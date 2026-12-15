import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/router/app_routes.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Native mobile operator sign-in screen connected to Master `tenant-login`.
///
/// Built on a full-bleed white canvas with a strict 24dp horizontal alignment
/// grid, inline Forgot Password action, pixel-aligned custom checkboxes,
/// focus-reactive fields, and smooth state reveal animations.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  late bool _acceptedConsent;
  String? _consentError;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  double _gutterFor(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 380 ? 18 : 24;

  @override
  void initState() {
    super.initState();
    _acceptedConsent = sl<AppPreferences>().termsAccepted;
    final lang = context.read<LocaleCubit>().state.languageCode;
    unawaited(
      sl<VisitTracker>().track(
        event: 'signin_open',
        page: 'login',
        languageCode: lang,
        oncePerSession: true,
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!_acceptedConsent) {
      setState(() {
        _consentError = context.isTelugu
            ? 'కొనసాగడానికి సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరించండి.'
            : 'Accept the Terms of Service and Privacy Policy to continue.';
      });
    } else if (_consentError != null) {
      setState(() => _consentError = null);
    }

    if (!formValid || !_acceptedConsent) return;

    FocusScope.of(context).unfocus();
    final lang = context.read<LocaleCubit>().state.languageCode;
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text.trim(),
        rememberMe: _rememberMe,
        languageCode: lang,
      ),
    );
  }

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  void _showForgotPasswordSheet() {
    final isTelugu = context.isTelugu;
    unawaited(
      showAppBottomSheet<void>(
        context: context,
        title: isTelugu ? 'పాస్‌వర్డ్ రీసెట్ సహాయం' : 'Password reset help',
        builder: (sheetCtx) {
          final email = _emailCtrl.text.trim();
          final msg = email.isEmpty
              ? 'Hello FinRoute Support, I need help resetting my FinRoute Collect login password.'
              : 'Hello FinRoute Support, I need help resetting the password for $email.';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isTelugu
                    ? 'ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్ ఉంటుంది. పాస్‌వర్డ్ రీసెట్ కోసం మీ FinRoute అడ్మినిస్ట్రేటర్ లేదా WhatsApp సపోర్ట్ (+91 89783 88567) ను సంప్రదించండి.'
                    : 'Each business runs on a private database. Contact your FinRoute administrator or WhatsApp support to reset your password or release a lost device.',
                style: Theme.of(sheetCtx).textTheme.bodyMedium?.copyWith(
                  color: sheetCtx.palette.inkSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FinRouteButton(
                label: isTelugu
                    ? 'WhatsApp సపోర్ట్‌ను సంప్రదించండి'
                    : 'Contact support on WhatsApp',
                icon: LucideIcons.messageCircle,
                expand: true,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  unawaited(
                    _openExternal(
                      'https://wa.me/918978388567?text=${Uri.encodeComponent(msg)}',
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final isTelugu = context.isTelugu;
    final gutter = _gutterFor(context);
    final viewport = MediaQuery.sizeOf(context);
    final isCompactScreen = viewport.width < 380 || viewport.height < 680;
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
          body: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              return SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Minimal aligned top bar
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        isCompactScreen ? 12 : 16,
                        isCompactScreen ? 6 : 10,
                        gutter,
                        4,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: state.isSubmitting
                                ? null
                                : () => context.go(AppRoutes.welcome),
                            icon: const Icon(LucideIcons.arrowLeft, size: 19),
                            style: IconButton.styleFrom(
                              backgroundColor: p.surface,
                              foregroundColor: p.ink,
                              side: BorderSide(color: p.rule),
                              minimumSize: const Size(38, 38),
                              padding: EdgeInsets.zero,
                            ),
                            tooltip: l10n.actionClose,
                          ),
                          const Spacer(),
                          const ThemeModeButton(),
                          const SizedBox(width: 8),
                          const LanguageToggle(),
                        ],
                      ),
                    ),

                    // Scrollable native banking form body
                    Expanded(
                      child: SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          isCompactScreen ? 4 : 8,
                          gutter,
                          16,
                        ),
                        child: AutofillGroup(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Brand lockup & headline
                                FinRouteEntrance(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      FinRouteLogo(
                                        height: isCompactScreen ? 24 : 30,
                                      ),
                                      SizedBox(
                                        height: isCompactScreen ? 10 : 18,
                                      ),
                                      Text(
                                        l10n.loginTitle,
                                        style: textTheme.displaySmall?.copyWith(
                                          fontSize: isTelugu
                                              ? (isCompactScreen ? 19 : 22)
                                              : (isCompactScreen ? 21 : 25),
                                          height: isTelugu ? 1.28 : 1.16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isTelugu
                                            ? 'మీ వ్యాపార ఖాతా ఇమెయిల్ మరియు పాస్‌వర్డ్ నమోదు చేయండి.'
                                            : 'Use your partner email and password to open your route ledger.',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: p.slate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Smooth animated notice / error banners
                                FinRouteAnimatedReveal(
                                  visible: state.noticeMessage != null,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: _StatusBanner(
                                      message: state.noticeMessage ?? '',
                                      isError: false,
                                    ),
                                  ),
                                ),
                                FinRouteAnimatedReveal(
                                  visible: state.errorMessage != null,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: _StatusBanner(
                                      message: state.errorMessage ?? '',
                                      isError: true,
                                    ),
                                  ),
                                ),

                                SizedBox(height: isCompactScreen ? 12 : 20),

                                // Elevated banking credentials card
                                FinRouteEntrance(
                                  delay: const Duration(milliseconds: 60),
                                  child: FinRouteCard(
                                    padding: EdgeInsets.all(
                                      isCompactScreen ? 14 : 20,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        FinRouteTextField(
                                          label: l10n.loginEmailLabel,
                                          hintText: l10n.loginEmailHint,
                                          controller: _emailCtrl,
                                          focusNode: _emailFocus,
                                          requiredField: true,
                                          enabled: !state.isSubmitting,
                                          prefixIconData: LucideIcons.mail,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          autofillHints: const [
                                            AutofillHints.username,
                                          ],
                                          onChanged: (_) {
                                            if (state.errorMessage != null) {
                                              context.read<AuthBloc>().add(
                                                const AuthErrorCleared(),
                                              );
                                            }
                                          },
                                          onFieldSubmitted: (_) =>
                                              _passwordFocus.requestFocus(),
                                          validator: (val) {
                                            final trimmed = (val ?? '').trim();
                                            if (trimmed.isEmpty) {
                                              return isTelugu
                                                  ? 'ఇమెయిల్ చిరునామా తప్పనిసరి.'
                                                  : 'Enter your registered email address.';
                                            }
                                            if (!_emailRegex.hasMatch(
                                              trimmed,
                                            )) {
                                              return isTelugu
                                                  ? 'సరైన ఇమెయిల్ నమోదు చేయండి.'
                                                  : 'Enter a valid email address.';
                                            }
                                            return null;
                                          },
                                        ),
                                        SizedBox(
                                          height: isCompactScreen ? 12 : 16,
                                        ),
                                        FinRouteTextField(
                                          label: l10n.loginPasswordLabel,
                                          labelTrailing: GestureDetector(
                                            onTap: state.isSubmitting
                                                ? null
                                                : _showForgotPasswordSheet,
                                            behavior: HitTestBehavior.opaque,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 2,
                                                  ),
                                              child: Text(
                                                l10n.loginForgotPassword,
                                                style: textTheme.labelMedium
                                                    ?.copyWith(
                                                      color: p.accent,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          hintText: l10n.loginPasswordHint,
                                          controller: _passwordCtrl,
                                          focusNode: _passwordFocus,
                                          requiredField: true,
                                          enabled: !state.isSubmitting,
                                          obscureText: _obscurePassword,
                                          prefixIconData: LucideIcons.lock,
                                          textInputAction: TextInputAction.done,
                                          autofillHints: const [
                                            AutofillHints.password,
                                          ],
                                          onFieldSubmitted: (_) => _submit(),
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscurePassword =
                                                  !_obscurePassword,
                                            ),
                                            icon: Icon(
                                              _obscurePassword
                                                  ? LucideIcons.eye
                                                  : LucideIcons.eyeOff,
                                              size: 18,
                                              color: p.slate,
                                            ),
                                            tooltip: _obscurePassword
                                                ? l10n.showPasswordLabel
                                                : l10n.hidePasswordLabel,
                                          ),
                                          validator: (val) {
                                            final trimmed = (val ?? '').trim();
                                            if (trimmed.isEmpty) {
                                              return isTelugu
                                                  ? 'పాస్‌వర్డ్ తప్పనిసరి.'
                                                  : 'Enter your password.';
                                            }
                                            if (trimmed.length < 4) {
                                              return isTelugu
                                                  ? 'కనీసం 4 అక్షరాలు ఉండాలి.'
                                                  : 'Password must be at least 4 characters.';
                                            }
                                            return null;
                                          },
                                        ),
                                        SizedBox(
                                          height: isCompactScreen ? 10 : 14,
                                        ),

                                        // Full-width flush Remember Me row
                                        FinRouteCheckboxRow(
                                          value: _rememberMe,
                                          enabled: !state.isSubmitting,
                                          onChanged: (val) =>
                                              setState(() => _rememberMe = val),
                                          label: Text(
                                            l10n.loginRememberMe,
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: p.inkSecondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: isCompactScreen ? 10 : 12,
                                        ),

                                        // Calm self-contained consent box
                                        AnimatedContainer(
                                          duration:
                                              MediaQuery.disableAnimationsOf(
                                                context,
                                              )
                                              ? Duration.zero
                                              : const Duration(
                                                  milliseconds: 180,
                                                ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: isCompactScreen ? 9 : 11,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _consentError != null
                                                ? p.dangerSoft
                                                : p.surfaceInput,
                                            borderRadius: AppRadii.input,
                                            border: Border.all(
                                              color: _consentError != null
                                                  ? p.dangerBorder
                                                  : p.rule,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              FinRouteCheckboxRow(
                                                value: _acceptedConsent,
                                                enabled: !state.isSubmitting,
                                                hasError: _consentError != null,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                checkboxTopOffset: 2,
                                                onChanged: (val) {
                                                  setState(() {
                                                    _acceptedConsent = val;
                                                    if (val) {
                                                      _consentError = null;
                                                    }
                                                  });
                                                },
                                                label: RichText(
                                                  text: TextSpan(
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color: p.inkSecondary,
                                                          height: 1.45,
                                                        ),
                                                    children: [
                                                      TextSpan(
                                                        text:
                                                            '${l10n.loginConsentPrefix} ',
                                                      ),
                                                      TextSpan(
                                                        text: isTelugu
                                                            ? 'సేవా నిబంధనలు'
                                                            : 'Terms of Service',
                                                        style: TextStyle(
                                                          color: p.accent,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                        recognizer:
                                                            TapGestureRecognizer()
                                                              ..onTap = () =>
                                                                  unawaited(
                                                                    _openExternal(
                                                                      'https://fin-route.site/terms',
                                                                    ),
                                                                  ),
                                                      ),
                                                      TextSpan(
                                                        text: isTelugu
                                                            ? ' & '
                                                            : ' & ',
                                                      ),
                                                      TextSpan(
                                                        text: isTelugu
                                                            ? 'గోప్యతా విధానం'
                                                            : 'Privacy Policy',
                                                        style: TextStyle(
                                                          color: p.accent,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                        recognizer:
                                                            TapGestureRecognizer()
                                                              ..onTap = () =>
                                                                  unawaited(
                                                                    _openExternal(
                                                                      'https://fin-route.site/privacy',
                                                                    ),
                                                                  ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              FinRouteAnimatedReveal(
                                                visible: _consentError != null,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 8,
                                                        left: 31,
                                                      ),
                                                  child: Text(
                                                    _consentError ?? '',
                                                    style: textTheme.bodySmall
                                                        ?.copyWith(
                                                          color: AppColors
                                                              .dangerDark,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 11.5,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Pinned elevated bottom CTA + trust line
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border(top: BorderSide(color: p.rule)),
                        boxShadow: AppColors.navShadow,
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            isCompactScreen ? 10 : 14,
                            gutter,
                            isCompactScreen ? 10 : 14,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              FinRouteButton(
                                label: state.isSubmitting
                                    ? l10n.loginVerifying
                                    : l10n.loginSubmit,
                                icon: LucideIcons.lockOpen,
                                isLoading: state.isSubmitting,
                                expand: true,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    LucideIcons.shieldCheck,
                                    size: 14,
                                    color: AppColors.paid,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l10n.welcomeBadge,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = isError ? p.dangerSoft : p.waitingSoft;
    final border = isError ? p.dangerBorder : p.waitingBorder;
    final fg = isError ? p.dangerDark : p.waitingDark;
    final iconColor = isError ? p.danger : p.waiting;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.input,
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              isError ? LucideIcons.circleAlert : LucideIcons.info,
              size: 17,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
