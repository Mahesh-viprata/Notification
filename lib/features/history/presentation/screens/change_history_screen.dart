import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Read-only audit trail displaying the latest 300 changes from the tenant's
/// `change_log` table with search and field-level old → new diffs.
class ChangeHistoryScreen extends StatefulWidget {
  const ChangeHistoryScreen({super.key});

  @override
  State<ChangeHistoryScreen> createState() => _ChangeHistoryScreenState();
}

class _ChangeHistoryScreenState extends State<ChangeHistoryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final DateFormat _dateFmt = DateFormat('dd MMM yyyy, hh:mm a');

  bool _loading = true;
  bool _supported = true;
  bool _initialized = false;
  String? _error;
  List<ChangeLogItem> _items = const [];
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ledger = context.read<LedgerCubit>().state.snapshot;
      final isTelugu = context.isTelugu;
      final res = await sl<ChangeLogService>().fetchLatest(
        customers: ledger.customers,
        weeks: ledger.weeks,
        isTelugu: isTelugu,
      );
      if (!mounted) return;
      setState(() {
        _items = res.items;
        _supported = res.supported;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final filtered = _items
        .where((i) => i.matchesQuery(_query))
        .toList(growable: false);

    final p = context.palette;

    return FinRouteGlassBackdrop(
      child: Scaffold(
        backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
        appBar: AppBar(
          title: Text(l10n.historyTitle),
          flexibleSpace: p.isGlass
              ? const FinRouteGlassAppBarBackground()
              : null,
          actions: [
            IconButton(
              onPressed: _loading ? null : () => unawaited(_load()),
              icon: const Icon(LucideIcons.refreshCw, size: 18),
              tooltip: l10n.actionRefresh,
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.historySubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: p.isGlass ? p.glassSurface : p.surface,
                        hintText: l10n.historySearchPlaceholder,
                        prefixIcon: Icon(
                          LucideIcons.search,
                          size: 17,
                          color: p.slate,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: Icon(
                                  LucideIcons.x,
                                  size: 16,
                                  color: p.slate,
                                ),
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: AppRadii.input,
                          borderSide: BorderSide(
                            color: p.isGlass ? p.glassBorder : p.rule,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _buildBody(context, filtered, isTelugu),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    List<ChangeLogItem> filtered,
    bool isTelugu,
  ) {
    final l10n = context.l10n;
    if (_loading) {
      return const LedgerSkeletonView();
    }
    if (_error != null) {
      return AppErrorState(
        message: _error!,
        onRetry: () => unawaited(_load()),
      );
    }
    if (!_supported) {
      return AppEmptyState(
        icon: LucideIcons.history,
        title: isTelugu
            ? 'మార్పుల చరిత్ర అందుబాటులో లేదు'
            : 'Change history not enabled',
        description: isTelugu
            ? 'ఈ డేటాబేస్‌కు చరిత్ర అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు.'
            : 'Ask your FinRoute administrator to enable the change log table on this database.',
      );
    }
    if (filtered.isEmpty) {
      return AppEmptyState(
        icon: LucideIcons.history,
        title: _query.isNotEmpty ? l10n.historyNoMatch : l10n.historyEmpty,
        description: _query.isNotEmpty
            ? (isTelugu
                  ? 'వేరే కస్టమర్, వారం లేదా మొత్తంతో వెతకండి.'
                  : 'Try searching with a different customer name, week, or amount.')
            : (isTelugu
                  ? 'చెల్లింపులు లేదా కస్టమర్ వివరాలు మార్చినప్పుడు అవి ఇక్కడ కనిపిస్తాయి.'
                  : 'Payments, customer edits, and cash settlements appear here automatically.'),
      );
    }

    return RefreshIndicator(
      color: context.palette.accent,
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, idx) => _HistoryCard(
          item: filtered[idx],
          timeLabel: filtered[idx].when != null
              ? _dateFmt.format(filtered[idx].when!)
              : '',
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.timeLabel,
  });

  final ChangeLogItem item;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final (
      Color fg,
      Color bg,
      String actionLabel,
    ) = switch (item.action) {
      'INSERT' => (p.paidDark, p.paidSoft, l10n.historyActionAdded),
      'DELETE' => (p.dangerDark, p.dangerSoft, l10n.historyActionDeleted),
      _ => (p.accent, p.accentSoft, l10n.historyActionUpdated),
    };

    return FinRouteCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: AppRadii.badge,
                    ),
                    child: Text(
                      actionLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              if (timeLabel.isNotEmpty)
                Text(
                  timeLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.slateMuted,
                  ),
                ),
            ],
          ),
          if (item.subject.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              item.subject,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (item.changes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.surfaceInput,
                borderRadius: AppRadii.input,
                border: Border.all(color: p.rule),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < item.changes.length; i++) ...[
                    if (i > 0) const SizedBox(height: 5),
                    _DiffRow(diff: item.changes[i]),
                  ],
                ],
              ),
            ),
          ],
          if (item.who.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.historyByUser(item.who),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.slate,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow({required this.diff});

  final ChangeFieldDiff diff;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${diff.label}:',
          style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        Text(
          diff.fromValue,
          style: textTheme.bodySmall?.copyWith(color: AppColors.slate),
        ),
        const Icon(
          LucideIcons.arrowRight,
          size: 12,
          color: AppColors.slateMuted,
        ),
        Text(
          diff.toValue,
          style: textTheme.bodySmall?.copyWith(
            color: context.palette.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
