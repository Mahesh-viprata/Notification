import 'dart:async';

import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:finroute_collect/features/auth/presentation/screens/launch_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  Widget wrapApp(Widget child, {Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      theme: AppTheme.light(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );
  }

  group('LaunchScreen & FinRouteSplashOverlay', () {
    testWidgets(
      'renders classic Obsidian & Gold splash cleanly in English and Telugu on 360x820',
      (tester) async {
        tester.view.physicalSize = const Size(360, 820);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var revealDone = false;
        await tester.pumpWidget(
          wrapApp(
            LaunchScreen(
              duration: const Duration(milliseconds: 400),
              onRevealCompleted: () => revealDone = true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(revealDone, isTrue);
        expect(find.text('FinRoute Collect'), findsOneWidget);
        expect(find.text('Weekly collection ledger'), findsOneWidget);
        expect(find.text('Private route ledger'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          wrapApp(
            const LaunchScreen(duration: Duration(milliseconds: 300)),
            locale: const Locale('te'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('వారపు వసూలు లెడ్జర్'), findsOneWidget);
        expect(find.text('సురక్షిత రూట్ ఖాతా'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'FinRouteSplashOverlay waits for both reveal and AuthBloc resolution then dissolves cleanly',
      (tester) async {
        final authBloc = _MockAuthBloc();
        final controller = StreamController<AuthState>.broadcast();
        addTearDown(controller.close);

        var current = const AuthState();
        when(() => authBloc.state).thenAnswer((_) => current);
        when(() => authBloc.stream).thenAnswer((_) => controller.stream);

        await tester.pumpWidget(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: wrapApp(
              const FinRouteSplashOverlay(
                revealDuration: Duration(milliseconds: 250),
                dissolveDuration: Duration(milliseconds: 150),
                child: Scaffold(body: Center(child: Text('Home Ready'))),
              ),
            ),
          ),
        );

        // Advance past revealDuration while auth is still unknown -> stays on splash.
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byType(LaunchScreen), findsOneWidget);

        // Resolve auth -> overlay cross-dissolves and unmounts cleanly.
        current = const AuthState(status: AuthStatus.unauthenticated);
        controller.add(current);
        await tester.pumpAndSettle();

        expect(find.byType(LaunchScreen), findsNothing);
        expect(find.text('Home Ready'), findsOneWidget);
      },
    );
  });
}
