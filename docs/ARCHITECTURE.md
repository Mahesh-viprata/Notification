# FinRoute Collect — Production Architecture (`v1.0.1+2`)

## 1. Overview
**FinRoute Collect** (`com.finroute.collect`, Dart package `finroute_collect`) is an offline-first Android & iOS microfinance weekly route collection ledger built with **Flutter 3.44+ / Dart 3.12+**, connecting directly to a two-tier isolated **Supabase** architecture (Master auth/directory + per-tenant ledger databases).

- **Platforms:** Android (`minSdk 24+`) & iOS (`13.0+`, mobile-only).
- **State management & DI:** `flutter_bloc` + `bloc_concurrency` + `equatable` + `get_it`.
- **Navigation:** `go_router` for top-level destinations (`/welcome`, `/login`, `/app`, `/archive`, `/periods`, `/close-period`, `/history`, `/guide`); dialogs and bottom sheets remain imperative.
- **Localization & Typography:** Official `flutter gen-l10n` ARB files (`lib/core/l10n/app_en.arb`, `app_te.arb`) with offline-bundled `Inter` (tabular numerals) and `NotoSansTelugu` fonts.

---

## 2. Layered Feature-First Architecture

```text
Presentation (Screens, Widgets, 4-Mode Theme Kit, Bill Receipt Roll, BLoC / Cubit)
   │
   ▼
Domain (Pure Dart Entities, LedgerCalculator, ReconciliationCalculator, PeriodCalculator, PasswordValidator)
   │
   ▼
Data (Drift SQLite Mirror + FIFO OutboxSyncEngine + MasterSupabaseService + Dynamic TenantSupabaseManager)
```

### Feature Modules (`lib/features/`)
| Module | Responsibility |
| :--- | :--- |
| `welcome` & `auth` | Bilingual onboarding, two-tier Master → Tenant login, single-device session monitor (`SessionMonitorCubit`, 60s heartbeat), Biometric/PIN App Lock (`AppLockCubit`). |
| `ledger` | `LedgerShellScreen` (bottom navigation + floating `FinRouteScrollToTopButton`), `QuickCollectTab` & `LedgerDirectoryTab` (Continuous Village **Bill Receipt Roll** + 14-column sticky `FullMatrixGrid`), `BorrowerQuickSheet`, `UpiQrSheet`, `ReminderQueueSheet`, `RouteSummaryShare`. |
| `cash` | `WeeklyCashTab` & Cash Book — rolling weekly cash reconciliation with carry-forward calculation and 6-week trend chart. |
| `customers` | Add/edit/move borrower, loan renewal, archive & restore flows. |
| `periods` & `archive` | 4-month period closing (`ClosePeriodScreen` + 0-pending outbox gate + SHA-256 archived reports), signed-URL report downloads, archived loan recovery. |
| `history`, `exports`, `guide` | 300-row searchable Change History, Telugu-safe A4 Landscape PDF (`Printing.convertHtml`), UTF-8 BOM CSV, complete 12-table JSON backup, 8-chapter bilingual Guided Tour. |

---

## 3. Offline-First Data & Sync Engine

- **Local-first rule:** Ledger screens watch local Drift SQLite streams directly; user writes commit locally and enqueue a mutation into `outbox_queue` inside a single atomic transaction.
- **Coalescing FIFO Outbox:** `OutboxSyncEngine` flushes queued operations in strict FIFO order with exponential backoff (`[5s, 15s, 60s, 120s]`) once network connectivity resumes.
- **Additive Schema Rule:** Drift `AppDatabase` (`schemaVersion`) must strictly move forward via additive migrations so field devices never lose unsent `outbox_queue` rows on app update.

---

## 4. 4-Mode Rendering & Impeller 60fps Guardrails

FinRoute Collect supports a persisted `2 × 2` theme matrix: **Brightness** (`Light` / `Dark`) × **UI Style** (`Normal` / `Liquid Glass`) + **Privacy Mode** (`₹ ••,•••`).

- **GPU-Cached Backdrop (`FinRouteGlassBackdrop`):** Liquid Glass titanium ribbons are rasterized once per viewport/theme via `Picture.toImageSync` and drawn directly onto the canvas.
- **Impeller Vulkan 60fps Rules:**
  - Never use `ImageFilter.compose(blur + ColorFilter)` inside `BackdropFilter`.
  - Never place `BackdropFilter` inside scrolling list rows.
  - Perforated Bill Receipt seams (`FinRouteReceiptPerforation`) and serrated tear edges (`FinRouteReceiptSerratedEdge`) draw lightweight paths with true transparent carved notches (zero `ClipPath`, zero `BackdropFilter`), keeping scroll smooth on mid-range Android devices.

---

## 5. Security & Platform Hardening

- **Build-Time Environment:** Only public `MASTER_SUPABASE_URL` and `MASTER_SUPABASE_ANON_KEY` are supplied via `--dart-define-from-file=.env` (`.env` is git-ignored). Never bundle `service_role` keys.
- **Secure Secret Storage:** Tenant JWTs, operator session metadata, and per-install `deviceSessionId` live exclusively in `flutter_secure_storage` (Android Keystore / iOS Keychain).
- **Android Hardening:**
  - Cloud backup & device-to-device transfer explicitly disabled (`allowBackup="false"`, `fullBackupContent="false"`, and Android 12+ `res/xml/data_extraction_rules.xml`).
  - Release manifest (`android/app/src/release/AndroidManifest.xml`) enforces `usesCleartextTraffic="false"` (HTTPS-only).
  - R8 minification + resource shrinking enabled with verified `proguard-rules.pro`.
- **iOS Hardening:** `Info.plist` declares `NSFaceIDUsageDescription`, `ITSAppUsesNonExemptEncryption=false`, and `LSApplicationQueriesSchemes` (`tel`, `https`, `whatsapp`, `upi`).
- **Telemetry Privacy:** `ErrorReporter` automatically scrubs JWTs, API keys, phone numbers, unrelated emails, and Telugu script runs before posting diagnostics to `report-error`.

---

## 6. Key Technical Decisions (Verified Spikes)

1. **Telugu PDF Shaping:** Pure-Dart `pdf` lacks full HarfBuzz/CoreText Indic conjunct shaping for complex Telugu clusters (`వత్తులు / గుణింతాలు`). Permanent Period & Ledger PDFs render via native OS WebView (`Printing.convertHtml` at `PdfPageFormat.a4.landscape`) for 1:1 fidelity with the web app, while retaining a pure-Dart `pdf` fallback for headless tests.
2. **SQLite At-Rest Storage:** `sqlcipher_flutter_libs` is end-of-life upstream on Dart 3.12; local Drift SQLite relies on OS app-private file isolation, hardware-encrypted device storage, disabled cloud backup/device transfer, optional Biometric/PIN App Lock, and immediate secret wipe on sign-out/revocation.
3. **Dynamic Tenant JWT Sessions:** `TenantSupabaseManager` constructs per-tenant `SupabaseClient` instances dynamically using `setSession`/`recoverSession`, persists refreshed tokens via `onAuthStateChange`, preserves offline sessions without network, and emits `onUnexpectedSignedOut` upon revocation.
