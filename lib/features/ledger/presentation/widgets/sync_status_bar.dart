import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/sync/outbox_models.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Compact actionable sync banner displayed below the AppBar only when changes
/// are waiting, sending, failed, or auth-blocked.
class SyncStatusBar extends StatefulWidget {
  const SyncStatusBar({
    required this.onOpenDetails,
    super.key,
  });

  final VoidCallback onOpenDetails;

  @override
  State<SyncStatusBar> createState() => _SyncStatusBarState();
}

class _SyncStatusBarState extends State<SyncStatusBar> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final retryAt = context.read<SyncCubit>().state.nextRetryAtMs;
      if (retryAt != null && mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncCubit, SyncStatusSnapshot>(
      builder: (context, sync) {
        final visible = sync.hasUnsent || sync.authBlocked;
        return FinRouteAnimatedReveal(
          visible: visible,
          child: visible
              ? _buildBanner(context, sync)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildBanner(BuildContext context, SyncStatusSnapshot sync) {
    final l10n = context.l10n;
    final isDanger = sync.failedCount > 0 || sync.authBlocked;
    final bg = isDanger ? AppColors.dangerSoft : AppColors.waitingSoft;
    final border = isDanger ? AppColors.dangerBorder : AppColors.waitingBorder;
    final fg = isDanger ? AppColors.dangerDark : AppColors.waitingDark;
    final iconColor = isDanger ? AppColors.danger : AppColors.waiting;

    final String message;
    if (sync.authBlocked) {
      message = l10n.syncAuthBlocked(sync.pendingCount);
    } else if (sync.failedCount > 0) {
      message = l10n.syncFailed(sync.failedCount);
    } else if (sync.isSending) {
      message = l10n.syncSaving(sync.pendingCount);
    } else {
      message = l10n.syncWaiting(sync.pendingCount);
    }

    int? secondsLeft;
    if (sync.nextRetryAtMs != null && !sync.isSending && !isDanger) {
      final diff = sync.nextRetryAtMs! - DateTime.now().millisecondsSinceEpoch;
      if (diff > 0) secondsLeft = (diff / 1000).ceil();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          if (sync.isSending)
            SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: iconColor,
              ),
            )
          else
            Icon(
              isDanger
                  ? Icons.error_outline_rounded
                  : Icons.cloud_upload_outlined,
              size: 17,
              color: iconColor,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (secondsLeft != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.syncNextTry(secondsLeft),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: fg.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!sync.isSending) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => unawaited(context.read<SyncCubit>().retryNow()),
              style: TextButton.styleFrom(
                foregroundColor: fg,
                backgroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 32),
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadii.button,
                  side: BorderSide(color: border),
                ),
              ),
              child: Text(
                l10n.syncTryNow,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          IconButton(
            onPressed: widget.onOpenDetails,
            icon: Icon(Icons.chevron_right_rounded, color: fg, size: 20),
            visualDensity: VisualDensity.compact,
            tooltip: l10n.syncDetails,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet listing queued, sending, and failed offline mutations with
/// retry and discard controls.
class UnsentChangesSheet extends StatelessWidget {
  const UnsentChangesSheet({super.key});

  static Future<void> show(BuildContext context) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'సింక్ స్థితి' : 'Sync & offline queue',
      subtitle: isTelugu
          ? 'ఇంటర్నెట్ రాగానే మీ మార్పులు క్రమంలో సర్వర్‌కు చేరుతాయి.'
          : 'Changes stay safely on this phone and sync in FIFO order.',
      builder: (_) => const UnsentChangesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final timeFmt = DateFormat('dd MMM, hh:mm a');

    return BlocBuilder<SyncCubit, SyncStatusSnapshot>(
      builder: (context, sync) {
        if (sync.entries.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.paidSoft,
                  borderRadius: AppRadii.card,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_done_rounded,
                      color: AppColors.paid,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.syncAllSaved,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.paidDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (sync.cloudError != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  sync.cloudError!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isTelugu
                        ? '${sync.entries.length} మార్పులు క్యూలో ఉన్నాయి'
                        : '${sync.entries.length} queued change(s)',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                FinRouteButton(
                  label: l10n.syncTryNow,
                  icon: Icons.sync_rounded,
                  compact: true,
                  isLoading: sync.isSending,
                  onPressed: () =>
                      unawaited(context.read<SyncCubit>().retryNow()),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.rule),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < sync.entries.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _OutboxEntryTile(
                      item: sync.entries[i],
                      timeLabel: timeFmt.format(
                        DateTime.fromMillisecondsSinceEpoch(
                          sync.entries[i].createdAtMs,
                        ),
                      ),
                      onDiscard: sync.entries[i].state == OutboxItemState.failed
                          ? () => _confirmDiscard(context, sync.entries[i])
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDiscard(BuildContext context, OutboxItem item) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.isTelugu
          ? 'ఈ మార్పును తొలగించాలా?'
          : 'Discard this change?',
      message: context.isTelugu
          ? 'ఇది సర్వర్‌కు సేవ్ అవ్వదు. తర్వాత మళ్ళీ నమోదు చేయవచ్చు.'
          : 'This unsent change will be removed from the queue and will not sync to the server.',
      confirmLabel: context.l10n.actionDelete,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      await context.read<SyncCubit>().discardEntry(item.id);
    }
  }
}

class _OutboxEntryTile extends StatelessWidget {
  const _OutboxEntryTile({
    required this.item,
    required this.timeLabel,
    this.onDiscard,
  });

  final OutboxItem item;
  final String timeLabel;
  final VoidCallback? onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isTelugu = context.isTelugu;
    final dotColor = switch (item.state) {
      OutboxItemState.failed => AppColors.danger,
      OutboxItemState.sending => AppColors.routeBlue,
      OutboxItemState.pending => AppColors.waiting,
    };
    final stateLabel = switch (item.state) {
      OutboxItemState.failed => isTelugu ? 'విఫలమైంది' : 'Failed',
      OutboxItemState.sending => isTelugu ? 'పంపుతోంది' : 'Sending',
      OutboxItemState.pending => l10n.statusPending,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label.isNotEmpty ? item.label : item.actionType,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    timeLabel,
                    stateLabel,
                    if (item.attempts > 0) '${item.attempts}x',
                  ].join('  '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (item.lastError != null && item.lastError!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.lastError!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.dangerDark,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onDiscard != null)
            IconButton(
              onPressed: onDiscard,
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: AppColors.danger,
              ),
              tooltip: l10n.actionDelete,
            ),
        ],
      ),
    );
  }
}
