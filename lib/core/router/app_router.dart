import 'dart:async';

import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/widgets/finroute_motion.dart';
import 'package:finroute_collect/core/widgets/widget_gallery_screen.dart';
import 'package:finroute_collect/features/archive/presentation/screens/archive_screen.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:finroute_collect/features/auth/presentation/screens/launch_screen.dart';
import 'package:finroute_collect/features/auth/presentation/screens/login_screen.dart';
import 'package:finroute_collect/features/history/presentation/screens/change_history_screen.dart';
import 'package:finroute_collect/features/ledger/presentation/screens/ledger_shell_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/close_period_screen.dart';
import 'package:finroute_collect/features/periods/presentation/screens/periods_screen.dart';
import 'package:finroute_collect/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Declarative [GoRouter] guarded by [AuthBloc] state transitions with smooth
/// native-feel page transitions.
class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    String initialLocation = AppRoutes.launch,
  }) : _refreshListenable = _GoRouterRefreshStream(authBloc.stream) {
    router = GoRouter(
      initialLocation: initialLocation,
      debugLogDiagnostics: kDebugMode,
      refreshListenable: _refreshListenable,
      redirect: (context, state) {
        final authState = authBloc.state;
        final loc = state.matchedLocation;

        if (kDebugMode && loc == AppRoutes.debugGallery) {
          return null;
        }

        if (authState.status == AuthStatus.unknown) {
          return loc == AppRoutes.launch ? null : AppRoutes.launch;
        }

        if (!authState.isSignedIn) {
          if (loc == AppRoutes.welcome || loc == AppRoutes.login) {
            return null;
          }
          if (authState.noticeMessage != null) {
            return AppRoutes.login;
          }
          return AppRoutes.welcome;
        }

        if (loc == AppRoutes.launch ||
            loc == AppRoutes.welcome ||
            loc == AppRoutes.login) {
          return AppRoutes.ledger;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.launch,
          pageBuilder: (context, state) => FinRoutePageTransitions.fade(
            key: state.pageKey,
            child: const LaunchScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          pageBuilder: (context, state) => FinRoutePageTransitions.fade(
            key: state.pageKey,
            child: const WelcomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
            key: state.pageKey,
            child: const LoginScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.ledger,
          pageBuilder: (context, state) => FinRoutePageTransitions.fade(
            key: state.pageKey,
            child: const LedgerShellScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.history,
          pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
            key: state.pageKey,
            child: const ChangeHistoryScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.periods,
          pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
            key: state.pageKey,
            child: const PeriodsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.closePeriod,
          pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
            key: state.pageKey,
            child: const ClosePeriodScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.archive,
          pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
            key: state.pageKey,
            child: const ArchiveScreen(),
          ),
        ),
        if (kDebugMode)
          GoRoute(
            path: AppRoutes.debugGallery,
            pageBuilder: (context, state) => FinRoutePageTransitions.slideFade(
              key: state.pageKey,
              child: const WidgetGalleryScreen(),
            ),
          ),
      ],
    );
  }

  late final GoRouter router;
  final _GoRouterRefreshStream _refreshListenable;

  void dispose() {
    _refreshListenable.dispose();
    router.dispose();
  }
}

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
