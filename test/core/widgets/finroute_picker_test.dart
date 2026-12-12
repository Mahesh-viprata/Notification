import 'package:finroute_collect/core/l10n/app_localizations.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_theme.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  group('FinRoutePickerField & showFinRoutePickerSheet', () {
    testWidgets(
      'opens frosted picker sheet, filters >6 options via search, and returns selection',
      (tester) async {
        String? selected = 'c1';
        final options = <FinRoutePickerOption<String?>>[
          const FinRoutePickerOption<String?>(
            value: null,
            label: 'Any borrower',
            icon: LucideIcons.sparkles,
          ),
          for (var i = 1; i <= 8; i++)
            FinRoutePickerOption<String?>(
              value: 'c$i',
              label: 'Borrower $i',
              subtitle: 'CUST-10$i',
              icon: LucideIcons.user,
            ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(const Locale('en'), glass: true),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FinRouteGlassBackdrop(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      expect(context.isGlassMode, isTrue);
                      return FinRoutePickerField<String?>(
                        label: 'Select borrower',
                        value: selected,
                        options: options,
                        onChanged: (v) => setState(() => selected = v),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        expect(find.text('Borrower 1'), findsOneWidget);

        // Open the modern frosted bottom sheet
        await tester.tap(find.text('Borrower 1'));
        await tester.pumpAndSettle();

        // Auto-search appears because options.length > 6
        expect(find.byType(TextField), findsOneWidget);

        // Filter down to Borrower 7
        await tester.enterText(find.byType(TextField), 'CUST-107');
        await tester.pumpAndSettle();
        expect(find.text('Borrower 7'), findsOneWidget);
        expect(find.text('Borrower 2'), findsNothing);

        // Select Borrower 7
        await tester.tap(find.text('Borrower 7'));
        await tester.pumpAndSettle();
        expect(selected, 'c7');
        expect(find.text('Borrower 7'), findsOneWidget);

        // Re-open and pick the nullable `null` option cleanly
        await tester.tap(find.text('Borrower 7'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Any borrower'));
        await tester.pumpAndSettle();
        expect(selected, isNull);
        expect(find.text('Any borrower'), findsOneWidget);
      },
    );

    testWidgets(
      'renders cleanly in Glass Dark theme without overflow or exceptions',
      (tester) async {
        var picked = 'week_2';
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(const Locale('en'), glass: true),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FinRouteGlassBackdrop(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  title: const Text('Picker test'),
                  flexibleSpace: const FinRouteGlassAppBarBackground(),
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: FinRouteCard(
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        expect(context.isGlassMode, isTrue);
                        expect(context.palette.isDark, isTrue);
                        return FinRoutePickerField<String>(
                          label: 'Collection week',
                          value: picked,
                          options: const [
                            FinRoutePickerOption<String>(
                              value: 'week_1',
                              label: 'Week 1',
                              subtitle: '05/04/2026',
                            ),
                            FinRoutePickerOption<String>(
                              value: 'week_2',
                              label: 'Week 2',
                              subtitle: '12/04/2026',
                            ),
                          ],
                          onChanged: (v) => setState(() => picked = v),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Week 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Week 1'));
        await tester.pumpAndSettle();
        expect(picked, 'week_1');
        expect(tester.takeException(), isNull);
      },
    );
  });
}
