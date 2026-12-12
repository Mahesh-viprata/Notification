import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrivacyCubit & AnimatedRupeeText masking', () {
    test('persists privacy mode across cubit instances', () async {
      SharedPreferences.setMockInitialValues({});
      final raw = await SharedPreferences.getInstance();
      final prefs = AppPreferences(raw);
      final cubit = PrivacyCubit(prefs);

      expect(cubit.state, isFalse);

      await cubit.toggle();
      expect(cubit.state, isTrue);
      expect(prefs.privacyMode, isTrue);

      await cubit.close();

      final reloaded = PrivacyCubit(AppPreferences(raw));
      expect(reloaded.state, isTrue);

      await reloaded.setEnabled(enabled: false);
      expect(reloaded.state, isFalse);
      expect(prefs.privacyMode, isFalse);

      await reloaded.close();
    });

    testWidgets(
      'VaultPrivacyToggleButton masks and unmasks AnimatedRupeeText live',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = AppPreferences(await SharedPreferences.getInstance());
        final cubit = PrivacyCubit(prefs);
        addTearDown(cubit.close);

        await tester.pumpWidget(
          BlocProvider<PrivacyCubit>.value(
            value: cubit,
            child: MaterialApp(
              theme: AppTheme.light(const Locale('en')),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const Scaffold(
                body: Column(
                  children: [
                    VaultPrivacyToggleButton(),
                    AnimatedRupeeText(amount: 12500),
                    AnimatedRupeeText(amount: 500, maskable: false),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('₹ 12,500'), findsOneWidget);
        expect(find.text('₹ 500'), findsOneWidget);
        expect(find.text('₹ ••,•••'), findsNothing);

        await tester.tap(find.byType(VaultPrivacyToggleButton));
        await tester.pumpAndSettle();

        expect(find.text('₹ ••,•••'), findsOneWidget);
        expect(find.text('₹ 12,500'), findsNothing);
        // Non-maskable text remains visible.
        expect(find.text('₹ 500'), findsOneWidget);

        await tester.tap(find.byType(VaultPrivacyToggleButton));
        await tester.pumpAndSettle();

        expect(find.text('₹ 12,500'), findsOneWidget);
        expect(find.text('₹ ••,•••'), findsNothing);
      },
    );
  });
}
