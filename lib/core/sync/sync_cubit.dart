import 'dart:async';

import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reactive Cubit exposing [SyncStatusSnapshot] to AppBar pills, banners, and
/// the Unsent/Failed Changes sheet.
class SyncCubit extends Cubit<SyncStatusSnapshot> {
  SyncCubit(this._engine) : super(_engine.currentState) {
    _sub = _engine.stream.listen(emit);
  }

  final OutboxSyncEngine _engine;
  StreamSubscription<SyncStatusSnapshot>? _sub;

  Future<void> retryNow() => _engine.retryAllNow();

  Future<void> discardEntry(String id) => _engine.discardEntry(id);

  Future<int> flushNow() => _engine.flushNow();

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
