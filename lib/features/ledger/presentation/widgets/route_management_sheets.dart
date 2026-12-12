import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/customers/presentation/widgets/upi_qr_sheet.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sheet to add a new village divider section at the start or end of the route.
class AddVillageSheet extends StatefulWidget {
  const AddVillageSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.l10n.actionAddVillage,
      subtitle: context.isTelugu
          ? 'మీ రూట్‌లో కొత్త గ్రామం విభాగాన్ని జోడించండి.'
          : 'Add a village divider section to organize borrowers on your route.',
      builder: (_) => const AddVillageSheet(),
    );
  }

  @override
  State<AddVillageSheet> createState() => _AddVillageSheetState();
}

class _AddVillageSheetState extends State<AddVillageSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  bool _insertAtBeginning = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    await context.read<LedgerCubit>().addVillage(
      villageName: _nameCtrl.text.trim(),
      insertAtBeginning: _insertAtBeginning,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: l10n.tableVillageName,
            controller: _nameCtrl,
            requiredField: true,
            prefixIconData: LucideIcons.mapPin,
            hintText: isTelugu ? 'ఉదా: రామపురం' : 'e.g. Rampuram',
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return isTelugu
                    ? 'గ్రామం పేరు తప్పనిసరి'
                    : 'Village name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isTelugu ? 'స్థానం' : 'Placement on route',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.palette.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _OptionRadioCard(
            title: isTelugu ? 'రూట్ చివరలో జోడించు' : 'Add at end of route',
            subtitle: isTelugu
                ? 'చివరి గ్రామం తర్వాత చూపబడుతుంది'
                : 'Appears after existing villages',
            selected: !_insertAtBeginning,
            onTap: () => setState(() => _insertAtBeginning = false),
          ),
          const SizedBox(height: 8),
          _OptionRadioCard(
            title: isTelugu
                ? 'రూట్ ప్రారంభంలో జోడించు'
                : 'Add at beginning of route',
            subtitle: isTelugu
                ? 'జాబితా పైభాగంలో చూపబడుతుంది'
                : 'Appears at the top of the ledger',
            selected: _insertAtBeginning,
            onTap: () => setState(() => _insertAtBeginning = true),
          ),
          const SizedBox(height: AppSpacing.xl),
          FinRouteButton(
            label: l10n.actionAddVillage,
            icon: LucideIcons.mapPinPlus,
            expand: true,
            isLoading: _saving,
            onPressed: () => unawaited(_submit()),
          ),
        ],
      ),
    );
  }
}

/// Sheet to rename an existing village divider inline.
class RenameVillageSheet extends StatefulWidget {
  const RenameVillageSheet({
    required this.dividerRowId,
    required this.currentName,
    super.key,
  });

  final String dividerRowId;
  final String currentName;

  static Future<void> show(
    BuildContext context, {
    required String dividerRowId,
    required String currentName,
  }) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.isTelugu ? 'గ్రామం పేరు మార్చండి' : 'Rename village',
      subtitle: currentName,
      builder: (_) => RenameVillageSheet(
        dividerRowId: dividerRowId,
        currentName: currentName,
      ),
    );
  }

  @override
  State<RenameVillageSheet> createState() => _RenameVillageSheetState();
}

class _RenameVillageSheetState extends State<RenameVillageSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    await context.read<LedgerCubit>().renameVillage(
      dividerRowId: widget.dividerRowId,
      newName: _nameCtrl.text.trim(),
    );
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: context.l10n.tableVillageName,
            controller: _nameCtrl,
            requiredField: true,
            prefixIconData: LucideIcons.mapPin,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? (isTelugu
                      ? 'గ్రామం పేరు తప్పనిసరి'
                      : 'Village name is required')
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          FinRouteButton(
            label: context.l10n.actionSave,
            expand: true,
            isLoading: _saving,
            onPressed: () => unawaited(_submit()),
          ),
        ],
      ),
    );
  }
}

