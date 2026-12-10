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
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
                  color: AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FinRouteButton(
                label: isTelugu
                    ? 'WhatsApp సపోర్ట్‌ను సంప్రదించండి'
                    : 'Contact support on WhatsApp',
                icon: Icons.chat_rounded,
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
    final isCompactScreen = MediaQuery.sizeOf(context).width < 380;

    return Scaffold(
      backgroundColor: AppColors.surface,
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
                    10,
                    gutter,
                    6,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: state.isSubmitting
                            ? null
                            : () => context.go(AppRoutes.welcome),
                        icon: const Icon(Icons.arrow_back_rounded, size: 22),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.paper,
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size(40, 40),
                          padding: EdgeInsets.zero,
                        ),
                        tooltip: l10n.actionClose,
                      ),
                      const Spacer(),
                      const LanguageToggle(),
                    ],
                  ),
                ),

                // Scrollable native form body
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      10,
                      gutter,
                      22,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const FinRouteLogo(height: 28),
                                  SizedBox(height: isCompactScreen ? 14 : 20),
                                  Text(
                                    l10n.loginTitle,
                                    style: textTheme.displaySmall?.copyWith(
                                      fontSize: isTelugu
                                          ? (isCompactScreen ? 20 : 22)
                                          : (isCompactScreen ? 22 : 25),
                                      height: isTelugu ? 1.3 : 1.18,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isTelugu
                                        ? 'మీ వ్యాపార ఖాతా ఇమెయిల్ మరియు పాస్‌వర్డ్ నమోదు చేయండి.'
                                        : 'Use your partner email and password to open your route ledger.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: AppColors.slate,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Smooth animated notice / error banners
                            FinRouteAnimatedReveal(
                              visible: state.noticeMessage != null,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _StatusBanner(
                                  message: state.noticeMessage ?? '',
                                  isError: false,
                                ),
                              ),
                            ),
                            FinRouteAnimatedReveal(
                              visible: state.errorMessage != null,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: _StatusBanner(
                                  message: state.errorMessage ?? '',
                                  isError: true,
                                ),
                              ),
                            ),

                            SizedBox(height: isCompactScreen ? 20 : 26),

                            // Inputs + controls with subtle staggered entrance
                            FinRouteEntrance(
                              delay: const Duration(milliseconds: 60),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  FinRouteTextField(
                                    label: l10n.loginEmailLabel,
                                    hintText: l10n.loginEmailHint,
                                    controller: _emailCtrl,
                                    focusNode: _emailFocus,
                                    requiredField: true,
                                    enabled: !state.isSubmitting,
                                    prefixIconData: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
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
                                      if (!_emailRegex.hasMatch(trimmed)) {
                                        return isTelugu
                                            ? 'సరైన ఇమెయిల్ నమోదు చేయండి.'
                                            : 'Enter a valid email address.';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 18),
                                  FinRouteTextField(
                                    label: l10n.loginPasswordLabel,
                                    labelTrailing: GestureDetector(
                                      onTap: state.isSubmitting
                                          ? null
                                          : _showForgotPasswordSheet,
                                      behavior: HitTestBehavior.opaque,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Text(
                                          l10n.loginForgotPassword,
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                color: AppColors.routeBlue,
                                                fontWeight: FontWeight.w600,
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
                                    prefixIconData: Icons.lock_outline_rounded,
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
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 19,
                                        color: AppColors.slate,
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
                                  const SizedBox(height: 14),

                                  // Full-width flush Remember Me row
                                  FinRouteCheckboxRow(
                                    value: _rememberMe,
                                    enabled: !state.isSubmitting,
                                    onChanged: (val) =>
                                        setState(() => _rememberMe = val),
                                    label: Text(
                                      l10n.loginRememberMe,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: AppColors.inkSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),

                                  // Calm self-contained consent box
                                  AnimatedContainer(
                                    duration:
                                        MediaQuery.disableAnimationsOf(
                                          context,
                                        )
                                        ? Duration.zero
                                        : const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      12,
                                      14,
                                      12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _consentError != null
                                          ? AppColors.dangerSoft
                                          : AppColors.paper,
                                      borderRadius: AppRadii.card,
                                      border: Border.all(
                                        color: _consentError != null
                                            ? AppColors.dangerBorder
                                            : AppColors.rule,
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
                                              if (val) _consentError = null;
                                            });
                                          },
                                          label: RichText(
                                            text: TextSpan(
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        AppColors.inkSecondary,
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
                                                  style: const TextStyle(
                                                    color: AppColors.routeBlue,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  recognizer: TapGestureRecognizer()
                                                    ..onTap = () => unawaited(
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
                                                  style: const TextStyle(
                                                    color: AppColors.routeBlue,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  recognizer: TapGestureRecognizer()
                                                    ..onTap = () => unawaited(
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
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                              left: 31,
                                            ),
                                            child: Text(
                                              _consentError ?? '',
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.dangerDark,
                                                    fontWeight: FontWeight.w600,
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
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Pinned bottom CTA + trust line
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.rule)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        14,
                        gutter,
                        14,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FinRouteButton(
                            label: state.isSubmitting
                                ? l10n.loginVerifying
                                : l10n.loginSubmit,
                            icon: Icons.lock_open_rounded,
                            isLoading: state.isSubmitting,
                            expand: true,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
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
    final bg = isError ? AppColors.dangerSoft : AppColors.waitingSoft;
    final border = isError ? AppColors.dangerBorder : AppColors.waitingBorder;
    final fg = isError ? AppColors.dangerDark : AppColors.waitingDark;
    final iconColor = isError ? AppColors.danger : AppColors.waiting;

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
              isError
                  ? Icons.error_outline_rounded
                  : Icons.info_outline_rounded,
              size: 18,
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
