import 'dart:async';

import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/widgets/finroute_glass.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sleek adaptive segmented pill toggle (`EN | తె`) with tactile feedback.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    this.compact = true,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final currentLocale = context.watch<LocaleCubit>().state;
    final isTelugu = currentLocale.languageCode == 'te';

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Segment(
          label: compact ? 'EN' : 'English',
          selected: !isTelugu,
          onTap: () {
            if (isTelugu) {
              unawaited(HapticFeedback.selectionClick());
              unawaited(
                context.read<LocaleCubit>().setLocale(LocaleCubit.english),
              );
            }
          },
        ),
        _Segment(
          label: compact ? 'తె' : 'తెలుగు',
          selected: isTelugu,
          onTap: () {
            if (!isTelugu) {
              unawaited(HapticFeedback.selectionClick());
              unawaited(
                context.read<LocaleCubit>().setLocale(LocaleCubit.telugu),
              );
            }
          },
        ),
      ],
    );

    return Semantics(
      label: isTelugu
          ? 'భాషను ఇంగ్లీష్ మరియు తెలుగు మధ్య మార్చండి'
          : 'Switch language between English and Telugu',
      child: p.isGlass
          ? FinRouteGlassPill(
              borderRadius: AppRadii.badge,
              elevated: false,
              child: Container(
                height: 32,
                padding: const EdgeInsets.all(2.5),
                child: row,
              ),
            )
          : Container(
              height: 32,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                color: p.surfaceSubtle,
                borderRadius: AppRadii.badge,
                border: Border.all(color: p.rule),
              ),
              child: row,
            ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? (p.isGlass
                    ? (p.isDark
                          ? Colors.white.withValues(alpha: 0.24)
                          : Colors.white.withValues(alpha: 0.88))
                    : p.surface)
              : Colors.transparent,
          borderRadius: AppRadii.badge,
          border: selected && p.isGlass
              ? Border.all(
                  color: Colors.white.withValues(alpha: p.isDark ? 0.45 : 0.96),
                )
              : null,
          boxShadow: selected ? AppColors.pillShadow : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? p.accent : p.slate,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
