import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_button.dart';
import 'package:flutter/material.dart';

/// Shows a clear confirmation dialog for standard or destructive actions.
/// Returns `true` when confirmed, `false` or `null` when dismissed.
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Row(
          children: [
            if (isDestructive) ...[
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.danger,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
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
