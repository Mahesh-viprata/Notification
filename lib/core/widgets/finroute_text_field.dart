import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Focus-reactive fintech text field with aligned label row, optional trailing
/// action (e.g. "Forgot password?"), subtle surface fill shift, and leading
/// icon tinting on focus.
class FinRouteTextField extends StatefulWidget {
  const FinRouteTextField({
    required this.label,
    super.key,
    this.labelTrailing,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.requiredField = false,
    this.maxLines = 1,
    this.prefixIconData,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
  });

  final String label;
  final Widget? labelTrailing;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool requiredField;
  final int maxLines;
  final IconData? prefixIconData;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;

  @override
  State<FinRouteTextField> createState() => _FinRouteTextFieldState();
}

class _FinRouteTextFieldState extends State<FinRouteTextField> {
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChange);
    _hasFocus = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant FinRouteTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      _effectiveFocusNode.addListener(_handleFocusChange);
      _hasFocus = _effectiveFocusNode.hasFocus;
    }
  }

  void _handleFocusChange() {
    final focused = _effectiveFocusNode.hasFocus;
    if (focused != _hasFocus && mounted) {
      setState(() => _hasFocus = focused);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final effectivePrefix =
        widget.prefixIcon ??
        (widget.prefixIconData != null
            ? Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: Icon(
                  widget.prefixIconData,
                  size: 19,
                  color: _hasFocus ? AppColors.routeBlue : AppColors.slate,
                ),
              )
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: textTheme.labelMedium?.copyWith(
                    color: _hasFocus ? AppColors.ink : AppColors.inkSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    TextSpan(text: widget.label),
                    if (widget.requiredField)
                      const TextSpan(
                        text: ' *',
                        style: TextStyle(color: AppColors.danger),
                      ),
                  ],
                ),
              ),
            ),
            if (widget.labelTrailing != null) ...[
              const SizedBox(width: 8),
              widget.labelTrailing!,
            ],
          ],
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: widget.controller,
          focusNode: _effectiveFocusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.obscureText,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          maxLines: widget.maxLines,
          inputFormatters: widget.inputFormatters,
          autofillHints: widget.autofillHints,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          onTap: widget.onTap,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.ink,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            helperText: widget.helperText,
            errorText: widget.errorText,
            filled: true,
            fillColor: _hasFocus ? AppColors.surface : AppColors.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            prefixIcon: effectivePrefix,
            prefixIconConstraints: widget.prefixIconData != null
                ? const BoxConstraints(minWidth: 42, minHeight: 24)
                : null,
            suffixIcon: widget.suffixIcon,
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.input,
              borderSide: const BorderSide(color: Color(0xFFDCE3EC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadii.input,
              borderSide: const BorderSide(
                color: AppColors.routeBlue,
                width: 1.6,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact rupee amount input aligned to button height (46 dp) with tabular
/// numerals and right-aligned decimal keypad.
class FinRouteAmountField extends StatelessWidget {
  const FinRouteAmountField({
    super.key,
    this.label,
    this.controller,
    this.focusNode,
    this.hintText = '0',
    this.allowNegative = false,
    this.enabled = true,
    this.highlightedPaid = false,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
    this.onSubmitted,
    this.validator,
  });

  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final bool allowNegative;
  final bool enabled;
  final bool highlightedPaid;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    final pattern = allowNegative
        ? RegExp(r'^-?\d*\.?\d{0,2}')
        : RegExp(r'^\d*\.?\d{0,2}');

    final field = SizedBox(
      height: 46,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        textAlign: TextAlign.right,
        keyboardType: TextInputType.numberWithOptions(
          decimal: true,
          signed: allowNegative,
        ),
        textInputAction: textInputAction,
        inputFormatters: [FilteringTextInputFormatter.allow(pattern)],
        style: AppTypography.amount(
          context,
          color: highlightedPaid ? AppColors.paidDark : AppColors.ink,
        ),
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        validator: validator,
        decoration: InputDecoration(
          hintText: hintText,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          fillColor: highlightedPaid ? AppColors.surface : AppColors.paper,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.xs,
            ),
            child: Text(
              '₹',
              style: AppTypography.amount(
                context,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: highlightedPaid ? AppColors.paid : AppColors.slate,
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadii.input,
            borderSide: BorderSide(
              color: highlightedPaid
                  ? AppColors.paidBorder
                  : AppColors.ruleStrong,
            ),
          ),
        ),
      ),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label!,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }
}
