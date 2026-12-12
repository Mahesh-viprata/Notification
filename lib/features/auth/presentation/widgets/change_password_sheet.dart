import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/utils/password_validator.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/domain/entities/operator_session.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Voluntary or forced password change sheet implementing FinRoute's exact
/// `password.js` strength and validation rules.
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({
    required this.session,
    required this.forced,
    super.key,
  });

  final OperatorSession session;
  final bool forced;

  static Future<void> show(
    BuildContext context, {
    required OperatorSession session,
    bool forced = false,
  }) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      isDismissible: !forced,
      enableDrag: !forced,
      title: forced
          ? (isTelugu ? 'కొత్త పాస్‌వర్డ్ ఎంచుకోండి' : 'Choose a new password')
          : context.l10n.actionPassword,
      subtitle: forced
          ? (isTelugu
                ? 'కొనసాగడానికి కనీసం 10 అక్షరాల కొత్త పాస్‌వర్డ్ సెట్ చేయండి.'
                : 'Your current password is too weak. Choose at least 10 characters to continue.')
          : (isTelugu
                ? 'కనీసం 10 అక్షరాలు. చిన్న వాక్యం గుర్తుంచుకోవడానికి సులభం.'
                : 'At least 10 characters. A short phrase is easy to remember.'),
      builder: (_) => ChangePasswordSheet(session: session, forced: forced),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showPasswords = false;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validationErrorFor(bool isTelugu) {
    final next = _newCtrl.text;
    if (next.isEmpty) return null;
    return PasswordValidator.validate(
      next,
      email: widget.session.email,
      isTelugu: isTelugu,
    );
  }

  bool get _mismatch =>
      _confirmCtrl.text.isNotEmpty && _confirmCtrl.text != _newCtrl.text;

  bool get _canSubmit =>
      !_submitting &&
      _currentCtrl.text.isNotEmpty &&
      _newCtrl.text.isNotEmpty &&
      _confirmCtrl.text.isNotEmpty &&
      PasswordValidator.validate(_newCtrl.text, email: widget.session.email) ==
          null &&
      !_mismatch;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final updated = await sl<AuthRepository>().changePassword(
        session: widget.session,
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
      );
      if (!mounted) return;
      context.read<AuthBloc>().add(AuthPasswordChanged(updated));
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'పాస్‌వర్డ్ మార్చబడింది. తదుపరి లాగిన్‌కు కొత్త పాస్‌వర్డ్ వాడండి.'
                : 'Password changed. Use your new password next time you sign in.',
          ),
        ),
      );
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = failure.message;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = context.isTelugu
            ? 'పాస్‌వర్డ్ మార్చడం సాధ్యం కాలేదు. మీ ఇంటర్నెట్ తనిఖీ చేయండి.'
            : 'Could not change the password. Check your internet.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final textTheme = Theme.of(context).textTheme;
    final strength = PasswordValidator.strength(_newCtrl.text);
    final validationError = _validationErrorFor(isTelugu);

    final (double progress, Color barColor, String label) = switch (strength) {
      PasswordStrength.weak => (
        0.33,
        AppColors.danger,
        isTelugu ? 'చాలా చిన్నది' : 'Too short',
      ),
      PasswordStrength.ok => (
        0.66,
        AppColors.waiting,
        isTelugu ? 'సరిపోతుంది' : 'OK',
      ),
      PasswordStrength.strong => (
        1.0,
        AppColors.paid,
        isTelugu ? 'బలంగా ఉంది' : 'Strong',
      ),
    };

    return PopScope(
      canPop: !widget.forced,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: isTelugu ? 'ప్రస్తుత పాస్‌వర్డ్' : 'Current password',
            controller: _currentCtrl,
            prefixIconData: LucideIcons.lock,
            obscureText: !_showPasswords,
            enabled: !_submitting,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          FinRouteTextField(
            label: isTelugu ? 'కొత్త పాస్‌వర్డ్' : 'New password',
            controller: _newCtrl,
            prefixIconData: LucideIcons.keyRound,
            obscureText: !_showPasswords,
            enabled: !_submitting,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          FinRouteAnimatedReveal(
            visible: _newCtrl.text.isNotEmpty,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AppRadii.badge,
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: AppColors.surfaceSubtle,
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    validationError ?? label,
                    style: textTheme.bodySmall?.copyWith(
                      color: validationError != null
                          ? AppColors.danger
                          : AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md + 2),
          FinRouteTextField(
            label: isTelugu
                ? 'కొత్త పాస్‌వర్డ్ మళ్ళీ నమోదు చేయండి'
                : 'Type the new password again',
            controller: _confirmCtrl,
            prefixIconData: LucideIcons.shieldCheck,
            obscureText: !_showPasswords,
            enabled: !_submitting,
            textInputAction: TextInputAction.done,
            errorText: _mismatch
                ? (isTelugu
                      ? 'రెండు పాస్‌వర్డ్లు సరిపోలడం లేదు.'
                      : 'The two new passwords do not match.')
                : null,
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) => unawaited(_submit()),
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteCheckboxRow(
            value: _showPasswords,
            enabled: !_submitting,
            onChanged: (v) => setState(() => _showPasswords = v),
            label: Text(
              isTelugu ? 'పాస్‌వర్డ్లు చూపించు' : 'Show passwords',
              style: textTheme.bodySmall?.copyWith(
                color: context.palette.inkSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          FinRouteAnimatedReveal(
            visible: _errorMessage != null,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.palette.dangerSoft,
                  borderRadius: AppRadii.input,
                  border: Border.all(color: context.palette.dangerBorder),
                ),
                child: Text(
                  _errorMessage ?? '',
                  style: textTheme.bodySmall?.copyWith(
                    color: context.palette.dangerDark,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FinRouteButton(
            label: isTelugu
                ? 'కొత్త పాస్‌వర్డ్ సేవ్ చేయండి'
                : 'Save new password',
            icon: LucideIcons.check,
            isLoading: _submitting,
            expand: true,
            onPressed: _canSubmit ? () => unawaited(_submit()) : null,
          ),
        ],
      ),
    );
  }
}
