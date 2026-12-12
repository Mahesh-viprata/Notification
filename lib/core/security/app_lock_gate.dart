import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/security/app_lock_cubit.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Full-screen biometric / phone PIN lock overlay rendered above the router
/// whenever the user is signed in and [AppLockCubit] is locked.
class AppLockGate extends StatefulWidget {
  const AppLockGate({required this.child, super.key});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  bool _autoPromptedForCurrentLock = false;

  void _triggerUnlock(BuildContext context) {
    final isTelugu = context.isTelugu;
    final reason = isTelugu
        ? 'FinRoute Collect తెరవడానికి వేలిముద్ర లేదా ఫోన్ పిన్ ఉపయోగించండి'
        : 'Unlock FinRoute Collect with your fingerprint or phone PIN';
    unawaited(context.read<AppLockCubit>().unlock(localizedReason: reason));
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final lockState = context.watch<AppLockCubit>().state;
    final showLock = authState.isSignedIn && lockState.isLocked;

    if (!showLock) {
      _autoPromptedForCurrentLock = false;
      return widget.child;
    }

    if (!_autoPromptedForCurrentLock && !lockState.isAuthenticating) {
      _autoPromptedForCurrentLock = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final curr = context.read<AppLockCubit>().state;
        if (curr.isLocked && !curr.isAuthenticating) {
          _triggerUnlock(context);
        }
      });
    }

    final isTelugu = context.isTelugu;
    final p = context.palette;

    return Stack(
      children: [
        IgnorePointer(child: widget.child),
        Positioned.fill(
          child: PopScope(
            canPop: false,
            child: Material(
              color: p.isGlass ? Colors.transparent : p.canvas,
              child: FinRouteGlassBackdrop(
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 28,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: FinRouteGlassSurface(
                          borderRadius: AppRadii.hero,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const FinRouteLogo(height: 36),
                                const SizedBox(height: 18),
                                FinRouteIconBadge(
                                  icon: LucideIcons.lockKeyhole,
                                  color: p.accent,
                                  backgroundColor: p.accentSoft,
                                  size: 52,
                                  iconSize: 24,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  isTelugu
                                      ? 'FinRoute Collect లాక్‌లో ఉంది'
                                      : 'FinRoute Collect is locked',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: p.ink,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isTelugu
                                      ? 'మీ లెడ్జర్ చూడటానికి వేలిముద్ర లేదా ఫోన్ పిన్‌తో అన్‌లాక్ చేయండి.'
                                      : 'Verify with your fingerprint or phone PIN to open your ledger.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: p.slate),
                                ),
                                if (lockState.lastOutcome ==
                                        AppLockAuthOutcome.cancelled ||
                                    lockState.lastOutcome ==
                                        AppLockAuthOutcome.failed) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.waitingSoft,
                                      borderRadius: AppRadii.badge,
                                      border: Border.all(
                                        color: p.waitingBorder,
                                      ),
                                    ),
                                    child: Text(
                                      isTelugu
                                          ? 'ధృవీకరణ పూర్తి కాలేదు. మళ్ళీ ప్రయత్నించండి.'
                                          : 'Verification cancelled. Tap below to try again.',
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: p.waitingDark,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 22),
                                FinRouteButton(
                                  label: isTelugu
                                      ? 'వేలిముద్ర / పిన్‌తో తెరవండి'
                                      : 'Unlock now',
                                  icon: LucideIcons.fingerprintPattern,
                                  expand: true,
                                  isLoading: lockState.isAuthenticating,
                                  onPressed: () => _triggerUnlock(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
