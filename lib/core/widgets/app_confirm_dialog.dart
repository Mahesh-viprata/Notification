import 'dart:ui';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/finroute_button.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:finroute_collect/core/widgets/finroute_surface_kit.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shows an adaptive confirmation dialog supporting Normal and iPhone Liquid
/// Glass modes for standard or destructive actions.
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
    barrierColor: isDark ? const Color(0x99030510) : const Color(0x5E0B1120),
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final p = dialogContext.palette;
      final textTheme = Theme.of(dialogContext).textTheme;
      final reduceMotion = MediaQuery.disableAnimationsOf(dialogContext);

      final body = Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(color: p.inkSecondary),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FinRouteButton(
                  label: cancelLabel ?? l10n.actionCancel,
                  variant: FinRouteButtonVariant.secondary,
                  compact: true,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                ),
                const SizedBox(width: 10),
                FinRouteButton(
                  label: confirmLabel ?? l10n.actionConfirm,
                  variant: isDestructive
                      ? FinRouteButtonVariant.danger
                      : FinRouteButtonVariant.primary,
                  compact: true,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
              ],
            ),
          ],
        ),
      );

      if (!p.isGlass) {
        return Dialog(
          backgroundColor: p.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.dialog,
            side: BorderSide(color: p.rule),
          ),
          child: body,
        );
      }

      final dialogRadius = BorderRadius.circular(26);
      Widget glassDialog = DecoratedBox(
        decoration: BoxDecoration(
          color: p.sheetSurface,
          borderRadius: dialogRadius,
        ),
        child: CustomPaint(
          foregroundPainter: LiquidGlassOpticalPainter(
            borderRadius: dialogRadius,
            isDark: p.isDark,
            strokeWidth: 1.5,
            rimOpacity: 1.15,
            glossOpacity: 0.9,
          ),
          child: body,
        ),
      );

      if (!reduceMotion) {
        glassDialog = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: glassDialog,
        );
      }

      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: dialogRadius,
          child: glassDialog,
        ),
      );
    },
  );
  return result ?? false;
}
