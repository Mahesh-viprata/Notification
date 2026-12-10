import 'dart:convert';

import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Executes all 14 FinRoute outbox actions + lender profile updates against
/// the active tenant [SupabaseClient], matching `outboxExecutors.js` 1:1.
class OutboxExecutors {
  const OutboxExecutors();

  Future<void> execute(
    SupabaseClient client, {
    required String actionType,
    required String payloadJson,
  }) async {
    final decoded = jsonDecode(payloadJson);
    final payload = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{};

    switch (actionType) {
      case 'payment':
        await _upsertPayment(client, payload);
      case 'customerField':
        await _updateCustomerField(client, payload);
      case 'recon':
        await _upsertReconciliation(client, payload);
      case 'addCustomer':
        await _addCustomer(client, payload);
      case 'deleteCustomer':
        await _deleteCustomer(client, payload);
      case 'renewCustomer':
        await _renewCustomer(client, payload);
      case 'archiveLoans':
        await _archiveLoans(client, payload);
      case 'addWeek':
        await _addWeek(client, payload);
      case 'deleteWeek':
        await _deleteWeek(client, payload);
      case 'rowOrder':
        await _updateRowOrder(client, payload);
      case 'weekDates':
        await _upsertWeekDates(client, payload);
      case 'deleteArchived':
        await _deleteArchived(client, payload);
      case 'addAdjustment':
        await _addAdjustment(client, payload);
      case 'deleteAdjustment':
        await _deleteAdjustment(client, payload);
      case 'lenderProfile':
        await _saveLenderProfile(client, payload);
      default:
        throw StateError('Unknown outbox change type "$actionType"');
    }
  }

