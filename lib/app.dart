import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/router/app_router.dart';
import 'package:finroute_collect/core/security/app_lock_cubit.dart';
import 'package:finroute_collect/core/security/app_lock_gate.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:finroute_collect/features/auth/presentation/screens/launch_screen.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/session/presentation/bloc/session_monitor_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Root widget for FinRoute Collect wiring BLoCs, lifecycle heartbeat & sync
/// flushes, bilingual theme, and auth-guarded routing.
class FinRouteApp extends StatefulWidget {
  const FinRouteApp({
    super.key,
    this.initialLocation,
    this.showLaunchSplash,
  });

  final String? initialLocation;

  /// Controls whether the branded Obsidian & Gold cold-start splash overlay
  /// runs before revealing the active route. Defaults to `true` on normal cold
  /// start (`initialLocation == null`) and `false` for deep initial routes.
  final bool? showLaunchSplash;

  @override
  State<FinRouteApp> createState() => _FinRouteAppState();
}

class _FinRouteAppState extends State<FinRouteApp> with WidgetsBindingObserver {
  late final LocaleCubit _localeCubit;
  late final ThemeCubit _themeCubit;
  late final PrivacyCubit _privacyCubit;
  late final AppLockCubit _appLockCubit;
  late final AuthBloc _authBloc;
  late final SessionMonitorCubit _sessionMonitor;
  late final SyncCubit _syncCubit;
  late final LedgerCubit _ledgerCubit;
  late final AppRouter _appRouter;
  String? _activeTenantEmail;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _localeCubit = sl<LocaleCubit>();
    _themeCubit = sl<ThemeCubit>();
    _privacyCubit = sl<PrivacyCubit>();
    _appLockCubit = sl<AppLockCubit>();
    _authBloc = sl<AuthBloc>()..add(const AuthStarted());
    _sessionMonitor = sl<SessionMonitorCubit>();
    _syncCubit = sl<SyncCubit>();
    _ledgerCubit = sl<LedgerCubit>();
    _appRouter = AppRouter(
      authBloc: _authBloc,
      initialLocation: widget.initialLocation ?? '/',
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _appLockCubit.noteAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      _appLockCubit.noteAppResumed();
      unawaited(_sessionMonitor.checkNow());
      if (_activeTenantEmail != null) {
        unawaited(_syncCubit.flushNow());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _appRouter.dispose();
    unawaited(_ledgerCubit.close());
    unawaited(_syncCubit.close());
    unawaited(_sessionMonitor.close());
    unawaited(_authBloc.close());
    unawaited(_appLockCubit.close());
    unawaited(_privacyCubit.close());
    unawaited(_themeCubit.close());
    unawaited(_localeCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: _localeCubit),
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<PrivacyCubit>.value(value: _privacyCubit),
        BlocProvider<AppLockCubit>.value(value: _appLockCubit),
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SessionMonitorCubit>.value(value: _sessionMonitor),
        BlocProvider<SyncCubit>.value(value: _syncCubit),
        BlocProvider<LedgerCubit>.value(value: _ledgerCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (prev, curr) =>
                prev.isSignedIn != curr.isSignedIn ||
                prev.session != curr.session,
            listener: (context, state) {
              if (state.isSignedIn && state.session != null) {
                final session = state.session!;
                _sessionMonitor.start(session);
                final emailKey = session.email.trim().toLowerCase();
                if (_activeTenantEmail != emailKey) {
                  _activeTenantEmail = emailKey;
                  unawaited(_ledgerCubit.initializeForTenant(emailKey));
                }
              } else {
                _sessionMonitor.stop();
                _appLockCubit.unlockForSignOut();
                if (_activeTenantEmail != null) {
                  _activeTenantEmail = null;
                  unawaited(_ledgerCubit.clearOnSignOut());
                }
              }
            },
          ),
          BlocListener<SessionMonitorCubit, SessionMonitorState>(
            listenWhen: (prev, curr) =>
                curr.revocationNotice != null &&
                curr.revocationNotice != prev.revocationNotice,
            listener: (context, state) {
              final notice = state.revocationNotice;
              if (notice != null) {
                _authBloc.add(AuthSessionRevoked(notice));
              }
            },
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) {
            return BlocBuilder<ThemeCubit, AppAppearance>(
              builder: (context, appearance) {
                return MaterialApp.router(
                  title: 'FinRoute Collect',
                  debugShowCheckedModeBanner: false,
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  theme: AppTheme.light(locale, glass: appearance.isGlass),
                  darkTheme: AppTheme.dark(locale, glass: appearance.isGlass),
                  themeMode: appearance.themeMode,
                  themeAnimationDuration: const Duration(milliseconds: 140),
                  themeAnimationCurve: Curves.easeOutCubic,
                  routerConfig: _appRouter.router,
                  builder: (context, child) {
                    final gated = AppLockGate(
                      child: child ?? const SizedBox.shrink(),
                    );
                    final enableSplash =
                        widget.showLaunchSplash ??
                        (widget.initialLocation == null);
                    return FinRouteSplashOverlay(
                      enabled: enableSplash,
                      child: gated,
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
