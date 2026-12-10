import 'package:finroute_collect/app.dart';
import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/widgets/finroute_checkbox.dart';
import 'package:finroute_collect/core/widgets/finroute_logo.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/widgets/change_password_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets(
    'Smoke: unauthenticated Welcome -> EN/TE toggle -> validation -> Login -> Ledger -> Sign out',
    (tester) async {
      final harness = await setupTestAppHarness();
      addTearDown(harness.dispose);

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      // 1. Lands on Welcome screen
      expect(find.text('Partner sign in'), findsOneWidget);
      expect(find.byType(FinRouteLogo), findsOneWidget);

      // 2. Switch to Telugu and open inquiry sheet
      await tester.tap(find.text('తె'));
      await tester.pumpAndSettle();
      expect(find.text('భాగస్వామి లాగిన్'), findsOneWidget);

      // Switch back to EN and enter Login screen
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Partner sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to your ledger'), findsOneWidget);

      // 3. Submit empty form -> blocked by validation
      await tester.tap(find.text('Sign in to tracker'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to your ledger'), findsOneWidget);
      expect(harness.authRepo.signInCount, 0);

      // 4. Enter invalid credentials and verify AuthBloc surfaces failure
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'wrong@finroute.site');
      await tester.enterText(fields.at(1), 'badpass');
      final consentCheckbox = find.byType(FinRouteCheckboxRow).at(1);
      await tester.ensureVisible(consentCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(consentCheckbox);
      await tester.pumpAndSettle();

      harness.authRepo.nextSignInError = const ValidationFailure(
        'Invalid email or password.',
      );
      final submitButton = find.text('Sign in to tracker');
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(find.text('Invalid email or password.'), findsOneWidget);
      expect(find.text('Sign in to your ledger'), findsOneWidget);

      // 5. Clear error and sign in cleanly -> lands on LedgerShellScreen
      harness.authRepo.nextSignInError = null;
      await tester.enterText(fields.at(0), 'operator@finroute.site');
      await tester.enterText(fields.at(1), 'StrongPass123');
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(harness.authRepo.signInCount, 1);
      expect(find.text('Collect'), findsOneWidget);
      expect(find.text('Ledger'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      // 6. Navigate to More -> Sign out -> back on WelcomeScreen
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final listFinder = find.byType(Scrollable).last;
      final signOutFinder = find.text('Sign out');
      await tester.scrollUntilVisible(
        signOutFinder,
        240,
        scrollable: listFinder,
      );
      await tester.ensureVisible(signOutFinder);
      await tester.pumpAndSettle();
      await tester.tap(signOutFinder);
      await tester.pumpAndSettle();

      // Confirm dialog
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();

      expect(harness.authRepo.signOutCount, 1);
      expect(find.text('Partner sign in'), findsOneWidget);
    },
  );

  testWidgets(
    'Smoke: restored session with mustChangePassword=true auto-opens forced ChangePasswordSheet',
    (tester) async {
      final harness = await setupTestAppHarness(
        initialSession: buildSampleSession(mustChangePassword: true),
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();

      expect(find.byType(ChangePasswordSheet), findsOneWidget);
      expect(find.text('Collect'), findsOneWidget);
    },
  );

  testWidgets(
    'Smoke: session revocation redirects authenticated operator to Login with notice banner',
    (tester) async {
      final harness = await setupTestAppHarness(
        initialSession: buildSampleSession(),
      );
      addTearDown(harness.dispose);

      await tester.pumpWidget(const FinRouteApp());
      await tester.pumpAndSettle();
      expect(find.text('Collect'), findsOneWidget);

      final shellContext = tester.element(find.text('Collect'));
      shellContext.read<AuthBloc>().add(
        const AuthSessionRevoked(
          'Signed in on another device. Please sign in again.',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign in to your ledger'), findsOneWidget);
      expect(
        find.text('Signed in on another device. Please sign in again.'),
        findsOneWidget,
      );
      expect(sl.isRegistered<AuthBloc>(), isTrue);
      expect(AppRoutes.login, '/login');
    },
  );
}
