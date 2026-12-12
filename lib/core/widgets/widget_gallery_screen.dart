import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Clean debug-only design system showcase reachable from More -> Gallery.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  final TextEditingController _amountController = TextEditingController(
    text: '500',
  );
  bool _markedPaid = false;
  String _selectedVillage = 'v1';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    ThemeCubit? themeCubit;
    try {
      themeCubit = context.watch<ThemeCubit>();
    } on Object {
      themeCubit = null;
    }

    return FinRouteGlassBackdrop(
      child: Scaffold(
        backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
        appBar: AppBar(
          title: Text(l10n.debugWidgetGallery),
          flexibleSpace: p.isGlass
              ? const FinRouteGlassAppBarBackground()
              : null,
          actions: const [
            ThemeModeButton(),
            SizedBox(width: 6),
            Padding(
              padding: EdgeInsets.only(right: AppSpacing.lg),
              child: LanguageToggle(),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            bottomInset + AppSpacing.xl,
          ),
          children: [
            if (themeCubit != null) ...[
              FinRouteCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Text('UI style', style: textTheme.titleSmall),
                    ),
                    FinRouteSegmentedControl<UiSurfaceStyle>(
                      height: 34,
                      selectedValue: themeCubit.surfaceStyle,
                      onChanged: (style) =>
                          unawaited(themeCubit!.setSurfaceStyle(style)),
                      options: const [
                        FinRouteSegmentOption<UiSurfaceStyle>(
                          value: UiSurfaceStyle.normal,
                          label: 'Normal',
                          icon: LucideIcons.layers,
                        ),
                        FinRouteSegmentOption<UiSurfaceStyle>(
                          value: UiSurfaceStyle.glass,
                          label: 'Glass',
                          icon: LucideIcons.sparkles,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            const RuledSummaryPanel(
              originalCapital: 1201700,
              totalPayable: 1529600,
              totalCollections: 407600,
              balanceDue: 1122000,
              netCashInHand: 407600,
            ),
            const SizedBox(height: AppSpacing.lg),
            FinRouteCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              backgroundColor: _markedPaid
                  ? p.paidSoft
                  : (p.isGlass ? p.glassSurface : p.surface),
              borderColor: _markedPaid
                  ? p.paidBorder
                  : (p.isGlass ? p.glassBorder : p.rule),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('దేవర సత్యవేణి', style: textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text('CUST-403', style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      StatusPill(
                        tone: _markedPaid
                            ? LoanStatusTone.paidOff
                            : LoanStatusTone.active,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: FinRouteAmountField(
                          controller: _amountController,
                          highlightedPaid: _markedPaid,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        height: 46,
                        child: FinRouteButton(
                          label: l10n.actionSaveAndNext,
                          compact: true,
                          onPressed: () {
                            setState(() => _markedPaid = !_markedPaid);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FinRouteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FinRoutePickerField<String>(
                    label: l10n.tableVillageName,
                    prefixIcon: LucideIcons.mapPin,
                    value: _selectedVillage,
                    options: const [
                      FinRoutePickerOption<String>(
                        value: 'v1',
                        label: 'Kakinada North',
                        subtitle: '24 borrowers',
                        icon: LucideIcons.mapPin,
                      ),
                      FinRoutePickerOption<String>(
                        value: 'v2',
                        label: 'Rajahmundry Rural',
                        subtitle: '18 borrowers',
                        icon: LucideIcons.mapPin,
                      ),
                      FinRoutePickerOption<String>(
                        value: 'v3',
                        label: 'Amalapuram',
                        subtitle: '12 borrowers',
                        icon: LucideIcons.mapPin,
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedVillage = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      SyncStatusPill(
                        state: SyncVisualState.saved,
                        label: l10n.syncAllSaved,
                      ),
                      SyncStatusPill(
                        state: SyncVisualState.waiting,
                        label: l10n.syncWaitingShort(2),
                      ),
                      const StatusPill(tone: LoanStatusTone.active),
                      const StatusPill(tone: LoanStatusTone.paidOff),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: FinRouteButton(
                          label: l10n.actionAddCustomer,
                          compact: true,
                          onPressed: () {
                            unawaited(
                              showAppBottomSheet<void>(
                                context: context,
                                title: l10n.actionAddCustomer,
                                builder: (_) => Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    FinRouteTextField(
                                      label: l10n.tableCustomerName,
                                      hintText: 'రాము / Ramu',
                                      requiredField: true,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    FinRouteButton(
                                      label: l10n.actionSave,
                                      expand: true,
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FinRouteButton(
                          label: l10n.actionDeleteWeek,
                          variant: FinRouteButtonVariant.secondary,
                          compact: true,
                          onPressed: () {
                            unawaited(
                              showAppConfirmDialog(
                                context: context,
                                title: l10n.actionDeleteWeek,
                                message: l10n.signOutUnsentMessage(2),
                                isDestructive: true,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
