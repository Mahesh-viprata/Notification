import 'dart:async';

import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

/// Compact WhatsApp lead inquiry sheet mirroring the FinRoute web contact form
/// (`+91 89783 88567`).
class WhatsAppInquirySheet extends StatefulWidget {
  const WhatsAppInquirySheet({super.key});

  static Future<void> show(BuildContext context) {
    final isTelugu = context.isTelugu;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu
          ? 'మీ వ్యాపారం గురించి చెప్పండి'
          : 'Tell us about your business',
      subtitle: isTelugu
          ? 'వివరాలు నింపి WhatsApp లో పంపండి.'
          : 'Opens WhatsApp to +91 89783 88567 with your message ready.',
      builder: (_) => const WhatsAppInquirySheet(),
    );
  }

  @override
  State<WhatsAppInquirySheet> createState() => _WhatsAppInquirySheetState();
}

class _WhatsAppInquirySheetState extends State<WhatsAppInquirySheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  final _townCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  String? _selectedTier;

  static const _tiersEn = [
    'Up to 50',
    '50 to 200',
    '200 to 500',
    'More than 500',
  ];
  static const _tiersTe = [
    '50 వరకు',
    '50 నుండి 200',
    '200 నుండి 500',
    '500 కంటే ఎక్కువ',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _businessCtrl.dispose();
    _townCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = context.l10n;
    final lines = <String>[
      l10n.whatsappLeadInquiry,
      'Name: ${_nameCtrl.text.trim()}',
      if (_phoneCtrl.text.trim().isNotEmpty) 'Phone: ${_phoneCtrl.text.trim()}',
      if (_businessCtrl.text.trim().isNotEmpty)
        'Business: ${_businessCtrl.text.trim()}',
      if (_townCtrl.text.trim().isNotEmpty)
        'Town / Area: ${_townCtrl.text.trim()}',
      if (_selectedTier != null) 'Customers: $_selectedTier',
      if (_messageCtrl.text.trim().isNotEmpty)
        'Note: ${_messageCtrl.text.trim()}',
    ];

    final uri = Uri.parse(
      'https://wa.me/918978388567?text=${Uri.encodeComponent(lines.join('\n'))}',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (launched) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'WhatsApp తెరవడం సాధ్యం కాలేదు (+91 89783 88567).'
                : 'Could not open WhatsApp. Contact +91 89783 88567.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final tiers = isTelugu ? _tiersTe : _tiersEn;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FinRouteTextField(
            label: isTelugu ? 'మీ పేరు' : 'Your name',
            hintText: isTelugu ? 'పేరు నమోదు చేయండి' : 'Enter your name',
            controller: _nameCtrl,
            requiredField: true,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return isTelugu
                    ? 'దయచేసి మీ పేరు నమోదు చేయండి.'
                    : 'Please enter your name.';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FinRouteTextField(
                  label: isTelugu ? 'ఫోన్ నంబర్' : 'Phone number',
                  hintText: '9876543210',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FinRouteTextField(
                  label: isTelugu ? 'పట్టణం / ప్రాంతం' : 'Town / area',
                  hintText: isTelugu ? 'ఉదా. రాజమండ్రి' : 'e.g. Rajahmundry',
                  controller: _townCtrl,
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu ? 'వ్యాపారం పేరు' : 'Business name',
            hintText: isTelugu ? 'మీ వ్యాపారం పేరు' : 'Your business name',
            controller: _businessCtrl,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            isTelugu ? 'కస్టమర్ల సంఖ్య' : 'Number of customers',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.inkSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: tiers.map((tier) {
              final selected = _selectedTier == tier;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedTier = selected ? null : tier;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.routeBlueSoft
                        : AppColors.surfaceSubtle,
                    borderRadius: AppRadii.badge,
                    border: Border.all(
                      color: selected
                          ? AppColors.routeBlue
                          : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    tier,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: selected
                          ? AppColors.routeBlue
                          : AppColors.inkSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.md),
          FinRouteTextField(
            label: isTelugu ? 'సందేశం' : 'Message',
            hintText: isTelugu
                ? 'మీరు అడగాలనుకునేది…'
                : 'Anything you would like to ask',
            controller: _messageCtrl,
            maxLines: 2,
          ),
          const SizedBox(height: AppSpacing.lg),
          FinRouteButton(
            label: isTelugu ? 'WhatsApp లో పంపండి' : 'Send on WhatsApp',
            icon: LucideIcons.messageCircle,
            expand: true,
            onPressed: () => unawaited(_submit()),
          ),
        ],
      ),
    );
  }
}
