import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Fetches the complete active tenant ledger from the operator's isolated
/// Supabase project, matching `loadTenantLedger` (`ht()`) in the web app 1:1.
class TenantLedgerRemoteDataSource {
  TenantLedgerRemoteDataSource(this._tenantManager);

  final TenantSupabaseManager _tenantManager;

  static const Duration _timeout = Duration(seconds: 25);

  Future<LedgerSnapshot> fetchFullLedger() async {
    final client = _tenantManager.client;
    if (client == null) {
      throw const UnauthorizedFailure('Tenant database client is not ready.');
    }

    try {
      final results = await Future.wait<dynamic>([
        _safeSelect(
          () => client
              .from('villages')
              .select()
              .order('display_order', ascending: true),
        ),
        client
            .from('customers')
            .select()
            .order('row_order', ascending: true)
            .timeout(_timeout),
        client
            .from('weeks')
            .select()
            .order('col_index', ascending: true)
            .timeout(_timeout),
        _safeSelect(() => client.from('payments').select()),
        _safeSelect(() => client.from('weekly_reconciliation').select()),
        _safeSelect(
          () => client
              .from('loan_archive')
              .select()
              .order('date_archived', ascending: false),
        ),
        _safeSingle(
          () => client.from('tenant_settings').select().limit(1).maybeSingle(),
        ),
        _safeOptionalTable(
          () => client
              .from('periods')
              .select()
              .order('period_no', ascending: true),
        ),
        _safeOptionalTable(
          () => client
              .from('adjustments')
              .select()
              .order('created_at', ascending: true),
        ),
      ]);

      final villagesRows = _asMapList(results[0]);
      final customersRows = _asMapList(results[1]);
      final weeksRows = _asMapList(results[2]);
      final paymentsRows = _asMapList(results[3]);
      final reconRows = _asMapList(results[4]);
      final archiveRows = _asMapList(results[5]);
      final settingsMap = results[6] is Map
          ? Map<String, dynamic>.from(results[6] as Map)
          : null;
      final periodsResult = results[7] as _OptionalTableResult;
      final adjResult = results[8] as _OptionalTableResult;

      final periodsSupported = periodsResult.supported && adjResult.supported;

      // Map payments by customerId -> { weekId: amount }.
      final paymentsByCustomer = <String, Map<String, double>>{};
      for (final p in paymentsRows) {
        final cid = (p['customer_id'] ?? '').toString();
        final wid = (p['week_id'] ?? '').toString();
        if (cid.isEmpty || wid.isEmpty) continue;
        paymentsByCustomer.putIfAbsent(cid, () => {})[wid] = _toDouble(
          p['amount'],
        );
      }

      // Map villages by lowercased name -> id.
      final villageIdByName = <String, String>{};
      for (final v in villagesRows) {
        final name = (v['name'] ?? '').toString().trim().toLowerCase();
        final id = (v['id'] ?? '').toString();
        if (name.isNotEmpty && id.isNotEmpty) {
          villageIdByName[name] = id;
        }
      }

      // Parse weeks.
      final weeks = weeksRows
          .map((w) {
            return LedgerWeek(
              id: (w['id'] ?? '').toString(),
              colIndex: (w['col_index'] as num?)?.toInt() ?? 1,
              label: (w['label'] ?? '').toString(),
              date: WeekDateUtils.toDisplayDate(w['week_date']?.toString()),
            );
          })
          .toList(growable: false);

      // Parse customers & resolve village ownership.
      var currentVillageName = '';
      String? currentVillageId;
      final rawCustomers = <LedgerCustomer>[];

      for (var i = 0; i < customersRows.length; i++) {
        final e = customersRows[i];
        final isDivider = e['is_village_divider'] == true;
        final id = (e['id'] ?? '').toString();
        final name = (e['name'] ?? '').toString();

        if (isDivider) {
          currentVillageName =
              (e['village_name']?.toString().trim().isNotEmpty == true
                      ? e['village_name'].toString()
                      : name)
                  .replaceAll('📍 VILLAGE:', '')
                  .replaceAll('VILLAGE:', '')
                  .trim();
          currentVillageId =
              e['village_id']?.toString() ??
              villageIdByName[currentVillageName.toLowerCase()] ??
              'VIL-${i + 1}';
        }

        final vName = isDivider
            ? currentVillageName
            : (e['village_name']?.toString().trim().isNotEmpty == true
                  ? e['village_name'].toString().trim()
                  : currentVillageName);
        final vId = isDivider
            ? currentVillageId
            : (e['village_id']?.toString() ??
                  (vName.isNotEmpty
                      ? villageIdByName[vName.toLowerCase()]
                      : null) ??
                  currentVillageId);

        final disbursed = _toDouble(e['disbursed']);
        final originalAmount = e['original_amount'] == null
            ? disbursed
            : _toDouble(e['original_amount']);

        rawCustomers.add(
          LedgerCustomer(
            id: id,
            rowId: 'row-$id-$i',
            name: name,
            phone: (e['phone'] ?? '').toString(),
            disbursed: disbursed,
            originalAmount: originalAmount,
            disbursedDate: WeekDateUtils.toDisplayDate(
              e['disbursed_date']?.toString(),
            ),
            startWeekId: e['start_week_id']?.toString(),
            isVillageDivider: isDivider,
            villageName: vName,
            villageId: vId,
            rowOrder: (e['row_order'] as num?)?.toInt() ?? (i + 1),
            renewedAtWeek: e['renewed_at_week']?.toString(),
            pastCyclePayments: _asDoubleMap(e['past_cycle_payments']),
            isArchived: e['is_archived'] == true,
            carriedPaid: _toDouble(e['carried_paid']),
            payments: paymentsByCustomer[id] ?? const {},
          ),
        );
      }

      // Parse reconciliation map.
      final reconMap = <String, WeeklyReconEntry>{};
      for (final r in reconRows) {
        final wid = (r['week_id'] ?? '').toString();
        if (wid.isEmpty) continue;
        reconMap[wid] = WeeklyReconEntry(
          weekId: wid,
          prevCash: r['prev_cash'] == null ? null : _toDouble(r['prev_cash']),
          expenses: _toDouble(r['expenses']),
          amountGiven: _toDouble(r['amount_given']),
          salaries: _toDouble(r['salaries']),
          notes: (r['notes'] ?? '').toString(),
          collectionsSnapshot: r['collections_snapshot'] == null
              ? null
              : _toDouble(r['collections_snapshot']),
        );
      }

      // Parse archive.
      final archive = archiveRows
          .map((a) {
            final id = (a['id'] ?? '').toString();
            return ArchivedLoan(
              id: id,
              originalId: (a['original_customer_id'] ?? id).toString(),
              name: (a['name'] ?? '').toString(),
              phone: (a['phone'] ?? '').toString(),
              villageName: (a['village_name'] ?? '').toString(),
              villageId: a['village_id']?.toString(),
              disbursed: _toDouble(a['disbursed']),
              originalAmount: _toDouble(a['original_amount']),
              totalRepaid: _toDouble(a['total_repaid']),
              finalBalance: _toDouble(a['final_balance']),
              status: (a['status'] ?? 'Paid Off').toString(),
              reason: (a['reason'] ?? '').toString(),
              dateArchived: WeekDateUtils.toDisplayDate(
                a['date_archived']?.toString(),
              ),
              payments: _asDoubleMap(a['payments_snapshot']),
            );
          })
          .toList(growable: false);

      // Parse periods & adjustments.
      final periods = periodsResult.rows
          .map((p) {
            return ClosedPeriod(
              id: (p['id'] ?? '').toString(),
              periodNo: (p['period_no'] as num?)?.toInt() ?? 0,
              startWeekId: (p['start_week_id'] ?? '').toString(),
              endWeekId: (p['end_week_id'] ?? '').toString(),
              startCol: (p['start_col'] as num?)?.toInt() ?? 0,
              endCol: (p['end_col'] as num?)?.toInt() ?? 0,
              startDate: WeekDateUtils.toDisplayDate(
                p['start_date']?.toString(),
              ),
              endDate: WeekDateUtils.toDisplayDate(p['end_date']?.toString()),
              status: (p['status'] ?? 'closed').toString(),
              totals: p['totals'] is Map
                  ? Map<String, dynamic>.from(p['totals'] as Map)
                  : const {},
              pdfPath: p['pdf_path']?.toString(),
              sheetPath: p['sheet_path']?.toString(),
              jsonPath: p['json_path']?.toString(),
              pdfBytes: (p['pdf_bytes'] as num?)?.toInt(),
              closedAt: p['closed_at']?.toString(),
              closedBy: (p['closed_by'] ?? '').toString(),
              purgedAt: p['purged_at']?.toString(),
            );
          })
          .toList(growable: false);

      final adjustments = adjResult.rows
          .map((a) {
            return LedgerAdjustment(
              id: (a['id'] ?? '').toString(),
              weekId: (a['week_id'] ?? '').toString(),
              customerId: a['customer_id']?.toString(),
              kind: (a['kind'] ?? '').toString(),
              amount: _toDouble(a['amount']),
              reason: (a['reason'] ?? '').toString(),
              refPeriodNo: (a['ref_period_no'] as num?)?.toInt(),
              refWeekId: a['ref_week_id']?.toString(),
              createdBy: (a['created_by'] ?? '').toString(),
              createdAt: a['created_at']?.toString(),
            );
          })
          .toList(growable: false);

      final normalized = LedgerCalculator.attachAdjustmentTotals(
        LedgerCalculator.normalizeCustomers(rawCustomers),
        adjustments,
        weeks,
      );

      final lenderProfile = LenderProfile(
        businessName: (settingsMap?['business_name'] ?? '').toString(),
        lenderName: (settingsMap?['lender_name'] ?? '').toString(),
        phone: (settingsMap?['phone'] ?? '').toString(),
        collectionDay: (settingsMap?['collection_day'] ?? '').toString(),
        notes: (settingsMap?['notes'] ?? '').toString(),
      );

      return LedgerSnapshot(
        weeks: weeks,
        customers: normalized,
        weeklyReconciliation: reconMap,
        archive: archive,
        periods: periods,
        adjustments: adjustments,
        periodsSupported: periodsSupported,
        periodMonths: (settingsMap?['period_months'] as num?)?.toInt() ?? 4,
        periodsKept: (settingsMap?['periods_kept'] as num?)?.toInt() ?? 3,
        lenderProfile: lenderProfile,
        lastSyncedAt: DateTime.now(),
      );
    } on Object catch (error) {
      throw FailureMapper.fromError(error);
    }
  }

