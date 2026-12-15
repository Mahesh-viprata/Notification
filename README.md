# FinRoute Collect

Offline-first bilingual (**English & తెలుగు**) Flutter mobile application (`com.finroute.collect`, **v1.0.1+2**) built for microfinance weekly route collection operators. Designed for zero-signal village roads using **BLoC/Cubit**, **go_router**, **Drift SQLite**, a coalescing **FIFO Outbox Sync Engine**, and two-tier isolated **Supabase** tenancy.

---

## Core Capabilities

- **Collect (`QuickCollectTab`) — Continuous Village Bill Receipt Roll:**
  - Sleek village receipt rolls separated by 60fps perforated tear-off seams (`◐ - - - - - ◑`) and serrated bottom tear edges (`FinRouteReceiptPerforation`, `FinRouteReceiptSerratedEdge`).
  - Auto-compacting **Paid Receipt Stubs (`~66dp`)** fit 5–8 borrowers on one screen with 1-tap inline edit expansion and unsaved-edit rollback; unpaid stubs offer left-aligned `₹` entry, Sapphire focus highlight, `Last wk` / `Clear` presets, and smart `Save & next` jump.
  - Floating 4-theme **Back to top (`↑`)** orb (`FinRouteScrollToTopButton`), 1-swipe Quick Pay (+ Undo), swipe Call/WhatsApp/Details, **Unpaid WhatsApp Reminder Queue**, and 1-tap end-of-day **Route Summary Share**.
- **Ledger (`LedgerDirectoryTab`):**
  - Live Ruled KPI summary panel (Original capital, Total payable, Collected, Balance due, Net cash) + 6-week collection trend chart.
  - Collapsible village **Cards** (matching Bill Receipt Roll layout), reorder mode, and a 14-column sticky 2D **Full table** (`FullMatrixGrid`) with inline week edits, prior-cycle strikethrough tracking, and aligned cash settlement footer rows.
  - Interactive **Borrower Quick Sheet** with Call, Telugu/English WhatsApp reminders & receipts, **Live Amount-Locked UPI QR** (`UpiQrSheet`), Move village, Renew loan, and Archive.
- **Weekly Cash Settlement (`WeeklyCashTab` & Cash Book):**
  - Rolling per-week cash carry-forward reconciliation (opening balance, collections, new loans, expenses, notes, manual carry override) and year-filtered Cash Book totals.
- **4-Month Periods, Audit & Exports (`ArchiveScreen`, `PeriodsScreen`, `ClosePeriodScreen`, `ChangeHistoryScreen`):**
  - Period Close wizard with 0-pending outbox gate and SHA-256 verification, 600s signed-URL report downloads, closed-period adjustments, 300-row searchable Change History, Telugu-safe A4 Landscape PDF reports, UTF-8 BOM Excel CSV (with formula protection), complete 12-table JSON backups (`finroute-tenant-backup` v1), and an 8-chapter bilingual **Guide**.
- **Themes, Security & Offline Resilience:**
  - 4 persisted visual modes: **Normal Light**, **Normal Dark**, **Liquid Glass Light**, and **Liquid Glass Dark** (GPU-cached titanium ribbon backdrop at locked 60fps on Impeller Vulkan).
  - **Offline-first Drift + FIFO Outbox** (`[5s, 15s, 60s, 120s]` backoff), 60-second **single-device session heartbeat** (`SessionMonitorCubit`), optional **Biometric / PIN App Lock** (`AppLockCubit`), **Vault Privacy Mode** (`₹ ••,•••`), `allowBackup="false"`, and PII-scrubbed crash telemetry.

---

## Project Layout

