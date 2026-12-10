import 'package:equatable/equatable.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChangeFieldDiff extends Equatable {
  const ChangeFieldDiff({
    required this.field,
    required this.label,
    required this.fromValue,
    required this.toValue,
  });

  final String field;
  final String label;
  final String fromValue;
  final String toValue;

  @override
  List<Object?> get props => [field, label, fromValue, toValue];
}

class ChangeLogItem extends Equatable {
  const ChangeLogItem({
    required this.id,
    required this.tableName,
    required this.action,
    required this.title,
    required this.subject,
    required this.changes,
    required this.who,
    required this.when,
  });

  final String id;
  final String tableName;
  final String action; // INSERT | UPDATE | DELETE
  final String title;
  final String subject;
  final List<ChangeFieldDiff> changes;
  final String who;
  final DateTime? when;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (title.toLowerCase().contains(q) ||
        subject.toLowerCase().contains(q) ||
        who.toLowerCase().contains(q)) {
      return true;
    }
    for (final c in changes) {
      if (c.label.toLowerCase().contains(q) ||
          c.fromValue.toLowerCase().contains(q) ||
          c.toValue.toLowerCase().contains(q)) {
        return true;
      }
    }
    return false;
  }

  @override
  List<Object?> get props => [
    id,
    tableName,
    action,
    title,
    subject,
    changes,
    who,
    when,
  ];
}

class ChangeHistoryResult {
  const ChangeHistoryResult({
    required this.items,
    required this.supported,
  });

  final List<ChangeLogItem> items;
  final bool supported;
}

/// Loads and formats the tenant `change_log` audit trail (latest 300 rows),
/// matching `ChangeHistoryModal` in the production web app.
class ChangeLogService {
  ChangeLogService(this._tenantManager);

  final TenantSupabaseManager _tenantManager;

  static const Set<String> _moneyFields = {
    'amount',
    'disbursed',
    'original_amount',
    'prev_cash',
    'expenses',
    'amount_given',
    'salaries',
    'total_repaid',
    'final_balance',
    'carried_paid',
  };

  static const Map<String, String> _fieldLabels = {
    'amount': 'Amount',
    'name': 'Name',
    'phone': 'Phone',
    'disbursed': 'Payable',
    'original_amount': 'Original capital',
    'disbursed_date': 'Given date',
    'village_name': 'Village',
    'prev_cash': 'Previous cash',
    'expenses': 'Expenses',
    'amount_given': 'Loans given',
    'salaries': 'Salaries',
    'notes': 'Notes',
    'label': 'Week label',
    'week_date': 'Week date',
    'reason': 'Reason',
    'status': 'Status',
    'is_archived': 'Archived',
    'business_name': 'Business name',
    'lender_name': 'Lender name',
    'collection_day': 'Collection day',
  };

  static const Map<String, String> _fieldLabelsTe = {
    'amount': 'మొత్తం',
    'name': 'పేరు',
    'phone': 'ఫోన్',
    'disbursed': 'చెల్లించాల్సినది',
    'original_amount': 'అసలు మొత్తం',
    'disbursed_date': 'ఇచ్చిన తేదీ',
    'village_name': 'గ్రామం',
    'prev_cash': 'మునుపటి నగదు',
    'expenses': 'ఖర్చులు',
    'amount_given': 'ఇచ్చిన లోన్లు',
    'salaries': 'జీతాలు',
    'notes': 'గమనికలు',
    'label': 'వారం పేరు',
    'week_date': 'వారం తేదీ',
    'reason': 'కారణం',
    'status': 'స్థితి',
    'is_archived': 'ఆర్కైవ్ అయింది',
    'business_name': 'వ్యాపార పేరు',
    'lender_name': 'లెండర్ పేరు',
    'collection_day': 'వసూలు రోజు',
  };

  static const Set<String> _ignoredFields = {
    'updated_at',
    'created_at',
    'row_order',
    'village_id',
    'past_cycle_payments',
    'payments_snapshot',
  };

