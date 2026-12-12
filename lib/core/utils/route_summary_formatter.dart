import 'package:finroute_collect/core/utils/formatters.dart';
import 'package:finroute_collect/core/utils/week_date_utils.dart';
import 'package:finroute_collect/features/ledger/domain/entities/ledger_models.dart';
import 'package:finroute_collect/features/ledger/domain/services/ledger_calculator.dart';
import 'package:share_plus/share_plus.dart';

/// Pure bilingual formatter & OS share helper for the 1-tap End-of-Day Route
/// Collection Summary (designed for WhatsApp & operator daily reporting).
abstract final class RouteSummaryFormatter {
  static String buildSummary({
    required String businessName,
    required LedgerWeek? activeWeek,
    required List<VillageSection> sections,
    required LedgerKpis kpis,
    required bool isTelugu,
  }) {
    var paidCount = 0;
    var totalCount = 0;
    var weekCollected = 0.0;
    for (final sec in sections) {
      weekCollected += sec.weekCollected;
      for (final c in sec.customers) {
        totalCount++;
        if (activeWeek != null && c.paymentForWeek(activeWeek.id) > 0) {
          paidCount++;
        }
      }
    }
    final pendingCount = (totalCount - paidCount).clamp(0, totalCount);
    final weekLabel = activeWeek == null
        ? WeekDateUtils.formatDmy(DateTime.now())
        : (activeWeek.date.isNotEmpty
              ? '${activeWeek.label} (${activeWeek.date})'
              : activeWeek.label);

    final buf = StringBuffer();
    if (isTelugu) {
      buf
        ..writeln('📊 $businessName — వసూలు సారాంశం')
        ..writeln('📅 $weekLabel')
        ..writeln('────────────────────')
        ..writeln(
          '✅ ఈ వారం వసూలు: ${CurrencyFormatter.formatInr(weekCollected)}',
        )
        ..writeln(
          '👥 చెల్లించినవారు: $paidCount / $totalCount ($pendingCount మిగిలాయి)',
        );
      if (sections.length > 1) {
        buf.writeln('\n📍 గ్రామాల వారీగా:');
        for (final sec in sections) {
          var vPaid = 0;
          if (activeWeek != null) {
            for (final c in sec.customers) {
              if (c.paymentForWeek(activeWeek.id) > 0) vPaid++;
            }
          }
          buf.writeln(
            '• ${sec.name}: ${CurrencyFormatter.formatInr(sec.weekCollected)} ($vPaid/${sec.customers.length})',
          );
        }
      }
      buf
        ..writeln('\n💼 మొత్తం ఖాతా స్థితి:')
        ..writeln(
          '• మిగిలిన బాకీ: ${CurrencyFormatter.formatInr(kpis.balanceDue)}',
        )
        ..writeln(
          '• చేతిలో నగదు: ${CurrencyFormatter.formatInr(kpis.netCashInHand)}',
        )
        ..write(
          '• యాక్టివ్ లోన్లు: ${kpis.activeCount} | పూర్తయినవి: ${kpis.paidOffCount}',
        );
    } else {
      buf
        ..writeln('📊 $businessName — Collection Summary')
        ..writeln('📅 $weekLabel')
        ..writeln('────────────────────')
        ..writeln(
          '✅ Collected this week: ${CurrencyFormatter.formatInr(weekCollected)}',
        )
        ..writeln('👥 Paid: $paidCount / $totalCount ($pendingCount pending)');
      if (sections.length > 1) {
        buf.writeln('\n📍 By village:');
        for (final sec in sections) {
          var vPaid = 0;
          if (activeWeek != null) {
            for (final c in sec.customers) {
              if (c.paymentForWeek(activeWeek.id) > 0) vPaid++;
            }
          }
          buf.writeln(
            '• ${sec.name}: ${CurrencyFormatter.formatInr(sec.weekCollected)} ($vPaid/${sec.customers.length} paid)',
          );
        }
      }
      buf
        ..writeln('\n💼 Portfolio totals:')
        ..writeln(
          '• Balance due: ${CurrencyFormatter.formatInr(kpis.balanceDue)}',
        )
        ..writeln(
          '• Net cash in hand: ${CurrencyFormatter.formatInr(kpis.netCashInHand)}',
        )
        ..write(
          '• Active loans: ${kpis.activeCount} | Paid off: ${kpis.paidOffCount}',
        );
    }
    return buf.toString();
  }

  static Future<void> shareSummary({
    required String businessName,
    required LedgerWeek? activeWeek,
    required List<LedgerCustomer> customers,
    required LedgerKpis kpis,
    required String generalLabel,
    required bool isTelugu,
  }) async {
    final sections = LedgerCalculator.groupByVillage(
      customers: customers,
      selectedWeekId: activeWeek?.id,
      generalLabel: generalLabel,
    );
    final text = buildSummary(
      businessName: businessName,
      activeWeek: activeWeek,
      sections: sections,
      kpis: kpis,
      isTelugu: isTelugu,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: isTelugu
            ? '$businessName వసూలు సారాంశం'
            : '$businessName Collection Summary',
      ),
    );
  }
}
