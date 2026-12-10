import 'dart:async';
import 'dart:convert';

import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/sync/outbox_executors.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

enum OutboxErrorDisposition { auth, retry, failed }

/// Single-flight FIFO offline outbox worker with coalescing, exponential
/// backoff (`5s -> 15s -> 60s -> 120s`), and auth-blocked safety.
class OutboxSyncEngine {
  OutboxSyncEngine({
    required LedgerLocalDao localDao,
    required TenantSupabaseManager tenantManager,
    required ReachabilityService reachability,
    required ErrorReporter errorReporter,
    OutboxExecutors executors = const OutboxExecutors(),
    Uuid? uuid,
  }) : _localDao = localDao,
       _tenantManager = tenantManager,
       _reachability = reachability,
       _errorReporter = errorReporter,
       _executors = executors,
       _uuid = uuid ?? const Uuid();

  final LedgerLocalDao _localDao;
  final TenantSupabaseManager _tenantManager;
  final ReachabilityService _reachability;
  final ErrorReporter _errorReporter;
  final OutboxExecutors _executors;
  final Uuid _uuid;

  final StreamController<SyncStatusSnapshot> _stateController =
      StreamController<SyncStatusSnapshot>.broadcast();

  SyncStatusSnapshot _state = const SyncStatusSnapshot();
  String? _activeTenantEmail;
  bool _draining = false;
  Timer? _retryTimer;
  StreamSubscription<bool>? _connectivitySub;

  SyncStatusSnapshot get currentState => _state;
  Stream<SyncStatusSnapshot> get stream => _stateController.stream;

