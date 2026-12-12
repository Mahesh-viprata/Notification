import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/app_bottom_sheet.dart';
import 'package:finroute_collect/core/widgets/finroute_surface_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Immutable option model for [FinRoutePickerField], [showFinRoutePickerSheet],
/// and [showFinRouteActionSheet].
@immutable
class FinRoutePickerOption<T> {
  const FinRoutePickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.iconBg,
    this.dotColor,
    this.trailingText,
    this.isDestructive = false,
  });

  final T value;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBg;
  final Color? dotColor;
  final String? trailingText;
  final bool isDestructive;
}

/// Sentinel wrapper allowing nullable `T` values (e.g. `String?` "Any month")
/// to be returned cleanly from [showFinRoutePickerSheet] without confusing
/// a selected `null` option with sheet dismissal.
final class FinRoutePickerSelection<T> {
  const FinRoutePickerSelection(this.value);
  final T value;
}

/// Displays a modern iPhone-inspired frosted selection bottom sheet replacing
/// legacy stock Material dropdowns and popup menus.
///
/// Automatically enables a live search bar whenever `options.length > 6` (or
/// when [searchable] is explicitly `true`). Returns a [FinRoutePickerSelection]
/// when an option is tapped, or `null` if dismissed.
Future<FinRoutePickerSelection<T>?> showFinRoutePickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<FinRoutePickerOption<T>> options,
  String? subtitle,
  T? selectedValue,
  bool hasSelection = false,
  bool? searchable,
  String? searchHint,
  Widget? footer,
}) {
  final enableSearch = searchable ?? options.length > 6;
  return showAppBottomSheet<FinRoutePickerSelection<T>>(
    context: context,
    title: title,
    subtitle: subtitle,
    builder: (sheetCtx) => _PickerSheetBody<T>(
      options: options,
      selectedValue: selectedValue,
      hasSelection: hasSelection,
      searchable: enableSearch,
      searchHint: searchHint,
      footer: footer,
    ),
  );
}

/// Convenience helper for modern iPhone-style action & filter menus replacing
/// stock Android `PopupMenuButton` popups.
Future<T?> showFinRouteActionSheet<T>({
  required BuildContext context,
  required String title,
  required List<FinRoutePickerOption<T>> options,
  String? subtitle,
  T? selectedValue,
}) async {
  final selection = await showFinRoutePickerSheet<T>(
    context: context,
    title: title,
    subtitle: subtitle,
    options: options,
    selectedValue: selectedValue,
    hasSelection: selectedValue != null,
    searchable: false,
  );
  return selection?.value;
}

/// Modern tactile form picker trigger replacing legacy `DropdownButtonFormField`.
///
/// Aligns pixel-for-pixel with `FinRouteTextField`, adapts seamlessly across
/// Normal Light, Normal Dark, Liquid Glass Light, and Liquid Glass Dark modes,
/// and opens [showFinRoutePickerSheet] on tap.
class FinRoutePickerField<T> extends StatelessWidget {
  const FinRoutePickerField({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
    this.label,
    this.sheetTitle,
    this.sheetSubtitle,
    this.placeholder,
    this.prefixIcon,
    this.requiredField = false,
    this.enabled = true,
    this.compact = false,
    this.searchable,
    this.searchHint,
    this.footer,
  });

  final String? label;
  final String? sheetTitle;
  final String? sheetSubtitle;
  final String? placeholder;
  final IconData? prefixIcon;
  final List<FinRoutePickerOption<T>> options;
  final T value;
  final ValueChanged<T>? onChanged;
  final bool requiredField;
  final bool enabled;
  final bool compact;
  final bool? searchable;
  final String? searchHint;
  final Widget? footer;

  FinRoutePickerOption<T>? get _selectedOption {
    for (final opt in options) {
      if (opt.value == value) return opt;
    }
    return null;
  }

