# FinRoute Collect

Offline-first bilingual (**English & తెలుగు**) Flutter mobile application (`com.finroute.collect`) for microfinance weekly route collection tracking, built with `flutter_bloc`, `go_router`, Drift SQLite + FIFO Outbox synchronization, and Supabase.

## Features
- **Collect (`QuickCollectTab`):** Week selector, live paid progress, `Unpaid this week` and village filters, one-tap Call, `Last wk` / `Clear` fill presets, and Save & Next auto-focus advancement.
- **Ledger (`LedgerDirectoryTab`):** Ruled KPI summary panel, collapsible village Cards and 2D sticky-header **Full table** with editable payment/week cells, prior-cycle strikethrough tracking, village subtotals, row reordering, Customer Quick Sheet (Call, WhatsApp reminder & receipt, move village, renew, archive), and batch archive/renew.
- **Weekly Cash Settlement (`WeeklyCashTab` & Cash Book):** Per-week rolling cash carry-forward reconciliation with optional cash notes, manual carry override, and year-filtered Cash Book totals.
- **4-Month Periods & Audits (`ArchiveScreen`, `PeriodsScreen`, `ClosePeriodScreen`, `ChangeHistoryScreen`):** Search/status filters on Archive records, month-filtered closed Period downloads (PDF, CSV, JSON via signed URLs), closed-period adjustment tracking, period close wizard with SHA-256 verification, and 300-row searchable Change History.
- **Offline Outbox & Single-Device Session Safety:** Local Drift mirror + FIFO coalescing `OutboxSyncEngine` (`[5s, 15s, 60s, 120s]` backoff) paired with 60s single-device heartbeat checks (`SessionMonitorCubit`) and offline grace handling.
- **Exports & Guide:** Bilingual Telugu-safe A4 Landscape PDF reports, UTF-8 BOM CSV with formula neutralization, 12-table JSON backups (`finroute-tenant-backup` v1), and an 8-chapter interactive **Guide**.

## Environment Configuration
Copy `.env.example` to `.env` (git-ignored) and set the **Master Supabase** client credentials:

```env
MASTER_SUPABASE_URL=https://your-master-project.supabase.co
MASTER_SUPABASE_ANON_KEY=sb_publishable_...
```

> Never commit `.env` or bundle `service_role` secrets into the mobile binary.

## Running, Testing & Building

```powershell
# Codegen localizations + format + static analysis + full test suite
flutter gen-l10n
dart format lib test integration_test
flutter analyze
flutter test

# On-device Android E2E integration test (hermetic, offline/fake backend)
flutter test integration_test/app_test.dart -d <emulator-id>

# Debug & Release APK builds (Android minSdk 24+)
flutter build apk --debug --dart-define-from-file=.env
flutter build apk --release --dart-define-from-file=.env
```

> Note: Configure your own release signing keystore in `android/app/build.gradle.kts` before publishing to Google Play / App Store Connect.

## Project Documentation
- [Architecture Overview](docs/ARCHITECTURE.md)
- [Development Checklist](docs/CHECKLIST.md)
- [Backend Integration Status](docs/INTEGRATION_STATUS.md)
- [Flutter Handoff Specification](docs/flutter-handoff/FLUTTER_MOBILE_APP_SPEC.md)