  static const Duration _debounceDelay = Duration(milliseconds: 500);
  static const List<Duration> _backoffSchedule = [
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 60),
    Duration(seconds: 120),
  ];

  static Duration backoffForAttempt(int attempts) {
    final idx = (attempts - 1).clamp(0, _backoffSchedule.length - 1);
    return _backoffSchedule[idx];
  }

  /// Classifies errors identically to `Wt()` in the production web app.
  static OutboxErrorDisposition classifyError(Object error) {
    var code = '';
    var status = 0;
    var message = error.toString();

    if (error is PostgrestException) {
      code = error.code ?? '';
      message = error.message;
    } else if (error is AuthException) {
      status = int.tryParse(error.statusCode ?? '') ?? 0;
      message = error.message;
    } else if (error is FunctionException) {
      status = error.status;
      message = error.reasonPhrase ?? error.toString();
    }

    if (code == '42501' ||
        RegExp('permission denied', caseSensitive: false).hasMatch(message)) {
      return OutboxErrorDisposition.auth;
    }

    if (code == 'PGRST301' ||
        code == 'PGRST303' ||
        status == 401 ||
        status == 408 ||
        status == 429 ||
        status >= 500 ||
        RegExp(
          'jwt expired|invalid jwt|jwt|failed to fetch|socketexception|'
          'networkerror|timed? ?out|clientexception|failed host lookup',
          caseSensitive: false,
        ).hasMatch(message)) {
      return OutboxErrorDisposition.retry;
    }

    if (code.isNotEmpty &&
        (RegExp(r'^[0-9A-Z]{5}$').hasMatch(code) || code.startsWith('PGRST'))) {
      return OutboxErrorDisposition.failed;
    }
    return OutboxErrorDisposition.retry;
  }

  /// Binds the engine to [tenantEmail], recovers any mid-crash `sending` rows,
  /// and begins listening for network connectivity transitions.
  Future<void> attachTenant(String tenantEmail) async {
    _retryTimer?.cancel();
    _retryTimer = null;
    await _connectivitySub?.cancel();

    final key = tenantEmail.trim().toLowerCase();
    _activeTenantEmail = key;

    await _localDao.resetInterruptedSending(key);
    final entries = await _localDao.loadOutbox(key);
    _emit(
      _state.copyWith(
        entries: entries,
        authBlocked: false,
        clearNextRetry: true,
      ),
    );

    _connectivitySub = _reachability.onInterfaceConnectedChanged.listen(
      (connected) {
        if (connected && _state.pendingCount > 0 && !_state.authBlocked) {
          _scheduleDrain(Duration.zero);
        }
      },
    );

    if (_state.pendingCount > 0) {
      _scheduleDrain(_debounceDelay);
    }
  }

  Future<void> detachTenant() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    await _connectivitySub?.cancel();
    _connectivitySub = null;
    _activeTenantEmail = null;
    _emit(const SyncStatusSnapshot());
  }

  /// Creates an [OutboxItem] ready to persist alongside an optimistic write.
  OutboxItem buildItem({
    required String tenantEmail,
    required String actionType,
    required Map<String, dynamic> payload,
    String? coalesceKey,
    String label = '',
  }) {
    return OutboxItem(
      id: _uuid.v4(),
      tenantEmail: tenantEmail.trim().toLowerCase(),
      actionType: actionType,
      coalesceKey: coalesceKey,
      label: label,
      payloadJson: jsonEncode(payload),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Refreshes in-memory outbox list after an atomic local write + enqueue and
  /// schedules a debounced FIFO drain.
  Future<void> notifyEnqueued() async {
    final key = _activeTenantEmail;
    if (key == null) return;
    final entries = await _localDao.loadOutbox(key);
    _emit(_state.copyWith(entries: entries));
    _scheduleDrain(_debounceDelay);
  }

  /// Attempts to flush all pending outbox items immediately.
  /// Returns the number of pending items still remaining afterwards.
  Future<int> flushNow() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    _emit(_state.copyWith(clearNextRetry: true));

    // Wait briefly if another drain is currently finishing.
    for (var i = 0; i < 40 && _draining; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    await _drain();
    return _state.pendingCount;
  }

  /// Resets all failed items back to pending, clears `authBlocked`, and retries.
  Future<void> retryAllNow() async {
    final key = _activeTenantEmail;
    if (key == null) return;
    await _localDao.retryAllFailed(key);
    final entries = await _localDao.loadOutbox(key);
    _emit(
      _state.copyWith(
        entries: entries,
        authBlocked: false,
        clearNextRetry: true,
      ),
    );
    await flushNow();
  }

  Future<void> discardEntry(String id) async {
    final key = _activeTenantEmail;
    if (key == null) return;
    await _localDao.removeOutboxItem(id);
    final entries = await _localDao.loadOutbox(key);
    _emit(_state.copyWith(entries: entries));
  }

  void updateCloudStatus({
    required bool connected,
    String? error,
    String? bannerText,
  }) {
    _emit(
      _state.copyWith(
        cloudConnected: connected,
        cloudError: error,
        clearCloudError: error == null,
        statusBannerText: bannerText,
        clearStatusBannerText: bannerText == null,
      ),
    );
  }

  void _scheduleDrain(Duration delay) {
    _retryTimer?.cancel();
    if (delay > _debounceDelay) {
      _emit(
        _state.copyWith(
          nextRetryAtMs: DateTime.now().add(delay).millisecondsSinceEpoch,
        ),
      );
    }
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      _emit(_state.copyWith(clearNextRetry: true));
      unawaited(_drain());
    });
  }

  Future<void> _drain() async {
    if (_draining) return;
    final key = _activeTenantEmail;
    final client = _tenantManager.client;
    if (key == null || client == null || _state.authBlocked) return;

    if (!await _reachability.hasActiveInterface()) {
      updateCloudStatus(connected: false);
      return;
    }

    _draining = true;
    _emit(_state.copyWith(isSending: true));

    try {
      while (_activeTenantEmail == key) {
        final entries = await _localDao.loadOutbox(key);
        _emit(_state.copyWith(entries: entries));

        OutboxItem? next;
        for (final item in entries) {
          if (item.state == OutboxItemState.pending ||
              item.state == OutboxItemState.sending) {
            next = item;
            break;
          }
        }
        if (next == null) {
          updateCloudStatus(connected: true);
          return;
        }

        await _localDao.updateOutboxItem(
          next.id,
          state: OutboxItemState.sending,
        );
        _emit(_state.copyWith(entries: await _localDao.loadOutbox(key)));

        try {
          await _executors.execute(
            client,
            actionType: next.actionType,
            payloadJson: next.payloadJson,
          );
          await _localDao.removeOutboxItem(next.id);
          _emit(
            _state.copyWith(
              entries: await _localDao.loadOutbox(key),
              cloudConnected: true,
              clearCloudError: true,
            ),
          );
        } on Object catch (error) {
          final disposition = classifyError(error);
          final attempts = next.attempts + 1;
          final errText = error.toString();

          if (disposition == OutboxErrorDisposition.failed) {
            await _localDao.updateOutboxItem(
              next.id,
              state: OutboxItemState.failed,
              attempts: attempts,
              lastError: errText,
            );
            _emit(_state.copyWith(entries: await _localDao.loadOutbox(key)));
            unawaited(
              _errorReporter.report(
                kind: 'save_failed',
                error: '${next.actionType}: $errText',
                page: 'outbox',
              ),
            );
            continue;
          }

          await _localDao.updateOutboxItem(
            next.id,
            state: OutboxItemState.pending,
            attempts: attempts,
            lastError: errText,
          );
          final updatedEntries = await _localDao.loadOutbox(key);

          if (disposition == OutboxErrorDisposition.auth) {
            _emit(
              _state.copyWith(
                entries: updatedEntries,
                authBlocked: true,
                cloudConnected: false,
                cloudError: errText,
              ),
            );
            return;
          }

          _emit(
            _state.copyWith(
              entries: updatedEntries,
              cloudConnected: false,
              cloudError: errText,
            ),
          );
          _scheduleDrain(backoffForAttempt(attempts));
          return;
        }
      }
    } finally {
      _draining = false;
      _emit(_state.copyWith(isSending: false));
    }
  }

  void _emit(SyncStatusSnapshot next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  Future<void> dispose() async {
    await detachTenant();
    await _stateController.close();
  }
}