/// Sheet to append a new collection week column (`Week N+1` + auto +7d date).
class AddWeekSheet extends StatefulWidget {
  const AddWeekSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.l10n.actionAddWeek,
      subtitle: context.isTelugu
          ? 'వచ్చే వారం వసూలు తేదీని జోడించండి.'
          : 'Append the next weekly collection column.',
      builder: (_) => const AddWeekSheet(),
    );
  }

  @override
  State<AddWeekSheet> createState() => _AddWeekSheetState();
}

class _AddWeekSheetState extends State<AddWeekSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelCtrl;
  late final TextEditingController _dateCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final weeks = context.read<LedgerCubit>().state.snapshot.weeks;
    final nextNum = weeks.length + 1;
    _labelCtrl = TextEditingController(text: 'Week $nextNum');

    var suggestedDate = DateTime.now();
    if (weeks.isNotEmpty) {
      final lastDate = WeekDateUtils.parseFlexibleDate(weeks.last.date);
      if (lastDate != null) {
        suggestedDate = DateTime(
          lastDate.year,
          lastDate.month,
          lastDate.day + 7,
        );
      }
    }
    _dateCtrl = TextEditingController(
      text: WeekDateUtils.formatDmy(suggestedDate),
    );
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final initial =
        WeekDateUtils.parseFlexibleDate(_dateCtrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _dateCtrl.text = WeekDateUtils.formatDmy(picked));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    await context.read<LedgerCubit>().addWeek(
      label: _labelCtrl.text.trim(),
      date: _dateCtrl.text.trim(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: isTelugu ? 'వారం పేరు' : 'Week label',
            controller: _labelCtrl,
            requiredField: true,
            prefixIconData: LucideIcons.calendarRange,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? (isTelugu ? 'వారం పేరు తప్పనిసరి' : 'Week label is required')
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu ? 'వసూలు తేదీ' : 'Collection date',
            controller: _dateCtrl,
            readOnly: true,
            prefixIconData: LucideIcons.calendar,
            suffixIcon: IconButton(
              onPressed: _pickDate,
              icon: const Icon(LucideIcons.calendarDays, size: 17),
            ),
            onTap: () => unawaited(_pickDate()),
          ),
          const SizedBox(height: AppSpacing.xl),
          FinRouteButton(
            label: l10n.actionAddWeek,
            icon: LucideIcons.plus,
            expand: true,
            isLoading: _saving,
            onPressed: () => unawaited(_submit()),
          ),
        ],
      ),
    );
  }
}

/// Sheet to adjust Week 1's date and cascade +7 days across all week columns.
class EditWeekOneDateSheet extends StatefulWidget {
  const EditWeekOneDateSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.isTelugu ? 'వారం 1 తేదీని మార్చండి' : 'Edit Week 1 date',
      subtitle: context.isTelugu
          ? 'మిగిలిన అన్ని వారాల తేదీలు +7 రోజుల చొప్పున స్వయంచాలకంగా మారతాయి.'
          : 'All following weeks automatically shift by +7 days.',
      builder: (_) => const EditWeekOneDateSheet(),
    );
  }

  @override
  State<EditWeekOneDateSheet> createState() => _EditWeekOneDateSheetState();
}

class _EditWeekOneDateSheetState extends State<EditWeekOneDateSheet> {
  late DateTime _selectedDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final weeks = context.read<LedgerCubit>().state.snapshot.weeks;
    _selectedDate =
        (weeks.isNotEmpty
            ? WeekDateUtils.parseFlexibleDate(weeks.first.date)
            : null) ??
        DateTime.now();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final state = context.watch<LedgerCubit>().state;
    final weeks = state.snapshot.weeks;

