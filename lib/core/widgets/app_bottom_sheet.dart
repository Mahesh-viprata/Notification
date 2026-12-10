import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Displays a consistent FinRoute modal bottom sheet with drag handle, title
/// bar, keyboard inset awareness, and safe-area padding.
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
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: AppRadii.bottomSheet),
    builder: (sheetContext) {
      return Builder(
        builder: (innerCtx) {
          innerCtx.watch<LocaleCubit>();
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
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(
                          top: AppSpacing.sm + 2,
                          bottom: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.ruleStrong,
                          borderRadius: AppRadii.badge,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.sm,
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
                                  style: textTheme.titleLarge,
                                ),
                                if (resolvedSubtitle != null &&
                                    resolvedSubtitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    resolvedSubtitle,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (isDismissible)
                            IconButton(
                              onPressed: () => Navigator.of(innerCtx).pop(),
                              icon: const Icon(Icons.close_rounded, size: 20),
                              tooltip: innerCtx.l10n.actionClose,
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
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
