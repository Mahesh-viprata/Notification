import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/welcome/presentation/widgets/whatsapp_inquiry_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Compact mobile-native onboarding welcome screen (Decision D6).
///
/// Shares the strict 24dp alignment grid, single orchestrated load entrance,
/// and calm fintech polish with LoginScreen.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  double _gutterFor(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 380 ? 18 : 24;

  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.languageCode;
    unawaited(
      sl<VisitTracker>().track(
        event: 'visit',
        page: 'welcome',
        languageCode: lang,
        oncePerSession: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final isTelugu = context.isTelugu;

    final highlights = [
      (
        icon: Icons.cloud_off_rounded,
        tint: AppColors.routeBlue,
        tintBg: AppColors.routeBlueSoft,
        title: isTelugu
            ? 'సిగ్నల్ లేకున్నా పనిచేస్తుంది'
            : 'Works without signal',
        subtitle: isTelugu
            ? 'ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది'
            : 'Saves on your phone first and syncs in order',
      ),
      (
        icon: Icons.translate_rounded,
        tint: AppColors.cycleIndigo,
        tintBg: AppColors.cycleIndigoSoft,
        title: isTelugu ? 'ఇంగ్లీష్ & తెలుగు' : 'English & Telugu',
        subtitle: isTelugu
            ? 'తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు'
            : 'Telugu names and Excel-ready PDF & CSV exports',
      ),
      (
        icon: Icons.inventory_2_outlined,
        tint: AppColors.paid,
        tintBg: AppColors.paidSoft,
        title: isTelugu ? '4 నెలల కాలాలు' : '4-month periods',
        subtitle: isTelugu
            ? 'నివేదికలు (PDF, CSV, JSON) శాశ్వతంగా భద్రంగా ఉంటాయి'
            : 'Locked reports (PDF, CSV, JSON) kept permanently',
      ),
      (
        icon: Icons.phonelink_lock_rounded,
        tint: AppColors.inkSecondary,
        tintBg: AppColors.surfaceSubtle,
        title: isTelugu ? 'ఒకసారి ఒక ఫోన్ మాత్రమే' : 'One phone per account',
        subtitle: isTelugu
            ? 'పొరపాటు మార్పులు జరగకుండా సురక్షిత లాక్'
            : 'Prevents conflicting edits across devices',
      ),
    ];

    final gutter = _gutterFor(context);
    final isCompactScreen = MediaQuery.sizeOf(context).width < 380;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Calm aligned top bar
            Padding(
              padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 6),
              child: const Row(
                children: [
                  FinRouteLogo(height: 28),
                  Spacer(),
                  LanguageToggle(),
                ],
              ),
            ),

            // Main scrollable story
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FinRouteEntrance(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.routeBlueSoft,
                              borderRadius: AppRadii.badge,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppColors.routeBlue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    l10n.welcomeBadge,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.routeBlueDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.welcomeTitle,
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: isTelugu
                                  ? (isCompactScreen ? 21 : 23)
                                  : (isCompactScreen ? 23 : 26),
                              height: isTelugu ? 1.3 : 1.16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.welcomeSubtitle,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.slate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Single unified ruled capability card
                    FinRouteEntrance(
                      delay: const Duration(milliseconds: 70),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: AppRadii.card,
                          border: Border.all(color: AppColors.rule),
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < highlights.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isCompactScreen ? 14 : 16,
                                  vertical: isCompactScreen ? 12 : 14,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: highlights[i].tintBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        highlights[i].icon,
                                        size: 18,
                                        color: highlights[i].tint,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            highlights[i].title,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  color: AppColors.ink,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            highlights[i].subtitle,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: AppColors.slate,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pinned bottom CTA tray with safe-area padding
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.rule)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FinRouteButton(
                        label: l10n.welcomeSignIn,
                        icon: Icons.login_rounded,
                        expand: true,
                        onPressed: () => context.go(AppRoutes.login),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      FinRouteButton(
                        label: l10n.welcomeContactWhatsApp,
                        variant: FinRouteButtonVariant.secondary,
                        icon: Icons.chat_bubble_outline_rounded,
                        expand: true,
                        onPressed: () =>
                            unawaited(WhatsAppInquirySheet.show(context)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