    if (state.hasClosedPeriods) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.waitingSoft,
          borderRadius: AppRadii.card,
          border: Border.all(color: AppColors.waitingBorder),
        ),
        child: Text(
          isTelugu
              ? 'కాలం ముగించిన తర్వాత వారం తేదీలను మార్చలేము.'
              : 'Week dates are locked once a 4-month period has been closed.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.waitingDark,
          ),
        ),
      );
    }

    final previewDates = WeekDateUtils.recalculateWeeklyDates(
      _selectedDate,
      weeks.length.clamp(1, 52),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => unawaited(_pickDate()),
          borderRadius: AppRadii.card,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.palette.surfaceInput,
              borderRadius: AppRadii.card,
              border: Border.all(
                color: context.palette.isGlass
                    ? context.palette.glassBorder
                    : context.palette.ruleStrong,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.calendarDays,
                  size: 19,
                  color: context.palette.accent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTelugu ? 'వారం 1 తేదీ' : 'Week 1 start date',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        WeekDateUtils.formatDmy(_selectedDate),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  LucideIcons.pencil,
                  size: 16,
                  color: AppColors.slate,
                ),
              ],
            ),
          ),
        ),
        if (previewDates.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.routeBlueSoft,
              borderRadius: AppRadii.input,
            ),
            child: Text(
              isTelugu
                  ? 'వారాలు 1–${previewDates.length}: ${previewDates.first} → ${previewDates.last}'
                  : 'Preview (${previewDates.length} weeks): ${previewDates.first} → ${previewDates.last}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.routeBlueDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        FinRouteButton(
          label: l10n.actionSave,
          expand: true,
          isLoading: _saving,
          onPressed: () async {
            final navigator = Navigator.of(context);
            setState(() => _saving = true);
            await context.read<LedgerCubit>().recalculateWeekOneDate(
              _selectedDate,
            );
            if (mounted) navigator.pop();
          },
        ),
      ],
    );
  }
}

/// Sheet to batch-archive Paid Off customers or all active customers.
class BatchArchiveRenewSheet extends StatefulWidget {
  const BatchArchiveRenewSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.l10n.actionArchiveRenew,
      subtitle: context.isTelugu
          ? 'పూర్తయిన లోన్‌లను ఆర్కైవ్‌లోకి తరలించండి.'
          : 'Move completed or all active loans into Loan Archive.',
      builder: (_) => const BatchArchiveRenewSheet(),
    );
  }

  @override
  State<BatchArchiveRenewSheet> createState() => _BatchArchiveRenewSheetState();
}

class _BatchArchiveRenewSheetState extends State<BatchArchiveRenewSheet> {
  bool _paidOffOnly = true;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final customers = context
        .watch<LedgerCubit>()
        .state
        .snapshot
        .customers
        .where((c) => !c.isVillageDivider && !c.isArchived)
        .toList();
    final paidOffCount = customers
        .where((c) => LedgerCalculator.balanceDue(c) <= 0)
        .length;
    final totalCount = customers.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OptionRadioCard(
          title: isTelugu
              ? 'చెల్లింపు పూర్తయినవి మాత్రమే ($paidOffCount)'
              : 'Archive Paid Off only ($paidOffCount)',
          subtitle: isTelugu
              ? 'బ్యాలెన్స్ ₹ 0 ఉన్న కస్టమర్లు మాత్రమే ఆర్కైవ్ అవుతారు'
              : 'Archives borrowers with ₹ 0 balance remaining',
          selected: _paidOffOnly,
          onTap: () => setState(() => _paidOffOnly = true),
        ),
        const SizedBox(height: 10),
        _OptionRadioCard(
          title: isTelugu
              ? 'అందరు యాక్టివ్ కస్టమర్లు ($totalCount)'
              : 'Archive all active customers ($totalCount)',
          subtitle: isTelugu
              ? 'మొత్తం ప్రస్తుత జాబితాను ఆర్కైవ్‌లో సేవ్ చేస్తుంది'
              : 'Saves every active customer snapshot into Loan Archive',
          selected: !_paidOffOnly,
          onTap: () => setState(() => _paidOffOnly = false),
        ),
        const SizedBox(height: AppSpacing.xl),
        FinRouteButton(
          label: l10n.actionConfirm,
          expand: true,
          isLoading: _saving,
          onPressed: (_paidOffOnly ? paidOffCount == 0 : totalCount == 0)
              ? null
              : () async {
                  final navigator = Navigator.of(context);
                  setState(() => _saving = true);
                  await context.read<LedgerCubit>().batchArchive(
                    paidOffOnly: _paidOffOnly,
                  );
                  if (mounted) navigator.pop();
                },
        ),
      ],
    );
  }
}

