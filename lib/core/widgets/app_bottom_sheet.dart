import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Displays an adaptive Light/Dark FinRoute modal bottom sheet with drag
/// handle, title bar, keyboard inset awareness, and safe-area padding.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  String Function(BuildContext)? titleBuilder,
  String? Function(BuildContext)? subtitleBuilder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final outerPalette = context.palette;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: true,
    barrierColor: outerPalette.isDark
        ? const Color(0x99030510)
        : const Color(0x6617153B),
    backgroundColor: outerPalette.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadii.bottomSheet),
    builder: (sheetContext) {
      return Builder(
        builder: (innerCtx) {
          innerCtx.watch<LocaleCubit>();
          final p = innerCtx.palette;
          final viewInsets = MediaQuery.viewInsetsOf(innerCtx);
          final textTheme = Theme.of(innerCtx).textTheme;
          final resolvedTitle = titleBuilder != null
              ? titleBuilder(innerCtx)
              : title;
          final resolvedSubtitle = subtitleBuilder != null
              ? subtitleBuilder(innerCtx)
              : subtitle;

          return Padding(
            padding: EdgeInsets.only(bottom: viewInsets.bottom),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(innerCtx).height * 0.9,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4.5,
                        margin: const EdgeInsets.only(
                          top: AppSpacing.md - 2,
                          bottom: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: p.ruleStrong,
                          borderRadius: AppRadii.badge,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg + 2,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.md,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  resolvedTitle,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (resolvedSubtitle != null &&
                                    resolvedSubtitle.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    resolvedSubtitle,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: p.slate,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (isDismissible)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Material(
                                color: p.surfaceSubtle,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  onTap: () => Navigator.of(innerCtx).pop(),
                                  customBorder: const CircleBorder(),
                                  child: Tooltip(
                                    message: innerCtx.l10n.actionClose,
                                    child: SizedBox(
                                      width: 34,
                                      height: 34,
                                      child: Icon(
                                        LucideIcons.x,
                                        size: 17,
                                        color: p.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg + 2,
                          AppSpacing.lg,
                          AppSpacing.lg + 2,
                          AppSpacing.xl,
                        ),
                        child: builder(innerCtx),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
