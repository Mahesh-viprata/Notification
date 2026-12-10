import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/tour/domain/tour_data.dart';
import 'package:flutter/material.dart';

/// Bilingual 8-chapter look-only Guided Tour picker and interactive step reader.
class GuidedTourSheet extends StatefulWidget {
  const GuidedTourSheet({
    required this.accountEmail,
    super.key,
  });

  final String accountEmail;

  static Future<void> show(
    BuildContext context, {
    required String accountEmail,
  }) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'యాప్ గైడ్' : 'FinRoute Guide',
      subtitle: isTelugu
          ? '8 చిన్న అధ్యాయాలు — ఏదీ మార్చకుండా ప్రతి భాగాన్ని నేర్చుకోండి.'
          : '8 short look-only chapters — nothing is saved or changed.',
      titleBuilder: (ctx) => ctx.isTelugu ? 'యాప్ గైడ్' : 'FinRoute Guide',
      subtitleBuilder: (ctx) => ctx.isTelugu
          ? '8 చిన్న అధ్యాయాలు — ఏదీ మార్చకుండా ప్రతి భాగాన్ని నేర్చుకోండి.'
          : '8 short look-only chapters — nothing is saved or changed.',
      builder: (_) => GuidedTourSheet(accountEmail: accountEmail),
    );
  }

  @override
  State<GuidedTourSheet> createState() => _GuidedTourSheetState();
}

class _GuidedTourSheetState extends State<GuidedTourSheet> {
  late Set<String> _doneChapters;
  TourChapter? _activeChapter;
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    final progress = sl<AppPreferences>().readTourProgress(widget.accountEmail);
    _doneChapters = Set<String>.from(progress.doneChapters);
  }

  Future<void> _markDone(String chapterId) async {
    _doneChapters.add(chapterId);
    await sl<AppPreferences>().writeTourProgress(
      widget.accountEmail,
      welcomed: true,
      doneChapters: _doneChapters.toList(),
    );
  }

  void _openChapter(TourChapter chapter) {
    setState(() {
      _activeChapter = chapter;
      _stepIndex = 0;
    });
  }

  Future<void> _nextStep() async {
    final chapter = _activeChapter;
    if (chapter == null) return;

    if (_stepIndex < chapter.steps.length - 1) {
      setState(() => _stepIndex++);
      return;
    }

    await _markDone(chapter.id);
    if (!mounted) return;
    final idx = GuidedTourCatalog.chapters.indexOf(chapter);
    if (idx >= 0 && idx + 1 < GuidedTourCatalog.chapters.length) {
      setState(() {
        _activeChapter = GuidedTourCatalog.chapters[idx + 1];
        _stepIndex = 0;
      });
    } else {
      setState(() => _activeChapter = null);
    }
  }

  void _prevStep() {
    if (_stepIndex > 0) {
      setState(() => _stepIndex--);
    } else {
      setState(() => _activeChapter = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final chapter = _activeChapter;
    if (chapter != null) {
      return _buildReader(context, chapter, isTelugu);
    }

    final total = GuidedTourCatalog.chapters.length;
    final completed = _doneChapters.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isTelugu
                    ? '$completed / $total అధ్యాయాలు పూర్తయ్యాయి'
                    : '$completed of $total chapters completed',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.slate,
                ),
              ),
            ),
            const LanguageToggle(),
          ],
        ),
        const SizedBox(height: 12),
        FinRouteButton(
          label: isTelugu ? 'పూర్తి గైడ్ ప్రారంభించండి' : 'Start full guide',
          icon: Icons.play_arrow_rounded,
          expand: true,
          onPressed: () => _openChapter(GuidedTourCatalog.chapters.first),
        ),
        const SizedBox(height: 14),
        Material(
          color: AppColors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.card,
            side: const BorderSide(color: AppColors.rule),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const Divider(height: 1),
                _ChapterTile(
                  chapter: GuidedTourCatalog.chapters[i],
                  done: _doneChapters.contains(
                    GuidedTourCatalog.chapters[i].id,
                  ),
                  isTelugu: isTelugu,
                  onTap: () => _openChapter(GuidedTourCatalog.chapters[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReader(
    BuildContext context,
    TourChapter chapter,
    bool isTelugu,
  ) {
    final step = chapter.steps[_stepIndex];
    final progress = (_stepIndex + 1) / chapter.steps.length;
    final hint = step.tabHint(isTelugu: isTelugu);
    final chapterIndex = GuidedTourCatalog.chapters.indexOf(chapter);
    final isLastStepOverall =
        chapterIndex == GuidedTourCatalog.chapters.length - 1 &&
        _stepIndex == chapter.steps.length - 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _activeChapter = null),
              icon: const Icon(Icons.list_rounded, size: 17),
              label: Text(isTelugu ? 'అధ్యాయాలు' : 'Chapters'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
            ),
            const Spacer(),
            Text(
              '${_stepIndex + 1} / ${chapter.steps.length}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.slate,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            const LanguageToggle(),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: AppRadii.badge,
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: AppColors.rule,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppColors.routeBlue,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Container(
            key: ValueKey<String>('${chapter.id}_$_stepIndex'),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.rule),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.routeBlueSoft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        step.icon,
                        color: AppColors.routeBlue,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chapter.title(isTelugu: isTelugu),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.routeBlueDark,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (hint != null)
                            Text(
                              hint,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.slate),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  step.title(isTelugu: isTelugu),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  step.body(isTelugu: isTelugu),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: FinRouteButton(
                label: isTelugu ? 'వెనక్కి' : 'Back',
                variant: FinRouteButtonVariant.secondary,
                expand: true,
                onPressed: _prevStep,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FinRouteButton(
                label: isLastStepOverall
                    ? (isTelugu ? 'పూర్తయింది' : 'Finish guide')
                    : (isTelugu ? 'తదుపరి' : 'Next'),
                expand: true,
                onPressed: () => unawaited(_nextStep()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.chapter,
    required this.done,
    required this.isTelugu,
    required this.onTap,
  });

  final TourChapter chapter;
  final bool done;
  final bool isTelugu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: done ? AppColors.paidSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          done ? Icons.check_rounded : chapter.icon,
          size: 18,
          color: done ? AppColors.paid : AppColors.inkSecondary,
        ),
      ),
      title: Text(
        chapter.title(isTelugu: isTelugu),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        isTelugu
            ? '${chapter.steps.length} అంశాలు  (${chapter.minutes} నిమి)'
            : '${chapter.steps.length} steps  (${chapter.minutes} min)',
        style: Theme.of(context).textTheme.labelSmall,
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 19,
        color: AppColors.slateMuted,
      ),
      onTap: onTap,
    );
  }
}