  Future<void> _upsertPayment(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    await client.from('payments').upsert(
      {
        'customer_id': payload['customerId'],
        'week_id': payload['weekId'],
        'amount': _toDouble(payload['amount']),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'customer_id,week_id',
    );
  }

  Future<void> _updateCustomerField(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final customerId = payload['customerId'].toString();
    final field = payload['field'].toString();
    final value = payload['value'];
    final isDivider = payload['isVillageDivider'] == true;

    final patch = <String, dynamic>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (field == 'disbursed' || field == 'originalAmount') {
      final col = field == 'originalAmount' ? 'original_amount' : 'disbursed';
      patch[col] = _toDouble(value);
    } else if (field == 'disbursedDate') {
      final iso = WeekDateUtils.toIsoDate(value?.toString());
      if (iso != null) patch['disbursed_date'] = iso;
    } else if (field == 'name') {
      final trimmed = (value ?? '').toString().trim();
      patch['name'] = trimmed;
      if (isDivider) patch['village_name'] = trimmed;
    } else if (field == 'phone') {
      patch['phone'] = (value ?? '').toString().trim();
    } else if (field == 'villageName') {
      final trimmed = (value ?? '').toString().trim();
      patch['village_name'] = trimmed;
      if (isDivider) patch['name'] = trimmed;
    } else if (field == 'villageId' || field == 'village_id') {
      patch['village_id'] = value;
    } else if (field == 'id') {
      patch['id'] = (value ?? '').toString().trim();
    }

    await client.from('customers').update(patch).eq('id', customerId);
  }

  Future<void> _upsertReconciliation(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final weekId = payload['weekId'].toString();
    final rawValues = payload['values'];
    final values = rawValues is Map
        ? Map<String, dynamic>.from(rawValues)
        : <String, dynamic>{};

    await client.from('weekly_reconciliation').upsert(
      {
        'week_id': weekId,
        'prev_cash': values['prevCash'] == null
            ? null
            : _toDouble(values['prevCash']),
        'expenses': _toDouble(values['expenses']),
        'amount_given': _toDouble(values['amountGiven']),
        'salaries': _toDouble(values['salaries']),
        'notes': (values['notes'] ?? '').toString(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'week_id',
    );
  }

  Future<void> _addCustomer(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final raw = payload['customer'];
    final c = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};

    final isoDate = WeekDateUtils.toIsoDate(c['disbursedDate']?.toString());
    var villageId = (c['villageId'] ?? c['village_id'])?.toString();
    final villageName = (c['villageName'] ?? c['village_name'] ?? '')
        .toString()
        .replaceAll('📍 VILLAGE:', '')
        .replaceAll('VILLAGE:', '')
        .trim();

    if (villageName.isNotEmpty) {
      try {
        final existing = await client
            .from('villages')
            .select('id')
            .ilike('name', villageName)
            .limit(1)
            .maybeSingle();
        if (existing != null && existing['id'] != null) {
          villageId = existing['id'].toString();
        } else {
          final nextVilId =
              villageId ?? 'VIL-${DateTime.now().millisecondsSinceEpoch}';
          await client.from('villages').upsert(
            [
              {'id': nextVilId, 'name': villageName},
            ],
            onConflict: 'id',
          );
          villageId = nextVilId;
        }
      } on Object catch (_) {
        // Non-fatal auto-resolve matching web behavior.
      }
    }

    await client.from('customers').upsert(
      [
        {
          'id': c['id'],
          'name': c['name'],
          'phone': (c['phone'] ?? '').toString(),
          'disbursed': _toDouble(c['disbursed']),
          'original_amount': _toDouble(c['originalAmount']),
          'disbursed_date': isoDate,
          'start_week_id': c['startWeekId'],
          'is_village_divider': c['isVillageDivider'] == true,
          'village_name': villageName,
          'village_id': villageId,
          'row_order': (c['rowOrder'] as num?)?.toInt() ?? 9999,
        },
      ],
      onConflict: 'id',
    );
  }

  Future<void> _deleteCustomer(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final customerId = payload['customerId'].toString();
    final rawArc = payload['archiveRecord'];
    if (rawArc is Map) {
      final a = Map<String, dynamic>.from(rawArc);
      await client.from('loan_archive').upsert(
        [
          {
            'id': a['id'],
            'original_customer_id': a['originalId'] ?? customerId,
            'name': a['name'],
            'phone': (a['phone'] ?? '').toString(),
            'village_name': (a['villageName'] ?? '').toString(),
            'village_id': a['villageId'],
            'disbursed': _toDouble(a['disbursed']),
            'original_amount': _toDouble(a['originalAmount']),
            'total_repaid': _toDouble(a['totalRepaid']),
            'final_balance': _toDouble(a['finalBalance']),
            'status': 'Deleted',
            'reason': (a['reason'] ?? 'Customer deleted by user').toString(),
            'date_archived': WeekDateUtils.formatIsoDate(DateTime.now()),
            'payments_snapshot': a['payments'] ?? <String, dynamic>{},
          },
        ],
        onConflict: 'id',
      );
    }
    await client.from('customers').delete().eq('id', customerId);
  }

  Future<void> _renewCustomer(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final customerId = payload['customerId'].toString();
    final newAmount = _toDouble(payload['newAmount']);
    final newDateIso = WeekDateUtils.toIsoDate(payload['newDate']?.toString());
    final renewedAtWeek = payload['renewedAtWeek']?.toString();
    final pastCycle = payload['pastCyclePayments'] ?? <String, dynamic>{};
    final rawArc = payload['archiveRecord'];

    try {
      await client.rpc<dynamic>(
        'finroute_renew_customer',
        params: {
          'p_customer_id': customerId,
          'p_new_amount': newAmount,
          'p_new_date': newDateIso,
          'p_renewed_at_week': renewedAtWeek,
          'p_past_cycle_payments': pastCycle,
          'p_archive': rawArc,
        },
      );
      return;
    } on PostgrestException catch (e) {
      if (!_isMissingRpc(e)) rethrow;
    }

    // Fallback for older tenant schemas without RPC.
    if (rawArc is Map) {
      final o = Map<String, dynamic>.from(rawArc);
      await client.from('loan_archive').upsert(
        [
          {
            'id': o['id'],
            'original_customer_id': customerId,
            'name': o['name'],
            'phone': (o['phone'] ?? '').toString(),
            'village_name': (o['villageName'] ?? '').toString(),
            'village_id': o['villageId'],
            'disbursed': _toDouble(o['disbursed']),
            'original_amount': _toDouble(o['originalAmount']),
            'total_repaid': _toDouble(o['totalRepaid']),
            'final_balance': _toDouble(o['finalBalance']),
            'status': 'Loan Renewed',
            'reason': 'Loan Renewed',
            'date_archived': WeekDateUtils.formatIsoDate(DateTime.now()),
            'payments_snapshot': o['payments'] ?? <String, dynamic>{},
          },
        ],
        onConflict: 'id',
      );
    }
    await client.from('payments').delete().eq('customer_id', customerId);
    await client
        .from('customers')
        .update({
          'disbursed': newAmount,
          'original_amount': newAmount,
          'disbursed_date': newDateIso,
          'renewed_at_week': renewedAtWeek,
          'past_cycle_payments': pastCycle,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', customerId);
  }

  Future<void> _archiveLoans(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final rawLoans = payload['loans'];
    if (rawLoans is! List || rawLoans.isEmpty) return;

    final todayIso = WeekDateUtils.formatIsoDate(DateTime.now());
    final rows = rawLoans.whereType<Map<dynamic, dynamic>>().map((raw) {
      final e = Map<String, dynamic>.from(raw);
      return {
        'id': e['id'],
        'original_customer_id': e['originalId'] ?? e['id'],
        'name': e['name'],
        'phone': (e['phone'] ?? '').toString(),
        'village_name': (e['villageName'] ?? '').toString(),
        'village_id': e['villageId'],
        'disbursed': _toDouble(e['disbursed']),
        'original_amount': _toDouble(e['originalAmount'] ?? e['disbursed']),
        'total_repaid': _toDouble(e['totalPaid'] ?? e['totalRepaid']),
        'final_balance': _toDouble(e['balance'] ?? e['finalBalance']),
        'status': (e['status'] ?? 'Archived').toString(),
        'reason': (e['reason'] ?? 'Batch Archived').toString(),
        'date_archived': todayIso,
        'payments_snapshot': e['payments'] ?? <String, dynamic>{},
      };
    }).toList();

    await client.from('loan_archive').upsert(rows, onConflict: 'id');

    final archivedIds = rawLoans
        .whereType<Map<dynamic, dynamic>>()
        .map((r) => (r['originalId'] ?? r['id'] ?? '').toString())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    if (archivedIds.isNotEmpty) {
      try {
        await client
            .from('customers')
            .update({
              'is_archived': true,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .inFilter('id', archivedIds);
      } on PostgrestException catch (e) {
        if (e.code != '42703' &&
            e.code != 'PGRST204' &&
            !RegExp(
              'column .* does not exist',
              caseSensitive: false,
            ).hasMatch(e.message)) {
          rethrow;
        }
      }
    }
  }

  Future<void> _addWeek(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final raw = payload['week'];
    final w = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    final isoDate =
        WeekDateUtils.toIsoDate(w['date']?.toString()) ??
        WeekDateUtils.formatIsoDate(DateTime.now());

    await client.from('weeks').upsert(
      [
        {
          'id': w['id'],
          'col_index': (w['colIndex'] as num?)?.toInt() ?? 1,
          'label': w['label'],
          'week_date': isoDate,
        },
      ],
      onConflict: 'id',
    );
  }

  Future<void> _deleteWeek(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final weekId = payload['weekId'].toString();
    await client.from('weeks').delete().eq('id', weekId);
  }

  Future<void> _updateRowOrder(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final rawIds = payload['orderedIds'];
    if (rawIds is! List || rawIds.isEmpty) return;
    final ids = rawIds.map((e) => e.toString()).toList();

    try {
      await client.rpc<dynamic>(
        'finroute_set_row_order',
        params: {'p_ids': ids},
      );
      return;
    } on PostgrestException catch (e) {
      if (!_isMissingRpc(e)) rethrow;
    }

    for (var i = 0; i < ids.length; i++) {
      await client
          .from('customers')
          .update({'row_order': i + 1})
          .eq('id', ids[i]);
    }
  }

  Future<void> _upsertWeekDates(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final rawWeeks = payload['weeks'];
    if (rawWeeks is! List || rawWeeks.isEmpty) return;

    final rows = <Map<String, dynamic>>[];
    for (var i = 0; i < rawWeeks.length; i++) {
      final raw = rawWeeks[i];
      if (raw is! Map) continue;
      final w = Map<String, dynamic>.from(raw);
      final iso =
          WeekDateUtils.toIsoDate(w['date']?.toString()) ??
          WeekDateUtils.formatIsoDate(DateTime.now());
      rows.add({
        'id': w['id'],
        'col_index': (w['colIndex'] as num?)?.toInt() ?? (i + 1),
        'label': (w['label'] ?? 'Week ${i + 1}').toString(),
        'week_date': iso,
      });
    }
    if (rows.isNotEmpty) {
      await client.from('weeks').upsert(rows, onConflict: 'id');
    }
  }

  Future<void> _deleteArchived(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final archiveId = payload['archiveId'].toString();
    await client
        .from('loan_archive')
        .delete()
        .or('id.eq.$archiveId,original_customer_id.eq.$archiveId');
  }

  Future<void> _addAdjustment(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final raw = payload['adjustment'];
    final a = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    await client
        .from('adjustments')
        .upsert(
          [
            {
              'id': a['id'],
              'week_id': a['weekId'],
              'customer_id': a['customerId'],
              'kind': a['kind'],
              'amount': _toDouble(a['amount']),
              'reason': a['reason'],
              'ref_period_no': a['refPeriodNo'],
              'ref_week_id': a['refWeekId'],
              'created_by': a['createdBy'],
            },
          ],
          onConflict: 'id',
          ignoreDuplicates: true,
        );
  }

  Future<void> _deleteAdjustment(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final id = payload['id'].toString();
    await client.from('adjustments').delete().eq('id', id);
  }

  Future<void> _saveLenderProfile(
    SupabaseClient client,
    Map<String, dynamic> payload,
  ) async {
    final fields = <String, dynamic>{
      'business_name': _emptyToNull(payload['businessName']?.toString()),
      'lender_name': _emptyToNull(payload['lenderName']?.toString()),
      'phone': _emptyToNull(payload['phone']?.toString()),
      'collection_day':
          _emptyToNull(payload['collectionDay']?.toString()) ?? 'Weekly',
      'notes': _emptyToNull(payload['notes']?.toString()),
    };

    try {
      final existing = await client
          .from('tenant_settings')
          .select('id')
          .limit(1)
          .maybeSingle();
      if (existing != null && existing['id'] != null) {
        await client
            .from('tenant_settings')
            .update(fields)
            .eq('id', existing['id'] as Object);
      } else {
        await client.from('tenant_settings').insert([
          {'id': 1, ...fields},
        ]);
      }
    } on PostgrestException catch (e) {
      if (e.code == '42703' ||
          e.code == 'PGRST204' ||
          RegExp(
            'column .* does not exist',
            caseSensitive: false,
          ).hasMatch(e.message)) {
        return; // Older tenant schema without lender profile columns.
      }
      rethrow;
    }
  }

  static bool _isMissingRpc(PostgrestException e) {
    return e.code == 'PGRST202' ||
        e.code == '42883' ||
        RegExp(
          'could not find the function|does not exist',
          caseSensitive: false,
        ).hasMatch(e.message);
  }

  static double _toDouble(Object? v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0;
  }

  static String? _emptyToNull(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return v.trim();
  }
}