```text
lib/
  core/        # Theme (4-mode palette), DI (get_it), router, Drift DB, FIFO outbox, security, widgets
  features/    # auth, welcome, ledger, cash, customers, archive, periods, history, exports, guide
android/       # R8/ProGuard keep rules, Android 12+ data extraction rules, release HTTPS manifest, icons
ios/           # Runner Info.plist (Face ID, export compliance, tel/whatsapp/upi schemes), AppIcon set
tool/          # verify_release.dart — cross-platform release gate, version sync & AAB/APK builder
scripts/       # verify_release.ps1 — PowerShell wrapper for Windows environments with scripts enabled
.github/       # workflows/ci.yml — automated push/PR format, analyze, hygiene & test CI pipeline
docs/          # DEPLOYMENT_GUIDE, ARCHITECTURE, PRIVACY_POLICY, ACCOUNT_DELETION, PROJECT_OVERVIEW, CHECKLIST
store_assets/  # Google Play Store graphic kits (Option A & Option B) + PLAY_STORE_LISTING.md
test/          # 103 unit, widget, smoke, regression & E2E integration tests
```

---

## Quick Start

### 1. Environment Setup
Copy `.env.example` to `.env` (git-ignored) and configure your **Master Supabase** client values:

```env
MASTER_SUPABASE_URL=https://YOUR_MASTER_PROJECT.supabase.co
MASTER_SUPABASE_ANON_KEY=sb_publishable_YOUR_KEY
APP_ENV=production
APP_BUILD=1.0.1
```

> Never commit `.env`, `android/key.properties`, `*.jks`, or any Supabase `service_role` secret.

### 2. Local Development & Quality Checks

```powershell
# Install dependencies & regenerate EN/TE localizations
flutter pub get
flutter gen-l10n

# Run on a connected Android/iOS device
flutter run --dart-define-from-file=.env

# Full cross-platform release quality gate (version sync, compliance, secret hygiene, format, analyze, 103 tests)
dart run tool/verify_release.dart
```

### 3. Production Release Builds

```bash
# Signed Play Store App Bundle with obfuscation (requires local android/key.properties)
dart run tool/verify_release.dart --build-aab --require-release-signing

# Universal Release APK (QA / direct install)
dart run tool/verify_release.dart --build-apk

# Smaller per-ABI APKs (~25 MB arm64-v8a for WhatsApp QA sharing)
dart run tool/verify_release.dart --build-apk --split-per-abi
```

See [docs/DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) for the complete keystore, Play Console, Data Safety, staged rollout, iOS TestFlight, monitoring, and rollback runbook.

---

## Documentation & Release Assets

| Document / Folder | Purpose |
| :--- | :--- |
| [CHANGELOG.md](CHANGELOG.md) | Release history (`v1.0.1+2`, `v1.0.0+1`) and EN/TE Play Store "What's New" copy |
| [docs/DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) | End-to-end production release, signing, Play Console, iOS, monitoring & rollback runbook |
| [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) | Ready-to-publish Privacy Policy aligned 1:1 with Play Console Data Safety |
| [docs/ACCOUNT_DELETION.md](docs/ACCOUNT_DELETION.md) | Mandatory Google Play Account & Data Deletion Policy |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Production architecture, 4-mode rendering rules, security hardening & spike decisions |
| [docs/PROJECT_OVERVIEW.md](docs/PROJECT_OVERVIEW.md) | Complete rebuild-grade technical & functional specification covering 100% of `lib/` |
| [docs/INTEGRATION_STATUS.md](docs/INTEGRATION_STATUS.md) | Verified Master & Tenant Supabase endpoint/RPC contract matrix |
| [docs/CHECKLIST.md](docs/CHECKLIST.md) | Phase 1–10 engineering & release readiness checklist |
| [store_assets/play_store/PLAY_STORE_LISTING.md](store_assets/play_store/PLAY_STORE_LISTING.md) | Play Console store listing copy, Data Safety answers & Option A / Option B graphic specs |
| [tool/verify_release.dart](tool/verify_release.dart) | Cross-platform automated release gate, version sync checker & AAB/APK builder with SHA-256 |
| [.github/workflows/ci.yml](.github/workflows/ci.yml) | Automated GitHub Actions CI pipeline for pushes and pull requests |