  Future<void> _openSheet(BuildContext context) async {
    if (!enabled || onChanged == null || options.isEmpty) return;
    FocusScope.of(context).unfocus();
    unawaited(HapticFeedback.selectionClick());
    final picked = await showFinRoutePickerSheet<T>(
      context: context,
      title: sheetTitle ?? label ?? '',
      subtitle: sheetSubtitle,
      options: options,
      selectedValue: value,
      hasSelection: _selectedOption != null,
      searchable: searchable,
      searchHint: searchHint,
      footer: footer,
    );
    if (picked != null) {
      onChanged?.call(picked.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final selected = _selectedOption;
    final effectiveIcon = selected?.icon ?? prefixIcon;
    final hasValue = selected != null;

    final trigger = FinRoutePressScale(
      enabled: enabled && onChanged != null,
      pressedScale: 0.985,
      child: Material(
        color: enabled ? p.surfaceInput : p.surfaceSubtle,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.input,
          side: BorderSide(
            color: p.isGlass ? p.glassBorder : p.ruleStrong,
          ),
        ),
        child: InkWell(
          onTap: enabled && onChanged != null
              ? () => unawaited(_openSheet(context))
              : null,
          borderRadius: AppRadii.input,
          splashColor: p.accent.withValues(alpha: 0.08),
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 42 : 48),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 11 : 13,
              vertical: compact ? 8 : 11,
            ),
            child: Row(
              children: [
                if (effectiveIcon != null) ...[
                  Icon(
                    effectiveIcon,
                    size: compact ? 15.5 : 17.5,
                    color: hasValue
                        ? (selected.iconColor ?? p.accent)
                        : p.slate,
                  ),
                  SizedBox(width: compact ? 8 : 10),
                ] else if (selected?.dotColor != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: selected!.dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasValue ? selected.label : (placeholder ?? '—'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: compact ? 13 : 14,
                          color: hasValue ? p.ink : p.slateMuted,
                          fontWeight: hasValue
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (!compact &&
                          selected?.subtitle != null &&
                          selected!.subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          selected.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: p.slateMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  LucideIcons.chevronsUpDown,
                  size: compact ? 15 : 16,
                  color: enabled ? p.slate : p.slateMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (label == null || label!.isEmpty) return trigger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (requiredField)
          Text.rich(
            TextSpan(
              style: textTheme.labelMedium?.copyWith(
                color: p.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: label),
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: p.danger),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          )
        else
          Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: p.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        const SizedBox(height: 7),
        trigger,
      ],
    );
  }
}

class _PickerSheetBody<T> extends StatefulWidget {
  const _PickerSheetBody({
    required this.options,
    required this.selectedValue,
    required this.hasSelection,
    required this.searchable,
    this.searchHint,
    this.footer,
  });

  final List<FinRoutePickerOption<T>> options;
  final T? selectedValue;
  final bool hasSelection;
  final bool searchable;
  final String? searchHint;
  final Widget? footer;

  @override
  State<_PickerSheetBody<T>> createState() => _PickerSheetBodyState<T>();
}

class _PickerSheetBodyState<T> extends State<_PickerSheetBody<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isTelugu = context.isTelugu;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.options
        : widget.options
              .where((o) {
                final hay = '${o.label} ${o.subtitle ?? ''}'.toLowerCase();
                return hay.contains(q);
              })
              .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.searchable) ...[
          SizedBox(
            height: 42,
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                filled: true,
                fillColor: p.surfaceInput,
                hintText:
                    widget.searchHint ??
                    (isTelugu ? 'వెతకండి...' : 'Search options...'),
                prefixIcon: Icon(
                  LucideIcons.search,
                  size: 16,
                  color: p.slate,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                        icon: Icon(LucideIcons.x, size: 15, color: p.slate),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: BorderSide(
                    color: p.isGlass ? p.glassBorder : p.ruleStrong,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                Icon(LucideIcons.searchX, size: 28, color: p.slateMuted),
                const SizedBox(height: 8),
                Text(
                  isTelugu ? 'ఫలితాలు కనబడలేదు' : 'No matching options',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: p.slate),
                ),
              ],
            ),
          )
        else
          FinRouteGroupedCard(
            children: [
              for (final opt in filtered)
                _PickerOptionRow<T>(
                  option: opt,
                  selected:
                      widget.hasSelection && opt.value == widget.selectedValue,
                  onTap: () {
                    unawaited(HapticFeedback.selectionClick());
                    Navigator.of(
                      context,
                    ).pop(FinRoutePickerSelection<T>(opt.value));
                  },
                ),
            ],
          ),
        if (widget.footer != null) ...[
          const SizedBox(height: AppSpacing.md),
          widget.footer!,
        ],
      ],
    );
  }
}

class _PickerOptionRow<T> extends StatelessWidget {
  const _PickerOptionRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final FinRoutePickerOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final accentColor = option.isDestructive
        ? p.danger
        : (option.iconColor ?? p.accent);
    final accentSoft = option.isDestructive
        ? p.dangerSoft
        : (option.iconBg ?? p.accentSoft);

    return InkWell(
      onTap: onTap,
      splashColor: accentColor.withValues(alpha: 0.08),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        color: selected
            ? p.accentSoft.withValues(alpha: p.isGlass ? 0.55 : 0.72)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (option.icon != null) ...[
              FinRouteIconBadge(
                icon: option.icon!,
                color: selected ? p.accent : accentColor,
                backgroundColor: selected ? p.accentSoft : accentSoft,
                size: 34,
                iconSize: 16,
              ),
              const SizedBox(width: 12),
            ] else if (option.dotColor != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: option.dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 11),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: option.isDestructive
                          ? p.danger
                          : (selected ? p.accentDark : p.ink),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  if (option.subtitle != null &&
                      option.subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 1.5),
                    Text(
                      option.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontSize: 11.5,
                        color: p.slateMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (option.trailingText != null &&
                option.trailingText!.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.surfaceSubtle,
                  borderRadius: AppRadii.badge,
                ),
                child: Text(
                  option.trailingText!,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    color: p.slate,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            if (selected) ...[
              const SizedBox(width: 10),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: p.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.check,
                  size: 13.5,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
