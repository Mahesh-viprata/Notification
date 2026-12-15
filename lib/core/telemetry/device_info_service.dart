import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:finroute_collect/core/config/app_env.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Resolves human-readable device and app build metadata for `tenant-login`
/// single-device labels and `report-error` diagnostics.
class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? deviceInfo})
    : _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _deviceInfo;

  String _cachedDeviceLabel = 'FinRoute Mobile';
  String _cachedAppVersion = AppEnv.appBuild;

  String get deviceLabel => _cachedDeviceLabel;
  String get appVersion => _cachedAppVersion;

  Future<void> initialize() async {
    try {
      final pkg = await PackageInfo.fromPlatform();
      _cachedAppVersion = '${pkg.version}+${pkg.buildNumber}';
    } on Object catch (_) {
      // Fallback to default version in unit tests or unsupported platforms.
    }

    try {
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        final brand = info.manufacturer.trim();
        final model = info.model.trim();
        final release = info.version.release;
        _cachedDeviceLabel = 'FinRoute App on Android $release ($brand $model)';
      } else if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        _cachedDeviceLabel =
            'FinRoute App on iOS ${info.systemVersion} (${info.utsname.machine})';
      }
    } on Object catch (_) {
      // Keep default label if platform channels are unavailable.
    }
  }
}
