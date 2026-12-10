import 'dart:async';
import 'dart:ui';

import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:flutter/widgets.dart';

/// Initializes bindings, DI container, and global sanitized crash reporting
/// before running [FinRouteApp].
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final errorReporter = sl<ErrorReporter>();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(
      errorReporter.report(
        kind: 'crash',
        error: details.exception,
        stackTrace: details.stack,
        page: details.context?.toDescription() ?? 'flutter_error',
      ),
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(
      errorReporter.report(
        kind: 'error',
        error: error,
        stackTrace: stack,
        page: 'platform_dispatcher',
      ),
    );
    return true;
  };

  runApp(const FinRouteApp());
}
