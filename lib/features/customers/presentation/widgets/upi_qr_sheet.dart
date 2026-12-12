import 'dart:async';

import 'package:finroute_collect/core/di/injection.dart';
import 'package:finroute_collect/core/l10n/l10n_extensions.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/theme/app_colors.dart';
import 'package:finroute_collect/core/theme/app_radii.dart';
import 'package:finroute_collect/core/theme/app_spacing.dart';
import 'package:finroute_collect/core/theme/app_typography.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/widgets/widgets.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pure NPCI UPI deep-link URI builder & validator for scannable payment QRs.
abstract final class UpiPaymentUri {
  static final RegExp _vpaPattern = RegExp(
    r'^[a-zA-Z0-9._-]{2,}@[a-zA-Z0-9.-]{2,}$',
  );

  /// Returns true when [raw] looks like a valid UPI VPA (`name@bank`).
  static bool isValidUpiId(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.contains(' ')) return false;
    return _vpaPattern.hasMatch(trimmed);
  }

  /// Builds a standard `upi://pay?...` deep link compatible with GPay, PhonePe,
  /// Paytm, BHIM, and bank UPI scanners.
  static Uri build({
    required String upiId,
    required String payeeName,
    double? amount,
    String? transactionNote,
  }) {
    final cleanPayee = payeeName.trim().isNotEmpty
        ? payeeName.trim()
        : 'FinRoute Collect';
    final params = <String, String>{
      'pa': upiId.trim(),
      'pn': cleanPayee,
      'cu': 'INR',
    };
    if (amount != null && amount > 0) {
      final rounded = (amount * 100).round() / 100;
      params['am'] = rounded == rounded.truncateToDouble()
          ? rounded.toInt().toString()
          : rounded.toStringAsFixed(2);
    }
    final cleanNote = transactionNote?.trim() ?? '';
    if (cleanNote.isNotEmpty) {
      params['tn'] = cleanNote.length > 50
          ? cleanNote.substring(0, 50)
          : cleanNote;
    }
    return Uri(scheme: 'upi', host: 'pay', queryParameters: params);
  }
}

/// Frosted bottom sheet displaying a scannable pre-filled UPI QR code for a
/// borrower's weekly installment, with inline one-time UPI ID configuration.
class UpiQrSheet extends StatefulWidget {
  const UpiQrSheet({
    required this.accountEmail,
    required this.businessName,
    required this.customer,
    required this.initialAmount,
    this.activeWeekLabel,
    this.preferences,
    super.key,
  });

  final String accountEmail;
  final String businessName;
  final LedgerCustomer customer;
  final double initialAmount;
  final String? activeWeekLabel;
  final AppPreferences? preferences;

  static Future<void> show(
    BuildContext context, {
    required String accountEmail,
    required String businessName,
    required LedgerCustomer customer,
    required double initialAmount,
    String? activeWeekLabel,
  }) {
    final isTelugu = context.isTelugu;
    final name = customer.name.isNotEmpty ? customer.name : customer.id;
    return showAppBottomSheet<void>(
      context: context,
      title: isTelugu ? 'UPI QR ద్వారా వసూలు' : 'Collect via UPI QR',
      subtitle: name,
      builder: (_) => UpiQrSheet(
        accountEmail: accountEmail,
        businessName: businessName,
        customer: customer,
        initialAmount: initialAmount,
        activeWeekLabel: activeWeekLabel,
      ),
    );
  }

  @override
  State<UpiQrSheet> createState() => _UpiQrSheetState();
}

class _UpiQrSheetState extends State<UpiQrSheet> {
  final _upiFormKey = GlobalKey<FormState>();
  late final AppPreferences _prefs;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _amountCtrl;
  late String _savedUpiId;
  bool _editingUpi = false;

  String get _emailKey => widget.accountEmail.trim().isNotEmpty
      ? widget.accountEmail.trim().toLowerCase()
      : 'default';

  @override
  void initState() {
    super.initState();
    _prefs = widget.preferences ?? sl<AppPreferences>();
    _savedUpiId = _prefs.getOperatorUpiId(_emailKey);
    _editingUpi = !UpiPaymentUri.isValidUpiId(_savedUpiId);
    _upiCtrl = TextEditingController(text: _savedUpiId);
    _amountCtrl = TextEditingController(
      text: widget.initialAmount > 0
          ? CurrencyFormatter.formatEditable(widget.initialAmount)
          : '',
    );
  }

