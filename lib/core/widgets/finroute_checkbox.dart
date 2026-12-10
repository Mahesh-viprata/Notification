import 'dart:async';

import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pixel-aligned custom animated checkbox without Material's awkward 48x48
/// visual inset bleed. Aligns flush with form field left edges while keeping
/// the entire row tappable with tactile haptic feedback.
class FinRouteCheckboxRow extends StatelessWidget {
  const FinRouteCheckboxRow({
    required this.value,
    required this.onChanged,
    required this.label,
    super.key,
    this.enabled = true,
    this.hasError = false,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.checkboxTopOffset = 0,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget label;
  final bool enabled;
  final bool hasError;
  final CrossAxisAlignment crossAxisAlignment;
  final double checkboxTopOffset;

  void _handleTap() {
    if (!enabled || onChanged == null) return;
    unawaited(HapticFeedback.selectionClick());
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);

    final borderColor = value
        ? AppColors.routeBlue
        : hasError
        ? AppColors.danger
        : AppColors.ruleStrong;

    return Semantics(
      checked: value,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? _handleTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: crossAxisAlignment,
            children: [
              Padding(
                padding: EdgeInsets.only(top: checkboxTopOffset),
                child: AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOut,
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value
                        ? (enabled
                              ? AppColors.routeBlue
                              : AppColors.routeBlue.withValues(alpha: 0.5))
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: borderColor,
                      width: value ? 1.5 : 1.4,
                    ),
                  ),
                  child: AnimatedScale(
                    duration: duration,
                    scale: value ? 1.0 : 0.4,
                    curve: Curves.easeOutBack,
                    child: AnimatedOpacity(
                      duration: duration,
                      opacity: value ? 1 : 0,
                      child: const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(child: label),
            ],
          ),
        ),
      ),
    );
  }
}
