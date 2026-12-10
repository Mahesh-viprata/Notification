# FinRoute Collect — Mobile Architecture & Spike Notes

## 1. Overview
FinRoute Collect is an offline-first Android & iOS microfinance weekly collection ledger built with Flutter 3.44 / Dart 3.12, connecting directly to the existing two-tier Supabase backend (Master auth/directory + isolated per-tenant ledger DBs).

- **App identity:** `FinRoute Collect` (`com.finroute.collect`, Dart package `finroute_collect`).
- **Platforms:** Android (minSdk 24) & iOS (desktop/web platform folders removed).
- **State management & DI:** `flutter_bloc` + `bloc_concurrency` + `equatable` + `get_it` (matching sibling project `smart_khata`).
- **Routing:** `go_router` for top-level destinations; bottom sheets and confirmation dialogs remain imperative.
- **Localization:** Official `flutter gen-l10n` ARB files (`lib/core/l10n/app_en.arb`, `app_te.arb`) with offline-bundled `Inter` (tabular numerals) and `NotoSansTelugu` fonts.

## 2. Layer Boundaries
```text
Presentation (Widgets + BLoC/Cubit)
   ↓
Domain (Pure Dart entities, LedgerCalculator, ReconciliationCalculator, PeriodCalculator, PasswordValidator)
   ↓
Data (Drift SQLite mirror + OutboxSyncEngine + MasterSupabaseService + dynamic TenantSupabaseManager)
```

- **Local-first rule:** Ledger screens watch Drift streams; writes commit locally and enqueue into `outbox_queue` in a single atomic transaction.
- **Security rules:**
  - Only public `MASTER_SUPABASE_URL` and `MASTER_SUPABASE_ANON_KEY` are supplied at build time via `--dart-define-from-file=.env` (`.env` is git-ignored).
  - Operator session metadata, tenant JWTs, and the per-install `deviceSessionId` live exclusively in `flutter_secure_storage` (Keystore / Keychain).
  - Android OS cloud backup is explicitly disabled (`android:allowBackup="false"`, `android:fullBackupContent="false"`).
  - Uncaught errors are scrubbed of JWTs, keys, phone numbers, unrelated emails, and Telugu script runs before posting to `report-error`.

## 3. Phase 3 Technical Spike Results

### Spike 1 — Telugu PDF Shaping (R2)
- **Tested:** Bundled `Inter-Regular.ttf` + `NotoSansTelugu-Regular.ttf` embed cleanly into `pdf` 3.13.1 (`test/core/spikes/telugu_pdf_spike_test.dart`), producing valid A4 Landscape PDFs.
- **Finding:** Pure-Dart `pdf` lacks full HarfBuzz/CoreText Indic conjunct shaping for complex Telugu clusters (`వత్తులు / గుణింతాలు`), which matches the live web app's reason for using browser HTML rendering (`html2canvas` + jsPDF).
- **Decision:** In Phase 7, generate permanent Period & Ledger PDFs via `Printing.convertHtml(html: ..., format: PdfPageFormat.a4.landscape)` on Android & iOS (which uses the native OS WebView engine for exact HarfBuzz/CoreText Telugu shaping and 1:1 visual fidelity with the web report), while keeping the pure-Dart `pdf` builder as a headless/unit-testable fallback.

### Spike 2 — SQLite At-Rest Storage (C5 / R6)
- **Finding:** During dependency resolution on Flutter 3.44.9 / Drift 2.35.4, `sqlcipher_flutter_libs` resolved to `0.7.0+eol` (end-of-life upstream; `drift_flutter` migrates toward Dart native `code_assets`).
- **Decision:** Store the Drift SQLite database in app-private storage with OS cloud backup disabled (`allowBackup="false"` on Android; excluded from iCloud backup on iOS) and wipe local auth secrets immediately on session revocation. Do **not** claim SQLCipher DB-file encryption in UI copy until a maintained Dart-3.12-compatible SQLite3MultipleCiphers / native-assets build is verified.

### Spike 3 — Dynamic Tenant JWT Session Handling
- **Finding:** `gotrue 2.27.3` exposes `client.auth.setSession(refreshToken, accessToken: accessToken)` and `recoverSession(jsonStr)` on dynamically constructed `SupabaseClient(tenantDbUrl, tenantAnonKey)` instances.
- **Decision:** Implemented in `TenantSupabaseManager` (`lib/core/network/tenant_supabase_manager.dart`): binds `onAuthStateChange` to persist refreshed tokens into `SecureStorageService`, preserves offline sessions when launching without network, and emits `onUnexpectedSignedOut` on token revocation.
