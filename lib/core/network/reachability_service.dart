import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Reports network interface changes and performs lightweight real-internet
/// reachability probes so captive/no-internet Wi-Fi does not fool the outbox.
class ReachabilityService {
  ReachabilityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Stream<bool> get onInterfaceConnectedChanged =>
      _connectivity.onConnectivityChanged.map(_hasActiveInterface).distinct();

  Future<bool> hasActiveInterface() async {
    final results = await _connectivity.checkConnectivity();
    return _hasActiveInterface(results);
  }

  /// Confirms both an active network interface and DNS resolution for [host].
  Future<bool> isReachable({String? host}) async {
    if (!await hasActiveInterface()) return false;
    final targetHost = (host == null || host.isEmpty) ? 'supabase.co' : host;
    try {
      final result = await InternetAddress.lookup(
        targetHost,
      ).timeout(const Duration(seconds: 4));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }

  static bool _hasActiveInterface(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}