  Future<List<Map<String, dynamic>>> _safeSelect(
    Future<dynamic> Function() query,
  ) async {
    try {
      final res = await query().timeout(_timeout);
      return _asMapList(res);
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) return const [];
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> _safeSingle(
    Future<dynamic> Function() query,
  ) async {
    try {
      final res = await query().timeout(_timeout);
      if (res is Map) return Map<String, dynamic>.from(res);
      return null;
    } on Object catch (_) {
      return null;
    }
  }

  Future<_OptionalTableResult> _safeOptionalTable(
    Future<dynamic> Function() query,
  ) async {
    try {
      final res = await query().timeout(_timeout);
      return _OptionalTableResult(supported: true, rows: _asMapList(res));
    } on PostgrestException catch (e) {
      if (_isMissingRelation(e)) {
        return const _OptionalTableResult(supported: false, rows: []);
      }
      return const _OptionalTableResult(supported: false, rows: []);
    } on Object catch (_) {
      return const _OptionalTableResult(supported: false, rows: []);
    }
  }

  static bool _isMissingRelation(PostgrestException e) {
    final code = e.code ?? '';
    return code == '42P01' ||
        code == 'PGRST205' ||
        code == 'PGRST202' ||
        RegExp(
          'does not exist|could not find',
          caseSensitive: false,
        ).hasMatch(e.message);
  }

  static List<Map<String, dynamic>> _asMapList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map(Map<String, dynamic>.from)
        .toList(growable: false);
  }

  static Map<String, double> _asDoubleMap(dynamic raw) {
    if (raw is! Map) return const {};
    final out = <String, double>{};
    raw.forEach((k, v) {
      out[k.toString()] = _toDouble(v);
    });
    return out;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class _OptionalTableResult {
  const _OptionalTableResult({
    required this.supported,
    required this.rows,
  });

  final bool supported;
  final List<Map<String, dynamic>> rows;
}
