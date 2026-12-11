import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Modal bottom sheet to add a new customer or edit an existing customer.
class AddEditCustomerSheet extends StatefulWidget {
  const AddEditCustomerSheet({
    this.existing,
    this.initialVillageRowId,
    super.key,
  });

  final LedgerCustomer? existing;
  final String? initialVillageRowId;

  static Future<void> showAdd(
    BuildContext context, {
    String? initialVillageRowId,
    String? initialVillageName,
  }) {
    final l10n = context.l10n;
    return showAppBottomSheet<void>(
      context: context,
      title: l10n.actionAddCustomer,
      subtitle: initialVillageName != null && initialVillageName.isNotEmpty
          ? initialVillageName
          : null,
      builder: (_) => AddEditCustomerSheet(
        initialVillageRowId: initialVillageRowId,
      ),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required LedgerCustomer customer,
  }) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'కస్టమర్ వివరాలను సవరించండి' : 'Edit customer details',
      subtitle: customer.id,
      builder: (_) => AddEditCustomerSheet(existing: customer),
    );
  }

  @override
  State<AddEditCustomerSheet> createState() => _AddEditCustomerSheetState();
}

class _AddEditCustomerSheetState extends State<AddEditCustomerSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _payableCtrl;
  late final TextEditingController _capitalCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _dateCtrl;

  String? _selectedVillageRowId;
  String? _selectedStartWeekId;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ledgerState = context.read<LedgerCubit>().state;
    final c = widget.existing;
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _payableCtrl = TextEditingController(
      text: c != null && c.disbursed > 0
          ? CurrencyFormatter.formatEditable(c.disbursed)
          : '',
    );
    _capitalCtrl = TextEditingController(
      text: c != null && c.originalAmount > 0
          ? CurrencyFormatter.formatEditable(c.originalAmount)
          : '',
    );
    _phoneCtrl = TextEditingController(text: c?.phone ?? '');
    _dateCtrl = TextEditingController(
      text: c != null && c.disbursedDate.isNotEmpty
          ? c.disbursedDate
          : WeekDateUtils.formatDmy(DateTime.now()),
    );

    if (c != null) {
      final match = ledgerState.villages.cast<VillageOption?>().firstWhere(
        (v) =>
            v != null &&
            ((c.villageId != null && v.id == c.villageId) ||
                (c.villageName.isNotEmpty &&
                    v.name.toLowerCase() == c.villageName.toLowerCase())),
        orElse: () => null,
      );
      _selectedVillageRowId = match?.rowId ?? '__top__';
      _selectedStartWeekId = c.startWeekId;
    } else {
      _selectedVillageRowId = widget.initialVillageRowId ?? '__top__';
      _selectedStartWeekId =
          ledgerState.activeCollectWeek?.id ??
          (ledgerState.openWeeks.isNotEmpty
              ? ledgerState.openWeeks.last.id
              : null);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _payableCtrl.dispose();
    _capitalCtrl.dispose();
    _phoneCtrl.dispose();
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

    final cubit = context.read<LedgerCubit>();
    final payable = double.tryParse(_payableCtrl.text.trim()) ?? 0;
    final capital = double.tryParse(_capitalCtrl.text.trim()) ?? payable;
    final villageArg = _selectedVillageRowId == '__top__'
        ? null
        : _selectedVillageRowId;

    if (_isEdit) {
      final original = widget.existing!;
      final villages = cubit.state.villages;
      final currentMatch = villages.cast<VillageOption?>().firstWhere(
        (v) =>
            v != null &&
            ((original.villageId != null && v.id == original.villageId) ||
                (original.villageName.isNotEmpty &&
                    v.name.toLowerCase() ==
                        original.villageName.toLowerCase())),
        orElse: () => null,
      );
      final currentRowId = currentMatch?.rowId ?? '__top__';
      final villageChanged = _selectedVillageRowId != currentRowId;

      await cubit.updateCustomerDetails(
        original: original,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        disbursed: payable,
        originalAmount: capital > 0 ? capital : payable,
        disbursedDate: _dateCtrl.text.trim(),
        targetVillageRowId: villageChanged ? _selectedVillageRowId : null,
      );
    } else {
      await cubit.addCustomer(
        name: _nameCtrl.text.trim(),
        payableAmount: payable,
        originalCapital: capital > 0 ? capital : payable,
        phone: _phoneCtrl.text.trim(),
        disbursedDate: _dateCtrl.text.trim(),
        startWeekId: _selectedStartWeekId,
        villageDividerRowId: villageArg,
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final state = context.watch<LedgerCubit>().state;
    final villages = state.villages;
    final weeks = state.openWeeks;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: l10n.tableCustomerName,
            controller: _nameCtrl,
            requiredField: true,
            prefixIconData: LucideIcons.user,
            hintText: isTelugu
                ? 'కస్టమర్ పేరు నమోదు చేయండి'
                : 'Enter full name',
            textInputAction: TextInputAction.next,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return isTelugu
                    ? 'పేరు తప్పనిసరి'
                    : 'Customer name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),

          // Village selector
          Text(
            l10n.tableVillageName,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(
            initialValue: _selectedVillageRowId ?? '__top__',
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: context.palette.surfaceInput,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: AppRadii.input,
                borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
              ),
            ),
            items: [
              DropdownMenuItem<String>(
                value: '__top__',
                child: Text(l10n.quickCollectGeneral),
              ),
              for (final v in villages)
                DropdownMenuItem<String>(
                  value: v.rowId,
                  child: Text(v.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (val) => setState(() => _selectedVillageRowId = val),
          ),
          const SizedBox(height: AppSpacing.md),

          // Payable & Original Capital side-by-side
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FinRouteAmountField(
                  label: '${l10n.kpiTotalPayable} *',
                  controller: _payableCtrl,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final parsed = double.tryParse(v?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return isTelugu ? 'చెల్లుబాటు మొత్తం' : 'Enter amount';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FinRouteAmountField(
                  label: l10n.kpiOriginalCapital,
                  controller: _capitalCtrl,
                  hintText: isTelugu ? 'ఐచ్ఛికం' : 'Optional',
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          FinRouteTextField(
            label: l10n.tableMobileNumber,
            controller: _phoneCtrl,
            prefixIconData: LucideIcons.phone,
            keyboardType: TextInputType.phone,
            hintText: isTelugu
                ? '10 అంకెల మొబైల్ నంబర్'
                : '10-digit mobile number',
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s]')),
            ],
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),

          FinRouteTextField(
            label: l10n.tableGivenDate,
            controller: _dateCtrl,
            readOnly: true,
            prefixIconData: LucideIcons.calendar,
            suffixIcon: IconButton(
              onPressed: _pickDate,
              icon: const Icon(LucideIcons.calendarDays, size: 17),
            ),
            onTap: () => unawaited(_pickDate()),
          ),

          if (!_isEdit && weeks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              isTelugu ? 'ప్రారంభ వారం' : 'Starting week',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _selectedStartWeekId ?? weeks.last.id,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: context.palette.surfaceInput,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                ),
              ),
              items: [
                for (final w in weeks)
                  DropdownMenuItem<String>(
                    value: w.id,
                    child: Text(
                      w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (val) => setState(() => _selectedStartWeekId = val),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: FinRouteButton(
                  label: l10n.actionCancel,
                  variant: FinRouteButtonVariant.secondary,
                  expand: true,
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FinRouteButton(
                  label: _isEdit ? l10n.actionSave : l10n.actionAddCustomer,
                  expand: true,
                  isLoading: _saving,
                  onPressed: () => unawaited(_submit()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal bottom sheet to archive a completed/active loan cycle and issue a new
/// loan amount for the same customer.
class RenewLoanSheet extends StatefulWidget {
  const RenewLoanSheet({
    required this.customer,
    super.key,
  });

  final LedgerCustomer customer;

  static Future<void> show(
    BuildContext context, {
    required LedgerCustomer customer,
  }) {
    return showAppBottomSheet<void>(
      context: context,
      title: context.l10n.actionRenewLoan,
      subtitle: customer.name.isNotEmpty ? customer.name : customer.id,
      builder: (_) => RenewLoanSheet(customer: customer),
    );
  }

  @override
  State<RenewLoanSheet> createState() => _RenewLoanSheetState();
}

class _RenewLoanSheetState extends State<RenewLoanSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _dateCtrl;
  String? _selectedWeekId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<LedgerCubit>().state;
    _amountCtrl = TextEditingController(
      text: widget.customer.disbursed > 0
          ? widget.customer.disbursed.round().toString()
          : '',
    );
    _dateCtrl = TextEditingController(
      text: WeekDateUtils.formatDmy(DateTime.now()),
    );
    _selectedWeekId =
        state.activeCollectWeek?.id ??
        (state.openWeeks.isNotEmpty ? state.openWeeks.last.id : null);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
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

    final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    await context.read<LedgerCubit>().renewCustomer(
      customer: widget.customer,
      newAmount: amt,
      newDate: _dateCtrl.text.trim(),
      renewedAtWeek: _selectedWeekId ?? '',
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final weeks = context.watch<LedgerCubit>().state.openWeeks;
    final paid = LedgerCalculator.totalPaid(widget.customer);
    final due = LedgerCalculator.balanceDue(widget.customer);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.palette.surfaceInput,
              borderRadius: AppRadii.card,
              border: Border.all(color: context.palette.rule),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTelugu
                      ? 'ప్రస్తుత లోన్ ఆర్కైవ్‌లో సేవ్ చేయబడి కొత్త లోన్ ప్రారంభమవుతుంది.'
                      : 'The current loan cycle will be saved to Archive and a fresh cycle will begin.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMini(
                        label: l10n.kpiTotalPayable,
                        value: CurrencyFormatter.formatInr(
                          widget.customer.disbursed,
                        ),
                      ),
                    ),
                    Expanded(
                      child: _SummaryMini(
                        label: l10n.tableTotalPaid,
                        value: CurrencyFormatter.formatInr(paid),
                        color: AppColors.paidDark,
                      ),
                    ),
                    Expanded(
                      child: _SummaryMini(
                        label: l10n.tableRemainingDue,
                        value: CurrencyFormatter.formatInr(due),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          FinRouteAmountField(
            label: isTelugu
                ? 'కొత్త చెల్లించవలసిన మొత్తం (₹) *'
                : 'New payable amount (₹) *',
            controller: _amountCtrl,
            validator: (v) {
              final parsed = double.tryParse(v?.trim() ?? '');
              if (parsed == null || parsed <= 0) {
                return isTelugu
                    ? 'కొత్త మొత్తం నమోదు చేయండి'
                    : 'Enter a valid amount';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),

          FinRouteTextField(
            label: isTelugu ? 'కొత్త లోన్ తేదీ' : 'New issue date',
            controller: _dateCtrl,
            readOnly: true,
            prefixIconData: LucideIcons.calendar,
            suffixIcon: IconButton(
              onPressed: _pickDate,
              icon: const Icon(LucideIcons.calendarDays, size: 17),
            ),
            onTap: () => unawaited(_pickDate()),
          ),

          if (weeks.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              isTelugu ? 'పునరుద్ధరణ వారం' : 'Renewal start week',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            DropdownButtonFormField<String>(
              initialValue: _selectedWeekId ?? weeks.last.id,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: context.palette.surfaceInput,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
                ),
              ),
              items: [
                for (final w in weeks)
                  DropdownMenuItem<String>(
                    value: w.id,
                    child: Text(
                      w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (val) => setState(() => _selectedWeekId = val),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: FinRouteButton(
                  label: l10n.actionCancel,
                  variant: FinRouteButtonVariant.secondary,
                  expand: true,
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FinRouteButton(
                  label: l10n.actionRenewLoan,
                  icon: LucideIcons.refreshCw,
                  expand: true,
                  isLoading: _saving,
                  onPressed: () => unawaited(_submit()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Modal bottom sheet capturing a mandatory deletion reason before saving the
/// borrower record to `loan_archive`.
class DeleteCustomerSheet extends StatefulWidget {
  const DeleteCustomerSheet({
    required this.customer,
    super.key,
  });

  final LedgerCustomer customer;

  static Future<void> show(
    BuildContext context, {
    required LedgerCustomer customer,
  }) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'కస్టమర్ తొలగించండి' : 'Delete & save to archive',
      subtitle: customer.name.isNotEmpty ? customer.name : customer.id,
      builder: (_) => DeleteCustomerSheet(customer: customer),
    );
  }

  @override
  State<DeleteCustomerSheet> createState() => _DeleteCustomerSheetState();
}

class _DeleteCustomerSheetState extends State<DeleteCustomerSheet> {
  static const List<({String en, String te})> _quickReasons = [
    (en: 'Loan fully paid off', te: 'లోన్ పూర్తిగా చెల్లించబడింది'),
    (en: 'Duplicate entry', te: 'డూప్లికేట్ నమోదు'),
    (en: 'Customer relocated', te: 'కస్టమర్ వేరే ఊరికి వెళ్లారు'),
    (en: 'Settled & closed early', te: 'ముందే సెటిల్ చేసి ముగించారు'),
    (en: 'Entered by mistake', te: 'పొరపాటున నమోదైంది'),
  ];

  final _reasonCtrl = TextEditingController();
  bool _deleting = false;
  String? _errorText;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete() async {
    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      setState(() {
        _errorText = context.isTelugu
            ? 'దయచేసి కారణం ఎంచుకోండి లేదా నమోదు చేయండి.'
            : 'Please pick or type a reason before deleting.';
      });
      return;
    }

    setState(() {
      _deleting = true;
      _errorText = null;
    });

    await context.read<LedgerCubit>().deleteCustomerToArchive(
      customer: widget.customer,
      reason: reason,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.dangerSoft,
            borderRadius: AppRadii.card,
            border: Border.all(color: AppColors.dangerBorder),
          ),
          child: Text(
            isTelugu
                ? '"${widget.customer.name}" యాక్టివ్ ట్రాకర్ నుండి తొలగించబడి లోన్ ఆర్కైవ్‌లో భద్రపరచబడతారు.'
                : '"${widget.customer.name}" will be removed from the active route and preserved in Loan Archive with their full payment history.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.dangerDark,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isTelugu ? 'కారణం ఎంచుకోండి' : 'Quick reasons',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.inkSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in _quickReasons)
              ChoiceChip(
                label: Text(isTelugu ? preset.te : preset.en),
                selected:
                    _reasonCtrl.text.trim() ==
                    (isTelugu ? preset.te : preset.en),
                onSelected: (_) {
                  final text = isTelugu ? preset.te : preset.en;
                  setState(() {
                    _reasonCtrl.text = text;
                    _errorText = null;
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FinRouteTextField(
          label: l10n.archiveReasonNotes,
          controller: _reasonCtrl,
          requiredField: true,
          maxLines: 2,
          errorText: _errorText,
          hintText: isTelugu
              ? 'కారణం లేదా నోట్ నమోదు చేయండి'
              : 'Enter reason or note',
          onChanged: (_) {
            if (_errorText != null) {
              setState(() => _errorText = null);
            }
          },
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: FinRouteButton(
                label: l10n.actionCancel,
                variant: FinRouteButtonVariant.secondary,
                expand: true,
                onPressed: _deleting ? null : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FinRouteButton(
                label: l10n.actionDelete,
                icon: LucideIcons.trash2,
                variant: FinRouteButtonVariant.danger,
                expand: true,
                isLoading: _deleting,
                onPressed: () => unawaited(_confirmDelete()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryMini extends StatelessWidget {
  const _SummaryMini({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.amount(
            context,
            fontSize: 13,
            color: color ?? AppColors.ink,
          ),
        ),
      ],
    );
  }
}
