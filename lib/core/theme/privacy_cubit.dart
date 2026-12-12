import 'dart:async';

import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Persisted Discreet / Privacy mode cubit (`true` = mask portfolio rupee totals
/// as `₹ ••,•••` when collecting cash in public).
class PrivacyCubit extends Cubit<bool> {
  PrivacyCubit(this._prefs) : super(_prefs.privacyMode);

  final AppPreferences _prefs;

  Future<void> setEnabled({required bool enabled}) async {
    if (state == enabled) return;
    emit(enabled);
    await _prefs.setPrivacyMode(enabled: enabled);
  }

  Future<void> toggle() => setEnabled(enabled: !state);
}

extension PrivacyModeContext on BuildContext {
  /// Returns `true` when discreet privacy masking is active.
  /// Safe to read in isolated widget tests without a `PrivacyCubit` ancestor.
  bool get isPrivacyMode {
    try {
      return watch<PrivacyCubit>().state;
    } on Object {
      return false;
    }
  }
}

/// Compact 34dp vault-surface privacy toggle (`Eye` / `EyeOff`) that lets field
/// operators mask or reveal hero portfolio totals in one tap without crowding
/// the AppBar.
class VaultPrivacyToggleButton extends StatelessWidget {
  const VaultPrivacyToggleButton({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    PrivacyCubit? cubit;
    try {
      cubit = context.watch<PrivacyCubit>();
    } on Object {
      cubit = null;
    }
    if (cubit == null) return const SizedBox.shrink();

    final hidden = cubit.state;
    return Material(
      color: hidden
          ? AppColors.goldMid.withValues(alpha: 0.22)
          : AppColors.vaultSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(11),
        side: BorderSide(
          color: hidden
              ? AppColors.goldHighlight.withValues(alpha: 0.55)
              : AppColors.vaultBorder,
        ),
      ),
      child: InkWell(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          unawaited(cubit!.toggle());
        },
        borderRadius: BorderRadius.circular(11),
        child: Tooltip(
          message: hidden ? 'Show amounts' : 'Hide amounts',
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              hidden ? LucideIcons.eyeOff : LucideIcons.eye,
              size: 15.5,
              color: hidden ? AppColors.goldHighlight : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
