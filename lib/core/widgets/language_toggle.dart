import 'dart:async';

import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Sleek, border-free segmented pill toggle (`EN | తె`).
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({
    super.key,
    this.compact = true,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.watch<LocaleCubit>().state;
    final isTelugu = currentLocale.languageCode == 'te';

    return Semantics(
      label: isTelugu
          ? 'భాషను ఇంగ్లీష్ మరియు తెలుగు మధ్య మార్చండి'
          : 'Switch language between English and Telugu',
      child: Container(
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle,
          borderRadius: AppRadii.badge,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Segment(
              label: compact ? 'EN' : 'English',
              selected: !isTelugu,
              onTap: () => unawaited(
                context.read<LocaleCubit>().setLocale(LocaleCubit.english),
              ),
            ),
            _Segment(
              label: compact ? 'తె' : 'తెలుగు',
              selected: isTelugu,
              onTap: () => unawaited(
                context.read<LocaleCubit>().setLocale(LocaleCubit.telugu),
              ),
            ),
          ],
        ),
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: AppRadii.badge,
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: selected ? AppColors.ink : AppColors.slate,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