/// View & Edit bottom sheet for the business / lender profile stored in
/// `tenant_settings` plus subscription plan & account overview.
class LenderProfileSheet extends StatefulWidget {
  const LenderProfileSheet({
    required this.accountEmail,
    this.subscriptionExpiresAtMs,
    super.key,
  });

  final String accountEmail;
  final int? subscriptionExpiresAtMs;

  static Future<void> show(
    BuildContext context, {
    required String accountEmail,
    int? subscriptionExpiresAtMs,
  }) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.l10n.actionLenderDetails,
      subtitle: accountEmail,
      builder: (_) => LenderProfileSheet(
        accountEmail: accountEmail,
        subscriptionExpiresAtMs: subscriptionExpiresAtMs,
      ),
    );
  }

  @override
  State<LenderProfileSheet> createState() => _LenderProfileSheetState();
}

class _LenderProfileSheetState extends State<LenderProfileSheet> {
  static const _collectionDays = [
    'Weekly',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Daily',
  ];

  static String _dayLabel(String day, bool isTelugu) {
    if (!isTelugu) return day;
    return switch (day) {
      'Weekly' => 'వారానికి ఒకసారి',
      'Sunday' => 'ఆదివారం',
      'Monday' => 'సోమవారం',
      'Tuesday' => 'మంగళవారం',
      'Wednesday' => 'బుధవారం',
      'Thursday' => 'గురువారం',
      'Friday' => 'శుక్రవారం',
      'Saturday' => 'శనివారం',
      'Daily' => 'ప్రతి రోజు',
      _ => day,
    };
  }

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _businessCtrl;
  late final TextEditingController _lenderCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _notesCtrl;
  String _collectionDay = 'Sunday';
  bool _saving = false;

  String get _upiEmailKey => widget.accountEmail.trim().isNotEmpty
      ? widget.accountEmail.trim().toLowerCase()
      : 'default';

  @override
  void initState() {
    super.initState();
    final profile = context.read<LedgerCubit>().state.snapshot.lenderProfile;
    _businessCtrl = TextEditingController(text: profile.businessName);
    _lenderCtrl = TextEditingController(text: profile.lenderName);
    _phoneCtrl = TextEditingController(text: profile.phone);
    final savedUpi = sl.isRegistered<AppPreferences>()
        ? sl<AppPreferences>().getOperatorUpiId(_upiEmailKey)
        : '';
    _upiCtrl = TextEditingController(text: savedUpi);
    _notesCtrl = TextEditingController(text: profile.notes);
    _collectionDay = _collectionDays.contains(profile.collectionDay)
        ? profile.collectionDay
        : 'Sunday';
  }