  @override
  void dispose() {
    _upiCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveUpiId() async {
    if (!(_upiFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final cleaned = _upiCtrl.text.trim();
    await _prefs.setOperatorUpiId(_emailKey, cleaned);
    if (!mounted) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _savedUpiId = cleaned;
      _editingUpi = false;
    });
  }

  double get _parsedAmount {
    final val = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    return val > 0 ? val : 0;
  }

  Uri get _paymentUri {
    final name = widget.customer.name.isNotEmpty
        ? widget.customer.name
        : widget.customer.id;
    final weekPart = (widget.activeWeekLabel?.trim().isNotEmpty ?? false)
        ? ' - ${widget.activeWeekLabel!.trim()}'
        : '';
    return UpiPaymentUri.build(
      upiId: _savedUpiId,
      payeeName: widget.businessName,
      amount: _parsedAmount > 0 ? _parsedAmount : null,
      transactionNote: '$name (${widget.customer.id})$weekPart',
    );
  }

  Future<void> _openUpiApp() async {
    unawaited(HapticFeedback.lightImpact());
    final launched = await launchUrl(
      _paymentUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'ఈ ఫోన్‌లో UPI యాప్ కనబడలేదు. QR స్కాన్ చేయండి.'
                : 'No UPI app found on this phone. Ask the borrower to scan the QR.',
          ),
        ),
      );
    }
  }

  Future<void> _copyUpiId() async {
    await Clipboard.setData(ClipboardData(text: _savedUpiId));
    unawaited(HapticFeedback.selectionClick());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.isTelugu
                ? 'UPI ID కాపీ అయింది: $_savedUpiId'
                : 'Copied UPI ID: $_savedUpiId',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isTelugu = context.isTelugu;
    final p = context.palette;

    if (_editingUpi) {
      return Form(
        key: _upiFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FinRouteGlassSurface(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    FinRouteIconBadge(
                      icon: LucideIcons.qrCode,
                      color: p.accent,
                      backgroundColor: p.accentSoft,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isTelugu
                            ? 'మీ వ్యాపార UPI ID (ఉదా: name@okaxis) నమోదు చేయండి. కస్టమర్లు నేరుగా స్కాన్ చేసి చెల్లించవచ్చు.'
                            : 'Add your UPI ID once (e.g. name@okaxis) so borrowers can scan and pay into your account.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FinRouteTextField(
              label: isTelugu ? 'మీ UPI ID' : 'Your UPI ID',
              controller: _upiCtrl,
              requiredField: true,
              prefixIconData: LucideIcons.atSign,
              hintText: 'yourname@okaxis',
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (!UpiPaymentUri.isValidUpiId(v ?? '')) {
                  return isTelugu
                      ? 'సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi)'
                      : 'Enter a valid UPI ID (e.g. name@upi)';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                if (UpiPaymentUri.isValidUpiId(_savedUpiId)) ...[
                  Expanded(
                    child: FinRouteButton(
                      label: context.l10n.actionCancel,
                      variant: FinRouteButtonVariant.secondary,
                      expand: true,
                      onPressed: () => setState(() => _editingUpi = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FinRouteButton(
                    label: isTelugu ? 'QR చూపించు' : 'Save & show QR',
                    icon: LucideIcons.qrCode,
                    expand: true,
                    onPressed: () => unawaited(_saveUpiId()),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final uriString = _paymentUri.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live editable amount field so operator can fine-tune before scanning
        FinRouteAmountField(
          label: isTelugu ? 'వసూలు మొత్తం (₹)' : 'Amount to collect (₹)',
          controller: _amountCtrl,
          highlightedPaid: _parsedAmount > 0,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),

        // High-contrast crisp white QR pad (scannable in Light, Dark & Glass modes)
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadii.hero,
              border: Border.all(color: p.rule),
              boxShadow: p.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                QrImageView(
                  data: uriString,
                  size: 196,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF0B1120),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF0B1120),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.businessName.trim().isNotEmpty
                      ? widget.businessName.trim()
                      : 'FinRoute Collect',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF0B1120),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _savedUpiId,
                  style: AppTypography.amount(
                    context,
                    fontSize: 12,
                    color: const Color(0xFF475569),
                  ),
                ),
                if (_parsedAmount > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: AppRadii.badge,
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      CurrencyFormatter.formatInr(_parsedAmount),
                      style: AppTypography.amount(
                        context,
                        fontSize: 13.5,
                        color: const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Subtle Change UPI ID link
        Center(
          child: TextButton.icon(
            onPressed: () {
              _upiCtrl.text = _savedUpiId;
              setState(() => _editingUpi = true);
            },
            icon: Icon(LucideIcons.pencil, size: 13.5, color: p.accent),
            label: Text(
              isTelugu ? 'UPI ID మార్చండి' : 'Change UPI ID',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: p.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),

        // Actions
        Row(
          children: [
            Expanded(
              child: FinRouteButton(
                label: isTelugu ? 'UPI ID కాపీ' : 'Copy UPI ID',
                icon: LucideIcons.copy,
                variant: FinRouteButtonVariant.secondary,
                compact: true,
                expand: true,
                onPressed: () => unawaited(_copyUpiId()),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FinRouteButton(
                label: isTelugu ? 'UPI యాప్ తెరువు' : 'Open UPI app',
                icon: LucideIcons.externalLink,
                compact: true,
                expand: true,
                onPressed: () => unawaited(_openUpiApp()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
