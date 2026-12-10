import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SessionMonitorState extends Equatable {
  const SessionMonitorState({
    this.isMonitoring = false,
    this.lastCheckedAt,
    this.revocationNotice,
  });

  final bool isMonitoring;
  final DateTime? lastCheckedAt;
  final String? revocationNotice;

  SessionMonitorState copyWith({
    bool? isMonitoring,
    DateTime? lastCheckedAt,
    String? revocationNotice,
    bool clearRevocation = false,
  }) {
    return SessionMonitorState(
      isMonitoring: isMonitoring ?? this.isMonitoring,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      revocationNotice: clearRevocation
          ? null
          : (revocationNotice ?? this.revocationNotice),
    );
  }

  @override
  List<Object?> get props => [isMonitoring, lastCheckedAt, revocationNotice];
}

/// Runs the 60-second single-device heartbeat, local session expiry guard, and
/// unexpected tenant JWT sign-out watcher.
///
/// Offline-first rule: network failures return `active == null` and NEVER log
/// the operator out while working without signal.
class SessionMonitorCubit extends Cubit<SessionMonitorState> {
  SessionMonitorCubit({
    required AuthRepository authRepository,
    AppPreferences? preferences,
    DateTime Function()? clock,
    Duration heartbeatInterval = const Duration(seconds: 60),
    Duration expiryCheckInterval = const Duration(seconds: 30),
  }) : _authRepository = authRepository,
       _preferences = preferences,
       _clock = clock ?? DateTime.now,
       _heartbeatInterval = heartbeatInterval,
       _expiryCheckInterval = expiryCheckInterval,
       super(const SessionMonitorState());

  final AuthRepository _authRepository;
  final AppPreferences? _preferences;
  final DateTime Function() _clock;
  final Duration _heartbeatInterval;
  final Duration _expiryCheckInterval;

  bool get _isTelugu => _preferences?.languageCode == 'te';

  String _tr(String en, String te) => _isTelugu ? te : en;

  OperatorSession? _activeSession;
  Timer? _heartbeatTimer;
  Timer? _expiryTimer;
  StreamSubscription<void>? _tenantSignOutSub;
  bool _heartbeatInFlight = false;

  void start(OperatorSession session) {
    stop();
    _activeSession = session;
    emit(const SessionMonitorState(isMonitoring: true));

    _expiryTimer = Timer.periodic(_expiryCheckInterval, (_) => _checkExpiry());

    _tenantSignOutSub = _authRepository.onUnexpectedTenantSignOut.listen((_) {
      if (_activeSession == null) return;
      _emitRevoked(
        _tr(
          'Your secure session ended. Please sign in again.',
          'మీ సురక్షిత సెషన్ ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి.',
        ),
      );
    });

    if (session.deviceSessionManaged) {
      unawaited(checkNow());
      _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
        unawaited(checkNow());
      });
    }
  }

  /// Invoked periodically and whenever the app resumes to the foreground.
  Future<void> checkNow() async {
    final session = _activeSession;
    if (session == null || _heartbeatInFlight) return;
    if (_checkExpiry()) return;
    if (!session.deviceSessionManaged) return;

    _heartbeatInFlight = true;
    try {
      final result = await _authRepository.pingHeartbeat(email: session.email);
      if (_activeSession == null) return;
      if (result.active == false) {
        final message = result.reason == 'suspended'
            ? _tr(
                'Your account has been suspended. Please contact your administrator.',
                'మీ ఖాతా తాత్కాలికంగా నిలిపివేయబడింది. దయచేసి మీ అడ్మినిస్ట్రేటర్‌ను సంప్రదించండి.',
              )
            : _tr(
                'You were signed out because this account was opened on another device or ended by your administrator.',
                'ఈ ఖాతా మరొక ఫోన్‌లో తెరవబడినందున లేదా అడ్మిన్ సెషన్ ముగించినందున మీరు లాగౌట్ అయ్యారు.',
              );
        _emitRevoked(message);
        return;
      }
      emit(state.copyWith(lastCheckedAt: _clock()));
    } finally {
      _heartbeatInFlight = false;
    }
  }

  bool _checkExpiry() {
    final session = _activeSession;
    if (session == null) return false;
    if (session.isLocallyExpired(_clock())) {
      _emitRevoked(
        _tr(
          'Your session has expired for security. Please sign in again.',
          'భద్రత కోసం మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి.',
        ),
      );
      return true;
    }
    return false;
  }

  void _emitRevoked(String notice) {
    stop();
    emit(
      SessionMonitorState(
        revocationNotice: notice,
      ),
    );
  }

  void stop() {
    _activeSession = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _expiryTimer?.cancel();
    _expiryTimer = null;
    unawaited(_tenantSignOutSub?.cancel());
    _tenantSignOutSub = null;
    if (state.isMonitoring) {
      emit(const SessionMonitorState());
    }
  }

  @override
  Future<void> close() async {
    stop();
    await super.close();
  }
}