  @override
  void dispose() {
    _businessCtrl.dispose();
    _lenderCtrl.dispose();
    _phoneCtrl.dispose();
    _upiCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    if (sl.isRegistered<AppPreferences>()) {
      await sl<AppPreferences>().setOperatorUpiId(
        _upiEmailKey,
        _upiCtrl.text.trim(),
      );
    }
    if (!mounted) return;
    await context.read<LedgerCubit>().saveLenderProfile(
      LenderProfile(
        businessName: _businessCtrl.text.trim(),
        lenderName: _lenderCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        collectionDay: _collectionDay,
        notes: _notesCtrl.text.trim(),
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final expMs = widget.subscriptionExpiresAtMs;
    final hasPlan = expMs != null && expMs > 0;
    final expDate = hasPlan ? DateTime.fromMillisecondsSinceEpoch(expMs) : null;
    final now = DateTime.now();
    final daysLeft = expDate != null
        ? DateTime(
            expDate.year,
            expDate.month,
            expDate.day,
          ).difference(DateTime(now.year, now.month, now.day)).inDays
        : null;

    final p = context.palette;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.accountEmail.isNotEmpty || hasPlan) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: daysLeft != null && daysLeft <= 7
                    ? p.waitingSoft
                    : p.surfaceInput,
                borderRadius: AppRadii.card,
                border: Border.all(
                  color: daysLeft != null && daysLeft <= 7
                      ? p.waitingBorder
                      : (p.isGlass ? p.glassBorder : p.rule),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.accountEmail.isNotEmpty) ...[
                    Text(
                      l10n.lenderAccountEmail,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.accountEmail,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (expDate != null) ...[
                    if (widget.accountEmail.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.lenderSubscriptionPlan,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.lenderPlanEnds(
                                  WeekDateUtils.formatDmy(expDate),
                                ),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: daysLeft != null && daysLeft <= 7
                                          ? p.waitingDark
                                          : p.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (daysLeft != null && daysLeft <= 14)
                          FinRouteButton(
                            label: l10n.planRenewNow,
                            icon: LucideIcons.messageCircle,
                            variant: FinRouteButtonVariant.secondary,
                            compact: true,
                            onPressed: () {
                              final end = WeekDateUtils.formatDmy(expDate);
                              final msg =
                                  'Hello FinRoute Support, I would like to renew the plan for ${_businessCtrl.text.trim()} (${widget.accountEmail}, ends $end).';
                              unawaited(
                                launchUrl(
                                  Uri.https('wa.me', '/918978388567', {
                                    'text': msg,
                                  }),
                                  mode: LaunchMode.externalApplication,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          FinRouteTextField(
            label: isTelugu ? 'వ్యాపార పేరు' : 'Business name',
            controller: _businessCtrl,
            requiredField: true,
            prefixIconData: LucideIcons.store,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? (isTelugu
                      ? 'వ్యాపార పేరు తప్పనిసరి'
                      : 'Business name is required')
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu ? 'యజమాని / లెండర్ పేరు' : 'Lender / owner name',
            controller: _lenderCtrl,
            prefixIconData: LucideIcons.user,
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: l10n.tableMobileNumber,
            controller: _phoneCtrl,
            prefixIconData: LucideIcons.phone,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu
                ? 'UPI ID (QR వసూలు కోసం)'
                : 'UPI ID (for QR collect)',
            controller: _upiCtrl,
            prefixIconData: LucideIcons.qrCode,
            hintText: 'yourname@okaxis',
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              final raw = (v ?? '').trim();
              if (raw.isEmpty) return null;
              if (!UpiPaymentUri.isValidUpiId(raw)) {
                return isTelugu
                    ? 'సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi)'
                    : 'Enter a valid UPI ID (e.g. name@upi)';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isTelugu ? 'వసూలు రోజు' : 'Collection day',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: p.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final day in _collectionDays)
                Builder(
                  builder: (context) {
                    final selected = _collectionDay == day;
                    return InkWell(
                      onTap: () => setState(() => _collectionDay = day),
                      borderRadius: AppRadii.badge,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? AppColors.primaryActionGradient
                              : null,
                          color: selected ? null : p.surfaceInput,
                          borderRadius: AppRadii.badge,
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : (p.isGlass ? p.glassBorder : p.ruleStrong),
                          ),
                          boxShadow: selected ? AppColors.pillShadow : null,
                        ),
                        child: Text(
                          _dayLabel(day, isTelugu),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: selected ? Colors.white : p.inkSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu ? 'రూట్ / ఆఫీస్ నోట్స్' : 'Route / office notes',
            controller: _notesCtrl,
            maxLines: 3,
            hintText: isTelugu
                ? 'ఐచ్ఛిక గమనికలు'
                : 'Optional route schedule or office details',
          ),
          const SizedBox(height: AppSpacing.xl),
          FinRouteButton(
            label: l10n.actionSave,
            expand: true,
            isLoading: _saving,
            onPressed: () => unawaited(_save()),
          ),
        ],
      ),
    );
  }
}

class _OptionRadioCard extends StatelessWidget {
  const _OptionRadioCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.card,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? context.palette.accentSoft
              : context.palette.surfaceInput,
          borderRadius: AppRadii.card,
          border: Border.all(
            color: selected ? context.palette.accent : context.palette.rule,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? LucideIcons.circleDot : LucideIcons.circle,
              color: selected
                  ? context.palette.accent
                  : context.palette.slateMuted,
              size: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: selected
                          ? context.palette.accentDark
                          : context.palette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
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
