import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_button.dart';
import 'package:finroute_collect/core/widgets/finroute_surface_kit.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shows an adaptive Light/Dark confirmation dialog for standard or destructive
/// actions. Returns `true` when confirmed, `false` when dismissed.
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final isDark = context.isDarkMode;
  final result = await showDialog<bool>(
    context: context,
    barrierColor: isDark ? const Color(0x99030510) : const Color(0x6617153B),
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final p = dialogContext.palette;
      return AlertDialog(
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
        actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
        title: Row(
          children: [
            FinRouteIconBadge(
              icon: isDestructive
                  ? LucideIcons.triangleAlert
                  : LucideIcons.circleHelp,
              color: isDestructive ? p.danger : p.accent,
              backgroundColor: isDestructive ? p.dangerSoft : p.accentSoft,
              size: 36,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          FinRouteButton(
            label: cancelLabel ?? l10n.actionCancel,
            variant: FinRouteButtonVariant.secondary,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          FinRouteButton(
            label: confirmLabel ?? l10n.actionConfirm,
            variant: isDestructive
                ? FinRouteButtonVariant.danger
                : FinRouteButtonVariant.primary,
            compact: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
