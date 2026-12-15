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
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
        icon: LucideIcons.cloudOff,
        title: isTelugu
            ? 'సిగ్నల్ లేకున్నా పనిచేస్తుంది'
            : 'Works without signal',
        subtitle: isTelugu
            ? 'ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది'
            : 'Saves on your phone first and syncs in order',
      ),
      (
        icon: LucideIcons.languages,
        title: isTelugu ? 'ఇంగ్లీష్ & తెలుగు' : 'English & Telugu',
        subtitle: isTelugu
            ? 'తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు'
            : 'Telugu names and Excel-ready PDF & CSV exports',
      ),
      (
        icon: LucideIcons.archive,
        title: isTelugu ? '4 నెలల కాలాలు' : '4-month periods',
        subtitle: isTelugu
            ? 'నివేదికలు (PDF, CSV, JSON) శాశ్వతంగా భద్రంగా ఉంటాయి'
            : 'Locked reports (PDF, CSV, JSON) kept permanently',
      ),
      (
        icon: LucideIcons.smartphone,
        title: isTelugu ? 'ఒకసారి ఒక ఫోన్ మాత్రమే' : 'One phone per account',
        subtitle: isTelugu
            ? 'పొరపాటు మార్పులు జరగకుండా సురక్షిత లాక్'
            : 'Prevents conflicting edits across devices',
      ),
    ];

    final gutter = _gutterFor(context);
    final isCompactScreen = MediaQuery.sizeOf(context).width < 380;
    final p = context.palette;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: p.isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: p.isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: p.isDark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: FinRouteGlassBackdrop(
        child: Scaffold(
          backgroundColor: p.isGlass ? Colors.transparent : p.canvas,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Crisp aligned top bar
                Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 8),
                  child: const Row(
                    children: [
                      FinRouteLogo(height: 28),
                      Spacer(),
                      ThemeModeButton(),
                      SizedBox(width: 8),
                      LanguageToggle(),
                    ],
                  ),
                ),

                // Main scrollable story
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Signature Sovereign Ink flagship hero banner
                        FinRouteEntrance(
                          child: FinRouteVaultCard(
                            padding: EdgeInsets.all(isCompactScreen ? 16 : 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.vaultSurface,
                                    borderRadius: AppRadii.badge,
                                    border: Border.all(
                                      color: AppColors.vaultBorder,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6.5,
                                        height: 6.5,
                                        decoration: const BoxDecoration(
                                          color: AppColors.champagneLight,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          l10n.welcomeBadge,
                                          style: textTheme.labelSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  l10n.welcomeTitle,
                                  style: textTheme.displaySmall?.copyWith(
                                    color: Colors.white,
                                    fontSize: isTelugu
                                        ? (isCompactScreen ? 20 : 22)
                                        : (isCompactScreen ? 22 : 25),
                                    height: isTelugu ? 1.32 : 1.18,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.welcomeSubtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.vaultMuted,
                                    height: 1.45,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.vaultSurface,
                                    borderRadius: AppRadii.input,
                                    border: Border.all(
                                      color: AppColors.vaultBorder,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _HeroStatChip(
                                          value: isTelugu
                                              ? 'ఆఫ్‌లైన్'
                                              : 'Offline',
                                          label: isTelugu
                                              ? 'ఫోన్ ఫస్ట్'
                                              : 'Field ready',
                                          accent: AppColors.vaultEmerald,
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 24,
                                        color: AppColors.vaultBorder,
                                      ),
                                      Expanded(
                                        child: _HeroStatChip(
                                          value: 'EN / తె',
                                          label: isTelugu
                                              ? 'ద్విభాషా'
                                              : 'Bilingual',
                                          accent: AppColors.vaultSky,
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: 24,
                                        color: AppColors.vaultBorder,
                                      ),
                                      Expanded(
                                        child: _HeroStatChip(
                                          value: 'PDF / CSV',
                                          label: isTelugu
                                              ? 'రిపోర్టులు'
                                              : 'Exports',
                                          accent: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Elevated pure-white capability ledger card
                        FinRouteEntrance(
                          delay: const Duration(milliseconds: 70),
                          child: FinRouteCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (var i = 0; i < highlights.length; i++) ...[
                                  if (i > 0)
                                    const Divider(height: 1, indent: 64),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isCompactScreen ? 14 : 16,
                                      vertical: isCompactScreen ? 12 : 14,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        FinRouteIconBadge(
                                          icon: highlights[i].icon,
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
                                                      color: p.ink,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                highlights[i].subtitle,
                                                style: textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: p.slate,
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

                // Pinned elevated bottom CTA dock
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.isGlass ? p.glassAppBar : p.surface,
                    border: Border(
                      top: BorderSide(
                        color: p.isGlass ? p.glassBorder : p.rule,
                      ),
                    ),
                    boxShadow: AppColors.navShadow,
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
                            icon: LucideIcons.logIn,
                            expand: true,
                            onPressed: () => context.go(AppRoutes.login),
                          ),
                          const SizedBox(height: AppSpacing.sm + 2),
                          FinRouteButton(
                            label: l10n.welcomeContactWhatsApp,
                            variant: FinRouteButtonVariant.secondary,
                            icon: LucideIcons.messageCircle,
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
        ),
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({
    required this.value,
    required this.label,
    required this.accent,
  });

  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.vaultMuted,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
}