  Future<ChangeHistoryResult> fetchLatest({
    required List<LedgerCustomer> customers,
    required List<LedgerWeek> weeks,
    bool isTelugu = false,
  }) async {
    final client = _tenantManager.client;
    if (client == null) {
      throw StateError('Not connected to tenant database.');
    }

    try {
      final raw = await client
          .from('change_log')
          .select()
          .order('changed_at', ascending: false)
          .limit(300)
          .timeout(const Duration(seconds: 20));

      final customerNames = <String, String>{
        for (final c in customers)
          if (c.id.isNotEmpty) c.id: c.name,
      };
      final weekLabels = <String, String>{
        for (final w in weeks)
          w.id: w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label,
      };

      final items = raw
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (row) => parseRow(
              Map<String, dynamic>.from(row),
              customerNames: customerNames,
              weekLabels: weekLabels,
              isTelugu: isTelugu,
            ),
          )
          .toList(growable: false);

      return ChangeHistoryResult(items: items, supported: true);
    } on PostgrestException catch (e) {
      if (e.code == '42P01' ||
          e.code == 'PGRST205' ||
          RegExp(
            'does not exist|could not find',
            caseSensitive: false,
          ).hasMatch(e.message)) {
        return const ChangeHistoryResult(items: [], supported: false);
      }
      rethrow;
    }
  }

  /// Pure parser for a single `change_log` row — easily unit-tested.
  static ChangeLogItem parseRow(
    Map<String, dynamic> row, {
    Map<String, String> customerNames = const {},
    Map<String, String> weekLabels = const {},
    bool isTelugu = false,
  }) {
    final id = (row['id'] ?? '').toString();
    final table = (row['table_name'] ?? '').toString();
    final action = (row['action'] ?? '').toString().toUpperCase();
    final recordId = (row['record_id'] ?? '').toString();
    final oldMap = row['old_values'] is Map
        ? Map<String, dynamic>.from(row['old_values'] as Map)
        : const <String, dynamic>{};
    final newMap = row['new_values'] is Map
        ? Map<String, dynamic>.from(row['new_values'] as Map)
        : const <String, dynamic>{};
    final primary = newMap.isNotEmpty ? newMap : oldMap;

    var subject = '';
    if (table == 'payments') {
      final parts = recordId.split(RegExp('[:|]'));
      final rawCid = (primary['customer_id'] ?? '').toString().trim();
      final rawWid = (primary['week_id'] ?? '').toString().trim();
      final cid = rawCid.isNotEmpty
          ? rawCid
          : (parts.isNotEmpty ? parts[0].trim() : '');
      final wid = rawWid.isNotEmpty
          ? rawWid
          : (parts.length > 1 ? parts[1].trim() : '');
      final cName = customerNames[cid] ?? cid;
      final wLabel = weekLabels[wid] ?? wid;
      subject = [
        if (cName.isNotEmpty) cName,
        if (wLabel.isNotEmpty) wLabel,
      ].join(' — ');
    } else if (table == 'customers' || table == 'loan_archive') {
      subject =
          (primary['name']?.toString().trim().isNotEmpty == true
              ? primary['name'].toString().trim()
              : customerNames[recordId]) ??
          recordId;
    } else if (table == 'weeks' || table == 'weekly_reconciliation') {
      final wid = (primary['week_id'] ?? recordId).toString();
      final label = (primary['label'] ?? '').toString();
      final date = (primary['week_date'] ?? '').toString();
      subject =
          weekLabels[wid] ??
          (label.isNotEmpty
              ? (date.isNotEmpty ? '$label ($date)' : label)
              : wid);
    } else if (table == 'adjustments') {
      final cid = (primary['customer_id'] ?? '').toString();
      final kind = (primary['kind'] ?? '').toString();
      final cName = customerNames[cid] ?? cid;
      subject = cName.isNotEmpty ? '$kind ($cName)' : kind;
    } else {
      subject = (primary['name'] ?? primary['business_name'] ?? recordId)
          .toString();
    }

    final title = _buildTitle(table, action, isTelugu: isTelugu);
    final labelsMap = isTelugu ? _fieldLabelsTe : _fieldLabels;
    final diffs = <ChangeFieldDiff>[];

    if (action == 'UPDATE') {
      for (final entry in newMap.entries) {
        if (_ignoredFields.contains(entry.key)) continue;
        final before = oldMap[entry.key];
        final after = entry.value;
        if (_formatValue(entry.key, before, isTelugu: isTelugu) ==
            _formatValue(entry.key, after, isTelugu: isTelugu)) {
          continue;
        }
        diffs.add(
          ChangeFieldDiff(
            field: entry.key,
            label: labelsMap[entry.key] ?? entry.key,
            fromValue: _formatValue(entry.key, before, isTelugu: isTelugu),
            toValue: _formatValue(entry.key, after, isTelugu: isTelugu),
          ),
        );
      }
    } else if (table == 'payments') {
      final amt = (action == 'DELETE' ? oldMap : newMap)['amount'];
      diffs.add(
        ChangeFieldDiff(
          field: 'amount',
          label: labelsMap['amount'] ?? 'Amount',
          fromValue: action == 'DELETE'
              ? _formatValue('amount', amt, isTelugu: isTelugu)
              : '—',
          toValue: action == 'DELETE'
              ? '—'
              : _formatValue('amount', amt, isTelugu: isTelugu),
        ),
      );
    } else if (table == 'adjustments') {
      final amt = (action == 'DELETE' ? oldMap : newMap)['amount'];
      final reason = (action == 'DELETE' ? oldMap : newMap)['reason'];
      diffs.add(
        ChangeFieldDiff(
          field: 'amount',
          label: labelsMap['amount'] ?? 'Amount',
          fromValue: action == 'DELETE'
              ? _formatValue('amount', amt, isTelugu: isTelugu)
              : '—',
          toValue: action == 'DELETE'
              ? '—'
              : _formatValue('amount', amt, isTelugu: isTelugu),
        ),
      );
      if (reason != null && reason.toString().trim().isNotEmpty) {
        diffs.add(
          ChangeFieldDiff(
            field: 'reason',
            label: labelsMap['reason'] ?? 'Reason',
            fromValue: '—',
            toValue: reason.toString().trim(),
          ),
        );
      }
    } else if (table == 'customers' && action == 'INSERT') {
      final payable = newMap['disbursed'];
      if (payable != null && (num.tryParse(payable.toString()) ?? 0) > 0) {
        diffs.add(
          ChangeFieldDiff(
            field: 'disbursed',
            label: labelsMap['disbursed'] ?? 'Payable',
            fromValue: '—',
            toValue: _formatValue('disbursed', payable, isTelugu: isTelugu),
          ),
        );
      }
    }

    final changedAtRaw = row['changed_at']?.toString();
    final when = changedAtRaw != null
        ? DateTime.tryParse(changedAtRaw)?.toLocal()
        : null;

    return ChangeLogItem(
      id: id,
      tableName: table,
      action: action,
      title: title,
      subject: subject,
      changes: diffs,
      who: (row['changed_by_email'] ?? '').toString(),
      when: when,
    );
  }

  static String _buildTitle(
    String table,
    String action, {
    bool isTelugu = false,
  }) {
    if (isTelugu) {
      final noun = switch (table) {
        'payments' => 'చెల్లింపు',
        'customers' => 'కస్టమర్',
        'weeks' => 'వారం కాలమ్',
        'weekly_reconciliation' => 'నగదు లెక్క',
        'loan_archive' => 'ఆర్కైవ్ రికార్డ్',
        'adjustments' => 'సవరణ',
        'periods' => 'కాలం',
        'tenant_settings' => 'వ్యాపార ప్రొఫైల్',
        _ => table.isEmpty ? 'రికార్డ్' : table,
      };
      final verb = switch (action) {
        'INSERT' => 'జోడించబడింది',
        'UPDATE' => 'సవరించబడింది',
        'DELETE' => 'తొలగించబడింది',
        _ => 'మార్చబడింది',
      };
      return '$noun $verb';
    }
    final noun = switch (table) {
      'payments' => 'Payment',
      'customers' => 'Customer',
      'weeks' => 'Week column',
      'weekly_reconciliation' => 'Cash settlement',
      'loan_archive' => 'Archive record',
      'adjustments' => 'Correction',
      'periods' => 'Period',
      'tenant_settings' => 'Business profile',
      _ => table.isEmpty ? 'Record' : table,
    };
    final verb = switch (action) {
      'INSERT' => 'added',
      'UPDATE' => 'updated',
      'DELETE' => 'deleted',
      _ => 'changed',
    };
    return '$noun $verb';
  }

  static String _formatValue(
    String field,
    Object? value, {
    bool isTelugu = false,
  }) {
    if (value == null || value.toString().trim().isEmpty) return '—';
    if (_moneyFields.contains(field)) {
      final parsed = value is num
          ? value.toDouble()
          : double.tryParse(value.toString());
      if (parsed != null && parsed.isFinite) {
        return CurrencyFormatter.formatInr(parsed);
      }
    }
    if (value is bool) {
      if (isTelugu) return value ? 'అవును' : 'కాదు';
      return value ? 'Yes' : 'No';
    }
    return value.toString();
  }
}
