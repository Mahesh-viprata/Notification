# FinRoute Collect — Complete Technical & Functional Project Overview

> **Purpose:** Complete, rebuild-grade technical architecture, design system, UI/UX specification, backend/sync contract, and bilingual localization reference for **FinRoute Collect** (`com.finroute.collect`). Every specification, token, formula, state transition, widget API, database column, Supabase contract, and string in this document was audited directly against the repository source code so an engineer or designer can understand or recreate the entire application without missing code, UI, or UX behavior.

| Attribute | Value |
|---|---|
| **Application Name** | FinRoute Collect |
| **Application ID / Package** | `com.finroute.collect` / Dart package `finroute_collect` |
| **Version** | `1.0.0+1` |
| **Target Platforms** | Android (`minSdk 24+`) & iOS (mobile-only) |
| **Framework & Toolchain** | Flutter `>=3.44.0` / Dart `^3.12.2` |
| **Architecture** | Offline-first layered feature-first (`flutter_bloc` + `get_it` + `go_router` + Drift SQLite + FIFO Outbox + two-tier Supabase) |
| **Languages** | Bilingual **English (`en`) & Telugu (`te` / తెలుగు)** with offline-bundled `Inter` & `NotoSansTelugu` fonts |
| **Theme System** | 2 × 2 matrix: Brightness (`Light` / `Dark`) × UI Style (`Normal` 60 fps zero-blur / `Apple iOS 26 Liquid Glass`) + Privacy Mode (`₹ ••,•••`) |
| **Core Domain** | Microfinance weekly route collection ledger, village grouping, borrower WhatsApp/call/UPI workflows, rolling weekly cash reconciliation, 4-month period closing with SHA-256 archived reports, and full audit history |

---

## Table of Contents

- **[1. Platform, Tech Stack & Application Architecture](#1-platform-tech-stack--application-architecture)**
  - [1.1 Product summary](#11-product-summary)
  - [1.2 Languages & toolchain](#12-languages--toolchain)
  - [1.3 Dependencies](#13-dependencies)
  - [1.4 Project structure](#14-project-structure)
  - [1.5 Layered architecture](#15-layered-architecture)
  - [1.6 Startup sequence](#16-startup-sequence)
  - [1.7 Routing](#17-routing)
  - [1.8 Environment & build configuration](#18-environment--build-configuration)
  - [1.9 Core infrastructure](#19-core-infrastructure)
  - [1.10 Android & iOS platform configuration](#110-android--ios-platform-configuration)
  - [1.11 Testing strategy, test inventory & verification commands](#111-testing-strategy-test-inventory--verification-commands)
- **[2. Design System: Themes, Colors, Typography & Tokens](#2-design-system-themes-colors-typography--tokens)**
  - [2.1 Design principles & visual identity](#21-design-principles--visual-identity)
  - [2.2 Theme model (axes, state, persistence)](#22-theme-model-axes-state-persistence)
  - [2.3 Color palette](#23-color-palette)
  - [2.4 Typography](#24-typography)
  - [2.5 Spacing, radii, elevation, borders & sizes](#25-spacing-radii-elevation-borders--sizes)
  - [2.6 `ThemeData` construction (`AppTheme._build`)](#26-themedata-construction-apptheme_build)
  - [2.7 Motion tokens](#27-motion-tokens)
  - [2.8 Privacy mode (`PrivacyCubit`)](#28-privacy-mode-privacycubit)
  - [2.9 Performance & Impeller decisions (Liquid Glass)](#29-performance--impeller-decisions-liquid-glass)
  - [2.10 Token cheat sheet](#210-token-cheat-sheet)
- **[3. Shared UI Component Library](#3-shared-ui-component-library)**
  - [3.1 Cross-cutting conventions](#31-cross-cutting-conventions)
  - [3.2 Liquid Glass primitives (`finroute_glass.dart`)](#32-liquid-glass-primitives-finroute_glassdart)
  - [3.3 Buttons and tap feedback](#33-buttons-and-tap-feedback)
  - [3.4 Cards and grouped surfaces](#34-cards-and-grouped-surfaces)
  - [3.5 Form controls](#35-form-controls)
  - [3.6 Selection controls and header utilities](#36-selection-controls-and-header-utilities)
  - [3.7 Data display](#37-data-display)
  - [3.8 Navigation dock (`aurora_widgets.dart`)](#38-navigation-dock-aurora_widgetsdart)
  - [3.9 Charts (`aurora_widgets.dart`)](#39-charts-aurora_widgetsdart)
  - [3.10 State views (`app_state_views.dart`)](#310-state-views-app_state_viewsdart)
  - [3.11 Motion (`finroute_motion.dart`)](#311-motion-finroute_motiondart)
  - [3.12 Brand, sheets and dialogs](#312-brand-sheets-and-dialogs)
  - [3.13 Debug widget gallery (`widget_gallery_screen.dart`)](#313-debug-widget-gallery-widget_gallery_screendart)
  - [3.14 Component usage map](#314-component-usage-map)
  - [3.15 Implementation notes and gotchas](#315-implementation-notes-and-gotchas)
- **[4. Data Model, Persistence, Backend & Sync](#4-data-model-persistence-backend--sync)**
  - [4.1 Two-tier backend overview](#41-two-tier-backend-overview)
  - [4.2 Master Supabase](#42-master-supabase)
  - [4.3 Tenant connection: `TenantSupabaseManager`](#43-tenant-connection-tenantsupabasemanager)
  - [4.4 Operator session, secure storage, device session id and single-device heartbeat](#44-operator-session-secure-storage-device-session-id-and-single-device-heartbeat)
  - [4.5 Local Drift schema (`lib/core/database/app_database.dart`)](#45-local-drift-schema-libcoredatabaseapp_databasedart)
  - [4.6 Domain entities (`lib/features/ledger/domain/entities/ledger_models.dart`)](#46-domain-entities-libfeaturesledgerdomainentitiesledger_modelsdart)
  - [4.7 `LedgerCalculator` (`lib/features/ledger/domain/services/ledger_calculator.dart`)](#47-ledgercalculator-libfeaturesledgerdomainservicesledger_calculatordart)
  - [4.8 Remote datasource (`TenantLedgerRemoteDataSource`)](#48-remote-datasource-tenantledgerremotedatasource)
  - [4.9 Repository (`LedgerRepository`)](#49-repository-ledgerrepository)
  - [4.10 Outbox sync engine & `SyncCubit`](#410-outbox-sync-engine--synccubit)
  - [4.11 Change log & period-close backend contracts](#411-change-log--period-close-backend-contracts)
  - [4.12 End-to-end sequence diagrams](#412-end-to-end-sequence-diagrams)
- **[5. Features: Launch, Welcome, Login, Session, App Lock & Guided Tour](#5-features-launch-welcome-login-session-app-lock--guided-tour)**
  - [5.1 Auth flow overview & state machine](#51-auth-flow-overview--state-machine)
  - [5.2 Launch / splash screen](#52-launch--splash-screen)
  - [5.3 Welcome / landing screen + WhatsApp inquiry sheet](#53-welcome--landing-screen--whatsapp-inquiry-sheet)
  - [5.4 Login screen](#54-login-screen)
  - [5.5 Change password sheet (voluntary & forced) + password rules](#55-change-password-sheet-voluntary--forced--password-rules)
  - [5.6 Session monitor UX (single-device, revoked, offline grace)](#56-session-monitor-ux-single-device-revoked-offline-grace)
  - [5.7 App lock (biometric / device PIN)](#57-app-lock-biometric--device-pin)
  - [5.8 Guided tour](#58-guided-tour)
  - [5.9 Language toggle behaviour on these screens](#59-language-toggle-behaviour-on-these-screens)
- **[6. Features: Ledger Shell, State Management & Collect Tab](#6-features-ledger-shell-state-management--collect-tab)**
  - [6.1 LedgerCubit & LedgerState](#61-ledgercubit--ledgerstate)
  - [6.2 Ledger Shell Screen (`LedgerShellScreen`)](#62-ledger-shell-screen-ledgershellscreen)
  - [6.3 Sync Status Bar & Unsent Changes Sheet (`sync_status_bar.dart`)](#63-sync-status-bar--unsent-changes-sheet-sync_status_bardart)
  - [6.4 Collect Tab (`QuickCollectTab`)](#64-collect-tab-quickcollecttab)
  - [6.5 Unpaid Reminder Queue Sheet (`unpaid_reminder_queue_sheet.dart`)](#65-unpaid-reminder-queue-sheet-unpaid_reminder_queue_sheetdart)
  - [6.6 Route Management Sheets (`route_management_sheets.dart`)](#66-route-management-sheets-route_management_sheetsdart)
  - [6.7 Week Date Utilities & Route Summary Formatter](#67-week-date-utilities--route-summary-formatter)
- **[7. Features: Ledger Directory, Customers & Weekly Cash](#7-features-ledger-directory-customers--weekly-cash)**
  - [7.1 Ledger tab overview & modes](#71-ledger-tab-overview--modes)
  - [7.2 KPI summary panel (`RuledSummaryPanel`)](#72-kpi-summary-panel-ruledsummarypanel)
  - [7.3 Village cards view (Cards mode)](#73-village-cards-view-cards-mode)
  - [7.4 Full table (`_FullMatrixGrid`)](#74-full-table-_fullmatrixgrid)
  - [7.5 Row reorder and batch archive/renew](#75-row-reorder-and-batch-archiverenew)
  - [7.6 Customer forms (`customer_form_sheets.dart`)](#76-customer-forms-customer_form_sheetsdart)
  - [7.7 Customer quick sheet (`CustomerQuickSheet`)](#77-customer-quick-sheet-customerquicksheet)
  - [7.8 UPI QR sheet (`upi_qr_sheet.dart`)](#78-upi-qr-sheet-upi_qr_sheetdart)
  - [7.9 Borrower actions & message templates (`borrower_actions.dart`)](#79-borrower-actions--message-templates-borrower_actionsdart)
  - [7.10 Formatters (`formatters.dart`)](#710-formatters-formattersdart)
  - [7.11 Weekly cash tab & Cash book (`weekly_cash_tab.dart`)](#711-weekly-cash-tab--cash-book-weekly_cash_tabdart)
- **[8. Features: 4-Month Periods, Archive, Change History & Exports](#8-features-4-month-periods-archive-change-history--exports)**
  - [8.1 The period concept](#81-the-period-concept)
  - [8.2 Periods screen (`PeriodsScreen`)](#82-periods-screen-periodsscreen)
  - [8.3 Close-period wizard (`ClosePeriodScreen`)](#83-close-period-wizard-closeperiodscreen)
  - [8.4 Loan archive screen (`ArchiveScreen`)](#84-loan-archive-screen-archivescreen)
  - [8.5 Change history (audit trail)](#85-change-history-audit-trail)
  - [8.6 Export service (`LedgerExportService`)](#86-export-service-ledgerexportservice)
- **[9. Localization (English & Telugu) & String Catalog](#9-localization-english--telugu--string-catalog)**
  - [9.1 Localization setup (gen-l10n)](#91-localization-setup-gen-l10n)
  - [9.2 `LocaleCubit`, persistence & `context.l10n`](#92-localecubit-persistence--contextl10n)
  - [9.3 Telugu typography considerations](#93-telugu-typography-considerations)
  - [9.4 Complete ARB string catalog (193 keys)](#94-complete-arb-string-catalog-193-keys)
  - [9.5 Inline / hard-coded bilingual strings (not in ARB)](#95-inline--hard-coded-bilingual-strings-not-in-arb)
  - [9.6 Number, date & currency localization](#96-number-date--currency-localization)
  - [9.7 Web-to-mobile translation parity (`docs/flutter-handoff/reference/translations.js`)](#97-web-to-mobile-translation-parity-docsflutter-handoffreferencetranslationsjs)
- **[10. Rebuild Blueprint & Known Implementation Caveats](#10-rebuild-blueprint--known-implementation-caveats)**
  - [10.1 Greenfield Recreation Sequence](#101-greenfield-recreation-sequence)
  - [10.2 Consolidated Known Implementation Caveats & Platform Gaps](#102-consolidated-known-implementation-caveats--platform-gaps)

---

## 1. Platform, Tech Stack & Application Architecture

### 1.1 Product summary

| Item | Value |
|---|---|
| Product name (launcher label, `MaterialApp.title`, iOS `CFBundleDisplayName`) | `FinRoute Collect` |
| Purpose | Offline-first weekly **route collection ledger** for small microfinance lenders. A field operator walks a route of villages every week (typically Sunday), records each borrower's weekly instalment, reconciles weekly cash, renews/archives loans, closes 4-month periods and exports reports. |
| Users | A single **operator** per tenant business (lender/collection agent). Each tenant has its own isolated Supabase project; one active device per account (single-device session). No super-admin features are implemented in the mobile app (they exist only in the web app). |
| Languages | English (`en`) and Telugu (`te`), switchable at runtime, persisted. |
| Platforms | **Android** (minSdk 24) and **iOS** (deployment target 13.0, iPhone + iPad). `linux/`, `macos/`, `web/`, `windows/` platform folders were deleted (still listed in `.metadata` migration block only). |
| Android `applicationId` / `namespace` | `com.finroute.collect` |
| iOS `PRODUCT_BUNDLE_IDENTIFIER` | `com.finroute.collect` (test target `com.finroute.collect.RunnerTests`) |
| Dart package name | `finroute_collect` (`publish_to: 'none'`) |
| pubspec description | `FinRoute Collect — Offline-first microfinance weekly collection ledger (English & Telugu).` |
| Version | `1.0.0+1` (`versionName 1.0.0`, `versionCode 1`; iOS `CFBundleShortVersionString=$(FLUTTER_BUILD_NAME)`, `CFBundleVersion=$(FLUTTER_BUILD_NUMBER)`) |
| Backend | Existing two-tier Supabase: **Master** project (Edge Functions `tenant-login`, `tenant-session`, `report-error`, `track`; legacy RPC `verify_tenant_login`) + one **Tenant** project per business (ledger tables, RPCs, `period-reports` storage bucket). Tenant URL/anon key/JWT are returned dynamically by `tenant-login`; only the Master URL + publishable key are compiled in. |
| Parity target | 1:1 functional parity with the production React web app (`Fin-Route-Sub-Product-Frontend`, live at `https://sub-project.fin-route.site/`). Many classes cite the web file they mirror (e.g. `outboxExecutors.js`, `useLedgerCalculations.js`, `password.js`). |

### 1.2 Languages & toolchain

| Area | Value | Source |
|---|---|---|
| Flutter SDK | **3.44.9** stable, framework revision `6b182d2c7585eba26d4edce0f97630effd256c33`, engine `5a2a6a42cce6…` | `.metadata`, `flutter --version` |
| Dart SDK | **3.12.2** | `flutter --version` |
| pubspec `environment` | `sdk: ^3.12.2`, `flutter: ">=3.44.0"` (lockfile `sdks: dart ">=3.12.2 <4.0.0"`, `flutter ">=3.44.0"`) | `pubspec.yaml`, `pubspec.lock` |
| Language features used | Dart 3 sealed classes (`AppFailure`, `AuthEvent`), `final class`, `abstract final class` (static-only holders), `abstract interface class`, records (`({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})`, `HeartbeatResult`), switch expressions, pattern matching | lib |
| Lints | `include: package:very_good_analysis/analysis_options.yaml`; `strict-casts`, `strict-inference`, `strict-raw-types` all `true`; excludes `**/*.g.dart`, `lib/core/l10n/app_localizations*.dart`, `build/**`; `unawaited_futures: error`; `invalid_annotation_target: ignore`; rules: `public_member_api_docs: false`, `avoid_print: true`, `avoid_dynamic_calls: true`, `prefer_const_constructors: true`, `prefer_final_locals: true`, `lines_longer_than_80_chars: false`, `prefer_initializing_formals: false` | `analysis_options.yaml` |
| Code generation | Drift (`build_runner` + `drift_dev`) → `lib/core/database/app_database.g.dart`; `flutter gen-l10n` (`flutter: generate: true`) → `lib/core/l10n/app_localizations*.dart` | — |
| l10n config | `arb-dir: lib/core/l10n`, `template-arb-file: app_en.arb`, `output-localization-file: app_localizations.dart`, `output-class: AppLocalizations`, `nullable-getter: false` (generated files are written into `lib/core/l10n/`, not synthetic package) | `l10n.yaml` |
| Android Gradle Plugin | `com.android.application` **9.0.1** | `android/settings.gradle.kts` |
| Kotlin Gradle plugin | `org.jetbrains.kotlin.android` **2.3.20** (declared `apply false` in settings; app module applies only `com.android.application` + `dev.flutter.flutter-gradle-plugin`) | `settings.gradle.kts`, `app/build.gradle.kts` |
| Flutter plugin loader | `dev.flutter.flutter-plugin-loader` 1.0.0 | `settings.gradle.kts` |
| Gradle wrapper | **9.1.0** (`gradle-9.1.0-all.zip`) | `gradle-wrapper.properties` |
| Java / JVM target | `sourceCompatibility`/`targetCompatibility = JavaVersion.VERSION_17`; `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }` | `app/build.gradle.kts` |
| compileSdk / targetSdk | `flutter.compileSdkVersion` / `flutter.targetSdkVersion` → **36 / 36** with Flutter 3.44.9 | Flutter `FlutterExtension.kt` |
| minSdk | `maxOf(flutter.minSdkVersion, 24)` → **24** | `app/build.gradle.kts` |
| NDK | `flutter.ndkVersion` → **28.2.13676358** | Flutter `FlutterExtension.kt` |
| gradle.properties | `org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError`, `android.useAndroidX=true`, `android.newDsl=false`, `android.builtInKotlin=false`, `kotlin.incremental=false`, `kotlin.incremental.useClasspathSnapshot=false` (the last two because project on `D:` and pub cache on `C:` break Kotlin incremental caches on Windows) | `android/gradle.properties` |
| Build output dir | Root `build.gradle.kts` relocates all Gradle build dirs to `../../build` (standard Flutter template), repos `google()` + `mavenCentral()` | `android/build.gradle.kts` |
| Kotlin source | `MainActivity.kt`: `package com.finroute.collect; class MainActivity : FlutterFragmentActivity()` (**FragmentActivity is required by `local_auth`** BiometricPrompt) | `android/app/src/main/kotlin/com/finroute/collect/MainActivity.kt` |
| Swift source | `AppDelegate.swift`: `@main @objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate` – `didFinishLaunching` just calls `super`; `didInitializeImplicitFlutterEngine(_:)` calls `GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)`. `SceneDelegate.swift`: `class SceneDelegate: FlutterSceneDelegate {}` (UIScene lifecycle). `SWIFT_VERSION = 5.0`. | `ios/Runner/*.swift`, `project.pbxproj` |
| iOS dependency manager | **No Podfile** – Flutter's Swift Package Manager integration (`ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage`, `swift-tools-version: 5.9`, `.iOS("13.0")`) | `ios/` |
| iOS signing | `CODE_SIGN_STYLE = Automatic`, `CODE_SIGN_IDENTITY[sdk=iphoneos*] = "iPhone Developer"`, no `DEVELOPMENT_TEAM` committed; `TARGETED_DEVICE_FAMILY = "1,2"` | `project.pbxproj` |

### 1.3 Dependencies

#### 1.3.1 Runtime dependencies (`dependencies:`)

| Package | Constraint | Resolved | Used for in this app (where) |
|---|---|---|---|
| `flutter` (sdk) | sdk | — | Framework. |
| `flutter_localizations` (sdk) | sdk | — | `GlobalMaterialLocalizations/GlobalWidgetsLocalizations/GlobalCupertinoLocalizations` delegates in `app.dart`; required by generated `AppLocalizations`. |
| `bloc_concurrency` | ^0.3.1 | 0.3.1 | `droppable()` transformer for `AuthStarted`, `AuthLoginRequested`, `AuthSessionRevoked`, `AuthLogoutRequested` in `AuthBloc` (prevents double submit). |
| `connectivity_plus` | ^7.3.2 | 7.3.2 | `ReachabilityService` – interface up/down stream & checks used by `OutboxSyncEngine`. |
| `crypto` | ^3.0.7 | 3.0.8 | SHA-256 digests of period archive artefacts in `PeriodCloseService`. |
| `cupertino_icons` | ^1.0.8 | 1.0.9 | Template leftover – **not referenced** in code (icons are Lucide). |
| `device_info_plus` | ^13.3.0 | 13.3.0 | `DeviceInfoService` – builds the device label sent to `tenant-login` and `report-error`. |
| `drift` | ^2.35.4 | 2.35.4 | Local SQLite mirror (`AppDatabase`, 10 tables) + `LedgerLocalDao`; `drift/native.dart` `NativeDatabase.memory()` in tests. |
| `drift_flutter` | ^0.3.1 | 0.3.1 | `driftDatabase(name: 'finroute_collect_v1')` – opens the on-device DB file in `AppDatabase._openDefaultConnection()`. |
| `equatable` | ^3.0.0 | 3.0.0 | Value equality for failures, BLoC states/events, entities (`AppFailure`, `AuthState`, `AppLockState`, `OutboxItem`, `SyncStatusSnapshot`, `LedgerSnapshot`, `OperatorSession`, `ChangeLogItem`, …). |
| `fl_chart` | ^1.3.2 | 1.3.2 | Charts in `core/widgets/aurora_widgets.dart` (`WeeklyCollectionTrendCard`, `CashFlowOverviewChart`). |
| `flutter_bloc` | ^9.1.2 | 9.1.2 (bloc 9.2.2) | All state management (`Bloc`/`Cubit`, `BlocProvider`, `MultiBlocListener`, `BlocBuilder`, `context.watch/read/select`). |
| `flutter_secure_storage` | ^11.2.0 | 11.2.0 | `SecureStorageService` – operator session JSON, tenant auth session JSON, device session UUID (Android Keystore / iOS Keychain). |
| `flutter_slidable` | ^4.0.3 | 4.0.3 | Swipe actions on borrower rows in `ledger_directory_tab.dart` and `quick_collect_tab.dart`. |
| `get_it` | ^9.3.0 | 9.3.0 | Service locator `sl` in `core/di/injection.dart`. |
| `go_router` | ^18.2.0 | 18.2.0 | `AppRouter` (auth-guarded routes), `CustomTransitionPage` transitions, `context.go/push` in Login/Welcome/Shell/Periods screens. |
| `http` | ^1.6.0 | 1.6.0 | Raw POSTs to Master `report-error` (`ErrorReporter`) and `track` (`VisitTracker`). |
| `intl` | ^0.20.2 | 0.20.2 | `NumberFormat`/`DateFormat` in `formatters.dart`, `change_history_screen.dart`, `sync_status_bar.dart`; generated l10n. |
| `local_auth` | ^3.0.3 | 3.0.3 (android 2.3.2, darwin 2.1.0) | `DeviceLocalAuthAdapter` in `app_lock_cubit.dart` – biometric / device PIN App Lock. |
| `lucide_icons_flutter` | ^4.0.5 | 4.0.5 | The entire icon set (`LucideIcons.*`); `main()` calls `LucideIcons.forceCompileTimeTreeShaking()`. |
| `package_info_plus` | ^10.2.2 | 10.2.2 | `DeviceInfoService.appVersion` = `'<version>+<buildNumber>'`. |
| `path_provider` | ^2.1.6 | 2.1.6 | `getTemporaryDirectory()` for export files in `LedgerExportService` before sharing. |
| `pdf` | ^3.13.1 | 3.13.1 | Pure-Dart PDF fallback builder (`buildPureDartPdfBytes`) embedding Inter + NotoSansTelugu; Telugu spike test. |
| `printing` | ^5.15.1 | 5.15.1 | `Printing.convertHtml(...)` (native WebView HTML→PDF for correct Telugu shaping) in `LedgerExportService`; preview/share in `close_period_screen.dart`. |
| `qr_flutter` | ^4.1.0 | 4.1.0 | UPI payment QR in `upi_qr_sheet.dart`. |
| `share_plus` | ^13.3.1 | 13.3.1 | OS share sheet for PDF/CSV/JSON exports and the end-of-day route summary (`route_summary_formatter.dart`). |
| `shared_preferences` | ^2.5.6 | 2.5.6 | `AppPreferences` (non-sensitive UI prefs). |
| `shimmer` | ^3.0.0 | 3.0.0 | Skeleton loaders in `app_state_views.dart` (`AppSkeletonBox`, `LedgerSkeletonView`). |
| `supabase_flutter` | ^2.18.3 | 2.18.3 (supabase 2.16.5, gotrue 2.27.3, postgrest 2.9.1, functions_client 2.7.1, storage_client 2.8.1, realtime_client 2.13.2) | Plain `SupabaseClient` instances only (**`Supabase.initialize` is never called**): Master client in `MasterSupabaseService`; dynamic tenant client in `TenantSupabaseManager`; PostgREST/RPC/Storage in executors, datasource, change log, period close, exports; exception types in `FailureMapper` / `OutboxSyncEngine.classifyError`. |
| `two_dimensional_scrollables` | ^0.5.7 | 0.5.7 | Sticky-header 2-D "Full table" (`TableView`) in `ledger_directory_tab.dart`. |
| `url_launcher` | ^6.3.3 | 6.3.3 | `tel:`, WhatsApp (`https://wa.me/…`/`whatsapp:`), `upi://pay`, https links, signed report URLs (borrower actions, login help, quick sheet, periods, inquiry sheet, shell). |
| `uuid` | ^4.6.0 | 4.6.0 | `Uuid().v4()` for the per-install device session id and outbox item ids. |

Notable transitive resolutions: `sqlite3 3.5.2`, `sqlite3_flutter_libs 0.6.0+eol`, `sqlcipher_flutter_libs 0.7.0+eol` (end-of-life; **no SQLCipher encryption is used**), `provider 6.1.5+1`, `web_socket_channel 3.0.3`.

#### 1.3.2 Dev dependencies (`dev_dependencies:`)

| Package | Constraint | Resolved | Used for |
|---|---|---|---|
| `build_runner` | ^2.15.1 | 2.15.1 | Runs Drift codegen (`dart run build_runner build --delete-conflicting-outputs`). |
| `drift_dev` | ^2.35.3 | 2.35.3 | Drift generator for `app_database.g.dart`. |
| `flutter_test` (sdk) | sdk | — | Unit/widget tests. |
| `integration_test` (sdk) | sdk | — | On-device E2E `integration_test/app_test.dart`. |
| `mocktail` | ^1.0.5 | 1.0.5 | Mocks of `SupabaseClient`, `TenantSupabaseManager`, `AuthRepository`, functions/rpc clients in tests. |
| `very_good_analysis` | ^10.3.0 | 10.3.0 | Lint ruleset. |

> [!NOTE]
> `docs/flutter-handoff/reference/pubspec_dependencies.yaml` (riverpod, google_fonts, csv, tutorial_coach_mark, …) is only the original *recommendation*; the app does **not** use those packages.

#### 1.3.3 `flutter:` section of `pubspec.yaml`

```yaml
flutter:
  uses-material-design: true
  generate: true
  assets:
    - assets/finroute_logo.png
    - assets/finroute_emblem.png
    - assets/fonts/NotoSansTelugu-Regular.ttf   # loaded via rootBundle for PDF
    - assets/fonts/NotoSansTelugu-Bold.ttf
    - assets/fonts/Inter-Regular.ttf
    - assets/fonts/Inter-Bold.ttf
  fonts:
    - family: Inter            # 400 Regular, 500 Medium, 600 SemiBold, 700 Bold
    - family: NotoSansTelugu   # 400 Regular, 500 Medium, 600 SemiBold, 700 Bold
```

Each family maps `assets/fonts/<Family>-<Weight>.ttf` to weights 400/500/600/700. `AppTypography.primaryFamily(locale)` = `NotoSansTelugu` for `te`, else `Inter`; fallback list is the other family. Asset usages: `assets/finroute_logo.png` (`FinRouteLogo`, PDF header via `rootBundle`), `assets/finroute_emblem.png` (gold medallion in `LaunchScreen`), `Inter-Regular/Bold` + `NotoSansTelugu-Regular` (pure-Dart PDF fonts).

### 1.4 Project structure

#### 1.4.1 Repository root

| Path | Purpose |
|---|---|
| `pubspec.yaml` / `pubspec.lock` | Package manifest / lock. |
| `analysis_options.yaml` | Lints (see 1.2). |
| `l10n.yaml` | gen-l10n config. |
| `.env.example` | Template for build-time defines (copy to git-ignored `.env`). |
| `.gitignore` | Standard Flutter + `.env`, `.env.local`, `.env.*.local`, `*.jks`, `*.keystore`, `key.properties`, `/android/key.properties`, `graft/`, `.ignore`, `/coverage/`, `app.*.symbols`, `app.*.map.json`. |
| `.metadata` | Flutter tool metadata (revision `6b182d2c…`, `unmanaged_files: lib/main.dart, ios/Runner.xcodeproj/project.pbxproj`). |
| `README.md` | Feature summary, env setup, run/test/build commands. |
| `.trail/learnings/` | Institutional notes (currently one: Liquid Glass Impeller GPU guardrails – never compose blur+ColorFilter in `BackdropFilter`; live `BackdropFilter` only for `FloatingGlassDock` (sigma 6) and modal sheets/dialogs; bake glass backdrop ribbons once via `Picture.toImageSync`; keep Normal Light/Dark untouched). |
| `android/`, `ios/` | Platform runners (see 1.10). |
| `assets/` | Images + fonts (below). |
| `docs/` | Architecture/spec docs (below). |
| `lib/`, `test/`, `integration_test/` | Source and tests. |

#### 1.4.2 `assets/`

| File | Size | Notes |
|---|---|---|
| `finroute_logo.png` | 72 KB | Primary wordmark logo (AppBar, auth screens, PDF). |
| `finroute_emblem.png` | 241 KB | Gold crest emblem used inside the splash medallion. |
| `fonts/Inter-Regular.ttf`, `Inter-Medium.ttf`, `Inter-SemiBold.ttf`, `Inter-Bold.ttf` | ~325 KB each | English UI font (tabular numerals). |
| `fonts/NotoSansTelugu-Regular.ttf`, `-Medium`, `-SemiBold`, `-Bold` | ~235–248 KB each | Telugu UI font. |
| `fonts/NotoSansTelugu-OFL.txt` | 4 KB | SIL Open Font License text. |

#### 1.4.3 `docs/`

| File | Content |
|---|---|
| `docs/ARCHITECTURE.md` | App identity, layer boundaries, security rules, Phase-3 spike results (Telugu PDF shaping → `Printing.convertHtml`; no SQLCipher; tenant JWT handling via `setSession`). |
| `docs/CHECKLIST.md` | Phase 1–9 delivery checklist (all ticked). |
| `docs/INTEGRATION_STATUS.md` | Table of every backend contract (Edge Functions, 10 mirrored tables, 14 outbox actions + `lenderProfile`, 3 RPCs, `change_log`, `period-reports`, `audit_logs`, backup) and implementing class. |
| `docs/flutter-handoff/README.md` | Contents of the handoff package. |
| `docs/flutter-handoff/FLUTTER_MOBILE_APP_SPEC.md` | Original web-parity spec (design tokens, screens, auth/session, outbox, exports, milestones M1–M5; super-admin portion **not** implemented). |
| `docs/flutter-handoff/.env.example` | Env template copy. |
| `docs/flutter-handoff/assets/` | `finroute_logo.png`; `icons/` (`icon-192.png`, `icon-512.png`, `icon-maskable-512.png`, `apple-touch-icon-180.png`); `landing/` (`app-mobile-screen.png`, `ledger-phone.png`) – reference only, not bundled. |
| `docs/flutter-handoff/reference/` | `translations.js`, `landingContent.js`, `tourSteps.js` (web copy sources for ARB + tour), `pubspec_dependencies.yaml`. |

#### 1.4.4 `lib/` tree (one line per file)

```text
lib/
├── main.dart                         # Entry: LucideIcons.forceCompileTimeTreeShaking(); await bootstrap()
├── bootstrap.dart                    # Binding init, DI, FlutterError/PlatformDispatcher crash hooks, runApp(FinRouteApp)
├── app.dart                          # FinRouteApp root: resolves BLoCs, lifecycle observer, MultiBlocProvider/Listener, MaterialApp.router
├── core/
│   ├── config/app_env.dart           # AppEnv: String.fromEnvironment keys (MASTER_SUPABASE_URL/ANON_KEY, APP_ENV, APP_BUILD)
│   ├── database/
│   │   ├── app_database.dart         # Drift schema: 10 tables (LocalVillages … OutboxQueue), schemaVersion 1, driftDatabase('finroute_collect_v1')
│   │   ├── app_database.g.dart       # Generated Drift code (do not edit)
│   │   └── ledger_local_dao.dart     # Tenant-scoped snapshot load/save, payment upsert+enqueue (atomic), outbox CRUD, crash recovery
│   ├── di/injection.dart             # get_it `sl` + configureDependencies({...overrides})
│   ├── error/app_failure.dart        # Sealed AppFailure hierarchy + FailureMapper.fromError
│   ├── l10n/
│   │   ├── app_en.arb / app_te.arb   # Source strings (EN template, TE)
│   │   ├── app_localizations*.dart   # Generated by flutter gen-l10n
│   │   ├── l10n_extensions.dart      # context.l10n, context.isTelugu
│   │   └── locale_cubit.dart         # LocaleCubit (en/te), persisted
│   ├── network/
│   │   ├── master_supabase_service.dart   # Master SupabaseClient; invokeFunction()/rpc() with 20 s timeout + FailureMapper
│   │   ├── reachability_service.dart      # connectivity_plus interface stream + DNS reachability probe
│   │   └── tenant_supabase_manager.dart   # Dynamic per-tenant SupabaseClient, setSession, token persistence, unexpected sign-out stream
│   ├── router/
│   │   ├── app_router.dart           # GoRouter with auth redirect + refresh stream + transitions
│   │   └── app_routes.dart           # Route path constants
│   ├── security/
│   │   ├── app_lock_cubit.dart       # LocalAuthAdapter, DeviceLocalAuthAdapter, AppLockState, AppLockCubit (5 s grace)
│   │   └── app_lock_gate.dart        # Full-screen lock overlay above the router
│   ├── storage/
│   │   ├── app_preferences.dart      # SharedPreferences wrapper (UI prefs only)
│   │   └── secure_storage_service.dart # flutter_secure_storage wrapper (session secrets, device id)
│   ├── sync/
│   │   ├── outbox_executors.dart     # 14 outbox actions + lenderProfile → tenant PostgREST/RPC
│   │   ├── outbox_models.dart        # OutboxItemState, OutboxItem, SyncStatusSnapshot
│   │   ├── outbox_sync_engine.dart   # Single-flight FIFO drain, error classification, backoff 5/15/60/120 s
│   │   └── sync_cubit.dart           # Exposes SyncStatusSnapshot; retryNow/discardEntry/flushNow
│   ├── telemetry/
│   │   ├── device_info_service.dart  # Device label + app version
│   │   ├── error_reporter.dart       # PII scrubber + rate-limited POST /functions/v1/report-error
│   │   └── visit_tracker.dart        # Anonymous POST /functions/v1/track events
│   ├── theme/
│   │   ├── app_colors.dart           # AppColors tokens + AppPalette ThemeExtension (Light/Dark × Normal/Glass) + context.palette
│   │   ├── app_radii.dart            # Corner radius scale
│   │   ├── app_spacing.dart          # 4-pt spacing scale + min touch target
│   │   ├── app_theme.dart            # AppTheme.light/dark(locale, glass:) Material 3 ThemeData
│   │   ├── app_typography.dart       # Inter / NotoSansTelugu text theme per locale
│   │   ├── privacy_cubit.dart        # PrivacyCubit (mask ₹ totals) + VaultPrivacyToggleButton
│   │   └── theme_cubit.dart          # ThemeCubit → AppAppearance(themeMode, UiSurfaceStyle normal/glass)
│   ├── utils/
│   │   ├── borrower_actions.dart     # Call, WhatsApp receipt/reminder, copy helpers
│   │   ├── csv_escaper.dart          # CSV escaping, formula-injection guard, UTF-8 BOM
│   │   ├── formatters.dart           # CurrencyFormatter (en-IN ₹), PhoneFormatter
│   │   ├── password_validator.dart   # PasswordValidator + PasswordStrength (web password.js parity)
│   │   ├── route_summary_formatter.dart # Bilingual end-of-day route summary text + share
│   │   └── week_date_utils.dart      # DD/MM/YYYY ⇄ YYYY-MM-DD, Week-1 +7-day recalculation, next Sunday
│   └── widgets/
│       ├── widgets.dart              # Barrel export of the design-system widgets below
│       ├── app_bottom_sheet.dart     # showAppBottomSheet (Normal/Glass, drag handle, title bar, keyboard aware)
│       ├── app_confirm_dialog.dart   # showAppConfirmDialog (standard/destructive)
│       ├── app_state_views.dart      # AppEmptyState, AppErrorState, AppSkeletonBox, LedgerSkeletonView (shimmer)
│       ├── aurora_widgets.dart       # AuroraProgressRing, ThemeModeButton, FloatingGlassDock, charts (fl_chart)
│       ├── finroute_button.dart      # FinRouteButton (+ FinRouteButtonVariant), gradient CTA, press scale, haptics
│       ├── finroute_card.dart        # FinRouteCard (Normal/Glass)
│       ├── finroute_checkbox.dart    # FinRouteCheckboxRow
│       ├── finroute_glass.dart       # Liquid Glass backdrop/surface/pill/app-bar background painters
│       ├── finroute_logo.dart        # FinRouteLogo (stadium platinum pill in dark mode)
│       ├── finroute_motion.dart      # FinRouteEntrance, FinRouteAnimatedReveal, FinRoutePageTransitions
│       ├── finroute_picker.dart      # FinRoutePickerField, showFinRoutePickerSheet, showFinRouteActionSheet
│       ├── finroute_surface_kit.dart # VaultCard, GroupedCard, SectionHeader, PressScale, SegmentedControl, AnimatedRupeeText, AnimatedProgressBar, Avatar, IconBadge
│       ├── finroute_text_field.dart  # FinRouteTextField, FinRouteAmountField (46 dp)
│       ├── language_toggle.dart      # LanguageToggle (EN | తె)
│       ├── ruled_summary_panel.dart  # RuledSummaryPanel (KPI vault + 2×2 ruled matrix)
│       ├── status_pill.dart          # StatusPill/LoanStatusTone, SyncStatusPill/SyncVisualState
│       └── widget_gallery_screen.dart # Debug-only design-system gallery (/debug/gallery)
└── features/
    ├── archive/presentation/screens/archive_screen.dart        # Loan Archive list: search, status filters, restore, permanent delete
    ├── auth/
    │   ├── data/repositories/supabase_auth_repository.dart     # tenant-login (+ legacy verify_tenant_login), tenant-session, USER_LOGIN audit
    │   ├── domain/entities/operator_session.dart               # OperatorSession (secure-storage JSON)
    │   ├── domain/repositories/auth_repository.dart            # AuthRepository interface + HeartbeatResult record
    │   ├── presentation/bloc/auth_bloc.dart|auth_event.dart|auth_state.dart  # AuthBloc / events / AuthStatus+AuthState
    │   ├── presentation/screens/launch_screen.dart             # Obsidian & Gold LaunchScreen + FinRouteSplashOverlay
    │   ├── presentation/screens/login_screen.dart              # Operator sign-in (Remember me, terms, forgot password)
    │   └── presentation/widgets/change_password_sheet.dart     # Voluntary / forced password change
    ├── cash/presentation/widgets/weekly_cash_tab.dart          # Weekly Cash Settlement + Cash Book
    ├── customers/presentation/widgets/
    │   ├── customer_form_sheets.dart   # AddEditCustomerSheet, RenewLoanSheet, DeleteCustomerSheet
    │   ├── customer_quick_sheet.dart   # Borrower detail sheet (metrics, call/WhatsApp, timeline, move village)
    │   └── upi_qr_sheet.dart           # UpiPaymentUri builder/validator + UpiQrSheet
    ├── exports/services/ledger_export_service.dart  # CSV (BOM), HTML→PDF / pure-Dart PDF, 12-table JSON backup, share
    ├── history/
    │   ├── data/change_log_service.dart                 # change_log (latest 300) fetch + diff formatting
    │   └── presentation/screens/change_history_screen.dart # Searchable audit trail
    ├── ledger/
    │   ├── data/datasources/tenant_ledger_remote_datasource.dart # Parallel fetch of all live tenant tables
    │   ├── data/repositories/ledger_repository.dart     # Local-first repo: local snapshot, syncFromCloud, optimistic commits
    │   ├── domain/entities/ledger_models.dart           # LedgerWeek, LedgerCustomer, WeeklyReconEntry, ArchivedLoan, ClosedPeriod, LedgerAdjustment, LenderProfile, LedgerKpis, LedgerSnapshot, …
    │   ├── domain/services/ledger_calculator.dart       # Pure KPI / balance / cash / period-due / village grouping math (+ CustomerStatusFilter)
    │   ├── presentation/bloc/ledger_cubit.dart          # LedgerCubit: tenant init, cloud refresh, filters, all optimistic mutations
    │   ├── presentation/bloc/ledger_state.dart          # LedgerState (+ LedgerViewMode) with derived getters
    │   ├── presentation/screens/ledger_shell_screen.dart # 4-tab shell (Collect, Ledger, Cash, More), AppBar, sync pill, period banner
    │   └── presentation/widgets/
    │       ├── ledger_directory_tab.dart        # Ledger tab: KPI panel, village cards, reorder, 2-D Full table
    │       ├── quick_collect_tab.dart           # Collect tab: week selector, filters, presets, Save & Next
    │       ├── route_management_sheets.dart     # Add/Rename village, Add week, Edit Week-1 date, Batch archive/renew, Lender profile
    │       ├── sync_status_bar.dart             # SyncStatusBar + UnsentChangesSheet
    │       └── unpaid_reminder_queue_sheet.dart # Step-through WhatsApp reminders for unpaid borrowers
    ├── periods/
    │   ├── data/period_close_service.dart               # Period report, signed URLs, artefact upload, finroute_close_period RPC
    │   └── presentation/screens/close_period_screen.dart|periods_screen.dart # Close wizard / 3-tab periods screen
    ├── session/presentation/bloc/session_monitor_cubit.dart # 60 s heartbeat, 30 s local expiry check, tenant sign-out watcher
    ├── tour/domain/tour_data.dart | presentation/screens/guided_tour_sheet.dart # 8-chapter bilingual guide catalog + sheet
    └── welcome/presentation/screens/welcome_screen.dart | widgets/whatsapp_inquiry_sheet.dart # Onboarding + WhatsApp lead form
```

The `test/` and `integration_test/` trees are inventoried in 1.11.

### 1.5 Layered architecture

#### 1.5.1 Conventions

- **Feature-first folders**: `lib/features/<feature>/{data,domain,presentation}/…`; a feature only creates the sub-layers it needs (e.g. `cash/` and `customers/` are presentation-only widgets; `exports/` is a single `services/` file; `history/` and `periods/` keep their service in `data/`).
- **`lib/core/`** holds cross-feature infrastructure: config, DI, Drift DB + DAO, network clients, routing, security, storage, sync engine, telemetry, theme tokens, pure utils, design-system widgets.
- **Presentation** = widgets + `Bloc`/`Cubit` (`flutter_bloc`). Only `AuthBloc` is event-driven; everything else is a `Cubit`. States extend `Equatable` and expose `copyWith` with `clearX` flags for nullable fields.
- **Domain** = pure Dart: entities (`ledger_models.dart`, `operator_session.dart`), `LedgerCalculator`, `GuidedTourCatalog`, `AuthRepository` interface; plus pure utils in `core/utils` (`PasswordValidator`, `WeekDateUtils`, `CurrencyFormatter`, `CsvEscaper`, `RouteSummaryFormatter`).
- **Data** = Drift (`AppDatabase`, `LedgerLocalDao`), outbox (`OutboxSyncEngine`, `OutboxExecutors`), Supabase gateways (`MasterSupabaseService`, `TenantSupabaseManager`, `TenantLedgerRemoteDataSource`, `SupabaseAuthRepository`, `ChangeLogService`, `PeriodCloseService`, `LedgerExportService`), and `LedgerRepository` as the façade the UI uses for ledger data.
- Errors crossing the data boundary are converted to `AppFailure` (`FailureMapper.fromError`); UI shows `failure.message` or localized text.
- **Navigation**: `go_router` for full screens only; bottom sheets (`showAppBottomSheet`) and dialogs (`showAppConfirmDialog`) are imperative.
- **Dependency injection**: services are `get_it` singletons; BLoCs are `get_it` factories resolved **once** in `FinRouteApp.initState` and provided with `BlocProvider.value` (so they behave as app-lifetime singletons and are closed in `FinRouteApp.dispose`).
- **Bilingual copy** in non-widget code (cubits, gate, monitor) is chosen inline with an `isTelugu ? te : en` helper (`_tr(en, te)`), reading `AppPreferences.languageCode`; widgets use `context.l10n` / `context.isTelugu`.

#### 1.5.2 Component diagram

```mermaid
flowchart TD
  subgraph Presentation
    UI["Screens and sheets (Welcome, Login, LedgerShell tabs, Periods, History, Archive)"]
    AB["AuthBloc"]
    LC["LedgerCubit"]
    SC["SyncCubit"]
    SM["SessionMonitorCubit"]
    UX["LocaleCubit / ThemeCubit / PrivacyCubit / AppLockCubit"]
  end
  subgraph Domain
    CALC["LedgerCalculator (pure)"]
    ENT["Entities: LedgerSnapshot, OperatorSession, ..."]
    AREPO["AuthRepository (interface)"]
  end
  subgraph Data
    LREPO["LedgerRepository"]
    DAO["LedgerLocalDao"]
    DB[("Drift SQLite finroute_collect_v1")]
    ENG["OutboxSyncEngine"]
    EXE["OutboxExecutors"]
    RDS["TenantLedgerRemoteDataSource"]
    SAR["SupabaseAuthRepository"]
    SVC["ChangeLogService / PeriodCloseService / LedgerExportService"]
    MSS["MasterSupabaseService"]
    TSM["TenantSupabaseManager"]
    SEC["SecureStorageService"]
    PREF["AppPreferences"]
    REACH["ReachabilityService"]
  end
  MASTER[("Master Supabase: Edge Functions")]
  TENANT[("Tenant Supabase: tables, RPCs, storage")]

  UI --> AB
  UI --> LC
  UI --> SC
  UI --> UX
  UI --> SVC
  LC --> LREPO
  LC --> CALC
  AB --> AREPO
  SM --> AREPO
  AREPO -.implemented by.-> SAR
  SC --> ENG
  LREPO --> DAO
  LREPO --> RDS
  LREPO --> ENG
  DAO --> DB
  ENG --> DAO
  ENG --> EXE
  ENG --> REACH
  EXE --> TSM
  RDS --> TSM
  SVC --> TSM
  SAR --> MSS
  SAR --> TSM
  SAR --> SEC
  TSM --> SEC
  UX --> PREF
  MSS --> MASTER
  TSM --> TENANT
```

#### 1.5.3 Write path (example: recording a payment)

1. **UI** (`QuickCollectTab` / Full table cell) calls `LedgerCubit.updatePayment(customerRowId:, weekId:, amount:)`.
2. **Cubit (optimistic)**: copies the customer's `payments` map with `[weekId] = amount`, replaces the customer in `state.snapshot.customers`, and `emit`s immediately – the UI (KPIs, progress, row tint) updates synchronously from in-memory state.
3. **Repository**: `LedgerRepository.savePaymentOptimistic(...)` builds an `OutboxItem` via `OutboxSyncEngine.buildItem` – `id = uuid.v4()`, `tenantEmail` lower-cased, `actionType: 'payment'`, `coalesceKey: 'payment:<customerId>:<weekId>'`, `label: 'Payment ₹<rounded> (<weekLabel>) for "<name>"'`, `payloadJson = jsonEncode({customerId, weekId, amount})`, `createdAtMs = now`.
4. **Drift transaction**: `LedgerLocalDao.upsertPaymentAndEnqueue(...)` upserts the `LocalPayments` row **and** enqueues the outbox row in the same Drift transaction (`_enqueueOutboxInTxn` coalesces with an existing *pending* item having the same `coalesceKey`).
5. **Engine notify**: `OutboxSyncEngine.notifyEnqueued()` reloads the tenant's outbox, emits a new `SyncStatusSnapshot` (→ `SyncCubit` → AppBar pill / `SyncStatusBar`), and schedules a drain after a **500 ms debounce**.
6. **Drain** (`_drain`, single-flight via `_draining`): aborts if no tenant, no tenant `SupabaseClient`, `authBlocked`, or no active network interface (then `updateCloudStatus(connected: false)`). Otherwise loops FIFO: picks the first `pending`/`sending` item, marks it `sending`, calls `OutboxExecutors.execute(client, actionType:, payloadJson:)` against the tenant Supabase, and on success deletes it.
7. **Failure handling** (`classifyError`): `failed` → item marked `failed` (with `attempts`, `lastError`), reported to `ErrorReporter` (`kind: 'save_failed'`, `page: 'outbox'`), and the loop **continues** with the next item; `auth` (`42501`/"permission denied") → item back to `pending`, `authBlocked = true`, drain stops; `retry` → item back to `pending`, drain stops and reschedules after `backoffForAttempt(attempts)` = 5 s, 15 s, 60 s, then 120 s (capped).
8. **Re-triggers**: connectivity regained (`onInterfaceConnectedChanged` true with pending > 0 and not auth-blocked → drain immediately), app resume (`SyncCubit.flushNow()` when a tenant is active), manual "Sync now"/"Retry" (`retryAllNow` resets failed → pending and clears `authBlocked`), and every `refreshFromCloud` (flush first).

Multi-row mutations (add customer, renew, archive, add week, reconciliation, etc.) use `LedgerRepository.commitSnapshotMutation(tenantEmail:, updatedSnapshot:, outboxMutations:)`: `saveSnapshot(..., enqueueOutbox: first)` rewrites the tenant mirror and enqueues the first mutation atomically, then enqueues remaining mutations one by one, then `notifyEnqueued()`.

```mermaid
sequenceDiagram
  participant UI as Widget
  participant C as LedgerCubit
  participant R as LedgerRepository
  participant D as LedgerLocalDao (Drift tx)
  participant E as OutboxSyncEngine
  participant X as OutboxExecutors
  participant T as Tenant Supabase
  UI->>C: updatePayment(rowId, weekId, amount)
  C->>C: emit(optimistic snapshot)
  C->>R: savePaymentOptimistic(...)
  R->>E: buildItem(payment, coalesceKey)
  R->>D: upsertPaymentAndEnqueue (one transaction)
  R->>E: notifyEnqueued()
  E->>E: debounce 500 ms, then _drain()
  E->>X: execute(client, actionType, payloadJson)
  X->>T: PostgREST upsert / RPC
  T-->>X: ok or error
  X-->>E: result
  E->>D: remove item / mark pending|failed
  E-->>C: (via SyncCubit) SyncStatusSnapshot stream
```

#### 1.5.4 Read path

> [!IMPORTANT]
> Despite `docs/ARCHITECTURE.md` saying "ledger screens watch Drift streams", the code has **no Drift `.watch()` queries**. Reads are snapshot-based: the whole tenant ledger is a single immutable `LedgerSnapshot` held in `LedgerState`, and every screen derives its view via `BlocBuilder<LedgerCubit, LedgerState>` + `LedgerState` getters / `LedgerCalculator`.

1. When `AuthBloc` becomes signed-in, `FinRouteApp` calls `LedgerCubit.initializeForTenant(emailKey)` (lower-cased, trimmed email).
2. `initializeForTenant`: `OutboxSyncEngine.attachTenant(key)` (resets interrupted `sending` rows to `pending`, loads outbox, subscribes to connectivity, schedules a 500 ms drain if pending) → reads period snooze from `AppPreferences` → `LedgerRepository.loadLocalSnapshot(key)` (Drift, fully offline) → `emit(LedgerState(tenantEmail, snapshot: cached, isInitialLoading: cached.isEmpty, isRefreshing: true, hasLoadedOnce: !cached.isEmpty, periodSnoozedUntilMs))` → `refreshFromCloud(silent: !cached.isEmpty)`.
3. `LedgerRepository.syncFromCloud(email)`: `flushNow()` first; if any items remain unsent → keep the **local** snapshot, `updateCloudStatus(connected: false, bannerText: 'Showing data saved on this device')`, return `fromCloud: false` (cubit toasts "Showing device data. N change(s) will sync when online." / Telugu equivalent). Otherwise `TenantLedgerRemoteDataSource.fetchFullLedger()` → `LedgerLocalDao.saveSnapshot(email, remote)` (mirror overwrite) → `updateCloudStatus(connected: true)`.
4. Wake-up retry: on `TimeoutFailure`, `NetworkFailure`, or failure `code` `503`/`504`, retry up to **2** times with banner `'Waking database (attempt n/2)…'` and a **2200 ms** delay; other `AppFailure`s fall back to the cached snapshot with `cloudError`. `UnauthorizedFailure` is rethrown → cubit sets `sessionAuthFailed: true` + `errorMessage`.
5. On sign-out, `LedgerCubit.clearOnSignOut()` → `detachTenant()` (cancels timers/subscription, resets `SyncStatusSnapshot`) and emits an empty `LedgerState(isInitialLoading: false)`. The Drift mirror is **not** wiped (tenant-scoped by email key).

Non-ledger reads (`ChangeLogService.fetchLatest`, `PeriodCloseService` signed URLs, `LedgerExportService` backups) go straight to the tenant Supabase from the screen, online-only.

### 1.6 Startup sequence

#### 1.6.1 `main.dart`

```dart
Future<void> main() async {
  LucideIcons.forceCompileTimeTreeShaking();
  await bootstrap();
}
```

#### 1.6.2 `bootstrap.dart`

```dart
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  final errorReporter = sl<ErrorReporter>();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(errorReporter.report(
      kind: 'crash', error: details.exception, stackTrace: details.stack,
      page: details.context?.toDescription() ?? 'flutter_error'));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(errorReporter.report(
      kind: 'error', error: error, stackTrace: stack, page: 'platform_dispatcher'));
    return true; // handled
  };
  runApp(const FinRouteApp());
}
```

- No `runZonedGuarded`; async errors are caught through `PlatformDispatcher.instance.onError`.
- **No** `SystemChrome.setPreferredOrientations` (orientation is not locked in Dart) and **no** global `SystemChrome.setSystemUIOverlayStyle`. Status/navigation bar styling comes from `AppBarTheme.systemOverlayStyle` (transparent status bar; icons light in dark theme, dark in light theme; nav bar = `palette.canvas`) and the `AnnotatedRegion<SystemUiOverlayStyle>` in `LaunchScreen` (transparent status bar, light icons, nav bar `#0B0E14`, light nav icons).
- No text-scale clamping (`MediaQuery.textScaler` is untouched).

#### 1.6.3 DI registration (`configureDependencies`)

Signature (all parameters optional; used by tests to inject fakes):

```dart
Future<void> configureDependencies({
  SharedPreferences? sharedPreferences, AuthRepository? authRepositoryOverride,
  AppDatabase? databaseOverride, LedgerRepository? ledgerRepositoryOverride,
  ReachabilityService? reachabilityOverride, VisitTracker? visitTrackerOverride,
  OutboxSyncEngine? syncEngineOverride, ChangeLogService? changeLogServiceOverride,
  PeriodCloseService? periodCloseServiceOverride,
  LedgerExportService? ledgerExportServiceOverride,
  DeviceInfoService? deviceInfoOverride, LocalAuthAdapter? localAuthAdapterOverride,
})
```

Guard: returns immediately if `sl.isRegistered<AppPreferences>()` (idempotent). Pre-work: `prefs = sharedPreferences ?? await SharedPreferences.getInstance()`; `deviceInfo = deviceInfoOverride ?? DeviceInfoService()`, and `await deviceInfo.initialize()` only when not overridden. Registrations, in order:

| # | Type | Lifetime | Construction / dependencies |
|---|---|---|---|
| 1 | `AppPreferences` | singleton | `AppPreferences(prefs)` |
| 2 | `SecureStorageService` | singleton | `SecureStorageService()` (iOS `KeychainAccessibility.first_unlock_this_device`) |
| 3 | `DeviceInfoService` | singleton | the pre-initialized `deviceInfo` |
| 4 | `ReachabilityService` | singleton | `reachabilityOverride ?? ReachabilityService()` |
| 5 | `MasterSupabaseService` | singleton | `MasterSupabaseService()` (creates `SupabaseClient(AppEnv.normalizedMasterUrl, AppEnv.masterSupabaseAnonKey)` only if `AppEnv.isMasterConfigured`) |
| 6 | `TenantSupabaseManager` | singleton | `TenantSupabaseManager(sl<SecureStorageService>())` |
| 7 | `VisitTracker` | singleton | `visitTrackerOverride ?? VisitTracker()` |
| 8 | `ErrorReporter` | singleton | `ErrorReporter(deviceLabelProvider: () => sl<DeviceInfoService>().deviceLabel)` (no `currentEmailProvider` wired → reported `email` is always `null`) |
| 9 | `AppDatabase` | singleton | `databaseOverride ?? AppDatabase()` |
| 10 | `LedgerLocalDao` | singleton | `LedgerLocalDao(sl<AppDatabase>())` |
| 11 | `OutboxSyncEngine` | singleton | `syncEngineOverride ?? OutboxSyncEngine(localDao:, tenantManager:, reachability:, errorReporter:)` (default `const OutboxExecutors()`, `const Uuid()`) |
| 12 | `TenantLedgerRemoteDataSource` | singleton | `TenantLedgerRemoteDataSource(sl<TenantSupabaseManager>())` |
| 13 | `ChangeLogService` | singleton | `override ?? ChangeLogService(sl<TenantSupabaseManager>())` |
| 14 | `LedgerExportService` | singleton | `override ?? LedgerExportService(sl<TenantSupabaseManager>())` |
| 15 | `PeriodCloseService` | singleton | `override ?? PeriodCloseService(tenantManager:, exportService: sl<LedgerExportService>())` |
| 16 | `LedgerRepository` | singleton | `override ?? LedgerRepository(localDao:, remoteDataSource:, syncEngine:)` |
| 17 | `AuthRepository` | singleton | `override ?? SupabaseAuthRepository(masterService:, tenantManager:, secureStorage:, deviceInfo:)` |
| 18 | `LocaleCubit` | factory | `LocaleCubit(sl<AppPreferences>())` |
| 19 | `ThemeCubit` | factory | `ThemeCubit(sl<AppPreferences>())` |
| 20 | `PrivacyCubit` | factory | `PrivacyCubit(sl<AppPreferences>())` |
| 21 | `AppLockCubit` | factory | `AppLockCubit(sl<AppPreferences>(), authAdapter: localAuthAdapterOverride)` (null → `DeviceLocalAuthAdapter()`) |
| 22 | `AuthBloc` | factory | `AuthBloc(authRepository:, preferences:, visitTracker:)` |
| 23 | `SessionMonitorCubit` | factory | `SessionMonitorCubit(authRepository:, preferences:)` (60 s heartbeat, 30 s expiry check defaults) |
| 24 | `SyncCubit` | factory | `SyncCubit(sl<OutboxSyncEngine>())` (initial state = `engine.currentState`, then mirrors `engine.stream`) |
| 25 | `LedgerCubit` | factory | `LedgerCubit(repository:, syncEngine:, preferences:)` |

Screens and sheets that need services read them directly with `sl<T>()` (e.g. `sl<ChangeLogService>()`, `sl<PeriodCloseService>()`, `sl<LedgerExportService>()`, `sl<AppPreferences>()`).

#### 1.6.4 `FinRouteApp` composition (`app.dart`)

`FinRouteApp({Key? key, String? initialLocation, bool? showLaunchSplash})` is a `StatefulWidget`; its state mixes in `WidgetsBindingObserver`.

**`initState`** (order matters):
1. `WidgetsBinding.instance.addObserver(this)`.
2. Resolve `LocaleCubit`, `ThemeCubit`, `PrivacyCubit`, `AppLockCubit` from `sl`.
3. `_authBloc = sl<AuthBloc>()..add(const AuthStarted())` – starts secure-session restoration immediately.
4. Resolve `SessionMonitorCubit`, `SyncCubit`, `LedgerCubit`.
5. `_appRouter = AppRouter(authBloc: _authBloc, initialLocation: widget.initialLocation ?? '/')`.
6. Field `String? _activeTenantEmail` tracks the tenant currently attached to the ledger.

**`didChangeAppLifecycleState`**:

| State | Action |
|---|---|
| `paused` or `hidden` | `_appLockCubit.noteAppBackgrounded()` |
| `resumed` | `_appLockCubit.noteAppResumed()`; `unawaited(_sessionMonitor.checkNow())`; if `_activeTenantEmail != null` → `unawaited(_syncCubit.flushNow())` |

**`dispose`**: remove observer, `_appRouter.dispose()`, then close (unawaited) Ledger, Sync, SessionMonitor, Auth, AppLock, Privacy, Theme, Locale.

**Widget tree**:

```text
MultiBlocProvider [BlocProvider.value ×8: LocaleCubit, ThemeCubit, PrivacyCubit, AppLockCubit,
                   AuthBloc, SessionMonitorCubit, SyncCubit, LedgerCubit]
└─ MultiBlocListener
   ├─ BlocListener<AuthBloc, AuthState>
   │    listenWhen: prev.isSignedIn != curr.isSignedIn || prev.session != curr.session
   │    signed in & session != null → _sessionMonitor.start(session);
   │        emailKey = session.email.trim().toLowerCase();
   │        if (_activeTenantEmail != emailKey) { _activeTenantEmail = emailKey;
   │            unawaited(_ledgerCubit.initializeForTenant(emailKey)); }
   │    else → _sessionMonitor.stop(); _appLockCubit.unlockForSignOut();
   │        if (_activeTenantEmail != null) { _activeTenantEmail = null;
   │            unawaited(_ledgerCubit.clearOnSignOut()); }
   └─ BlocListener<SessionMonitorCubit, SessionMonitorState>
        listenWhen: curr.revocationNotice != null && curr.revocationNotice != prev.revocationNotice
        → _authBloc.add(AuthSessionRevoked(notice))
   └─ BlocBuilder<LocaleCubit, Locale>
      └─ BlocBuilder<ThemeCubit, AppAppearance>
         └─ MaterialApp.router(...)
```

**`MaterialApp.router` configuration**:

| Property | Value |
|---|---|
| `title` | `'FinRoute Collect'` |
| `debugShowCheckedModeBanner` | `false` |
| `locale` | `LocaleCubit` state (`Locale('en')` or `Locale('te')`) |
| `supportedLocales` | `AppLocalizations.supportedLocales` (en, te) |
| `localizationsDelegates` | `AppLocalizations.delegate`, `GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate` |
| `theme` / `darkTheme` | `AppTheme.light(locale, glass: appearance.isGlass)` / `AppTheme.dark(locale, glass: appearance.isGlass)` (locale drives font family) |
| `themeMode` | `appearance.themeMode` (only `light` or `dark`; never `system`) |
| `themeAnimationDuration` / `themeAnimationCurve` | `Duration(milliseconds: 140)` / `Curves.easeOutCubic` |
| `routerConfig` | `_appRouter.router` |
| `builder` | `(context, child) => FinRouteSplashOverlay(enabled: widget.showLaunchSplash ?? (widget.initialLocation == null), child: AppLockGate(child: child ?? const SizedBox.shrink()))` |

So the layering above every route is: **splash overlay (top) → app-lock gate → router page**.

#### 1.6.5 Cold-start splash chain

1. **Native**: Android shows `LaunchTheme` – `#0B0E14` background (`@color/splash_background`) with centred `@drawable/splash_icon` (API 31+: `windowSplashScreenBackground` + `windowSplashScreenAnimatedIcon`). iOS shows `LaunchScreen.storyboard` (white background, centred `LaunchImage` – the committed LaunchImage PNGs are 68-byte placeholders, so iOS effectively shows plain white).
2. **Flutter**: `GoRouter` starts at `/` → `LaunchScreen` (status `unknown` forces `/`). Simultaneously `FinRouteSplashOverlay` stacks its own `LaunchScreen(duration: 1400 ms)` above everything.
3. `FinRouteSplashOverlay` dissolves only when **both** the reveal animation has completed (`onRevealCompleted`) **and** `AuthBloc.state.status != AuthStatus.unknown` (watched via `context.select`). Dissolve: `AnimationController(320 ms)`, `t = Curves.easeOutCubic(value)`, `opacity = 1 - t`, `scale = 1 + 0.03·t`, `IgnorePointer` while dissolving; on completion the overlay unmounts (`_dismissed = true`) and returns `child` directly. With OS reduce-motion (`MediaQuery.disableAnimationsOf`) the reveal jumps to the end and the overlay is removed on the next frame without animation.
4. Disabled (`enabled: false`) when `initialLocation` is supplied (tests / deep links) unless `showLaunchSplash: true`.

### 1.7 Routing

#### 1.7.1 Routes (`AppRoutes` + `AppRouter`)

All routes are **top-level** `GoRoute`s (the `/ledger/...` paths are not nested sub-routes); every route uses `pageBuilder` with a `CustomTransitionPage` keyed by `state.pageKey`.

| Constant | Path | Screen | Transition | Reached from |
|---|---|---|---|---|
| `AppRoutes.launch` | `/` | `LaunchScreen` | `fade` | initial location; forced while auth `unknown` |
| `AppRoutes.welcome` | `/welcome` | `WelcomeScreen` | `fade` | redirect when signed out; `LoginScreen` back → `context.go(AppRoutes.welcome)` |
| `AppRoutes.login` | `/login` | `LoginScreen` | `slideFade` | Welcome CTA → `context.go(AppRoutes.login)`; redirect when signed out with a notice |
| `AppRoutes.ledger` | `/ledger` | `LedgerShellScreen` (4 internal tabs, not routes) | `fade` | redirect after sign-in |
| `AppRoutes.history` | `/ledger/history` | `ChangeHistoryScreen` | `slideFade` | Shell `context.push` |
| `AppRoutes.periods` | `/ledger/periods` | `PeriodsScreen` | `slideFade` | Shell `context.push` |
| `AppRoutes.closePeriod` | `/ledger/periods/close` | `ClosePeriodScreen` | `slideFade` | Shell period banner / `PeriodsScreen` `context.push` |
| `AppRoutes.archive` | `/ledger/archive` | `ArchiveScreen` | `slideFade` | Shell `context.push` |
| `AppRoutes.debugGallery` | `/debug/gallery` | `WidgetGalleryScreen` | `slideFade` | **Registered only when `kDebugMode`**; More tab "Gallery" `context.push` |

GoRouter options: `initialLocation` (default `AppRoutes.launch`), `debugLogDiagnostics: kDebugMode`, `refreshListenable: _GoRouterRefreshStream(authBloc.stream)`. No `errorBuilder`/`errorPageBuilder` → go_router's default error page for unknown paths.

#### 1.7.2 Redirect guard (evaluated on every navigation and every `AuthBloc` emission)

```dart
redirect: (context, state) {
  final authState = authBloc.state;
  final loc = state.matchedLocation;
  if (kDebugMode && loc == AppRoutes.debugGallery) return null;          // gallery always allowed in debug
  if (authState.status == AuthStatus.unknown) {
    return loc == AppRoutes.launch ? null : AppRoutes.launch;             // restoring session
  }
  if (!authState.isSignedIn) {
    if (loc == AppRoutes.welcome || loc == AppRoutes.login) return null;
    if (authState.noticeMessage != null) return AppRoutes.login;           // revoked → login banner
    return AppRoutes.welcome;
  }
  if (loc == AppRoutes.launch || loc == AppRoutes.welcome || loc == AppRoutes.login) {
    return AppRoutes.ledger;                                               // signed in
  }
  return null;
}
```

`AuthState.isSignedIn` is `true` for both `AuthStatus.authenticated` and `AuthStatus.passwordChangeRequired` (the forced change-password sheet is opened from inside the ledger shell). `AuthStatus` values: `unknown`, `unauthenticated`, `authenticated`, `passwordChangeRequired`.

| Auth state | Requested location | Result |
|---|---|---|
| `unknown` | `/` | stay |
| `unknown` | anything else | `/` |
| signed out, no notice | `/welcome` or `/login` | stay |
| signed out, no notice | other | `/welcome` |
| signed out, `noticeMessage != null` (session revoked) | other | `/login` |
| signed in | `/`, `/welcome`, `/login` | `/ledger` |
| signed in | `/ledger…` | stay |

`_GoRouterRefreshStream extends ChangeNotifier`: subscribes to `authBloc.stream.asBroadcastStream()` and calls `notifyListeners()` on every state; `dispose()` cancels the subscription. `AppRouter.dispose()` disposes the listenable then the router.

#### 1.7.3 Page transitions (`FinRoutePageTransitions` in `finroute_motion.dart`)

| Builder | Forward | Reverse | Animation |
|---|---|---|---|
| `slideFade<T>({key, child})` | 220 ms | 190 ms | `SlideTransition` from `Offset(1, 0)` → `Offset.zero`, `CurvedAnimation(curve: Curves.fastOutSlowIn, reverseCurve: Curves.easeInCubic)` (despite the name, there is no fade – pure GPU slide) |
| `fade<T>({key, child})` | 220 ms | 180 ms | `FadeTransition` with `Curves.easeOut` |

Both return `child` unanimated when `MediaQuery.disableAnimationsOf(context)` is true. Related motion helpers in the same file: `FinRouteEntrance` (fade + 12 px upward slide, 340 ms, `Curves.easeOutCubic`, optional `delay`), `FinRouteAnimatedReveal` (`AnimatedSize` + `AnimatedSwitcher`, 220 ms, `easeOutCubic`/`easeOut`/`easeIn`), both reduce-motion aware.

### 1.8 Environment & build configuration

#### 1.8.1 Compile-time configuration (`AppEnv`)

`lib/core/config/app_env.dart` defines `abstract final class AppEnv`, which reads all values via `String.fromEnvironment(...)` (injected at build/run time with `--dart-define-from-file=.env` or individual `--dart-define=KEY=VALUE` flags):

| Key | Constant | Default | Helper / Notes |
|---|---|---|---|
| `MASTER_SUPABASE_URL` | `AppEnv.masterSupabaseUrl` | `''` | `AppEnv.normalizedMasterUrl` trims whitespace and strips trailing slashes (`replaceAll(RegExp(r'/+$'), '')`). |
| `MASTER_SUPABASE_ANON_KEY` | `AppEnv.masterSupabaseAnonKey` | `''` | Public/publishable Master key (`sb_publishable_…`). |
| `APP_ENV` | `AppEnv.appEnv` | `'production'` | Included in `ErrorReporter` `appVersion` string (`'<appBuild> (<appEnv>)'`). |
| `APP_BUILD` | `AppEnv.appBuild` | `'1.0.0'` | Included in `ErrorReporter` `appVersion` string. |

`AppEnv.isMasterConfigured` returns `masterSupabaseUrl.trim().isNotEmpty && masterSupabaseAnonKey.trim().isNotEmpty`.

Template (`.env.example`, copied by developers to git-ignored `.env`):

```env
MASTER_SUPABASE_URL=https://YOUR_MASTER_PROJECT.supabase.co
MASTER_SUPABASE_ANON_KEY=sb_publishable_YOUR_KEY

APP_ENV=production
APP_BUILD=1.0.0
```

#### 1.8.2 Missing / unconfigured environment behavior

When `--dart-define-from-file=.env` is omitted (e.g. unit/widget tests or misconfigured local builds), `AppEnv.isMasterConfigured` is `false`:
- `MasterSupabaseService` leaves its internal `SupabaseClient?` as `null` (`isConfigured == false`). Any call to `invokeFunction()` or `rpc()` throws `ServerFailure('Sign-in service is not configured. Provide MASTER_SUPABASE_URL and MASTER_SUPABASE_ANON_KEY via --dart-define-from-file=.env.')`.
- `ErrorReporter.report()` and `VisitTracker.track()` silently return early without issuing HTTP requests.
- The app still boots offline into Welcome/Login or restores a cached local session without crashing.

#### 1.8.3 Secret hygiene

- Only the Master Supabase URL and **publishable** anon key are compiled into the mobile binary.
- **Never** commit `.env`, `.env.local`, `.env.*.local`, `android/key.properties`, `*.jks`, or `*.keystore` (all listed in `.gitignore`), and **never** bundle Supabase `service_role` keys or admin secrets into the app.
- Per-tenant Supabase URLs, anon keys, and JWTs are never compiled in; they are returned dynamically by `tenant-login` and stored exclusively in `SecureStorageService`.

#### 1.8.4 Build commands & release signing

```powershell
# Local run with Master environment defines
flutter run --dart-define-from-file=.env

# Android Debug & Release APKs (minSdk 24+)
flutter build apk --debug --dart-define-from-file=.env
flutter build apk --release --dart-define-from-file=.env

# Android Play Store App Bundle (AAB)
flutter build appbundle --release --dart-define-from-file=.env

# iOS Release archive / IPA (macOS + Xcode + Apple Developer Team required)
flutter build ipa --release --dart-define-from-file=.env
```

- **Android signing (`android/app/build.gradle.kts`)**: reads optional `android/key.properties` (`keyAlias`, `keyPassword`, `storeFile` resolved relative to `android/` via `rootProject.file(...)`, `storePassword`). When present, `buildTypes.release` signs with `signingConfigs["release"]`; when absent, it **falls back to `signingConfigs["debug"]`** so local/CI release verification succeeds without a keystore. Supply a Play Store upload keystore in `android/key.properties` before publishing.
- **Android R8 / ProGuard**: release builds enable `isMinifyEnabled = true` and `isShrinkResources = true` using `proguard-android-optimize.txt` + `android/app/proguard-rules.pro` (keeps `io.flutter.*`, `com.finroute.collect.**`, `androidx.biometric.**`, `com.it_nomads.fluttersecurestorage.**`, `com.google.crypto.tink.**`, `eu.simonbinder.sqlite3_flutter_libs.**`, `net.nfet.flutter.printing.**`, `dev.fluttercommunity.plus.**`, and `kotlin.Metadata`; suppresses optional `-dontwarn` references for `tink`, `play.core`, `StringConcatFactory`, `javax.annotation`, and `IgnoreJRERequirement`).
- **iOS signing (`ios/Runner.xcodeproj/project.pbxproj`)**: `CODE_SIGN_STYLE = Automatic`, `CODE_SIGN_IDENTITY[sdk=iphoneos*] = "iPhone Developer"`, with **no `DEVELOPMENT_TEAM` committed**. Configure an Apple Developer Team in Xcode or CI export options before uploading to App Store Connect.

### 1.9 Core infrastructure

#### 1.9.1 Error model (`AppFailure`)

`lib/core/error/app_failure.dart` defines a Dart 3 sealed hierarchy (`sealed class AppFailure extends Equatable implements Exception`) with fields `final String message`, `final String? code`, `final Object? cause`, and `props => [message, code]`.

| Subtype (`final class`) | Extra fields / `props` | Default `message` |
|---|---|---|
| `NetworkFailure` | — | `'No internet connection. Changes stay saved on this device.'` |
| `TimeoutFailure` | — | `'The request timed out. Please try again.'` |
| `UnauthorizedFailure` | — | `'Please sign in again to continue.'` |
| `SessionRevokedFailure` | `final bool isSuspended` (`props` adds `isSuspended`) | `isSuspended == true`: `'Your account has been suspended. Please contact your administrator.'`; `false`: `'You were signed out because this account was opened on another device or ended by your administrator.'` |
| `RateLimitedFailure` | — | `'Too many attempts. Please wait a few minutes and try again.'` |
| `ValidationFailure` | `super.code` | Caller-supplied (no default). |
| `ServerFailure` | `super.code`, `super.cause` | Caller-supplied (no default). |
| `StorageFailure` | `super.cause` | Caller-supplied (no default; currently unused/unthrown in `lib/`). |
| `UnknownFailure` | positional `cause` | `'Something went wrong. Your saved data is safe.'` |

**Mapping helper (`FailureMapper.fromError(Object error)`)** evaluates in exact order:
1. `AppFailure` → returned unchanged.
2. `PostgrestException`:
   - `code == '42501'` or `RegExp('permission denied', caseSensitive: false)` on `message` → `UnauthorizedFailure(msg)`.
   - `code == 'PGRST301' || code == 'PGRST303'` or `RegExp('jwt expired|invalid jwt', caseSensitive: false)` on `message` → `UnauthorizedFailure('Your secure session expired. Please sign in again.')`.
   - Otherwise → `ServerFailure(msg, code: code, cause: error)`.
3. `AuthException`: parses `int.tryParse(error.statusCode ?? '')`; `429` → `RateLimitedFailure`, `401`/`403` → `UnauthorizedFailure`, else `ServerFailure(error.message, code: error.statusCode, cause: error)`.
4. `FunctionException`: resolves message as `details['message'] ?? details['error']` (when `details is Map<String, dynamic>`) `?? reasonPhrase ?? 'Service request failed.'`; `status == 429` → `RateLimitedFailure`, `401`/`403` → `UnauthorizedFailure`, `408`/`504` → `TimeoutFailure`, else `ServerFailure(msg, code: status.toString(), cause: error)`.
5. Stringified fallback (`error.toString()`):
   - Matches `RegExp('SocketException|Failed host lookup|NetworkError|Failed to fetch|ClientException', caseSensitive: false)` → `const NetworkFailure()`.
   - Matches `RegExp('TimeoutException|timed out', caseSensitive: false)` → `const TimeoutFailure()`.
6. Everything else → `UnknownFailure('Something went wrong. Your saved data is safe.', error)`.

**Bilingual message behavior**: `AppFailure` defaults and `FailureMapper` outputs are **English-only**. When `AuthBloc` catches `AppFailure`, it surfaces `failure.message` directly (using a bilingual `_preferences.languageCode == 'te'` message only for unexpected non-`AppFailure` `Object` errors). Similarly, `LedgerCubit` displays `UnauthorizedFailure.message` directly, while `SessionMonitorCubit` and UI screens bypass `AppFailure` text and emit localized English/Telugu copy via `_tr(en, te)` or `context.l10n`.

#### 1.9.2 Local storage (`AppPreferences` & `SecureStorageService`)

Non-sensitive UI/UX state lives in `SharedPreferences` (`lib/core/storage/app_preferences.dart`). All email-scoped keys normalize the tenant email via `email.trim().toLowerCase()`.

| Key / Prefix | SP Type | Default | Validation / Encoding & Consumers |
|---|---|---|---|
| `finroute_preferred_language` | `String` | `'en'` | Only `'en'` or `'te'` accepted (`LocaleCubit`, non-widget `_tr`). |
| `finroute_theme_mode` | `String` | `'light'` | Only `'light'` or `'dark'` accepted (`ThemeCubit`). |
| `finroute_ui_style` | `String` | `'normal'` | Only `'normal'` or `'glass'` accepted (`ThemeCubit`). |
| `finroute_privacy_mode` | `bool` | `false` | Masks `₹` KPI/balance figures (`PrivacyCubit`). |
| `finroute_app_lock_enabled` | `bool` | `false` | Persists biometric/PIN App Lock toggle (`AppLockCubit`). |
| `finroute_terms_accepted` | `bool` | `false` | Pre-checks login consent checkbox after first sign-in (`LoginScreen`, `AuthBloc`). |
| `finroute_upi_id_<email>` | `String` | `''` | Trimmed operator VPA for QR collection (`UpiQrSheet`). |
| `finroute_period_snooze_<email>` | `int` | `0` | Epoch ms until the 4-month period-due banner reappears (`LedgerCubit`). |
| `finroute_plan_dismiss_<email>` | `String` | `''` | ISO date string (`YYYY-MM-DD`) when the subscription-expiry banner was dismissed for the day. |
| `finroute_lender_profile_<email>` | `String` (JSON) | `null` | Cached `Map<String, dynamic>` lender profile; returns `null` on `FormatException`. |
| `finroute_tour_<email>` | `String` (JSON) | `(welcomed: false, doneChapters: [])` | Encodes `{"welcomed": bool, "done": List<String>}` (deduplicated via `.toSet().toList()`); returns default on `FormatException`. |

Sensitive credentials live exclusively in `SecureStorageService` (`lib/core/storage/secure_storage_service.dart`) backed by `flutter_secure_storage ^11.2.0`:

| Key | Value / Contract |
|---|---|
| `finroute_device_session_id` | Stable per-install UUID v4 (`getOrCreateDeviceSessionId()`); validated against `^[A-Za-z0-9-]{16,64}$`, regenerated if missing/invalid, and **preserved** across `clearAllAuthSecrets()`. |
| `finroute_operator_session_v1` | Serialized `OperatorSession` JSON (tenant URL, anon key, metadata, expiry timestamps). |
| `finroute_tenant_auth_session_v1` | Serialized GoTrue tenant JWT session JSON (`access_token`, `refresh_token`, etc.), kept in sync by `TenantSupabaseManager.onAuthStateChange`. |

`clearAllAuthSecrets()` deletes `finroute_operator_session_v1` and `finroute_tenant_auth_session_v1` concurrently (`Future.wait`) while retaining `finroute_device_session_id`.

**Platform encryption options**:
- **iOS**: explicitly configured with `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)` — accessible after first device unlock and never synced via iCloud Keychain or migrated to another device.
- **Android**: `aOptions` is not explicitly overridden, so it uses the `flutter_secure_storage` 11.2.0 default `AndroidOptions()` — `StorageCipherAlgorithm.AES_GCM_NoPadding` for stored values wrapped by Android Keystore `KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding` (`resetOnError: true`, `migrateOnAlgorithmChange: true`, `migrateWithBackup: false`, `enforceBiometrics: false`). Legacy Jetpack `EncryptedSharedPreferences` is no longer used in v11.

#### 1.9.3 App Lock (`AppLockCubit` & `AppLockGate`)

Technical architecture (`lib/core/security/app_lock_cubit.dart`, `app_lock_gate.dart`; user-facing UX is detailed in Section 5):

- **Abstraction & adapter**: `abstract interface class LocalAuthAdapter` (`isSupported()`, `authenticate({required String localizedReason})`) with production `DeviceLocalAuthAdapter` wrapping `local_auth 3.0.3` (`LocalAuthentication`).
  - `isSupported()` returns `true` if `_auth.isDeviceSupported()` or `_auth.canCheckBiometrics` is true; catches `PlatformException` / `LocalAuthException` → `false`.
  - `authenticate()` calls `_auth.authenticate(localizedReason: localizedReason, persistAcrossBackgrounding: true)` with default `biometricOnly: false` (allows Fingerprint, Face ID, or device PIN/pattern/passcode fallback).
  - Exception mapping to `AppLockAuthOutcome` (`authenticated`, `cancelled`, `unavailable`, `failed`): `userCanceled` / `systemCanceled` / `timeout` → `cancelled`; `noBiometricsEnrolled` / `noCredentialsSet` / `noBiometricHardware` / `biometricHardwareTemporarilyUnavailable` → `unavailable`; all other `LocalAuthExceptionCode` values → `failed`; `PlatformException` → `unavailable`.
- **State (`AppLockState`)**: `{bool enabled, bool isLocked, bool isAuthenticating = false, AppLockAuthOutcome? lastOutcome}`. Cold-start initializes both `enabled` and `isLocked` from `AppPreferences.appLockEnabled`.
- **Grace period & lifecycle integration**:
  - Default `lockGracePeriod = const Duration(seconds: 5)` (both duration and `clock` are constructor-injectable for tests) so quick trips to Dialer or WhatsApp during route collection do not re-lock the app.
  - `FinRouteApp.didChangeAppLifecycleState` invokes `noteAppBackgrounded()` on `AppLifecycleState.paused` or `hidden`, and `noteAppResumed()` on `resumed`.
  - `noteAppBackgrounded()` stamps `_backgroundedAt ??= _clock()` only if `state.enabled && !state.isAuthenticating` (preventing the OS biometric dialog's brief pause from re-arming a lock).
  - `noteAppResumed()` clears `_backgroundedAt` and emits `isLocked: true` only when `state.enabled && !state.isLocked && !state.isAuthenticating` and `_clock().difference(bgAt) >= _lockGracePeriod`.
  - On sign-out (`AuthBloc` listener in `app.dart`), `unlockForSignOut()` clears `_backgroundedAt` and unlocks so a subsequent fresh sign-in is not double-prompted.
- **Persistence & anti-lockout**:
  - `setEnabled(enabled:, localizedReason:)` enforces a single-flight guard (`if (state.isAuthenticating) return cancelled`), checks `isSupported()` when enabling, requires `authenticate() == authenticated`, and only then writes `finroute_app_lock_enabled`.
  - During `unlock()`, if `_auth.isSupported()` returns `false` (e.g. operator disabled their OS screen lock in Settings), the cubit **auto-disables** App Lock (`setAppLockEnabled(enabled: false)` and emits `enabled: false, isLocked: false, lastOutcome: unavailable`) rather than locking the user out permanently.
- **Gate contract (`AppLockGate`)**: mounted inside `MaterialApp.router.builder` directly beneath `FinRouteSplashOverlay` and above the active route. Renders the overlay only when `authState.isSignedIn && lockState.isLocked` (unauthenticated screens are never gated), auto-triggers `unlock()` once per lock cycle via `addPostFrameCallback` (`_autoPromptedForCurrentLock`), wraps the child route in `IgnorePointer`, blocks back navigation via `PopScope(canPop: false)`, and displays the bilingual unlock card with a retry banner on `cancelled`/`failed`.

#### 1.9.4 Telemetry & reachability

**`DeviceInfoService` (`lib/core/telemetry/device_info_service.dart`)**
- Initialized once during `configureDependencies()` (skipped if overridden in tests); failures silently preserve defaults (`deviceLabel = 'FinRoute Mobile'`, `appVersion = '1.0.0'`).
- Metadata collected:
  - `PackageInfo.fromPlatform()` → `appVersion = '${pkg.version}+${pkg.buildNumber}'` (currently cached but not read elsewhere; `ErrorReporter` uses `AppEnv.appBuild`).
  - `DeviceInfoPlugin`:
    - Android: `'FinRoute App on Android ${info.version.release} (${info.manufacturer.trim()} ${info.model.trim()})'`
    - iOS: `'FinRoute App on iOS ${info.systemVersion} (${info.utsname.machine})'`
- Consumed by `SupabaseAuthRepository.signIn()` (`deviceLabel` sent to `tenant-login`) and `ErrorReporter` (`deviceLabelProvider`).

**`ErrorReporter` (`lib/core/telemetry/error_reporter.dart`)**
- Endpoint: `POST ${AppEnv.normalizedMasterUrl}/functions/v1/report-error` with headers `Content-Type: application/json`, `apikey: AppEnv.masterSupabaseAnonKey`, timeout **8 seconds**. No-ops when `!AppEnv.isMasterConfigured`; all network/serialization errors are swallowed.
- Call sites: `FlutterError.onError` (`kind: 'crash'`), `PlatformDispatcher.instance.onError` (`kind: 'error'`), and `OutboxSyncEngine` permanent item failures (`kind: 'save_failed'`, `page: 'outbox'`).
- JSON payload:
  ```json
  {
    "kind": "crash | error | save_failed",
    "email": "<operatorEmail or null>",
    "message": "<sanitized error.toString(), max 500 chars>",
    "detail": "<sanitized stackTrace, max 4000 chars>",
    "page": "<truncated to 200 chars>",
    "device": "<deviceLabelProvider(), default 'Flutter Mobile'>",
    "appVersion": "<AppEnv.appBuild> (<AppEnv.appEnv>)"
  }
  ```
  > [!NOTE]
  > `configureDependencies()` registers `ErrorReporter(deviceLabelProvider: () => sl<DeviceInfoService>().deviceLabel)` without passing `currentEmailProvider`, so in production `operatorEmail` defaults to `''` and the `email` payload field is always `null` (and **all** emails in stack traces/messages are scrubbed to `[email]`).
- **PII-scrubbing pipeline (`ErrorReporter.sanitize(raw, {operatorEmail = '', maxLength = 2000})`)** applied in exact order:
  1. Bearer tokens: `RegExp(r'\b(Bearer\s+)[A-Za-z0-9._-]+', caseSensitive: false)` → `'${m.group(1)}[secret]'`
  2. Supabase keys: `RegExp(r'\bsb_(?:secret|publishable)_[A-Za-z0-9_-]+')` → `'[secret]'`
  3. JWTs: `RegExp(r'\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+')` → `'[secret]'`
  4. Emails: `RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}')` → preserves `operatorEmail` (case-insensitive exact match), replaces every other email with `'[email]'`
  5. Phone / long numeric sequences: `RegExp(r'\+?\d[\d\s-]{4,}\d')` → strips non-digits (`RegExp(r'\D')`); replaces with `'[number]'` **only if digit count `>= 6`** (preserves short codes/IDs/years)
  6. Telugu script runs: `RegExp('[\u0C00-\u0C7F]+(?:\\s+[\u0C00-\u0C7F]+)*')` → `'[text]'` (prevents Telugu borrower/village names leaving the device)
  7. Truncation: if `out.length > maxLength`, slices `out.substring(0, maxLength)` + `'…'` (U+2026).
- **Rate limiting & deduplication (`allowReport(sanitizedMessage)`)**: sliding 1-minute cap of **5 reports/minute** (`_sentTimestamps`) plus **10-minute** per-exact-sanitized-message deduplication (`_recentByMessage`).

**`VisitTracker` (`lib/core/telemetry/visit_tracker.dart`)**
- Endpoint: `POST ${AppEnv.normalizedMasterUrl}/functions/v1/track` with headers `Content-Type: application/json`, `apikey: AppEnv.masterSupabaseAnonKey`, timeout **6 seconds**. No-ops if `!AppEnv.isMasterConfigured`; swallows all errors.
- JSON payload (zero PII): `{"event": event, "page": page, "source": "mobile_app", "device": device /* default "phone" */, "lang": "te" | "en"}`.
- Session deduplication: in-memory `_countedOnceKeys` (`Set<String>`) keyed by `'$page::$event'`; when `oncePerSession: true`, each pair fires at most once per app process.
- Events emitted: `WelcomeScreen.initState` (`event: 'visit'`, `page: 'welcome'`, `oncePerSession: true`), `LoginScreen.initState` (`event: 'signin_open'`, `page: 'login'`, `oncePerSession: true`), `AuthBloc._onLoginRequested` (`event: 'signin_ok'`, `page: 'app'`, `oncePerSession: false`).

**`ReachabilityService` (`lib/core/network/reachability_service.dart`)**
- Wraps `connectivity_plus` (`Connectivity()`).
- Maps `List<ConnectivityResult>` via `_hasActiveInterface`: returns `results.any((r) => r != ConnectivityResult.none)` (any Wi-Fi/cellular/ethernet/VPN/bluetooth link = `true`; empty or `[ConnectivityResult.none]` = `false`).
- `Stream<bool> get onInterfaceConnectedChanged`: `_connectivity.onConnectivityChanged.map(_hasActiveInterface).distinct()` — subscribed to by `OutboxSyncEngine` to trigger immediate FIFO drain upon reconnect.
- `Future<bool> hasActiveInterface()`: one-shot `_connectivity.checkConnectivity()` check (used by `OutboxSyncEngine._drain()`).
- `Future<bool> isReachable({String? host})`: checks `hasActiveInterface()`, then runs `InternetAddress.lookup(host ?? 'supabase.co').timeout(const Duration(seconds: 4))` verifying a non-empty `rawAddress` (catches all errors → `false`). Currently available as a DNS probe helper; `OutboxSyncEngine` relies on `hasActiveInterface()` + `onInterfaceConnectedChanged`.

### 1.10 Android & iOS platform configuration

#### 1.10.1 Android (`android/`)

Gradle/AGP/Kotlin/JVM/NDK/signing settings are detailed in 1.2 and 1.8.4 (`applicationId = "com.finroute.collect"`, `minSdk = maxOf(flutter.minSdkVersion, 24)` → 24, `compileSdk`/`targetSdk` = 36, `gradle.properties` disables Kotlin incremental compilation across Windows drives).

- **`AndroidManifest.xml` permissions**:
  - `android.permission.INTERNET`
  - `android.permission.ACCESS_NETWORK_STATE`
  - `android.permission.USE_BIOMETRIC`
- **`<application>` flags**: `android:label="FinRoute Collect"`, `android:icon="@mipmap/ic_launcher"`, `android:allowBackup="false"`, `android:fullBackupContent="false"` (blocks Android Auto Backup of SQLite ledger and preferences).
- **`MainActivity` (`android/app/src/main/kotlin/com/finroute/collect/MainActivity.kt`)**:
  ```kotlin
  package com.finroute.collect
  import io.flutter.embedding.android.FlutterFragmentActivity
  class MainActivity : FlutterFragmentActivity()
  ```
  Extending `FlutterFragmentActivity` (not `FlutterActivity`) is **required** by `local_auth`'s AndroidX `BiometricPrompt`. Manifest sets `exported="true"`, `launchMode="singleTop"`, `taskAffinity=""`, `theme="@style/LaunchTheme"`, `hardwareAccelerated="true"`, `windowSoftInputMode="adjustResize"`, full `configChanges`, `io.flutter.embedding.android.NormalTheme` → `@style/NormalTheme`, and `flutterEmbedding = 2`.
- **`<queries>` package-visibility intents (Android 11+)**:
  - `android.intent.action.PROCESS_TEXT` (`mimeType="text/plain"`)
  - `android.intent.action.DIAL` (`scheme="tel"`)
  - `android.intent.action.VIEW` (`scheme="https"`)
  - `android.intent.action.VIEW` (`scheme="whatsapp"`)
  - `android.intent.action.VIEW` (`scheme="upi"`)
- **Launch themes, splash resources & adaptive icon**:
  - Colors: `values/colors.xml` defines `ic_launcher_background = #FFFFFF` and `splash_background = #0B0E14`; `values-night/colors.xml` defines `splash_background = #0B0E14`.
  - Drawables: `drawable/launch_background.xml` and `drawable-v21/launch_background.xml` are identical `<layer-list>` drawables filling `@color/splash_background` (`#0B0E14`) with centered `@drawable/splash_icon` (`drawable-nodpi/splash_icon.png`, 83.8 KB).
  - Pre-API 31 styles (`values/styles.xml` & `values-night/styles.xml`): `LaunchTheme` inherits `Theme.Black.NoTitleBar` with `android:windowBackground = @drawable/launch_background`; `NormalTheme` inherits `Theme.Light.NoTitleBar` (day) or `Theme.Black.NoTitleBar` (night) with `android:windowBackground = ?android:colorBackground`.
  - API 31+ Android 12 SplashScreen styles (`values-v31/styles.xml` & `values-night-v31/styles.xml`): `LaunchTheme` adds `android:windowSplashScreenBackground = @color/splash_background` (`#0B0E14`) and `android:windowSplashScreenAnimatedIcon = @drawable/splash_icon`, while preserving `windowBackground = @drawable/launch_background`; `NormalTheme` matches day/night parents above.
  - Adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`): `<background android:drawable="@color/ic_launcher_background"/>` (`#FFFFFF`) + `<foreground android:drawable="@mipmap/ic_launcher_foreground"/>`, backed by legacy and foreground PNGs across `mdpi` through `xxxhdpi`.

#### 1.10.2 iOS (`ios/`)

- **Bundle & build config (`project.pbxproj`)**: `PRODUCT_BUNDLE_IDENTIFIER = com.finroute.collect` (tests: `com.finroute.collect.RunnerTests`), `IPHONEOS_DEPLOYMENT_TARGET = 13.0`, `TARGETED_DEVICE_FAMILY = "1,2"` (iPhone + iPad), `SWIFT_VERSION = 5.0`. **No `ios/Podfile`** — plugins are resolved via Flutter's Swift Package Manager integration (`ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage`, `swift-tools-version: 5.9`).
- **Delegates**: `AppDelegate.swift` conforms to `FlutterAppDelegate, FlutterImplicitEngineDelegate` and registers plugins in `didInitializeImplicitFlutterEngine(_:)` via `GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)`; `SceneDelegate.swift` subclasses `FlutterSceneDelegate` (UIScene lifecycle).
- **`ios/Runner/Info.plist` key settings**:
  - `CFBundleDisplayName`: `FinRoute Collect`; `CFBundleName`: `finroute_collect`; `CFBundleIdentifier`: `$(PRODUCT_BUNDLE_IDENTIFIER)`; version `$(FLUTTER_BUILD_NAME)` / `$(FLUTTER_BUILD_NUMBER)`.
  - `LSRequiresIPhoneOS = true`, `CADisableMinimumFrameDurationOnPhone = true`, `UIApplicationSupportsIndirectInputEvents = true`.
  - `LSApplicationQueriesSchemes`: `tel`, `https`, `whatsapp`.
  - `UIApplicationSceneManifest`: `UIApplicationSupportsMultipleScenes = false`, single scene config `'flutter'` bound to `$(PRODUCT_MODULE_NAME).SceneDelegate` and `Main.storyboard`.
  - Orientations: iPhone supports `Portrait`, `LandscapeLeft`, `LandscapeRight`; iPad (`~ipad`) adds `PortraitUpsideDown`.
  - App icons (`AppIcon.appiconset`): full iPhone, iPad, and 1024×1024 marketing icons populated.

> [!WARNING]
> **iOS platform gaps verified in code (must resolve before App Store submission):**
> 1. **`NSFaceIDUsageDescription` is absent** from `ios/Runner/Info.plist`, even though `local_auth` (`AppLockCubit`) is wired for biometric authentication — required by iOS for Face ID and App Store review.
> 2. **iCloud backup exclusion for SQLite is not implemented**: although `docs/ARCHITECTURE.md` specifies excluding the DB from iCloud backup, `AppDatabase._openDefaultConnection()` uses default `driftDatabase(name: 'finroute_collect_v1')`, which places `finroute_collect_v1.sqlite` in `Documents/` (included in iCloud backups by default), and neither `AppDelegate.swift` nor `app_database.dart` sets `NSURLIsExcludedFromBackupKey` or relocates it to `Library/Application Support`. (Keychain secrets *are* excluded via `KeychainAccessibility.first_unlock_this_device`.)
> 3. **Launch storyboard assets**: `LaunchImage.imageset` PNGs are 68-byte default placeholders on a white `LaunchScreen.storyboard` (causing a brief white flash before `FinRouteSplashOverlay`).
> 4. **Signing & UPI**: `DEVELOPMENT_TEAM` is unset in `project.pbxproj`, and `upi` is not in `LSApplicationQueriesSchemes` (unlike Android `<queries>`).

### 1.11 Testing strategy, test inventory & verification commands

#### 1.11.1 Hermetic test architecture & `TestAppHarness`

All unit, widget, smoke, regression, and on-device E2E tests are **100% hermetic** (zero live Supabase calls, zero real device sensors/network):
- **`test/helpers/test_app_harness.dart`** (`setupTestAppHarness(...)`) resets `sl`, mocks `SharedPreferences.setMockInitialValues(initialPrefs)`, opens a real in-memory Drift SQLite database (`AppDatabase(NativeDatabase.memory())`) paired with the production `LedgerLocalDao` and production `OutboxSyncEngine`, and wires fakes through `configureDependencies(...)`:
  - `FakeReachabilityService`: toggleable `connected` flag + broadcast `emitConnected({required bool connected})` stream.
  - `FakeVisitTracker`: records `(event, page, languageCode)` tuples.
  - `FakeAuthRepository`: in-memory `OperatorSession`, injectable `nextSignInError`, `forcePasswordChangeOnNextSignIn`, `seedSubscriptionExpiresAtMs`, `nextHeartbeat`, `unexpectedSignOutController`, and `signInCount`/`signOutCount` counters.
  - `FakeLedgerRepository`: subclasses `LedgerRepository`; `syncFromCloud` persists `seedSnapshot` into the real Drift `LedgerLocalDao` and returns pending outbox counts.
  - `FakeChangeLogService`, `FakeLedgerExportService`, `FakePeriodCloseService`: deterministic return values, injectable errors, and invocation counters (`fetchCalls`, `pdfShareCalls`, `csvShareCalls`, `backupCalls`, `signedUrlCalls`, `closePeriodCalls`).
  - `ConfigurableOutboxExecutors` + `mocktail` `_FakeMockSupabaseClient`/`_FakeTenantManager`: records every executed `(actionType, payloadJson)` and supports per-action failure injection.
  - Fixtures: `buildRichLedgerSnapshot({includeClosedPeriod, includeRenewedAndArchived, extraOpenWeeks})` (4+ weeks, 2 villages `002`/`003`, 4 borrowers including Telugu `దేవర సత్యవేణి` + renewed prior-cycle `Lakshmi Devi`, Paid Off/Renewed/Deleted archive entries, 1 closed period, 3 reconciliations, 1 adjustment, `LenderProfile`) and `buildSampleSession(...)`.
  - `TestAppHarness.dispose()` closes `syncEngine`, `authRepo`, `reachability`, `db`, and resets `sl`.
- **`integration_test/app_test.dart`**: runs via `IntegrationTestWidgetsFlutterBinding.ensureInitialized()` with self-contained offline fakes (`_OnDeviceReachability`, `_OnDeviceVisitTracker`, `_OnDeviceAuthRepo`, `_NoopExecutors`, `_OnDeviceLedgerRepo`, `_OnDeviceChangeLogService`, `_OnDevicePeriodCloseService`) + `NativeDatabase.memory()`, exercising Welcome → Login → Collect → Ledger Full table → Cash & Cash book → More → Periods → Change history → Telugu toggle (`తె` → `వసూలు`) on an Android emulator/device.

#### 1.11.2 Complete test inventory (31 files, 102 tests)

| File | Layer / Type | Tests | What it verifies |
|---|---:|---:|---|
| `test/helpers/test_app_harness.dart` | Harness | 0 | Shared fakes, `NativeDatabase.memory()` Drift setup, rich snapshot/session fixtures, `setupTestAppHarness()` & teardown. |
| `test/widget_test.dart` | Widget | 6 | Welcome → Telugu toggle → sign-in; Design System Gallery KPI panel in EN/TE; 360×820 overflow check on Welcome/Login; `PlanExpiryBanner` 7-day threshold & dismiss; `ArchiveScreen` search & status chips; `CustomerQuickSheet` prior-cycle strikethrough & Send receipt. |
| `test/core/security/app_lock_cubit_test.dart` | Unit | 4 | Default disabled/unlocked state; biometric support + auth gate before enabling; 5 s background grace-period locking; auto-disable anti-lockout when OS screen lock is removed. |
| `test/core/spikes/telugu_pdf_spike_test.dart` | Spike | 1 | Phase 3 verification that bundled `Inter-Regular.ttf` + `NotoSansTelugu-Regular.ttf` embed into an A4 Landscape pure-Dart PDF. |
| `test/core/sync/outbox_sync_engine_test.dart` | Unit + Drift | 4 | Backoff schedule (`5s → 15s → 60s → 120s` cap); error classification (RLS `42501` → `auth`, JWT/network → `retry`, SQL constraint → `failed`); full Drift snapshot round-trip; pending payment coalescing & `sending` crash recovery. |
| `test/core/telemetry/error_reporter_test.dart` | Unit | 2 | PII scrubber (Bearer, `sb_*`, JWT, unrelated emails, 6+ digit phones, Telugu runs while keeping operator email); 10-min dedupe & 5/min rate limit. |
| `test/core/theme/privacy_cubit_test.dart` | Unit + Widget | 2 | `PrivacyCubit` persistence across instances; `VaultPrivacyToggleButton` live masking/unmasking of `AnimatedRupeeText`. |
| `test/core/theme/theme_cubit_test.dart` | Unit | 2 | Default Normal Light appearance; independent persistence of Light/Dark and Normal/Glass axes. |
| `test/core/utils/csv_escaper_test.dart` | Unit | 2 | Spreadsheet formula neutralization (`=`, `+`, `-`, `@`); UTF-8 BOM, CRLF, quoted commas, and Telugu script preservation. |
| `test/core/utils/formatters_test.dart` | Unit | 6 | `CurrencyFormatter` Indian grouping (`₹`), negatives, 2-decimal format, paise integer conversion without drift, editable string formatting; `PhoneFormatter` normalization & 10-digit Indian suffix checks. |
| `test/core/utils/password_validator_test.dart` | Unit | 2 | Web `password.js` parity validation rules & `PasswordStrength` scoring. |
| `test/core/utils/route_summary_formatter_test.dart` | Unit | 2 | End-of-day bilingual (EN & Telugu) route summary text generation with village breakdowns. |
| `test/core/utils/week_date_utils_test.dart` | Unit | 5 | Flexible parsing (`DD/MM/YYYY`, `DD-MM-YYYY`, `YYYY-MM-DD`); invalid calendar date rejection (`31/02/2026`); +7-day recalculation from Week 1; end-of-month clamping; next Sunday midnight calculation. |
| `test/core/widgets/finroute_picker_test.dart` | Widget | 2 | Frosted picker sheet search filtering (>6 options) & selection return; Glass Dark theme rendering without overflow. |
| `test/features/auth/auth_bloc_test.dart` | Unit (BLoC) | 5 | Cold-start unauthenticated restore; `mustChangePassword` → `passwordChangeRequired`; sign-in + terms persistence → `authenticated`; `AppFailure` → `errorMessage`; session revocation + `noticeMessage`. |
| `test/features/auth/launch_screen_test.dart` | Widget | 2 | Obsidian & Gold `LaunchScreen` on 360×820 in EN/TE; `FinRouteSplashOverlay` waiting for both reveal animation & `AuthBloc` resolution before dissolving. |
| `test/features/customers/upi_qr_sheet_test.dart` | Unit + Widget | 3 | Indian VPA validation; `upi://pay` URI construction & amount formatting; first-time UPI ID prompt, persistence, and QR rendering. |
| `test/features/exports/ledger_export_service_test.dart` | Unit | 5 | CSV BOM/Telugu/formula escape/cash settlement; HTML report escaping & tables; `finroute-tenant-backup` v1 JSON envelope; pure-Dart Telugu PDF binary generation; archived-customer exclusion, decimals & village subtotals. |
| `test/features/history/change_log_service_test.dart` | Unit | 3 | `parseRow` payment INSERT formatting; customer UPDATE diffs skipping metadata columns; Telugu titles/labels/booleans. |
| `test/features/ledger/ledger_calculator_test.dart` | Unit | 7 | `totalPaid`/`balanceDue`/status/KPIs; post-`renewedAtWeek` adjustment scoping; 4-month/17-week period-due detection; sequential `CUST-101+` ID generation; village grouping & subtotals; `isArchived` exclusion; exact customer ID matching (`CUST-1` vs `CUST-10`). |
| `test/features/ledger/ledger_cubit_test.dart` | Unit (Cubit) | 4 | `moveRow` borrower swaps, `visibleRowIds`, divider crossing & village block swaps; `restoreArchivedLoan` deduplication under owning village; `updateReconciliation` notes preservation; `LedgerState` previous-week across closed-period boundary & open-period exports. |
| `test/features/ledger/unpaid_reminder_queue_sheet_test.dart` | Widget | 2 | Step-through queue over unpaid borrowers to completion; localized Telugu copy rendering. |
| `test/features/periods/period_close_service_test.dart` | Unit | 2 | Period close report figures, archive JSON & SHA-256 digest computation; `buildPeriodScopedCustomers` filtering & empty-divider pruning. |
| `test/features/session/session_monitor_cubit_test.dart` | Unit (Cubit) | 3 | Offline heartbeat (`active == null`) never revokes; suspended heartbeat (`active == false`) revokes; expired local `expiresAt` revokes immediately. |
| `test/features/tour/guided_tour_catalog_test.dart` | Unit | 1 | All 8 guided-tour chapters define non-empty English and Telugu copy. |
| `test/integration/end_to_end_flows_test.dart` | Widget E2E | 3 | Flow 1: Offline Quick Collect → KPI update → Drift + Outbox → FIFO flush on reconnect; Flow 2: Add Village → Add Customer → Renew → Archive & Restore → Exports; Flow 3: Close Period zero-pending outbox gate → sync unlock → completion. |
| `test/regression/fixed_bugs_regression_test.dart` | Regression | 8 | `ChangeHistoryScreen` `didChangeDependencies` fix & unsupported fallback; `WeeklyCashTab` active pill viewport & notes preservation; Full Table village collapse, prior-cycle strikethrough & phone tap; `PeriodsScreen` Cash Book & month filter; `CustomerQuickSheet` renewed chip; 360×820 Launch→Welcome overflow; `SupabaseAuthRepository.parseSubscriptionExpiryMs` formats. |
| `test/regression/outbox_and_auth_regression_test.dart` | Regression | 5 | Outbox offline defer & reconnect FIFO drain; `SocketException` retry backoff, RLS `42501` `authBlocked`, and non-blocking SQL constraint failure; `signIn` DD/MM/YYYY subscription expiry & tenant connect; `verify_tenant_login` fallback **only** on 404; offline heartbeat `active: null`. |
| `test/smoke/all_screens_smoke_test.dart` | Smoke | 5 | Full screen/tab/sheet traversal without errors/overflow at 360×820 (EN & Telugu), 412×915, Debug Gallery, and Liquid Glass Light & Dark modes. |
| `test/smoke/auth_navigation_smoke_test.dart` | Smoke | 3 | Unauthenticated Welcome → EN/TE → validation → Login → Ledger → Sign out; `mustChangePassword` auto-opening forced sheet; revocation redirect to Login with notice banner. |
| `integration_test/app_test.dart` | On-device E2E | 1 | Hermetic Android E2E walking Welcome → Login → Collect → Full Table → Cash/Cash Book → More → Periods → Change History → Telugu switch with zero exceptions. |

> [!NOTE]
> **Standalone unit-test gaps**: `AppFailure`/`FailureMapper`, `SecureStorageService`, `DeviceInfoService`, `VisitTracker`, and `ReachabilityService` do not have dedicated unit test files (they are exercised indirectly through auth, outbox, and widget tests).

#### 1.11.3 Verification commands

```powershell
# 1. Regenerate ARB localizations (required after editing lib/core/l10n/app_*.arb)
flutter gen-l10n

# 2. Regenerate Drift database code (required after editing lib/core/database/app_database.dart)
dart run build_runner build --delete-conflicting-outputs

# 3. Format source & tests (use `--output=none --set-exit-if-changed` in CI)
dart format lib test integration_test

# 4. Static analysis (very_good_analysis + strict-casts/inference/raw-types + unawaited_futures: error)
flutter analyze

# 5. Full unit, widget, smoke, regression & hermetic E2E suite (101 tests in test/)
flutter test

# 6. On-device Android E2E integration test (1 test, hermetic)
flutter test integration_test/app_test.dart -d <emulator-or-device-id>
```

---

## 2. Design System: Themes, Colors, Typography & Tokens

All design tokens live in `lib/core/theme/`:

| File | Contents |
|---|---|
| `app_colors.dart` | `AppColors` (static brand/semantic constants, gradients, shadows), `AppPalette` (`ThemeExtension`, 4 adaptive variants), `AppPaletteContext` extension (`context.palette`, `context.isDarkMode`, `context.isGlassMode`) |
| `app_theme.dart` | `AppTheme.light(locale, {glass})` / `AppTheme.dark(locale, {glass})` → cached Material 3 `ThemeData` |
| `app_typography.dart` | `AppTypography` (font families, locale-aware `TextTheme`, `amount()` tabular rupee style) |
| `app_spacing.dart` | `AppSpacing` 4-pt scale |
| `app_radii.dart` | `AppRadii` corner radii + `BorderRadius` presets |
| `theme_cubit.dart` | `UiSurfaceStyle` enum, `AppAppearance` state, `ThemeCubit` |
| `privacy_cubit.dart` | `PrivacyCubit`, `PrivacyModeContext` extension (`context.isPrivacyMode`), `VaultPrivacyToggleButton` |

Motion tokens are in `lib/core/widgets/finroute_motion.dart`; the Liquid Glass rendering engine is in `lib/core/widgets/finroute_glass.dart` (covered here only as far as tokens and performance rules go).

### 2.1 Design principles & visual identity

**Brand.** The product name is "FinRoute Collect" (`MaterialApp.title: 'FinRoute Collect'`). The brand mark is a stylised blue "F" whose lower stroke turns into a green upward arrow, with an orange/amber dot (a sun or coin) in the notch of the F. The gradient runs from deep royal blue (top-left) to emerald green (arrow tip).

| Asset | Size | Content | Where it's used |
|---|---|---|---|
| `assets/finroute_logo.png` | 72 KB, wide (about 4.3:1) | Emblem + "FinRoute" wordmark ("Fin" in royal blue, "Route" in green), on a transparent background | `FinRouteLogo` widget (AppBar title on the ledger shell at `height: 28`, plus other screens); PDF export header (`ledger_export_service.dart` loads it with `rootBundle.load`) |
| `assets/finroute_emblem.png` | 240 KB, square (512×512) | Emblem only (the F, the arrow and the amber dot) | Launch/splash screen (`launch_screen.dart`): shown inside a pearl-white disc (gradient `0xFFFFFFFF → 0xFFF1F5FA`) ringed in champagne gold |

**`FinRouteLogo`** (`lib/core/widgets/finroute_logo.dart`, default `height = 32`):
- **Light** (`!context.isDarkMode`): `Image.asset('assets/finroute_logo.png', height: height, fit: BoxFit.contain, semanticLabel: 'FinRoute logo')`.
- **Dark**: the image is drawn at `(height - 8).clamp(16, 44)` inside a "platinum stadium pill" so the blue wordmark stays readable on dark backgrounds. The pill is a `FittedBox(scaleDown, centerLeft)` → `Container(height: (height + 4).clamp(28, 52), padding: h10, alignment: center)` with a vertical gradient `0xFFFFFFFF → 0xFFEEF3FA`, radius 999, a 1px border of `Colors.white` at alpha 0.4, and the shadow `0x33000000` blur 8, offset (0,2).

**The four looks.** The app has two independent axes, brightness (Light/Dark) and surface style (Normal/Glass), which give four named looks. The names below are the user-facing labels from the Preferences sheet:

| Look (EN label / TE label) | Palette | Character |
|---|---|---|
| **Platinum Light** / ప్లాటినం లైట్ | `AppPalette.light` | "Enterprise Platinum Frost." A cool porcelain canvas (`#F3F5F9`) behind opaque white cards with 1px hairline rules (`#E2E8F2`) and soft architectural shadows. The primary is Enterprise Sapphire `#1D4ED8`. Feels like a Stripe-dashboard-style ledger. |
| **Obsidian Dark** / అబ్సిడియన్ డార్క్ | `AppPalette.dark` | "Obsidian Executive." A near-black blue canvas (`#070A12`), navy surfaces (`#0F1523`) and brighter sapphire (`#3B82F6`) and emerald (`#10B981`). |
| **Daylight Glass** / డేలైట్ గ్లాస్ | `AppPalette.glassLight` | "Apple iOS 26 Liquid Glass – Silver Pearl Crystal." A baked monochrome titanium-ribbon backdrop (light blue-grey) behind translucent white panes (32% white) drawn with 5-layer optics: inner bevel, convex meniscus, bottom caustic, specular rim and outer etch. |
| **Midnight Glass** / మిడ్‌నైట్ గ్లాస్ | `AppPalette.glassDark` | "Space Black Smoked Crystal." A near-black titanium backdrop (`#04060B` base) behind 12%-white smoked panes with white rims. |

Identity elements shared by all four looks:
- **Obsidian & champagne-gold "vault" hero cards** (`AppColors.vault*`, `gold*`, `vaultGradient`, `goldRimGradient`). They work like an Amex Black / CRED-style credit card face and hold the main portfolio totals (Balance Due, Cash in hand). In Glass mode they become translucent smoked crystal (`glassVaultGradient` / `glassLightVaultGradient`).
- **Semantic money colours** carry state only: emerald = paid / money in / synced; amber = active / pending / waiting; crimson = due / error / destructive; steel-cyan = village / secondary tags.
- **Tabular figures** on every rupee amount (`AppTypography.amount`).
- **Light-theme-first:** the default appearance is Light + Normal.
- **Lucide icons** (`lucide_icons_flutter`) throughout.
- **Haptics:** `HapticFeedback.selectionClick()` fires on every theme, privacy and segment toggle.

**Theme history (git):**

| Commit | Date | Change |
|---|---|---|
| `004a534` | 2026-12-10 | First full app, light-only "Sapphire & Emerald" palette (Tailwind slate, `ink = 0xFF0F172A`, `paidDark = 0xFF065F46`) |
| `a1eb3d0` "new chanegs" | 2026-12-11 | Introduced the "Enterprise Obsidian & Platinum" palette (`ink = 0xFF0B1120`, `royalIndigo`, the `aurora*` sky/sapphire accents, the obsidian/gold vault tokens), Light/Dark `ThemeCubit`, `aurora_widgets.dart` (dock, charts, progress ring, `ThemeModeButton`) and `finroute_surface_kit.dart`. The `aurora*` names come from an earlier violet/cyan/magenta "Aurora" idea but now hold sky/sapphire blues. The `heritageEmerald`/`emerald*` names are legacy aliases that now point at sapphire. |
| `d44e3cf` | 2026-12-12 | Added the independent persisted **Normal ↔ Glass** axis (`UiSurfaceStyle`, `finroute_ui_style`), the Glass engine (`FinRouteGlassBackdrop`, `FinRouteGlassSurface`, `LiquidGlassOpticalPainter`) and frosted pickers (`FinRoutePickerField`, `showFinRoutePickerSheet`, `showFinRouteActionSheet`) |
| `5a82c44` | 2026-12-12 | Rebuilt Glass optics (5 layers, monochrome titanium ribbons, sliding dock lens) and an Impeller performance pass: baked backdrop, single-pass blur, cached `ThemeData`. Normal Light/Dark were left untouched. |

### 2.2 Theme model (axes, state, persistence)

#### 2.2.1 Axes

| Axis | Type | Values | Persist key (SharedPreferences, via `AppPreferences`) | Stored strings | Default |
|---|---|---|---|---|---|
| Brightness | `ThemeMode` | `ThemeMode.light`, `ThemeMode.dark` (**no system mode**: `ThemeMode.system` is normalised to `light`) | `finroute_theme_mode` | `'light'` / `'dark'` | `light` (any value other than `'dark'` reads as light) |
| Surface style | `enum UiSurfaceStyle { normal, glass }` | `normal`, `glass` | `finroute_ui_style` | `'normal'` / `'glass'` | `normal` (any value other than `'glass'` reads as normal) |
| Privacy (see 2.8) | `bool` | on/off | `finroute_privacy_mode` | bool | `false` |
| Locale (affects typography) | `Locale` (`LocaleCubit`) | `en`, `te` | `finroute_preferred_language` | `'en'` / `'te'` | `en` |

`AppPreferences` validates on write: `setThemeModeCode` ignores anything other than `'light'`/`'dark'`, and `setUiStyleCode` ignores anything other than `'normal'`/`'glass'`.

Combination → palette, as resolved in `AppTheme._build`:

```dart
final palette = switch ((dark, glass)) {
  (false, false) => AppPalette.light,      // Platinum Light
  (true,  false) => AppPalette.dark,       // Obsidian Dark
  (false, true)  => AppPalette.glassLight, // Daylight Glass
  (true,  true)  => AppPalette.glassDark,  // Midnight Glass
};
```

#### 2.2.2 `AppAppearance` (state, `@immutable`)

- Fields: `final ThemeMode themeMode; final UiSurfaceStyle surfaceStyle;`
- Getters: `bool get isDark => themeMode == ThemeMode.dark;` and `bool get isGlass => surfaceStyle == UiSurfaceStyle.glass;`
- `copyWith({ThemeMode? themeMode, UiSurfaceStyle? surfaceStyle})`
- Value equality on both fields; `hashCode => Object.hash(themeMode, surfaceStyle)`.

#### 2.2.3 `ThemeCubit extends Cubit<AppAppearance>`

```dart
ThemeCubit(this._preferences)
  : super(AppAppearance(
      themeMode: _preferences.themeModeCode == 'dark' ? ThemeMode.dark : ThemeMode.light,
      surfaceStyle: _preferences.uiStyleCode == 'glass' ? UiSurfaceStyle.glass : UiSurfaceStyle.normal,
    ));
```

| Member | Behaviour |
|---|---|
| `themeMode`, `surfaceStyle`, `isDark`, `isGlass` | Pass-through getters on `state` |
| `Future<void> toggle()` | Light ↔ Dark via `setThemeMode` |
| `Future<void> setThemeMode(ThemeMode mode)` | Normalises (`dark` stays dark, anything else becomes light). Returns early if unchanged. Otherwise **emits first**, then persists `'dark'`/`'light'`. |
| `Future<void> toggleSurfaceStyle()` | Normal ↔ Glass |
| `Future<void> setSurfaceStyle(UiSurfaceStyle style)` | Returns early if unchanged; emits, then persists `'glass'`/`'normal'` |

DI (`lib/core/di/injection.dart`): `registerFactory<ThemeCubit>(() => ThemeCubit(sl<AppPreferences>()))` (the same pattern is used for `PrivacyCubit` and `LocaleCubit`). `_FinRouteAppState.initState` creates exactly one instance of each, provides it with `BlocProvider.value` and closes it in `dispose`.

#### 2.2.4 How the theme is applied (`lib/app.dart`)

```dart
BlocBuilder<LocaleCubit, Locale>(builder: (context, locale) =>
  BlocBuilder<ThemeCubit, AppAppearance>(builder: (context, appearance) =>
    MaterialApp.router(
      title: 'FinRoute Collect',
      debugShowCheckedModeBanner: false,
      locale: locale,
      theme: AppTheme.light(locale, glass: appearance.isGlass),
      darkTheme: AppTheme.dark(locale, glass: appearance.isGlass),
      themeMode: appearance.themeMode,            // only ever light/dark
      themeAnimationDuration: const Duration(milliseconds: 140),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: _appRouter.router,
      builder: (context, child) => FinRouteSplashOverlay(
        enabled: widget.showLaunchSplash ?? (widget.initialLocation == null),
        child: AppLockGate(child: child ?? const SizedBox.shrink()),
      ),
    )));
```

- `AppTheme` caches built themes in `static final Map<(String, bool, bool), ThemeData> _cache`, keyed by the record `(locale.languageCode, dark, glass)`, through `putIfAbsent`. At most 8 `ThemeData` objects (2 locales × 2 × 2) are ever built, so flipping themes or rebuilding never re-creates `ThemeData`.
- Because `ThemeData` lerps over 140 ms, `AppPalette.lerp` interpolates every colour. `isDark`, `isGlass` and `cardShadow` snap at `t < 0.5`.
- Widgets read tokens via `context.palette` (`Theme.of(this).extension<AppPalette>() ?? AppPalette.light`), `context.isDarkMode` (`Theme.of(this).brightness == Brightness.dark`) and `context.isGlassMode` (`palette.isGlass`).
- **Glass backdrop:** each top-level screen wraps its `Scaffold` in `FinRouteGlassBackdrop`. This applies to the ledger shell, welcome, login, archive, change history, periods, close period, the widget gallery and `AppLockGate`. In Glass mode the scaffold uses `backgroundColor: Colors.transparent`, and the AppBar uses `backgroundColor: Colors.transparent` + `flexibleSpace: FinRouteGlassAppBarBackground()`. In Normal mode the scaffold background is `p.canvas`. `FinRouteGlassBackdrop` always keeps the same `Stack` slot structure (`[backdrop-or-SizedBox.shrink(), child]`), so toggling Normal ↔ Glass never unmounts the Scaffold or resets scroll or form state.

#### 2.2.5 Theme-switching UX

There are three entry points:

1. **`ThemeModeButton`** (`lib/core/widgets/aurora_widgets.dart`): a 32×32 circular one-tap Light/Dark toggle placed in AppBar actions. It appears on the ledger shell (between the sync pill and `LanguageToggle`, separated by `SizedBox(width: 6)`), the login screen, the welcome screen and the widget gallery.
   - Icon: shows `LucideIcons.sun` when dark (meaning "switch to light") and `LucideIcons.moon` when light. Size 15.5. Colour `AppColors.champagneLight` (`#FBBF24`) when dark, `p.accent` when light. `key: ValueKey<bool>(isDark)`.
   - Animation: `AnimatedSwitcher` 240 ms (`Duration.zero` under reduce-motion) with `RotationTransition(turns: Tween(0.78 → 1))` wrapping a `FadeTransition`.
   - Normal chrome: `Material(color: p.surfaceSubtle, shape: CircleBorder(side: BorderSide(color: p.rule)))` + `InkWell(customBorder: CircleBorder())`.
   - Glass chrome: `FinRouteGlassPill(borderRadius: 999, elevated: false)` → transparent `Material` → `InkWell`.
   - Tooltip: `'Switch to light theme'` / `'Switch to dark theme'`. On tap: `HapticFeedback.selectionClick()`, then `cubit.toggle()`.
   - If no `ThemeCubit` is available (an isolated test), the button renders `SizedBox.shrink()`. Every theme widget uses this try/catch around `context.watch` pattern.
2. **More tab → "Preferences & account" / "ప్రాధాన్యతలు & ఖాతా"** (`ledger_shell_screen.dart`). A `FinRouteGroupedCard(dividerIndent: 64)` lists, in order: `_InlineThemeRow`, `_InlineSurfaceStyleRow`, `_InlinePrivacyRow`, `_InlineAppLockRow`, then lender details, guide, password (if available) and the debug-only widget gallery. Each inline row is laid out as `Padding(h14, v11)` → `Row[FinRouteIconBadge(iconSize 17.5), SizedBox(12), Expanded(Column[title, SizedBox(2), subtitle]), SizedBox(8), FinRouteSegmentedControl(height: 34)]`. The title uses `bodyMedium` at fontSize 14, w700, `p.ink`; the subtitle uses `bodySmall` at fontSize 11.5, `p.slateMuted`; both are single-line with ellipsis.

   | Row | Badge icon / colour / bg | Title EN / TE | Subtitle | Segments (value: label EN/TE, icon) |
   |---|---|---|---|---|
   | Theme | dark: `moon`, `AppColors.champagneLight` on `p.waitingSoft`; light: `sun`, `p.accent` on `p.accentSoft` | Theme / యాప్ థీమ్ | One of the four look names in 2.1 (Platinum Light, Obsidian Dark, Daylight Glass, Midnight Glass, plus Telugu) | `ThemeMode.light`: Light/లైట్, `sun`; `ThemeMode.dark`: Dark/డార్క్, `moon` → `setThemeMode` |
   | UI style | glass: `sparkles`, `p.accent` on `p.accentSoft`; normal: `layers`, `p.violet` on `p.villageTint` | UI style / UI శైలి | Liquid Glass / లిక్విడ్ గ్లాస్, or Classic / సాధారణ | `normal`: Normal/సాధారణ, `layers`; `glass`: Glass/గ్లాస్, `sparkles` → `setSurfaceStyle` |
   | Privacy | hidden: `eyeOff`, `p.waiting` on `p.waitingSoft`; shown: `eye`, `p.paid` on `p.paidSoft` | Privacy mode / ప్రైవసీ మోడ్ | Totals masked / మొత్తాలు దాచబడ్డాయి, or Totals visible / మొత్తాలు కనిపిస్తాయి | `false`: Show/చూపు, `eye`; `true`: Hide/దాచు, `eyeOff` → `setEnabled` |

3. **Widget gallery** (debug only, `widget_gallery_screen.dart`): has a `ThemeModeButton` plus a Normal/Glass `FinRouteSegmentedControl<UiSurfaceStyle>`.

**`FinRouteSegmentedControl<T>`** (`finroute_surface_kit.dart`) is the shared switch used above.
- Params: `options`, `selectedValue`, `onChanged`, `expand = false`, `height = 40`.
- Track: `padding: all(3)`, radius `AppRadii.button` (12). Normal track is `p.surfaceSubtle` with a `p.rule` border. Glass track is a `FinRouteGlassPill(tintColor: p.surfaceSubtle, elevated: false)`.
- Selected thumb: an `AnimatedContainer` (210 ms, `easeOutCubic`; zero under reduce-motion) with radius `AppRadii.sm - 3` = 9 and shadow `AppColors.pillShadow`. Fill is `p.surface` in Normal. In Glass it is white at alpha 0.22 (dark) or 0.86 (light), with a white border at alpha 0.42 (dark) or 0.95 (light).
- Segment padding: h10, or h6 when `expand`. With `expand`, the label sits inside `Flexible`/`FittedBox(scaleDown)`.
- Label: `labelSmall` at fontSize 12; `p.accent` w700 when selected, `p.slate` w500 otherwise. Icon size 14.5 in the same colour, followed by a 5px gap.
- Tapping an unselected segment fires `HapticFeedback.selectionClick()` and then `onChanged`.

### 2.3 Color palette

Hex values are written `0xAARRGGBB`, exactly as declared. Approximate alpha percentages are given for translucent values.

#### 2.3.1 `AppColors` — static constants (`abstract final class AppColors`)

These are fixed brand constants. Normal-mode widgets mostly read the adaptive `AppPalette` instead (2.3.2). `AppColors` is used directly for the theme-independent vault/gold hero surfaces, charts, snackbars and the date-picker header.

**Light platinum neutrals**

| Constant | Value | Role |
|---|---|---|
| `ink` | `0xFF0B1120` | Deep obsidian ink; primary text (light) |
| `inkSecondary` | `0xFF334155` | Secondary text |
| `slate` | `0xFF64748B` | Muted text / icons |
| `slateMuted` | `0xFF94A3B8` | Captions, hints |
| `porcelain` | `0xFFF3F5F9` | Platinum-frost canvas |
| `paper` | `= porcelain` | Alias |
| `surface` | `0xFFFFFFFF` | Cards |
| `surfaceSubtle` | `0xFFE9EEF6` | Subtle fills, segmented tracks |
| `surfaceInput` | `0xFFF5F7FB` | Input fill |
| `rule` | `0xFFE2E8F2` | Hairline dividers / card borders |
| `ruleStrong` | `0xFFCBD5E1` | Input borders, outlines |

**Enterprise Sapphire & ocean sky (primary)**

| Constant | Value | Role |
|---|---|---|
| `royalIndigo` | `0xFF1D4ED8` | Primary brand accent (Sapphire) |
| `royalIndigoDark` | `0xFF1E3A8A` | Pressed / on-container text |
| `royalIndigoSoft` | `0xFFEFF6FF` | Soft accent fill |
| `royalIndigoBorder` | `0xFFBFDBFE` | Accent border |
| `auroraViolet` | `0xFF0284C7` | Secondary (sky-600) |
| `auroraCyan` | `0xFF38BDF8` | Chart accent (sky-400) |
| `auroraMagenta` | `0xFF3B82F6` | Blue-500 accent |
| `heritageEmerald`, `emeraldDeep`, `emeraldSoft`, `emeraldBorder` | `= royalIndigo`, `royalIndigoDark`, `royalIndigoSoft`, `royalIndigoBorder` | Legacy brand aliases (they now point at sapphire, despite the names) |
| `routeBlue`, `routeBlueDark`, `routeBlueSoft`, `routeBlueBorder` | same four sapphire values | Aliases |

**Sovereign champagne / amber accent**

| Constant | Value |
|---|---|
| `champagne` | `0xFFD97706` |
| `champagneDark` | `0xFFB45309` |
| `champagneLight` | `0xFFFBBF24` (sun icon in dark mode; outflow figures on the vault) |
| `champagneSoft` | `0xFFFFFBEB` |
| `champagneBorder` | `0xFFFDE68A` |

**Obsidian vault & champagne gold (hero cards; identical in every theme)**

| Constant | Value | Role |
|---|---|---|
| `vaultDark` | `0xFF0E1015` | Vault base; snackbar bg (light); chart tooltips; date-picker header |
| `vaultMid` | `0xFF1A1E26` | Vault mid tone |
| `vaultSurface` | `0x14FFFFFF` (white about 8%) | Inner tiles / buttons on the vault |
| `vaultBorder` | `0x36E8CA86` (gold about 21%) | Inner tile borders, dividers on the vault |
| `vaultTopSheen` | `0x88F6E2B3` (about 53%) | Top sheen highlight |
| `vaultMuted` | `0xFFC2C8D4` | Muted labels on the vault |
| `vaultEmerald` | `0xFF4ADE80` | Positive figures on the vault; snackbar action colour; bar-chart gradient top |
| `vaultSky` | `0xFFEED296` | Pale gold accent |
| `goldHighlight` | `0xFFF6E2B3` | Gold-foil highlight (privacy toggle "hidden" icon, % badge text) |
| `goldMid` | `0xFFD6AE60` | Gold mid |
| `goldDeep` | `0xFF966F2C` | Gold shadow |

**Money semantics**

| Group | Constants |
|---|---|
| Paid / money in / synced (Treasury Emerald) | `paid 0xFF059669`, `paidBright 0xFF10B981`, `paidDark 0xFF047857`, `paidSoft 0xFFECFDF5`, `paidBorder 0xFFA7F3D0` |
| Active / pending sync / renewal (Sovereign Amber) | `waiting 0xFFD97706`, `waitingDark 0xFFB45309`, `waitingSoft 0xFFFFFBEB`, `waitingBorder 0xFFFDE68A` |
| Due / error / destructive (Institutional Crimson) | `danger 0xFFE11D48`, `dangerDark 0xFFBE123C`, `dangerSoft 0xFFFFF1F2`, `dangerBorder 0xFFFECDD3` |
| Village / secondary steel-cyan | `cycleIndigo 0xFF0369A1`, `cycleIndigoDark 0xFF0C4A6E`, `cycleIndigoSoft 0xFFF0F9FF`, `cycleIndigoBorder 0xFFBAE6FD` |

**Gradients**

| Constant | begin → end | stops | colours |
|---|---|---|---|
| `vaultGradient` | topLeft → bottomRight | 0.0, 0.46, 1.0 | `0xFF14161D`, `0xFF1E222C`, `0xFF0D0F14` |
| `profileCardGradient` (obsidian carbon card face) | topLeft → bottomRight | 0.0, 0.44, 0.78, 1.0 | `0xFF15171F`, `0xFF21242E`, `0xFF17181E`, `0xFF0E1015` |
| `glassVaultGradient` (Glass Dark hero, smoked black diamond) | topLeft → bottomRight | 0.0, 0.46, 1.0 | `0x52121A2B` (32%), `0x361E2C45` (21%), `0x570B101C` (34%) |
| `glassLightVaultGradient` (Glass Light hero, smoked titanium) | topLeft → bottomRight | 0.0, 0.46, 1.0 | `0x9E0F172A` (62%), `0x821E2B44` (51%), `0xA60B1120` (65%) |
| `goldRimGradient` (beveled metallic frame) | topLeft → bottomRight | 0.0, 0.28, 0.62, 1.0 | `0xFFF6E2B3`, `0xFFC89B4B`, `0xFF524021`, `0xFFE5C47E` |
| `goldBarGradient` (progress bars, crest) | default (centerLeft → centerRight) | none | `0xFFC59643`, `0xFFF6E2B3` |
| `primaryActionGradient` | topLeft → bottomRight | none | `0xFF2563EB`, `0xFF1D4ED8` |

**Shadows** (`List<BoxShadow>`; spread is always 0)

| Constant | Layers (colour, blur, offset) |
|---|---|
| `cardShadow` | `0x0A0B1120` blur 16 (0,4) + `0x050B1120` blur 2 (0,1) |
| `glassLightShadow` | `0x120F172A` blur 18 (0,6) |
| `glassDarkShadow` | `0x47000000` blur 20 (0,8) |
| `heroShadow` | `0x36081022` blur 28 (0,12) + `0x140F172A` blur 6 (0,2) |
| `pillShadow` | `0x120B1120` blur 8 (0,2) |
| `primaryButtonShadow` | `0x331D4ED8` blur 14 (0,5) |
| `navShadow` | `0x160B1120` blur 20 (0,−4) |

#### 2.3.2 `AppPalette` — the adaptive `ThemeExtension<AppPalette>`

There are 44 fields (2 bools, 41 colours, 1 shadow list) and four `static const` instances. `copyWith` covers every field. `lerp` uses `Color.lerp` on every colour, while `isDark`, `isGlass` and `cardShadow` switch at `t < 0.5`. If `other` is not an `AppPalette`, `lerp` returns `this`.

| Field | `light` (Platinum) | `dark` (Obsidian) | `glassLight` (Daylight Crystal) | `glassDark` (Midnight Smoked) |
|---|---|---|---|---|
| `isDark` | false | true | false | true |
| `isGlass` | false | false | true | true |
| `canvas` | `0xFFF3F5F9` | `0xFF070A12` | `0xFFDCE5F2` | `0xFF04060B` |
| `surface` | `0xFFFFFFFF` | `0xFF0F1523` | `0x52FFFFFF` (32%) | `0x1FFFFFFF` (12%) |
| `surfaceSubtle` | `0xFFE9EEF6` | `0xFF161F33` | `0x45FFFFFF` (27%) | `0x1CFFFFFF` (11%) |
| `surfaceInput` | `0xFFF5F7FB` | `0xFF0B101C` | `0x54FFFFFF` (33%) | `0x210B101C` (13%) |
| `rule` | `0xFFE2E8F2` | `0xFF1E293E` | `0xB8FFFFFF` (72%) | `0x36FFFFFF` (21%) |
| `ruleStrong` | `0xFFCBD5E1` | `0xFF2D3C59` | `0x8894A8C4` (53%) | `0x52FFFFFF` (32%) |
| `ink` | `0xFF0B1120` | `0xFFF8FAFC` | `0xFF090F1E` | `0xFFF8FAFC` |
| `inkSecondary` | `0xFF334155` | `0xFFCBD5E1` | `0xFF233046` | `0xFFDCE4F0` |
| `slate` | `0xFF64748B` | `0xFF94A3B8` | `0xFF44546D` | `0xFFA6B4CA` |
| `slateMuted` | `0xFF94A3B8` | `0xFF64748B` | `0xFF667792` | `0xFF7D8DA6` |
| `accent` | `0xFF1D4ED8` | `0xFF3B82F6` | `0xFF1D4ED8` | `0xFF60A5FA` |
| `accentDark` | `0xFF1E3A8A` | `0xFF93C5FD` | `0xFF1E3A8A` | `0xFFBFDBFE` |
| `accentSoft` | `0xFFEFF6FF` | `0xFF132240` | `0x66DBEAFE` (40%) | `0x472563EB` (28%) |
| `accentBorder` | `0xFFBFDBFE` | `0xFF24437E` | `0xB393C5FD` (70%) | `0x8060A5FA` (50%) |
| `violet` (secondary) | `0xFF0284C7` | `0xFF38BDF8` | `0xFF0284C7` | `0xFF38BDF8` |
| `paid` | `0xFF059669` | `0xFF10B981` | `0xFF059669` | `0xFF10B981` |
| `paidDark` | `0xFF047857` | `0xFF6EE7B7` | `0xFF047857` | `0xFF6EE7B7` |
| `paidSoft` | `0xFFECFDF5` | `0xFF09271F` | `0x66D1FAE5` (40%) | `0x45059669` (27%) |
| `paidBorder` | `0xFFA7F3D0` | `0xFF145340` | `0xBD6EE7B7` (74%) | `0x8034D399` (50%) |
| `paidRowTint` | `0xFFF3FDF8` | `0xFF0A1D1B` | `0x5410B981` (33%) | `0x38059669` (22%) |
| `waiting` | `0xFFD97706` | `0xFFF59E0B` | `0xFFD97706` | `0xFFF59E0B` |
| `waitingDark` | `0xFFB45309` | `0xFFFCD34D` | `0xFFB45309` | `0xFFFDE68A` |
| `waitingSoft` | `0xFFFFFBEB` | `0xFF281E0B` | `0x70FEF3C7` (44%) | `0x47D97706` (28%) |
| `waitingBorder` | `0xFFFDE68A` | `0xFF574014` | `0xBDFCD34D` (74%) | `0x80FBBF24` (50%) |
| `danger` | `0xFFE11D48` | `0xFFFB7185` | `0xFFE11D48` | `0xFFFB7185` |
| `dangerDark` | `0xFFBE123C` | `0xFFFDA4AF` | `0xFFBE123C` | `0xFFFECDD3` |
| `dangerSoft` | `0xFFFFF1F2` | `0xFF2B121D` | `0x70FFE4E8` (44%) | `0x47E11D48` (28%) |
| `dangerBorder` | `0xFFFECDD3` | `0xFF6B2038` | `0xBDFDA4AF` (74%) | `0x80FB7185` (50%) |
| `villageTint` | `0xFFF0F9FF` | `0xFF0E2133` | `0x66E0F2FE` (40%) | `0x450284C7` (27%) |
| `villageText` | `0xFF0369A1` | `0xFF7DD3FC` | `0xFF0369A1` | `0xFF7DD3FC` |
| `dockBackground` | `0xFAFFFFFF` (98%) | `0xF50B101C` (96%) | `0x4AFFFFFF` (29%) | `0x24FFFFFF` (14%) |
| `dockBorder` | `0xFFD8E1EE` | `0x28FFFFFF` (16%) | `0xFFFFFFFF` | `0x66FFFFFF` (40%) |
| `shimmerBase` | `0xFFE6ECF5` | `0xFF161F33` | `0x75D6E1F0` (46%) | `0x33FFFFFF` (20%) |
| `shimmerHighlight` | `0xFFF8FAFC` | `0xFF24314F` | `0xCCFFFFFF` (80%) | `0x4DFFFFFF` (30%) |
| `cardShadow` | `AppColors.cardShadow` | `[0x4A000000 blur 20 (0,8)]` | `AppColors.glassLightShadow` | `AppColors.glassDarkShadow` |
| `glassSurface` | `0xFFFFFFFF` | `0xFF0F1523` | `0x4DFFFFFF` (30%) | `0x1CFFFFFF` (11%) |
| `glassBorder` | `0xFFE2E8F2` | `0xFF1E293E` | `0xFAFFFFFF` (98%) | `0x52FFFFFF` (32%) |
| `glassHighlight` | `0x00FFFFFF` | `0x00FFFFFF` | `0xFFFFFFFF` | `0xA6FFFFFF` (65%) |
| `glassAppBar` | `0xFFFFFFFF` | `0xFF0F1523` | `0x52FFFFFF` (32%) | `0x47090D18` (28%) |
| `sheetSurface` | `0xFFFFFFFF` | `0xFF0F1523` | `0xA6F4F8FE` (65%) | `0x960C111E` (59%) |

Notes:
- In Normal mode the `glass*` fields simply repeat the opaque surface and rule values, so glass-aware widgets degrade cleanly.
- Fallback: `context.palette` returns `AppPalette.light` when no extension is present.

#### 2.3.3 Semantic status mapping (as used by widgets)

| Domain state | Foreground | Background | Dot / accent | Source |
|---|---|---|---|---|
| `LoanStatusTone.active` | `waitingDark` | `waitingSoft` | `waiting` | `StatusPill` (`status_pill.dart`) |
| `LoanStatusTone.paidOff` | `paidDark` | `paidSoft` | `paid` | 〃 |
| `LoanStatusTone.archived` | `slate` | `surfaceSubtle` | `slateMuted` | 〃 |
| `LoanStatusTone.deleted` | `dangerDark` | `dangerSoft` | `danger` | 〃 |
| `SyncVisualState.saved` | `paidDark` | `paidSoft` | `paid` | `SyncStatusPill` |
| `SyncVisualState.syncing` / `.waiting` | `waitingDark` | `waitingSoft` | `waiting` | 〃 |
| `SyncVisualState.attention` | `dangerDark` | `dangerSoft` | `danger` | 〃 |
| Paid row in the ledger grid | row tint `paidRowTint` | | | ledger table |
| Net cash < 0 | `danger` value + dot | | | `RuledSummaryPanel` |
| Positive delta / negative delta chip | `paidDark` on `paidSoft` (border `paidBorder`) / `waitingDark` on `waitingSoft` (border `waitingBorder`) | | | `WeeklyCollectionTrendCard` |

`StatusPill` chrome: `padding h8 v3`, radius `AppRadii.badge`. In Glass mode it becomes a glass pill with `rimTint: dotColor` at alpha 0.55 (dark) or 0.72 (light), and the dot gets a glow at alpha 0.35 (dark) or 0.24 (light).

There is no separate "partial" or "overdue" colour. Those states reuse the `waiting` (amber) and `danger` (crimson) families.

#### 2.3.4 Chart colours (`fl_chart`, in `aurora_widgets.dart`)

| Chart | Element | Value |
|---|---|---|
| `WeeklyCollectionTrendCard` (`LineChart`, height 100, animation 350 ms) | Line | `isCurved: true`, `curveSmoothness: 0.32`, `barWidth: 2.8`, round caps; gradient `[AppColors.royalIndigo, AppColors.auroraCyan, AppColors.paidBright]` |
| | Dots | last point: radius 4.5, colour `paidBright`; others: radius 3, colour `auroraCyan`; stroke 2 in `p.surface` |
| | Area | vertical gradient from `p.accent` at alpha 0.26 (dark) or 0.16 (light) to `p.paid` at alpha 0.01 |
| Both charts | Grid | horizontal lines only, `p.rule`, width 1, `dashArray [3, 4]`, 2 intervals (`topY = max × 1.2`, or 1000 when empty) |
| | Axes | left: reserved 42, `labelSmall` 9.5 in `p.slateMuted`; bottom: "Week N" shortened to "WN", 10 in `p.slateMuted` |
| | Tooltip | bg `AppColors.vaultDark`, radius 10, white text w700 (11.5 line / 11 bar) |
| `CashFlowOverviewChart` (`BarChart`, height 112, animation 350 ms, last 6 weeks) | Inflow rod | width 12, top radius 6, gradient bottom→top `[AppColors.paid, AppColors.vaultEmerald]` |
| | Outflow rod | width 12, top radius 6, solid `p.waiting`; `barsSpace: 4` |
| | Legend | 7×7 dots in `p.paid` (inflow) and `p.waiting` (outflow), `labelSmall` 10 |

#### 2.3.5 Fixed overlay colours (in `AppTheme` and the glass widgets)

| Use | Value |
|---|---|
| Bottom-sheet modal barrier (dark) | `0xAD02040A` (68%) |
| Bottom-sheet modal barrier (light) | `0x660B1120` (40%) |
| SnackBar bg (dark) | `0xFF17233B` |
| SnackBar bg (light) | `AppColors.vaultDark` `0xFF0E1015` |
| Glass AppBar gradient (top→bottom, stops 0, 0.72, 1), dark | `0x80070B14`, `0x5C0B1221`, `0x47131E33` |
| Glass AppBar gradient, light | `0x78FFFFFF`, `0x52FFFFFF`, `0x3DFFFFFF` |
| Glass AppBar bottom border | white at alpha 0.24 (dark) or 0.94 (light), plus a 0.6px hairline of `0x2893C5FD` (dark) or `0x160F172A` (light) |
| Glass backdrop base gradient (topLeft→bottomRight, stops 0, 0.42, 0.78, 1), dark | `0xFF0A0F1A`, `0xFF04060B`, `0xFF070C15`, `0xFF030509` |
| Glass backdrop base gradient, light | `0xFFDCE5F2`, `0xFFCFDCEE`, `0xFFE3EBF6`, `0xFFC4D3E8` |
| Glass backdrop ribbons | Monochrome titanium radial and ribbon shapes drawn over the base. Blues and greys such as `0xFF3E5985` @0.46, `0xFF4F6F9E` @0.52 and `0xFF8AA8D4` @0.36 (dark), and `0xFFAABBD4` @0.54, `0xFF8FA5C6` @0.64 and `0xFFDFE7F4` @0.36 (light). Full painter detail belongs to the widgets section (`_LiquidGlassBackdropPainter`). |
| Glass pill elevation shadow | `0x33000000` (dark) or `0x0E0F172A` (light), blur 12, (0,4) |
| Dock outer shadow | dark `0x52000000`; glass-light `0x180F172A`; normal-light `0x1C0B1120`; blur 20, (0,8) |
| Dock lens droplet (glass) | vertical gradient (stops 0, 0.48, 1): white at 0.30/0.14/0.20 (dark) or 0.96/0.66/0.84 (light); border white at 0.44 (dark) or 0.98 (light), width 1.25; shadow `0x38000000` / `0x140F172A` blur 8 (0,2) |
| Splash palette (`launch_screen.dart`) | `_obsidianDeep 0xFF0B0E14`, `_obsidianSpotlight 0xFF161C29`, `_champagneHighlight 0xFFF6E2B3`, `_champagneGold 0xFFDFBA72`, `_champagneAntique 0xFFA77E36`, `_ivoryTitle 0xFFF7F8FA`, `_platinumMist 0xFFA4AFC3`, `_mutedSlate 0xFF6F7B91` |

### 2.4 Typography

#### 2.4.1 Font families & assets

Both families are bundled offline in `pubspec.yaml` (`flutter.fonts`). No Google Fonts are fetched at runtime.

| Family | Weight → file |
|---|---|
| `Inter` (`AppTypography.englishFont`) | 400 `assets/fonts/Inter-Regular.ttf`; 500 `Inter-Medium.ttf`; 600 `Inter-SemiBold.ttf`; 700 `Inter-Bold.ttf` |
| `NotoSansTelugu` (`AppTypography.teluguFont`) | 400 `assets/fonts/NotoSansTelugu-Regular.ttf`; 500 `-Medium.ttf`; 600 `-SemiBold.ttf`; 700 `-Bold.ttf` |

- `flutter.assets` also lists `assets/finroute_logo.png`, `assets/finroute_emblem.png`, `assets/fonts/NotoSansTelugu-Regular.ttf`, `assets/fonts/NotoSansTelugu-Bold.ttf`, `assets/fonts/Inter-Regular.ttf` and `assets/fonts/Inter-Bold.ttf`. The four font files are listed redundantly as raw assets, presumably so the PDF exporter can load them as bytes.
- `assets/fonts/NotoSansTelugu-OFL.txt` (the licence) is in the folder but is not declared in `pubspec.yaml`.
- `uses-material-design: true`, `generate: true` (gen-l10n).

#### 2.4.2 Locale logic

```dart
static String primaryFamily(Locale l) => l.languageCode == 'te' ? 'NotoSansTelugu' : 'Inter';
static List<String> fallbackFamilies(Locale l) => l.languageCode == 'te' ? const ['Inter'] : const ['NotoSansTelugu'];
```

- In English, Inter is primary and NotoSansTelugu is the fallback, so Telugu borrower names still render. In Telugu it is the other way round.
- `ThemeData.fontFamily` and `ThemeData.fontFamilyFallback` are set the same way, so styles outside the custom scale also follow the locale.
- **Telugu adjustments:**
  - `letterSpacing` is forced to `0` for every theme style; negative tracking breaks Telugu conjuncts.
  - Line heights are taller: body 1.42 (EN 1.38), headings 1.28 (EN 1.20).
  - The headline and title sizes are 1px smaller.

#### 2.4.3 `AppTypography.textTheme(locale, {bool dark})`

Every style is built by `base(...)` as `TextStyle(fontFamily, fontFamilyFallback, fontSize, fontWeight, height, color: color ?? palette.ink, letterSpacing: isTelugu ? 0 : letterSpacing, fontFeatures: tabular ? [FontFeature.tabularFigures()] : null)`.

Here `palette = dark ? AppPalette.dark : AppPalette.light`. The text theme always uses the **Normal** palette's ink and slate, even in Glass mode: the glass-only ink values `0xFF090F1E` and `0xFFDCE4F0` are not used in the default text colours. Widgets that need them read `context.palette` explicitly.

| Style | Size EN / TE | Weight | Height EN / TE | Letter spacing (EN; TE = 0) | Colour | Tabular |
|---|---|---|---|---|---|---|
| `displaySmall` | 26 / 26 | w700 | 1.20 / 1.28 | −0.5 | ink | ✔ |
| `headlineMedium` | 21 / 20 | w700 | 1.20 / 1.28 | −0.35 | ink | |
| `headlineSmall` | 18 / 17 | w700 | 1.20 / 1.28 | −0.2 | ink | |
| `titleLarge` | 17 / 16 | w700 | 1.20 / 1.28 | −0.15 | ink | |
| `titleMedium` | 15 | w600 | 1.38 / 1.42 | none | ink | |
| `titleSmall` | 13.5 | w600 | 1.38 / 1.42 | none | ink | |
| `bodyLarge` | 15 | w400 | 1.38 / 1.42 | none | ink | |
| `bodyMedium` | 13.5 | w400 | 1.38 / 1.42 | none | ink | |
| `bodySmall` | 12 | w400 | 1.38 / 1.42 | none | **slate** | |
| `labelLarge` | 14 | w600 | 1.2 | none | ink | |
| `labelMedium` | 12 | w600 | 1.3 | none | **slate** | |
| `labelSmall` | 11 | w600 | 1.25 | none | **slate** | |

`displayLarge`, `displayMedium` and `headlineLarge` are not set; they fall back to the Material 3 defaults with the locale font family applied.

#### 2.4.4 Rupee amounts — `AppTypography.amount(context, {fontSize = 16, fontWeight = w700, Color? color})`

```dart
TextStyle(
  fontFamily: 'Inter',                       // always Inter digits, even in Telugu
  fontFamilyFallback: fallbackFamilies(locale), // locale from Localizations.maybeLocaleOf(context) ?? 'en'
  fontSize: fontSize, fontWeight: fontWeight,
  height: 1.15,
  color: color ?? context.palette.ink,
  letterSpacing: -0.3,                       // not zeroed for Telugu
  fontFeatures: const [FontFeature.tabularFigures()],
)
```

`AnimatedRupeeText` (`finroute_surface_kit.dart`) uses it with a default size of 26 and weight w700. Hero balances are drawn at 28.

Common inline overrides seen across the UI:
- Preference row titles: `bodyMedium` 14 w700.
- Subtitles: `bodySmall` 11.5.
- Segment labels: `labelSmall` 12.
- Input error text: `bodySmall` 11.5.

### 2.5 Spacing, radii, elevation, borders & sizes

#### 2.5.1 `AppSpacing` (4-pt scale)

| Token | Value |
|---|---|
| `xxs` | 2 |
| `xs` | 4 |
| `sm` | 8 |
| `md` | 12 |
| `lg` | 16 |
| `xl` | 24 |
| `xxl` | 32 |
| `minTouchTarget` | 48 (Material/WCAG minimum; button min height) |
| `screenPadding` | 16 (horizontal gutter on compact phones) |

#### 2.5.2 `AppRadii`

| Token | Value | `BorderRadius` preset |
|---|---|---|
| `xs` | 8 | none |
| `sm` | 12 | `input`, `button` = `circular(12)` |
| `md` | 18 | `card` = `circular(18)` |
| `heroRadius` | 22 | `hero` = `circular(22)` |
| `lg` | 22 | `dialog` = `circular(22)` |
| `sheet` | 28 | `bottomSheet` = `BorderRadius.vertical(top: Radius.circular(28))` (const) |
| `full` | 999 | `badge` = `circular(999)` (pills/stadiums) |

The presets other than `bottomSheet` are `static final`, not const.

Derived and component radii used elsewhere:
- Segmented thumb: `sm - 3` = 9.
- Checkbox: 4.
- `VaultPrivacyToggleButton`: 11.
- Chart tooltips: 10.
- Chart bar tops: 6.
- **Glass cards:** `FinRouteGlassSurface` replaces the default `AppRadii.card` (18) with **24**.
- Dock: 32 (glass) / 26 (normal). Dock lens: 26.

#### 2.5.3 Elevation, borders, sizes

| Item | Value |
|---|---|
| Elevation | AppBar 0 (`scrolledUnderElevation` 0); Card 0; FilledButton 0; Dialog 0; PopupMenu 8; SnackBar 8. Depth comes from the custom `BoxShadow` lists, not Material elevation. |
| Surface tint | `Colors.transparent` on AppBar, Card, PopupMenu, BottomSheet, Dialog and DatePicker (no M3 tonal tint) |
| Border widths | default hairline 1; focused or focused-error input 1.7; checkbox side 1.4; date-picker today border 1.4; glass pill optical stroke 1.35; dock optical stroke 1.6; dock lens border 1.25; glass AppBar hairline 0.6 |
| Divider | thickness 1, space 1 |
| AppBar | `toolbarHeight` 56, `titleSpacing` 16 (`AppSpacing.lg`; the ledger shell overrides it to 14) |
| Icon sizes | AppBar circular toggles 15.5 (in 32×32); preference badges 17.5; segment icons 14.5; chart header icon 14 (in a 28×28 tile, radius 8); privacy toggle icon 15.5 |
| Control sizes | `ThemeModeButton` 32×32; `VaultPrivacyToggleButton` default 34 (28 inside hero panels); segmented control height default 40 (34 in preference rows); dock height 64 (glass) / 62 (normal), outer padding LTRB 14, 0, 14, 10, inner padding 5 |

### 2.6 `ThemeData` construction (`AppTheme._build`)

#### 2.6.1 Top level

```dart
ThemeData(
  useMaterial3: true,
  brightness: dark ? Brightness.dark : Brightness.light,
  colorScheme: colorScheme,
  extensions: [palette],
  scaffoldBackgroundColor: palette.canvas,
  canvasColor: palette.surface,
  fontFamily: AppTypography.primaryFamily(locale),
  fontFamilyFallback: AppTypography.fallbackFamilies(locale),
  textTheme: AppTypography.textTheme(locale, dark: dark),
  /* component themes below */
)
```

#### 2.6.2 `ColorScheme.fromSeed(seedColor: palette.accent, brightness, …)` — explicit overrides

| Field | Value | Light | Dark | Glass Light | Glass Dark |
|---|---|---|---|---|---|
| `primary` | `palette.accent` | `#1D4ED8` | `#3B82F6` | `#1D4ED8` | `#60A5FA` |
| `onPrimary` | `Colors.white` | | | | |
| `primaryContainer` | `accentSoft` | `#EFF6FF` | `#132240` | `0x66DBEAFE` | `0x472563EB` |
| `onPrimaryContainer` | `accentDark` | `#1E3A8A` | `#93C5FD` | `#1E3A8A` | `#BFDBFE` |
| `secondary` | `violet` | `#0284C7` | `#38BDF8` | `#0284C7` | `#38BDF8` |
| `onSecondary` | `Colors.white` | | | | |
| `secondaryContainer` | `villageTint` | `#F0F9FF` | `#0E2133` | `0x66E0F2FE` | `0x450284C7` |
| `onSecondaryContainer` | `villageText` | `#0369A1` | `#7DD3FC` | `#0369A1` | `#7DD3FC` |
| `error` | `danger` | `#E11D48` | `#FB7185` | `#E11D48` | `#FB7185` |
| `onError` | `Colors.white` | | | | |
| `errorContainer` | `dangerSoft` | see 2.3.2 | | | |
| `onErrorContainer` | `dangerDark` | see 2.3.2 | | | |
| `surface` | `palette.surface` | `#FFFFFF` | `#0F1523` | `0x52FFFFFF` | `0x1FFFFFFF` |
| `onSurface` | `ink` | | | | |
| `onSurfaceVariant` | `slate` | | | | |
| `outline` | `ruleStrong` | | | | |
| `outlineVariant` | `rule` | | | | |

All other roles (tertiary, `surfaceContainer*`, `inverseSurface`, `inversePrimary`, `shadow`, `scrim`, `surfaceTint` and so on) are generated by `fromSeed`'s default `DynamicSchemeVariant.tonalSpot` from the accent seed.

#### 2.6.3 Component themes

| Theme | Exact values |
|---|---|
| `appBarTheme` | `backgroundColor: glass ? palette.glassAppBar : palette.surface`; `foregroundColor: ink`; `elevation 0`; `scrolledUnderElevation 0`; `surfaceTintColor: transparent`; `toolbarHeight 56`; `titleSpacing 16`; `centerTitle: false`; `titleTextStyle: textTheme.titleLarge`; `systemOverlayStyle: SystemUiOverlayStyle(statusBarColor: transparent, statusBarIconBrightness: dark ? light : dark, systemNavigationBarColor: palette.canvas, systemNavigationBarIconBrightness: dark ? light : dark)`; `shape: Border(bottom: BorderSide(color: glass ? glassBorder : rule))` (1px) |
| `cardTheme` (`CardThemeData`) | `color: surface`; `elevation 0`; `margin: EdgeInsets.zero`; `surfaceTintColor: transparent`; `shape: RoundedRectangleBorder(borderRadius: AppRadii.card /*18*/, side: BorderSide(color: rule))` |
| `popupMenuTheme` | `color: surface`; `surfaceTintColor: transparent`; `elevation 8`; shape radius 18, side `rule`; `textStyle: bodyMedium` |
| `dividerTheme` | `color: rule`, `thickness 1`, `space 1` |
| `inputDecorationTheme` | `filled: true`; `fillColor: surfaceInput`; `isDense: true`; `contentPadding: symmetric(h14, v14)`; `hintStyle: bodyMedium` in `slateMuted`; `labelStyle: labelMedium` in `inkSecondary`; `errorStyle: bodySmall` in `danger`, fontSize 11.5. Borders are all `OutlineInputBorder(borderRadius: AppRadii.input /*12*/)`: `border` and `enabledBorder` → `ruleStrong` 1px; `focusedBorder` → `accent` 1.7; `errorBorder` → `danger` 1px; `focusedErrorBorder` → `danger` 1.7 |
| `checkboxTheme` | `shape: RoundedRectangleBorder(circular(4))`; `side: BorderSide(ruleStrong, width 1.4)`; `fillColor`: `accent` when `WidgetState.selected`, otherwise transparent. The check colour is the M3 default. |
| `filledButtonTheme` | `backgroundColor: accent`; `foregroundColor: white`; `minimumSize: Size(64, 48)`; `padding: symmetric(h16, v12)`; shape radius 12; `textStyle: labelLarge`; `elevation 0` |
| `outlinedButtonTheme` | `foregroundColor: ink`; `backgroundColor: surface`; `minimumSize: Size(64, 48)`; `padding: h16 v12`; `side: BorderSide(ruleStrong)`; radius 12; `textStyle: labelLarge` |
| `textButtonTheme` | `foregroundColor: accent`; `minimumSize: Size(44, 40)`; `padding: symmetric(h: 10 /*sm+2*/, v: 6 /*xs+2*/)`; radius 12; `textStyle: labelLarge` |
| `chipTheme` | `backgroundColor: surfaceInput`; `selectedColor: accentSoft`; `side: BorderSide(rule)`; `labelStyle: labelSmall` in `inkSecondary`; `secondaryLabelStyle: labelSmall` in `accent` w700; shape radius 999 (`AppRadii.badge`) |
| `bottomSheetTheme` | `backgroundColor: sheetSurface`; `modalBarrierColor: dark ? 0xAD02040A : 0x660B1120`; `surfaceTintColor: transparent`; `showDragHandle: false`; `shape: RoundedRectangleBorder(borderRadius: AppRadii.bottomSheet /*top 28*/)` |
| `dialogTheme` (`DialogThemeData`) | `backgroundColor: sheetSurface`; `surfaceTintColor: transparent`; `elevation 0`; shape radius 22 (`AppRadii.dialog`), side `glass ? glassBorder : rule`; `titleTextStyle: titleLarge`; `contentTextStyle: bodyMedium` in `inkSecondary` |
| `datePickerTheme` | `backgroundColor: sheetSurface`; `surfaceTintColor: transparent`; `headerBackgroundColor: AppColors.vaultDark (0xFF0E1015)`; `headerForegroundColor: white`; shape radius 22, side `glass ? glassBorder : rule`. `dayForegroundColor`: selected → white, disabled → `slateMuted`, else `ink`. `dayBackgroundColor`: selected → `accent`, else transparent. `todayBorder: BorderSide(accent, 1.4)`. `todayForegroundColor`: selected → white, else `accent`. |
| `snackBarTheme` | `backgroundColor: dark ? 0xFF17233B : AppColors.vaultDark`; `elevation 8`; `contentTextStyle: bodySmall` in white w500; `actionTextColor: AppColors.vaultEmerald (0xFF4ADE80)`; `behavior: SnackBarBehavior.floating`; shape radius 12 |

**Not overridden (Material 3 defaults):** `navigationBarTheme` (the app uses its own `FloatingGlassDock`), `switchTheme`, `tabBarTheme`, `tooltipTheme`, `listTileTheme`, `iconTheme`, `floatingActionButtonTheme`, `progressIndicatorTheme`, `pageTransitionsTheme`, `splashFactory` and `visualDensity`. Route transitions come from `FinRoutePageTransitions` via go_router `CustomTransitionPage` (2.7), not from `pageTransitionsTheme`. Dropdowns and popup menus are mostly replaced by custom frosted pickers and action sheets (`finroute_picker.dart`).

### 2.7 Motion tokens

There is no central duration or curve class. The canonical values live in `finroute_motion.dart` and are repeated consistently across widgets. The house curve is **`Curves.easeOutCubic`**.

#### 2.7.1 Primitives in `finroute_motion.dart`

| API | Spec |
|---|---|
| `FinRouteEntrance({child, delay = Duration.zero, duration = 340ms, offsetY = 12})` | `SingleTickerProviderStateMixin`; `CurvedAnimation(easeOutCubic)` drives opacity 0→1 and a `Transform.translate` from `Offset(0, 12)` to `Offset.zero`, all inside an `AnimatedBuilder` → `Opacity`. A non-zero delay starts via a `Timer` (with a `mounted` check; cancelled in `dispose`). **Reduce motion: returns `child` directly.** |
| `FinRouteAnimatedReveal({visible, child})` | `AnimatedSize(220ms, easeOutCubic, alignment: topCenter)` wrapping `AnimatedSwitcher(220ms, switchInCurve: easeOut, switchOutCurve: easeIn)`; shows `child` or `SizedBox.shrink()`. Reduce motion makes the duration `Duration.zero`. |
| `FinRoutePageTransitions.slideFade<T>({key, child})` | `CustomTransitionPage`, forward 220 ms, reverse 190 ms. Despite the name it uses **only** a `SlideTransition` from `Offset(1, 0)` to `Offset.zero` with `CurvedAnimation(curve: fastOutSlowIn, reverseCurve: easeInCubic)`; the fade was removed to avoid a full-screen `saveLayer`. Reduce motion returns `child` with no transition. |
| `FinRoutePageTransitions.fade<T>({key, child})` | Forward 220 ms, reverse 180 ms, `FadeTransition(CurvedAnimation(easeOut))`. Reduce motion returns `child`. |

#### 2.7.2 Duration catalogue (as used in the codebase)

| Duration | Curve | Where |
|---|---|---|
| 110 ms | easeOutCubic | Press-scale feedback: `FinRoutePressScale` (default `pressedScale 0.972`; pickers 0.985) and `FinRouteButton` (scale 0.968) |
| 140 ms | easeOutCubic | `MaterialApp.themeAnimationDuration` (cross-fade when the theme changes) |
| 160 ms | (various) | `FinRouteButton` state, `FinRouteCheckboxRow` (check scale 0.4→1.0 with `easeOutBack`; fill `easeOut`), picker option rows |
| 180 ms | easeOutCubic | `FinRouteCard` |
| 200 ms | easeOutCubic | `LanguageToggle` thumb, `StatusPill`/`SyncStatusPill` |
| 210 ms | easeOutCubic | `FinRouteSegmentedControl` thumb |
| 220 ms | easeOutCubic | Dock lens slide (`AnimatedPositioned`), dock tab content, `FinRouteAnimatedReveal`, route push |
| 220 ms | easeOutBack | Selected dock icon scale 1.0→1.07 |
| 240 ms | rotation 0.78→1 turns + fade | `ThemeModeButton` icon swap |
| 300 ms | easeOutCubic | `AnimatedRupeeText` count-up (`TweenAnimationBuilder<double>`) |
| 340 ms | easeOutCubic | `FinRouteEntrance`; tab re-tap scroll-to-top (`animateTo(0)`; skipped if `offset <= 4`) |
| 350 ms | fl_chart default | Line and bar chart transitions |
| 420 ms | easeOutCubic | `AnimatedProgressBar` fill |
| 520 ms | easeOutCubic | `AuroraProgressRing` |
| 1300 ms | (period) | Skeleton shimmer period (`AppSkeletonBox`, `shimmer` package, using `shimmerBase`/`shimmerHighlight`) |
| 1400 ms / 320 ms | none | Launch splash reveal / dissolve (`FinRouteSplashOverlay`) |

#### 2.7.3 Reduced motion

Every animated widget checks `MediaQuery.disableAnimationsOf(context)`. When it returns true:
- Durations become `Duration.zero`.
- Entrance and route transitions return the child unchanged.
- `AnimatedRupeeText` renders the final formatted value immediately.
- Press-scale is disabled.
- Scroll-to-top uses `jumpTo(0)`.
- **Live `BackdropFilter` blurs are skipped**: dock, glass surfaces and pills with `useBlur`, sheets and dialogs. Glass panes then show only their tint and optics.

### 2.8 Privacy mode (`PrivacyCubit`)

**Purpose.** A "discreet mode" so a field operator can collect cash in public without showing portfolio totals to onlookers.

**State and persistence.**
- `class PrivacyCubit extends Cubit<bool>`; `true` means amounts are hidden.
- The initial state is `AppPreferences.privacyMode` (`getBool('finroute_privacy_mode') ?? false`).
- `setEnabled({required bool enabled})` returns early if unchanged; otherwise it emits, then calls `_prefs.setPrivacyMode(enabled: ...)`.
- `toggle()` calls `setEnabled(enabled: !state)`.
- DI: `registerFactory<PrivacyCubit>`. One instance is created and provided in `FinRouteApp`.

**Reading the state:**

```dart
extension PrivacyModeContext on BuildContext {
  bool get isPrivacyMode { try { return watch<PrivacyCubit>().state; } on Object { return false; } }
}
```

It is safe without a provider (it returns `false`, e.g. in tests). Because it uses `watch`, the calling widget rebuilds when the state changes.

**Masking is text substitution, not blur.** No `ImageFilter` or blur is applied. Formatted amounts are swapped for fixed bullet strings while the original text style is kept, so the layout does not jump:

| Surface | Masked text | Notes |
|---|---|---|
| `AnimatedRupeeText` (`finroute_surface_kit.dart`) | `'₹ ••,•••'` | Applies when `maskable` (default **true**) and `context.isPrivacyMode`. Uses the same `AppTypography.amount` style. Covers hero balances such as Balance Due in `RuledSummaryPanel` and the Collect/Cash heroes. No call site sets `maskable: false`. |
| `RuledSummaryPanel` 2×2 metric matrix | `'₹ ••,•••'` | Original Capital, Total Payable, Total Collections, Net Cash |
| `WeeklyCashTab` vault mini-stats | `'₹ ••••'` (shorter) | Opening, + Inflow, − Outflow |

Not masked: percentages (for example the `pct%` gold badge), counts, per-borrower rows, charts and exports. Masking targets the portfolio totals only.

**Toggles:**

1. `VaultPrivacyToggleButton({double size = 34})` sits on the vault hero surfaces at `size: 28` (`RuledSummaryPanel` header, `WeeklyCashTab`, `QuickCollectTab`).
   - Chrome: `Material(shape: RoundedRectangleBorder(radius 11))` + `InkWell(radius 11)`.
   - Shown state (not hidden): fill `AppColors.vaultSurface` (`0x14FFFFFF`), border `AppColors.vaultBorder`, white `LucideIcons.eye` icon.
   - Hidden state: fill `AppColors.goldMid` at alpha 0.22, border `AppColors.goldHighlight` at alpha 0.55, `LucideIcons.eyeOff` icon in `AppColors.goldHighlight`.
   - Icon size 15.5. Tooltip `'Show amounts'` / `'Hide amounts'` (English only). On tap: `HapticFeedback.selectionClick()`, then `cubit.toggle()`.
   - Renders `SizedBox.shrink()` if no cubit is available.
2. The "Privacy mode" row in More → Preferences & account (Show/Hide segmented control, see 2.2.5).

### 2.9 Performance & Impeller decisions (Liquid Glass)

Source: `.trail/learnings/2026-12-12-liquid-glass-impeller-gpu-normal-mode-mahesh.md` (id `l-a3298d6f`, branch `IOS_UI`, status active). It touches `finroute_glass.dart`, `aurora_widgets.dart`, `app_colors.dart` and `ledger_shell_screen.dart`. The decisions came from profiling on a Moto G32 (Adreno 610, Impeller/Vulkan). Commit `5a82c44` reports a Liquid Glass median frame time of 66.5 ms → 22.3 ms and Normal mode at 55.6–57.6 FPS.

| # | Rule | Implementation |
|---|---|---|
| 1 | **Never** put `ImageFilter.compose(blur + ColorFilter.matrix)` inside a `BackdropFilter`. A ColorFilter has infinite coverage and forces full-screen offscreen subpasses every frame (about 55–66 ms). | `finRouteGlassFilter({double sigma = 6})` returns a pure `ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp)`. |
| 2 | Keep live `BackdropFilter` for the **floating dock and modal sheets/dialogs only**. Do not wrap the `Scaffold` in a `BackdropGroup`. Do not blur the opaque Normal-mode dock. | `FloatingGlassDock`: `BackdropFilter(finRouteGlassFilter())` (**sigma 6**), glass mode only and skipped under reduce-motion. `app_bottom_sheet.dart` and `app_confirm_dialog.dart`: **sigma 20**. `FinRouteGlassSurface` (default `useBlur: false`, `blurSigma: 18`) and `FinRouteGlassPill` (default `useBlur: false`, `blurSigma: 16`) do not blur by default; they rest on the pre-softened backdrop. `FinRouteGlassAppBarBackground` uses a translucent gradient with zero subpasses instead of a blur. |
| 3 | Impeller does **not** raster-cache `RepaintBoundary`, so the backdrop must be baked. | `FinRouteGlassBackdrop._backdropImageFor({isDark})` records `_LiquidGlassBackdropPainter` once per brightness into a `PictureRecorder` at 420×920 logical px, then calls `picture.toImageSync(420, 920)` and caches the result in `static final Map<bool, ui.Image> _bakedBackdrops`. Each frame draws it as `RawImage(fit: BoxFit.cover)` inside `IgnorePointer` (about 0.15 ms, versus about 35 ms for live painting). |
| 4 | Avoid `BlurStyle.outer` shadows and redundant nested `canvas.clipRRect` inside `LiquidGlassOpticalPainter`; the outer `ClipRRect` already clips. | Glass widgets use plain analytic `BoxShadow`s on an outer `Container` plus a single `ClipRRect`. Middle borrower rows use a zero-`CustomPaint` vertical-border fast path (`LiquidGlassGroupRowPainter` for group rows). |
| 5 | Leave Normal Light/Dark **untouched** by glass work. Liquid Glass must use **monochrome Apple Titanium waves**: never rainbow aurora, never flat uniform backgrounds. | The backdrop uses only blue-grey titanium tones (2.3.5). Every glass widget branches on `p.isGlass` and falls back to an opaque `p.surface` + `p.rule` container in Normal mode. |

Other performance choices in the same commit that affect theming:
- `AppTheme` caches `ThemeData` per `(languageCode, dark, glass)`.
- `LedgerState` derived getters are memoised (`late final`).
- `BlocBuilder`s in `LedgerShellScreen` and `_MoreTab` are scoped narrowly.
- Tabs are lazy-mounted (`_mountedTabs`), each with its own `RepaintBoundary`.
- Full-screen `saveLayer` `FadeTransition`s on tab and route switches were removed, which is why `slideFade` only slides.
- Charts and the dock are wrapped in `RepaintBoundary`.

**Glass optics defaults** for rebuilding `LiquidGlassOpticalPainter` call sites:

| Widget | strokeWidth | rimOpacity | glossOpacity | causticOpacity |
|---|---|---|---|---|
| `FinRouteGlassSurface` | painter default | 1.0 | 1.0 | 1.0 |
| `FinRouteGlassPill` | 1.35 | 1.05 | 1.15 | 0.9 |
| `FloatingGlassDock` | 1.6 | 1.2 | 1.25 | 1.15 |

### 2.10 Token cheat sheet

| Category | Normal Light | Normal Dark | Glass Light | Glass Dark |
|---|---|---|---|---|
| Canvas / scaffold | `#F3F5F9` | `#070A12` | `#DCE5F2` + baked titanium backdrop (scaffold transparent) | `#04060B` + baked backdrop |
| Surface (cards) | `#FFFFFF` | `#0F1523` | `0x52FFFFFF`; glass panes `0x4DFFFFFF` | `0x1FFFFFFF`; panes `0x1CFFFFFF` |
| Rule / strong rule | `#E2E8F2` / `#CBD5E1` | `#1E293E` / `#2D3C59` | `0xB8FFFFFF` / `0x8894A8C4` | `0x36FFFFFF` / `0x52FFFFFF` |
| Ink / secondary / slate / muted | `#0B1120` / `#334155` / `#64748B` / `#94A3B8` | `#F8FAFC` / `#CBD5E1` / `#94A3B8` / `#64748B` | `#090F1E` / `#233046` / `#44546D` / `#667792` | `#F8FAFC` / `#DCE4F0` / `#A6B4CA` / `#7D8DA6` |
| Primary (accent) | `#1D4ED8` | `#3B82F6` | `#1D4ED8` | `#60A5FA` |
| Secondary (violet / sky) | `#0284C7` | `#38BDF8` | `#0284C7` | `#38BDF8` |
| Paid / Waiting / Danger | `#059669` / `#D97706` / `#E11D48` | `#10B981` / `#F59E0B` / `#FB7185` | as Light | as Dark |
| Sheet / dialog bg | `#FFFFFF` | `#0F1523` | `0xA6F4F8FE` + blur σ20 | `0x960C111E` + blur σ20 |
| Dock bg / border | `0xFAFFFFFF` / `#D8E1EE`, radius 26, h 62 | `0xF50B101C` / `0x28FFFFFF` | `0x4AFFFFFF` + blur σ6, radius 32, h 64 | `0x24FFFFFF` + blur σ6 |
| Card shadow | `0x0A0B1120` b16 (0,4) + `0x050B1120` b2 (0,1) | `0x4A000000` b20 (0,8) | `0x120F172A` b18 (0,6) | `0x47000000` b20 (0,8) |
| Card radius | 18 | 18 | 24 | 24 |

| Shared token | Value |
|---|---|
| Fonts | Inter (EN) / NotoSansTelugu (TE), each with the other as fallback; weights 400/500/600/700 |
| Type scale (EN) | display S 26/w700; headline M 21, headline S 18, title L 17 (all w700, height 1.20); title M 15/w600; title S 13.5/w600; body L 15; body M 13.5; body S 12 (slate) at height 1.38; label L 14/w600; label M 12/w600; label S 11/w600 |
| Telugu deltas | headline/title −1px; heights 1.28 / 1.42; letterSpacing 0 |
| Amount | Inter, tabular figures, height 1.15, tracking −0.3, default 16/w700 |
| Spacing | 2 · 4 · 8 · 12 · 16 · 24 · 32; touch target 48; gutter 16 |
| Radii | 8 · 12 (input/button) · 18 (card) · 22 (hero/dialog) · 28 (sheet top) · 999 (badge) |
| Vault hero | gradient `#14161D → #1E222C → #0D0F14` (TL→BR, stops 0/.46/1); gold rim `#F6E2B3 → #C89B4B → #524021 → #E5C47E`; gold bar `#C59643 → #F6E2B3`; positive `#4ADE80`; muted `#C2C8D4` |
| Barriers | dark `0xAD02040A`; light `0x660B1120` |
| SnackBar | floating, radius 12, bg `#0E1015` (light) / `#17233B` (dark), action `#4ADE80` |
| Motion | theme 140 ms; press 110 ms; segment 210 ms; route 220/190 ms (`fastOutSlowIn`/`easeInCubic`); entrance 340 ms + 12px rise; house curve `easeOutCubic`; everything collapses to zero under `disableAnimations` |
| Persistence keys | `finroute_theme_mode` (`light`\|`dark`), `finroute_ui_style` (`normal`\|`glass`), `finroute_privacy_mode` (bool), `finroute_preferred_language` (`en`\|`te`) |
| Defaults | Light + Normal + privacy off + English |

---

## 3. Shared UI Component Library

All reusable widgets live in `lib/core/widgets/` and are re-exported by the barrel file `lib/core/widgets/widgets.dart`:

```dart
export 'app_bottom_sheet.dart';
export 'app_confirm_dialog.dart';
export 'app_state_views.dart';
export 'aurora_widgets.dart';
export 'finroute_button.dart';
export 'finroute_card.dart';
export 'finroute_checkbox.dart';
export 'finroute_glass.dart';
export 'finroute_logo.dart';
export 'finroute_motion.dart';
export 'finroute_picker.dart';
export 'finroute_surface_kit.dart';
export 'finroute_text_field.dart';
export 'language_toggle.dart';
export 'ruled_summary_panel.dart';
export 'status_pill.dart';
```

`widget_gallery_screen.dart` is **not** exported. Only the router imports it, and only for the debug route (see §3.13).

Icons come from `lucide_icons_flutter` (`LucideIcons.*`). The few exceptions use Material `Icons.check_rounded` (avatar paid badge). Shimmer comes from `shimmer`. Charts use `fl_chart`.

### 3.1 Cross-cutting conventions

#### 3.1.1 Palette access and the four visual modes

Every widget reads colours from the `AppPalette` `ThemeExtension` through `context.palette` (`Theme.of(context).extension<AppPalette>() ?? AppPalette.light`). The palette has two flags that pick one of four modes:

| Mode | `isDark` | `isGlass` | Palette constant |
|---|---|---|---|
| Normal Light ("Platinum Frost") | false | false | `AppPalette.light` |
| Normal Dark ("Obsidian Executive") | true | false | `AppPalette.dark` |
| Liquid Glass Light ("Daylight Crystal") | false | true | `AppPalette.glassLight` |
| Liquid Glass Dark ("Midnight Smoked Crystal") | true | true | `AppPalette.glassDark` |

Other helpers: `context.isDarkMode` (`Theme.brightness == dark`) and `context.isGlassMode`. Widgets branch on `p.isGlass` and swap a solid `Container`/`Material` surface for a glass composite: a translucent fill, then `LiquidGlassOpticalPainter`, then an optional `BackdropFilter`, all wrapped in a `ClipRRect`.

Token values used most often in this section (full table in the Theme section):

| Token | Light | Dark | Glass Light | Glass Dark |
|---|---|---|---|---|
| `surface` | `#FFFFFF` | `#0F1523` | `#52FFFFFF` | `#1FFFFFFF` |
| `surfaceSubtle` | `#E9EEF6` | `#161F33` | `#45FFFFFF` | `#1CFFFFFF` |
| `surfaceInput` | `#F5F7FB` | `#0B101C` | `#54FFFFFF` | `#210B101C` |
| `rule` | `#E2E8F2` | `#1E293E` | `#B8FFFFFF` | `#36FFFFFF` |
| `ruleStrong` | `#CBD5E1` | `#2D3C59` | `#8894A8C4` | `#52FFFFFF` |
| `ink` | `#0B1120` | `#F8FAFC` | `#090F1E` | `#F8FAFC` |
| `inkSecondary` | `#334155` | `#CBD5E1` | `#233046` | `#DCE4F0` |
| `slate` | `#64748B` | `#94A3B8` | `#44546D` | `#A6B4CA` |
| `slateMuted` | `#94A3B8` | `#64748B` | `#667792` | `#7D8DA6` |
| `accent` | `#1D4ED8` | `#3B82F6` | `#1D4ED8` | `#60A5FA` |
| `accentDark` | `#1E3A8A` | `#93C5FD` | `#1E3A8A` | `#BFDBFE` |
| `accentSoft` | `#EFF6FF` | `#132240` | `#66DBEAFE` | `#472563EB` |
| `accentBorder` | `#BFDBFE` | `#24437E` | `#B393C5FD` | `#8060A5FA` |
| `paid` / `paidDark` / `paidSoft` / `paidBorder` | `#059669`/`#047857`/`#ECFDF5`/`#A7F3D0` | `#10B981`/`#6EE7B7`/`#09271F`/`#145340` | `#059669`/`#047857`/`#66D1FAE5`/`#BD6EE7B7` | `#10B981`/`#6EE7B7`/`#45059669`/`#8034D399` |
| `waiting` / `waitingDark` / `waitingSoft` / `waitingBorder` | `#D97706`/`#B45309`/`#FFFBEB`/`#FDE68A` | `#F59E0B`/`#FCD34D`/`#281E0B`/`#574014` | `#D97706`/`#B45309`/`#70FEF3C7`/`#BDFCD34D` | `#F59E0B`/`#FDE68A`/`#47D97706`/`#80FBBF24` |
| `danger` / `dangerDark` / `dangerSoft` / `dangerBorder` | `#E11D48`/`#BE123C`/`#FFF1F2`/`#FECDD3` | `#FB7185`/`#FDA4AF`/`#2B121D`/`#6B2038` | `#E11D48`/`#BE123C`/`#70FFE4E8`/`#BDFDA4AF` | `#FB7185`/`#FECDD3`/`#47E11D48`/`#80FB7185` |
| `violet` | `#0284C7` | `#38BDF8` | `#0284C7` | `#38BDF8` |
| `glassSurface` | `#FFFFFF` | `#0F1523` | `#4DFFFFFF` | `#1CFFFFFF` |
| `glassBorder` | `#E2E8F2` | `#1E293E` | `#FAFFFFFF` | `#52FFFFFF` |
| `sheetSurface` | `#FFFFFF` | `#0F1523` | `#A6F4F8FE` | `#960C111E` |
| `dockBackground` | `#FAFFFFFF` | `#F50B101C` | `#4AFFFFFF` | `#24FFFFFF` |
| `dockBorder` | `#D8E1EE` | `#28FFFFFF` | `#FFFFFF` | `#66FFFFFF` |
| `shimmerBase` / `shimmerHighlight` | `#E6ECF5`/`#F8FAFC` | `#161F33`/`#24314F` | `#75D6E1F0`/`#CCFFFFFF` | `#33FFFFFF`/`#4DFFFFFF` |
| `cardShadow` | `AppColors.cardShadow` | `[0x4A000000, blur 20, (0,8)]` | `AppColors.glassLightShadow` | `AppColors.glassDarkShadow` |

Static (mode-independent) `AppColors` used by components:

| Token | Value |
|---|---|
| `royalIndigo` | `#1D4ED8` |
| `auroraCyan` | `#38BDF8` |
| `paidBright` | `#10B981` |
| `danger` (static) | `#E11D48` |
| `champagneLight` | `#FBBF24` |
| `vaultDark` | `#0E1015` |
| `vaultSurface` | `#14FFFFFF` |
| `vaultBorder` | `#36E8CA86` |
| `vaultTopSheen` | `#88F6E2B3` |
| `vaultMuted` | `#C2C8D4` |
| `vaultEmerald` | `#4ADE80` |
| `goldHighlight` / `goldMid` / `goldDeep` | `#F6E2B3` / `#D6AE60` / `#966F2C` |
| `primaryActionGradient` | Linear TL→BR `[#2563EB, #1D4ED8]` |
| `vaultGradient` | Linear TL→BR stops `[0, .46, 1]` `[#14161D, #1E222C, #0D0F14]` |
| `glassVaultGradient` | TL→BR stops `[0,.46,1]` `[#52121A2B, #361E2C45, #570B101C]` |
| `glassLightVaultGradient` | TL→BR stops `[0,.46,1]` `[#9E0F172A, #821E2B44, #A60B1120]` |
| `goldRimGradient` | TL→BR stops `[0,.28,.62,1]` `[#F6E2B3, #C89B4B, #524021, #E5C47E]` |
| `goldBarGradient` | Linear L→R `[#C59643, #F6E2B3]` |
| `cardShadow` | `[0x0A0B1120 blur16 (0,4)], [0x050B1120 blur2 (0,1)]` |
| `glassLightShadow` | `[0x120F172A blur18 (0,6)]` |
| `glassDarkShadow` | `[0x47000000 blur20 (0,8)]` |
| `heroShadow` | `[0x36081022 blur28 (0,12)], [0x140F172A blur6 (0,2)]` |
| `pillShadow` | `[0x120B1120 blur8 (0,2)]` |
| `primaryButtonShadow` | `[0x331D4ED8 blur14 (0,5)]` |

Radii (`AppRadii`): `xs 8`, `sm 12`, `md 18`, `heroRadius/lg 22`, `sheet 28`, `full 999`. The `BorderRadius` constants are `input = button = 12`, `card = 18`, `hero = 22`, `dialog = 22`, `badge = 999`, and `bottomSheet = vertical(top: 28)`.

Spacing (`AppSpacing`): `xxs 2`, `xs 4`, `sm 8`, `md 12`, `lg 16`, `xl 24`, `xxl 32`, `minTouchTarget 48`, `screenPadding 16`.

Typography: `AppTypography.amount(context, {fontSize = 16, fontWeight = w700, color})` gives Inter with tabular figures, `height 1.15` and `letterSpacing -0.3`. The default colour is `palette.ink`. Every rupee figure in this library uses it. Text-theme sizes referenced below: `titleLarge` 17 (te 16) w700, `titleMedium` 15 w600, `titleSmall` 13.5 w600, `bodyLarge` 15, `bodyMedium` 13.5, `bodySmall` 12 (slate), `labelMedium` 12 w600 (slate), `labelSmall` 11 w600 (slate).

#### 3.1.2 Reduced motion

Every animated component checks `MediaQuery.disableAnimationsOf(context)`. When it is true:
- durations become `Duration.zero`, or the animation wrapper is skipped completely (`FinRouteEntrance`, `FinRoutePressScale`, route transitions, shimmer);
- **`BackdropFilter` blurs are skipped** in bottom sheets, dialogs, the dock, glass surfaces and glass pills. The translucent fill and the optical painter still render.

#### 3.1.3 Haptics vocabulary

| Haptic | Where |
|---|---|
| `HapticFeedback.lightImpact()` | Every `FinRouteButton` tap |
| `HapticFeedback.selectionClick()` | Checkbox toggle, picker field open, picker option select, segmented control change, dock tab change, language toggle, theme toggle, privacy toggle |

Haptic calls are wrapped in `unawaited(...)`.

#### 3.1.4 Tween animations do not play on first build

`AuroraProgressRing`, `AnimatedRupeeText` and `AnimatedProgressBar` use `TweenAnimationBuilder` with `Tween(end: value)` and no `begin`. Flutter starts such a tween at `end`, so the first frame shows the final value. The animation only plays when the value changes, from the old value to the new one.

#### 3.1.5 Optional cubit lookup

Widgets that depend on app cubits (`ThemeModeButton`, `VaultPrivacyToggleButton`, `context.isPrivacyMode`, `showAppBottomSheet`'s `LocaleCubit` watch) wrap `context.watch<…>()` in `try { … } on Object { … }`. Without that provider they degrade gracefully: they return `SizedBox.shrink()` or fall back to a default. This keeps isolated widget tests working. `LanguageToggle` is the exception: it calls `context.watch<LocaleCubit>()` directly and requires the provider.

---

### 3.2 Liquid Glass primitives (`finroute_glass.dart`)

This file holds the rendering engine behind "Liquid Glass" mode.

#### 3.2.1 `finRouteGlassFilter`

```dart
ui.ImageFilter finRouteGlassFilter({double sigma = 6}) =>
    ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma, tileMode: TileMode.clamp);
```

All `BackdropFilter`s in the app use this function. Sigmas in use:

| Caller | Sigma |
|---|---|
| `FloatingGlassDock` | default **6** |
| `FinRouteGlassPill` (`useBlur: true`) | `blurSigma` default **16** |
| `FinRouteGlassSurface` (`useBlur: true`) | `blurSigma` default **18** |
| `showAppBottomSheet` (glass) | **20** |
| `showAppConfirmDialog` (glass) | **20** |

Feature code never calls it directly.

#### 3.2.2 `FinRouteGlassBackdrop`

**Purpose:** paints the "sculpted titanium ribbon" studio background behind a screen when glass mode is on. Glass panels are translucent, so this backdrop is what they visually refract.

**API:** `const FinRouteGlassBackdrop({required Widget child, Key? key})`.

**Layout:** `Stack(fit: StackFit.expand)` with two **stable slots**:
1. In glass mode, `Positioned.fill(IgnorePointer(RawImage(image: baked, fit: BoxFit.cover)))`. Otherwise `const SizedBox.shrink()`.
2. `child`.

Because the slot structure never changes, toggling Normal ↔ Glass never unmounts the child `Scaffold`, so scroll and form state survive.

**Baking:** the backdrop is drawn **once per brightness** into a GPU `ui.Image` and cached in `static final Map<bool, ui.Image> _bakedBackdrops`. The bake records `_LiquidGlassBackdropPainter(isDark)` onto a **420 × 920** logical canvas, calls `picture.toImageSync(420, 920)` and disposes the picture. The image is then scaled with `BoxFit.cover`. Each frame therefore draws one textured quad instead of re-running five `MaskFilter.blur` passes.

**Screens that wrap their Scaffold in it:** Welcome, Login, Ledger shell, Periods, Close period, Archive, Change history, App-lock gate, and the Widget gallery. Those Scaffolds use `backgroundColor: p.isGlass ? Colors.transparent : p.canvas`.

**`_LiquidGlassBackdropPainter` (exact recipe).** `w`, `h` = canvas size. `bounds` = full rect. Radials are drawn as full-rect `RadialGradient` fills via `_drawRadial(center, radius, colors, stops)`.

```dart
// 1. Base linear gradient topLeft→bottomRight, stops [0, .42, .78, 1]
dark : [#0A0F1A, #04060B, #070C15, #030509]
light: [#DCE5F2, #CFDCEE, #E3EBF6, #C4D3E8]
```

**Dark branch:**

| Layer | Geometry | Paint |
|---|---|---|
| Radial A | center `Alignment(0.75,-0.78)`, radius 0.95, stops `[0,.5,1]` | `#3E5985 @0.46`, `#1E2D47 @0.18`, transparent |
| Ribbon 1 (fill) | `M(-.18w,.08h) C(.25w,.01h  .56w,.28h  1.18w,.14h) L(1.18w,.36h) C(.58w,.50h  .20w,.24h  -.18w,.32h) Z` | `MaskFilter.blur(normal,12)`; linear TL→BR stops `[0,.34,.65,1]`: `#1A263C@.34`, `#4F6F9E@.52`, `#8AA8D4@.36`, `#152033@.24` |
| Crest 1 (stroke) | top curve of ribbon 1 only | stroke 3.2, blur 7; linear L→R: transparent, `#BBD3F5@.44`, `#E0ECFF@.32`, transparent |
| Ribbon 2 (fill) | `M(-.16w,.56h) C(.28w,.38h  .72w,.62h  1.18w,.44h) L(1.18w,.67h) C(.72w,.85h  .26w,.61h  -.16w,.78h) Z` | blur 14; linear TR→BL stops `[0,.38,.72,1]`: `#283A59@.30`, `#5D7DAD@.46`, `#33496D@.40`, `#101827@.20` |
| Crest 2 (stroke) | top curve of ribbon 2 | stroke 3, blur 7; transparent, `#AEC8EE@.38`, `#7B9BC9@.26`, transparent |
| Ribbon 3 (fill) | `M(-.12w,.86h) C(.34w,.76h  .68w,.96h  1.14w,.82h) L(1.14w,1.08h) L(-.12w,1.08h) Z` | blur 12; linear top→bottom: `#476491@.42`, `#182438@.26`, transparent |
| Radial B | center `(-0.78,0.22)`, radius 0.64, stops `[0,.52,1]` | `#6B8BB8@.34`, `#283A57@.14`, transparent |

**Light branch ("Daylight silver liquid titanium"):**

| Layer | Geometry | Paint |
|---|---|---|
| Radial A | center `(-0.72,-0.82)`, radius 1, stops `[0,.48,1]` | white@.94, `#F1F5FC@.52`, transparent |
| Fold 1 | `M(-.18w,.16h) C(.24w,.04h  .62w,.28h  1.18w,.11h) L(1.18w,.35h) C(.60w,.49h  .22w,.26h  -.18w,.37h) Z` | blur 12; TL→BR stops `[0,.35,.68,1]`: `#AABBD4@.54`, `#8FA5C6@.64`, `#B5C5DC@.50`, `#DFE7F4@.36` |
| Ridge 1 | top curve of fold 1 | stroke 5, blur 8, solid white@.88 |
| Fold 2 | `M(-.15w,.50h) C(.30w,.36h  .68w,.60h  1.18w,.44h) L(1.18w,.69h) C(.66w,.84h  .28w,.60h  -.15w,.72h) Z` | blur 14; TR→BL stops `[0,.42,.76,1]`: `#9EB3D1@.58`, `#879EC0@.60`, `#BBC9DF@.50`, white@.32 |
| Ridge 2 | top curve of fold 2 | stroke 5, blur 8, white@.90 |
| Fold 3 | `M(-.12w,.85h) C(.34w,.75h  .68w,.95h  1.14w,.80h) L(1.14w,1.08h) L(-.12w,1.08h) Z` | blur 12; top→bottom: `#91A7C8@.54`, `#B5C5DC@.42`, `#E3EAF5@.25` |
| Radial B | center `(-0.82,0.34)`, radius 0.66, stops `[0,.52,1]` | white@.78, `#EBF0F9@.30`, transparent |

`shouldRepaint` → `isDark` changed.

#### 3.2.3 `LiquidGlassOpticalPainter`

**Purpose:** a shader-only foreground painter (no `MaskFilter`) that makes any rounded rect look like thick curved glass. It is used as `CustomPaint(foregroundPainter: …)` on top of a translucent `DecoratedBox`. Callers always clip with an enclosing `ClipRRect`, so the painter does not clip itself.

**API**

| Param | Type | Default | Meaning |
|---|---|---|---|
| `borderRadius` | `BorderRadius` | required | Shape |
| `isDark` | `bool` | required | Picks the dark/light alpha set |
| `strokeWidth` | `double` | `1.55` | Specular rim width |
| `rimOpacity` | `double` | `1.0` | Multiplier for the inner bevel, etch and rim (0 disables them) |
| `glossOpacity` | `double` | `1.0` | Multiplier for the dome gloss and top glint |
| `causticOpacity` | `double` | `1.0` | Multiplier for the bottom bounce light |
| `rimTint` | `Color?` | null | Replaces the white and prism colours of the rim |
| `outerEtch` | `bool` | `true` | Dark hairline etch (light mode only) |

**Layers, in paint order:**

```dart
final rect = Offset.zero & size;
final rrect = borderRadius.toRRect(rect);

// 1. Inner bevel halo (if rimOpacity > 0)
//    stroke 2.4 on borderRadius.toRRect(rect.deflate(2.4)),
//    linear TL→BR stops [0,.30,.70,1], white alphas × rimOpacity:
//    dark  [.16, .03, .02, .12]   (clamps .8/.4/.4/.7)
//    light [.48, .10, .08, .38]

// 2. Dome gloss (if glossOpacity > 0)
final domeHeight = math.min(size.height * 0.54, 72.0);
final glossRect = Rect.fromLTWH(-size.width*0.10, -domeHeight*0.42,
                                size.width*1.20, domeHeight*1.42);
final topAlpha = (isDark ? 0.20 : 0.58) * glossOpacity;
// drawOval(glossRect) with linear top→bottom stops [0,.44,1]:
// white@topAlpha (≤.92), white@topAlpha*.24 (≤.45), white@0
//    + top glint: inset = min(width*0.14, 24); line from (inset,1.6) to
//      (width-inset,1.6), stroke 1.2 round cap, horizontal gradient
//      white@0 → white@(dark .52 / light .95 × gloss) → white@0

// 3. Bottom caustic (if causticOpacity > 0)
final causticH = math.min(size.height * 0.24, 22.0);
// rect at bottom, gradient bottom→top:
// causticColor@(dark .14 / light .40 × caustic, ≤.58) → @0
// causticColor = dark ? Color(0xFFBBD6FF) : Colors.white

// 4. Outer etch (if outerEtch && !isDark && rimOpacity > 0)
//    stroke 0.7 on rrect, color #0F172A @ (0.13*rimOpacity, ≤.24)

// 5. Specular crystal rim (if rimOpacity > 0)
final inset = strokeWidth/2 + (!isDark && outerEtch ? 0.45 : 0.0);
// stroke strokeWidth on borderRadius.toRRect(rect.deflate(inset));
// primary  = rimTint ?? white
// prismCool = rimTint ?? (dark #B3DAFF : light #CFF2FF)
// prismWarm = rimTint ?? (dark #D8D6FF : light #E6E9FF)
// linear TL→BR stops [0,.18,.46,.78,1]:
// primary@hi, prismCool@prism, primary@mid, prismWarm@prism*.85, primary@br
// hi = (dark .74 / light 1.0)×rim; prism = (.38/.78)×rim;
// mid = (.12/.38)×rim; br = (.50/.94)×rim   (all clamped 0..1)
```

`shouldRepaint` compares all eight fields.

**Per-caller parameter presets:**

| Caller | radius | stroke | rim | gloss | caustic | rimTint | etch |
|---|---|---|---|---|---|---|---|
| `FinRouteGlassSurface` | 24 (or custom) | 1.55 | param (1.0) | param (1.0) | param (1.0) | `borderColor` | true |
| `FinRouteGlassPill` | badge / custom | 1.35 | 1.05 | 1.15 | 0.9 | `rimTint` | true |
| Bottom sheet | top 28 | 1.6 | 1.15 | 0.95 | 0.65 | — | true |
| Confirm dialog | 26 | 1.5 | 1.15 | 0.9 | 1.0 | — | true |
| Floating dock | 32 | 1.6 | 1.2 | 1.25 | 1.15 | — | true |
| Vault card (glass) | 26 | 1.65 | 1.22 | 1.42 | 1.25 | dark: `goldHighlight`, light: white | **false**, `isDark: true` forced |

#### 3.2.4 `LiquidGlassGroupRowPainter`

**Purpose:** the glass optics for a *grouped list rendered as separate sliver rows*: the virtualized borrower rows in the Ledger Directory tab and the Quick Collect tab. Each row paints its own slice of one continuous glass panel. The first row gets the top gloss, the last row gets the bottom caustic, and the side walls run through all rows with no horizontal seams between them.

**API:** `const LiquidGlassGroupRowPainter({required bool isFirst, required bool isLast, required double cornerRadius, required bool isDark})`.

**Paint recipe:**
- Corner radius applies only to the top corners when `isFirst` and to the bottom corners when `isLast`.
- **isFirst:** draws a gloss oval `Rect.fromLTWH(-.08w, -28, 1.16w, 74)`, gradient top→bottom white@(dark .16 / light .54) → white@(.03/.14) → 0. Also draws a top glint line from `(cornerRadius, 1.4)` to `(w - cornerRadius, 1.4)`, stroke 1.3, horizontal white@0 → @(.56/.96) → @0.
- **isLast:** a bottom caustic rect 22 high, gradient bottom→top, `#BBD6FF`@.14 (dark) or white@.40 (light) → 0.
- **Edge paint:** stroke 1.45, linear TL→BR: white@(.55/.96), (dark `#AED5FF`@.24 / light `#D6F3FF`@.72), white@(.36/.88).
- **Single row (isFirst && isLast):** in light mode, a hairline rrect stroke 0.7 `#210F172A`. Then the edge paint on `rect.deflate(0.9)`. Return.
- **Otherwise:** builds an *open* path inset 0.9 with corner radius `max(0, cornerRadius - 0.9)`:
  - first row = left wall up, top-left arc, top edge, top-right arc, right wall down (open at the bottom);
  - last row = the mirror image (counter-clockwise arcs), open at the top;
  - middle rows = two vertical lines only.
- In light mode the path is first stroked at 2.0 with `#180F172A` (a soft shadow etch), then with the edge paint.

`shouldRepaint` compares all four fields.

#### 3.2.5 `FinRouteGlassSurface`

**Purpose:** the adaptive card/panel surface. Normal mode draws a solid bordered container; glass mode draws the 5-layer glass.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `borderRadius` | `BorderRadius?` | null → `AppRadii.card` (18) normal / **24** glass |
| `backgroundColor` | `Color?` | null → `p.surface` normal / `p.glassSurface` glass |
| `borderColor` | `Color?` | null → `p.rule` normal; in glass it becomes the painter `rimTint` |
| `shadows` | `List<BoxShadow>?` | null → none in normal; `p.cardShadow` in glass |
| `useBlur` | `bool` | **false** |
| `blurSigma` | `double` | 18 |
| `clipBehavior` | `Clip` | `Clip.antiAlias` |
| `glossOpacity` / `causticOpacity` / `rimOpacity` | `double` | 1.0 |

**Normal mode:** `Container(decoration: color, radius, Border.all(borderColor ?? p.rule), boxShadow: shadows, clipBehavior)`.

**Glass mode:**
- `glassRadius` = 24 if `borderRadius` is null or equal to `AppRadii.card`, else `borderRadius`.
- Structure: `Container(radius, boxShadow: shadows ?? p.cardShadow)` → `ClipRRect` → [optional `BackdropFilter(sigma)` if `useBlur && !reduceMotion`] → `DecoratedBox(color: effectiveBg, radius)` → `CustomPaint(foregroundPainter: LiquidGlassOpticalPainter(...))` → `child`.
- Blur is off by default because cards sit directly on the pre-blurred cached backdrop. This keeps scrolling at 60 fps.

```
 ╭──────────────────────────────╮  ← rim stroke (prismatic gradient TL→BR)
 │ ░░░░ dome gloss oval ░░░░░░  │  ← top 54% (max 72dp), white fade
 │ ─────── top glint ───────    │  ← y=1.6, inset min(14%w, 24)
 │        child content         │  ← fill = glassSurface (30% / 11% white)
 │ ▁▁▁▁▁ bottom caustic ▁▁▁▁▁▁  │  ← bottom 24% (max 22dp)
 ╰──────────────────────────────╯  ← light mode: 0.7dp dark etch outside rim
```

**Used by:** `FinRouteCard` (glass branch), `FinRouteGroupedCard` (glass branch), `RuledSummaryPanel` (glass branch), both charts in `aurora_widgets`, the app-lock gate, the UPI QR sheet, the ledger shell (2×), and the unpaid reminder queue sheet (2×).

#### 3.2.6 `FinRouteGlassPill`

**Purpose:** a compact glass capsule or orb for AppBar controls, search fields, dropdown triggers, filter chips and the glass segmented/language controls. **It always renders glass**, so callers only use it when `p.isGlass`.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `borderRadius` | `BorderRadius?` | `AppRadii.badge` (999) |
| `tintColor` | `Color?` | `p.glassSurface` |
| `rimTint` | `Color?` | null |
| `useBlur` | `bool` | false |
| `blurSigma` | `double` | 16 |
| `elevated` | `bool` | true |

**Structure:** `Container(radius, boxShadow: elevated ? [BoxShadow(dark 0x33000000 / light 0x0E0F172A, blur 12, offset (0,4))] : null)` → `ClipRRect` → [optional `BackdropFilter`] → `DecoratedBox(color: tint)` → optical painter (1.35 / 1.05 / 1.15 / 0.9).

**Used by:** `ThemeModeButton`, `LanguageToggle`, `FinRouteSegmentedControl` and `SyncStatusPill` in glass mode. Also the ledger shell, the ledger directory tab (1×) and quick collect (3×; search fields and chips).

#### 3.2.7 `FinRouteGlassAppBarBackground`

**Purpose:** the translucent AppBar fill for glass mode, used as `AppBar(flexibleSpace: p.isGlass ? const FinRouteGlassAppBarBackground() : null)`. It has **no** `BackdropFilter`; the blur budget is reserved for the dock.

**API:** `const FinRouteGlassAppBarBackground({Key? key})`. Returns `SizedBox.shrink()` when not in glass mode.

**Visual:** `RepaintBoundary` → `Container` with:
- a vertical linear gradient, stops `[0, .72, 1]`: dark `[#80070B14, #5C0B1221, #47131E33]`, light `[#78FFFFFF, #52FFFFFF, #3DFFFFFF]`;
- a bottom border of 1 dp, white@.24 (dark) or white@.94 (light);
- a 0.6 dp hairline aligned to the bottom inside it, `#2893C5FD` (dark) or `#160F172A` (light).

**Used by:** Ledger shell, Periods, Close period, Archive, Change history, Widget gallery.

---

### 3.3 Buttons and tap feedback

#### 3.3.1 `FinRouteButton` (`finroute_button.dart`)

**Purpose:** the single button component used for every CTA. It has four variants, a loading state, haptics and a press-scale effect.

```dart
enum FinRouteButtonVariant { primary, secondary, danger, ghost }
```

| Param | Type | Default | Notes |
|---|---|---|---|
| `label` | `String` | required | Single line, ellipsis |
| `onPressed` | `VoidCallback?` | required (nullable) | null → disabled |
| `variant` | `FinRouteButtonVariant` | `primary` | |
| `icon` | `IconData?` | null | 17 dp, 8 dp gap before the label |
| `isLoading` | `bool` | false | Replaces the icon with a spinner and disables the button |
| `expand` | `bool` | false | Full width (`SizedBox(width: ∞)`, min width ∞, row `MainAxisSize.max`) |
| `compact` | `bool` | false | Smaller height and padding; drops the primary shadow |

**Sizing**

| | Regular | Compact |
|---|---|---|
| Min height | **50** | **42** |
| Padding | h `16` (lg), v `12` | h `12` (md), v `8` |
| Min width | 64 (ghost 48), or ∞ when `expand` | same |
| Radius | `AppRadii.button` = 12 | same |

**Content:** `AnimatedSwitcher` (160 ms, or 0 under reduced motion) keyed on `ValueKey(isLoading)`, so loading/idle cross-fades. Inside is a centered `Row`:
- [spinner `SizedBox(17×17)` `CircularProgressIndicator(strokeWidth 2.2)` + 8 gap] **or** [icon 17 + 8 gap];
- then `Flexible(Text(label, maxLines 1, ellipsis))`.

The spinner is white for primary/danger and `p.accent` for secondary/ghost. The text style comes from the Material button themes (documented in the Theme section).

**Enabled** = `!isLoading && onPressed != null`. On tap: `HapticFeedback.lightImpact()`, then `onPressed()`.

**Variants**

| Variant | Base widget | Fill | Foreground | Border | Shadow | Radius (glass) |
|---|---|---|---|---|---|---|
| `primary` | `FilledButton` (transparent bg) wrapped in a `DecoratedBox` | `AppColors.primaryActionGradient` (`#2563EB`→`#1D4ED8`, TL→BR). Disabled: gradient removed, button `disabledBackgroundColor = p.accent @0.35` | white; disabled white@0.8 | Glass + enabled: `Border.all(white@0.36, width 1.1)` | `AppColors.primaryButtonShadow` (`0x331D4ED8`, blur 14, (0,5)) **only when enabled and not compact** | DecoratedBox radius **16** in glass, 12 otherwise (button shape stays 12) |
| `secondary` | `OutlinedButton` | `p.glassSurface` (glass) / `p.surface` | `p.ink` | glass `p.glassBorder` width 1.2; normal `p.ruleStrong` width 1.0 | none | **16** in glass, 12 otherwise |
| `danger` | `FilledButton` | `AppColors.danger` **static** `#E11D48` in all modes | white | — | none | 12 |
| `ghost` | `TextButton` | none | `p.accent` | — | none | 12 |

**Press feedback:** the button is wrapped in `Listener(onPointerDown → pressed = true (only if enabled); onPointerUp/Cancel → false)` → `AnimatedScale(scale: pressed && enabled && !reduceMotion ? 0.968 : 1.0, duration: 110 ms, curve: easeOutCubic)`.

**Accessibility:** the Material buttons provide button semantics, the disabled state and the label. Use `expand` inside forms. Compact buttons are 42 dp tall, below the 48 dp guideline; when they sit next to a 46 dp amount field, the caller wraps them in `SizedBox(height: 46)`.

**Used by:** practically every feature screen and sheet (see the usage map), plus `AppEmptyState`, `AppErrorState` and `showAppConfirmDialog`.

#### 3.3.2 `FinRoutePressScale` (`finroute_surface_kit.dart`)

**Purpose:** a generic tactile "micro-dip" wrapper for tappable surfaces.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `enabled` | `bool` | true |
| `pressedScale` | `double` | **0.972** |

**Behaviour:** if `!enabled` or reduced motion is on, it returns `child` unchanged. Otherwise it uses `Listener(onPointerDown/Up/Cancel)` → `AnimatedScale(110 ms, easeOutCubic)`. It does not handle taps itself; the child's `InkWell` does.

**Used by:** `FinRouteCard` (when `onTap != null`), `FinRoutePickerField` (scale 0.985), the ledger shell (5×), the ledger directory tab (2×) and quick collect (2×).

---

### 3.4 Cards and grouped surfaces

#### 3.4.1 `FinRouteCard` (`finroute_card.dart`)

**Purpose:** the general elevated card. It supports an optional tap with press-scale and an optional left semantic stripe.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `padding` | `EdgeInsetsGeometry` | `EdgeInsets.all(16)` |
| `backgroundColor` | `Color?` | `p.glassSurface` (glass) / `p.surface` |
| `borderColor` | `Color?` | `p.glassBorder` (glass) / `p.rule` |
| `accentColor` | `Color?` | null → no stripe |
| `borderRadius` | `BorderRadius?` | `AppRadii.card` (18; becomes 24 in glass via `FinRouteGlassSurface`) |
| `elevated` | `bool` | true → `p.cardShadow` |
| `useGlassBlur` | `bool` | true → passed to `FinRouteGlassSurface.useBlur` (blur 18) |
| `onTap` | `VoidCallback?` | null |

**Composition**
1. `content` = `Material(transparency)` → either `Padding(child)` or `InkWell(onTap, borderRadius: radius, splash p.accent@0.08, highlight p.accent@0.04)` → `Padding(child)`.
2. If `accentColor` is set, `content` is wrapped in a `DecoratedBox(border: Border(left: BorderSide(accentColor, width: 3.5)))`. This draws a 3.5 dp left stripe, clipped to the rounded corners.
3. **Glass mode:** `FinRouteGlassSurface(borderRadius, backgroundColor: bg, borderColor: borderColor (raw param → rim tint), shadows: elevated ? p.cardShadow : [], useBlur: useGlassBlur)`.
4. **Normal mode:** `AnimatedContainer(180 ms easeOutCubic; 0 under reduced motion)` with colour, radius, `Border.all(border)` and the shadow if elevated, then `ClipRRect(radius)`. The animated container makes background and border changes cross-fade. The gallery's "mark paid" card uses this to tint to `paidSoft`/`paidBorder`.
5. If `onTap != null`, the whole card is wrapped in `FinRoutePressScale` (0.972).

**Used by:** Welcome, Login, Archive, Change history, Close period (3×), Periods (2×), Guided tour, Widget gallery.

#### 3.4.2 `FinRouteGroupedCard` (`finroute_surface_kit.dart`)

**Purpose:** an iOS-style grouped "banking sheet" that stacks rows separated by inset hairlines.

| Param | Type | Default |
|---|---|---|
| `children` | `List<Widget>` | required |
| `dividerIndent` | `double` | 16 |
| `useGlassBlur` | `bool` | false |

**Content:** `Material(transparency)` → `Column(min, stretch)`. Between rows it inserts `Divider(height: 1, indent: dividerIndent)`; the divider colour comes from the theme's divider token.

**Glass:** `FinRouteGlassSurface(useBlur: useGlassBlur, shadows: p.cardShadow)` (radius 24).

**Normal:** `Container(color p.surface, radius 18, Border.all(p.rule), boxShadow p.cardShadow, clip antiAlias)` → `Material(color: p.surface)`, so row InkWells splash on an opaque surface.

```
╭────────────────────────────────╮
│  row 0                          │
│    ───────────────────────────  │ ← Divider indent 16 (left only)
│  row 1                          │
│    ───────────────────────────  │
│  row 2                          │
╰────────────────────────────────╯
```

**Used by:** the picker sheet body, Weekly cash tab (2×), Ledger shell (3×; "More" menus), Sync status bar sheet, Periods, Guided tour.

#### 3.4.3 `FinRouteVaultCard` (`finroute_surface_kit.dart`)

**Purpose:** the signature "Obsidian Black & Brushed Champagne Gold" hero card (an Amex Black / CRED look). It is used for the hero KPI blocks.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `padding` | `EdgeInsetsGeometry` | `EdgeInsets.all(18)` |
| `onTap` | `VoidCallback?` | null |
| `borderRadius` | `BorderRadius?` | glass: 26; normal: `AppRadii.hero` (22) |
| `accentGlow` | `Color?` | `AppColors.goldMid` (`#D6AE60`) |
| `gradient` | `Gradient?` | per mode (see below) |
| `showMetallicRim` | `bool` | true |

**Branch A, glass mode with `showMetallicRim`:** `RepaintBoundary` → `Container(radius, shadow [dark 0x52000000 / light 0x1F0F172A, blur 22, offset (0,8)])` → `ClipRRect` → `DecoratedBox(gradient: gradient ?? (dark ? glassVaultGradient : glassLightVaultGradient))`. On top of that:
- the optical painter with `isDark: true` (always, because the vault face is dark smoked crystal), stroke 1.65, rim 1.22, gloss 1.42, caustic 1.25, `rimTint` = `goldHighlight` (dark) or white (light), `outerEtch: false`;
- a `Stack` of [`Positioned.fill(IgnorePointer(RepaintBoundary(CustomPaint(_VaultMeshPainter))))`, then `Material(transparency)` → `Padding` or `InkWell(splash white@0.14, highlight white@0.06)`].

**Branch B, normal mode, or `showMetallicRim == false` in any mode:**
- `effectiveGradient` = `gradient ?? (isGlass ? glass vault gradient for brightness : AppColors.vaultGradient)`.
- Content = `DecoratedBox(gradient)` → `Stack`:
  1. the mesh painter (as above);
  2. a **1 dp top specular gleam**: `Positioned(top 0, left 18, right 18)`, a 1 dp line with a horizontal gradient transparent → `vaultTopSheen #88F6E2B3` → transparent;
  3. `Material(transparency)` + optional `InkWell(splash goldHighlight@0.10, highlight @0.05)`.
- Inner card = `ClipRRect(innerRadius)`, where `innerRadius = circular((radius.topLeft.x - 1.25).clamp(0, 40))` when there is a rim and the radius is non-zero.
- With `showMetallicRim`: an outer `Container(padding: all(1.25), gradient: goldRimGradient, radius, boxShadow: [...AppColors.heroShadow, BoxShadow(goldMid@0.16, blur 18, offset (0,6))])` creates a 1.25 dp gold foil frame.
- Without the rim it returns the inner card only (used inside `RuledSummaryPanel` with `BorderRadius.zero`).

**`_VaultMeshPainter(accentGlow)`** paints, in order:

```dart
// a) diagonal satin: linear Alignment(-0.8,-1)→(0.9,1), stops [0,.34,.50,.66,1],
//    [transparent, transparent, goldHighlight@0.055, transparent, transparent]
// b) top-right glow: radial center (0.86,-0.84) r 0.92, [accentGlow@0.18, transparent]
// c) bottom-left warmth: radial center (-0.92,0.96) r 0.80, [goldDeep@0.14, transparent]
// d) 4 guilloché arcs: stroke 0.85, goldHighlight@0.085
for (var i = 0; i < 4; i++) {
  final o = i * 24.0;
  path..moveTo(w*0.38 + o, -14)
      ..quadraticBezierTo(w*0.72 + o*0.5, h*0.44, w + 18, h*0.78 - o*0.38);
}
// e) dot grid: goldHighlight@0.11, radius 0.85, step 14,
//    x from w*0.64 to < w-10, y from 12 to < h*0.44
```

`shouldRepaint` → `accentGlow` changed.

**Used by:** Weekly cash tab (2×), Customer quick sheet, Ledger shell, Quick collect hero (with `AuroraProgressRing` and `VaultPrivacyToggleButton`), Periods, Welcome, and `RuledSummaryPanel`.

---

### 3.5 Form controls

#### 3.5.1 `FinRouteTextField` (`finroute_text_field.dart`)

**Purpose:** a labelled text input whose label, fill and prefix icon react to focus. It wraps `TextFormField`.

| Param | Type | Default |
|---|---|---|
| `label` | `String` | required |
| `labelTrailing` | `Widget?` | null (e.g. a "Forgot?" link; placed after the label with an 8 gap) |
| `controller` | `TextEditingController?` | null |
| `focusNode` | `FocusNode?` | null (an internal node is created and disposed) |
| `hintText` / `helperText` / `errorText` | `String?` | null |
| `keyboardType` | `TextInputType?` | null |
| `textInputAction` | `TextInputAction?` | null |
| `obscureText` | `bool` | false |
| `enabled` | `bool` | true |
| `readOnly` | `bool` | false |
| `requiredField` | `bool` | false → appends `' *'` in `p.danger` |
| `maxLines` | `int` | 1 |
| `prefixIconData` | `IconData?` | null |
| `prefixIcon` | `Widget?` | null (takes priority over `prefixIconData`) |
| `suffixIcon` | `Widget?` | null |
| `inputFormatters` | `List<TextInputFormatter>?` | null |
| `autofillHints` | `Iterable<String>?` | null |
| `validator` | `FormFieldValidator<String>?` | null |
| `onChanged` / `onFieldSubmitted` | `ValueChanged<String>?` | null |
| `onTap` | `VoidCallback?` | null |

**State:** `_hasFocus` is updated from a focus-node listener. `didUpdateWidget` re-binds the listener if `focusNode` changes.

**Layout**

```
Label text *                       [labelTrailing]
                 ↕ 7
╭───────────────────────────────────────────────╮
│ ⓘ  hint / value                         [sfx] │  ← contentPadding 14/14
╰───────────────────────────────────────────────╯
 helper / error (from InputDecoration)
```

| Element | Spec |
|---|---|
| Label | `RichText` max 1 line, ellipsis. `labelMedium` w600. Colour `p.ink` when focused, `p.inkSecondary` otherwise. Required asterisk in `p.danger` |
| Gap | 7 |
| Input text | `bodyLarge` with `color: p.ink`, `fontSize: 14.5` |
| Fill | `filled: true`. Focused → `p.surface`; unfocused → `p.surfaceInput` |
| Prefix (from `prefixIconData`) | `Padding(left 14, right 10)` + icon size 18, `p.accent` when focused, `p.slate` otherwise. `prefixIconConstraints: BoxConstraints(minWidth: 42, minHeight: 24)` |
| Enabled border | `OutlineInputBorder(radius 12, side p.rule)` |
| Focused border | `OutlineInputBorder(radius 12, side p.accent, width 1.7)` |
| Error/disabled borders | From the theme's `inputDecorationTheme` (not overridden here) |

**Used by:** Login, Change password sheet, Weekly cash tab, Customer form sheets, UPI QR sheet, Route management sheets, Periods, WhatsApp inquiry sheet.

#### 3.5.2 `FinRouteAmountField` (`finroute_text_field.dart`)

**Purpose:** a compact rupee input, **46 dp** tall to line up with compact buttons. It has right-aligned tabular numerals and an emerald "paid" highlight.

| Param | Type | Default |
|---|---|---|
| `label` | `String?` | null → no label column |
| `controller` | `TextEditingController?` | null |
| `focusNode` | `FocusNode?` | null |
| `hintText` | `String` | `'0'` |
| `allowNegative` | `bool` | false |
| `enabled` | `bool` | true |
| `highlightedPaid` | `bool` | false |
| `textInputAction` | `TextInputAction` | `TextInputAction.done` |
| `onChanged` | `ValueChanged<String>?` | null |
| `onSubmitted` | `ValueChanged<String>?` | null (mapped to `onFieldSubmitted`) |
| `validator` | `FormFieldValidator<String>?` | null |

**Input rules**
- Keyboard: `TextInputType.numberWithOptions(decimal: true, signed: allowNegative)`.
- Formatter: `FilteringTextInputFormatter.allow(allowNegative ? RegExp(r'^-?\d*\.?\d{0,2}') : RegExp(r'^\d*\.?\d{0,2}'))`. That allows at most two decimals and an optional leading minus.
- `textAlign: TextAlign.right`.

**Visual**

| Element | Normal | `highlightedPaid` |
|---|---|---|
| Text | `AppTypography.amount` (16 w700), `p.ink` | `p.paidDark` |
| Fill | `p.surfaceInput` | `p.paidSoft` |
| `₹` prefix (amount 15 w600, padding left 12 / right 4, `prefixIconConstraints: BoxConstraints()`) | `p.slate` | `p.paid` |
| Enabled border (radius 12) | `p.rule` | `p.paidBorder` |
| Focused border (width 1.7) | `p.accent` | `p.paid` |

`contentPadding: h 12, v 12`. `filled` is not set here and is inherited from the theme's input decoration.

**Label (optional):** `labelMedium`, `p.inkSecondary`, then a 6 gap, then the field.

**Used by:** Weekly cash tab, Customer form sheets (3×), Customer quick sheet, UPI QR sheet, Ledger directory tab (inline row entry), Periods, Widget gallery.

#### 3.5.3 `FinRouteCheckboxRow` (`finroute_checkbox.dart`)

**Purpose:** a pixel-aligned custom checkbox with a label. It avoids the 48 × 48 inset of the Material `Checkbox`, so the box lines up flush with field edges, while the whole row stays tappable.

| Param | Type | Default |
|---|---|---|
| `value` | `bool` | required |
| `onChanged` | `ValueChanged<bool>?` | required (nullable) |
| `label` | `Widget` | required |
| `enabled` | `bool` | true |
| `hasError` | `bool` | false |
| `crossAxisAlignment` | `CrossAxisAlignment` | `center` |
| `checkboxTopOffset` | `double` | 0 (top padding for the box; used with `start` alignment on multi-line labels) |

**Layout:** `Semantics(checked: value, enabled: enabled)` → `InkWell(radius 8, onTap: enabled ? toggle : null)` → `Padding(v 4)` → `Row`: [box 20 × 20], gap **11**, `Expanded(label)`.

**Box**

| State | Fill | Border |
|---|---|---|
| Checked, enabled | `p.accent` | `p.accent`, 1.5 |
| Checked, disabled | `p.accent @0.5` | `p.accent`, 1.5 |
| Unchecked | `p.surface` | `p.ruleStrong`, 1.4 |
| Unchecked, `hasError` | `p.surface` | `p.danger`, 1.4 |

- Radius 6. The box is an `AnimatedContainer` (160 ms, `easeOut`).
- Check glyph: `LucideIcons.check`, 13, white, inside `AnimatedScale` (1.0 when checked / 0.4 unchecked, `easeOutBack`) and `AnimatedOpacity` (1 / 0), both 160 ms.
- Tap: if enabled and `onChanged` is set, `selectionClick` haptic, then `onChanged(!value)`.

**Used by:** Login ("remember me"/consent), Change password sheet, Weekly cash tab, Close period (2×).

#### 3.5.4 Picker system (`finroute_picker.dart`)

This replaces stock `DropdownButtonFormField` and `PopupMenuButton` with frosted bottom-sheet pickers.

##### `FinRoutePickerOption<T>` (immutable)

| Field | Type | Default | Use |
|---|---|---|---|
| `value` | `T` | required | |
| `label` | `String` | required | |
| `subtitle` | `String?` | null | Second line; also matched by search |
| `icon` | `IconData?` | null | Shows an icon badge in the row and an icon in the trigger |
| `iconColor` | `Color?` | null → `p.accent` | |
| `iconBg` | `Color?` | null → `p.accentSoft` | |
| `dotColor` | `Color?` | null | Coloured dot (9 dp in rows, 8 dp in the trigger) when there is no icon |
| `trailingText` | `String?` | null | Grey count chip on the right |
| `isDestructive` | `bool` | false | Danger-coloured label and badge |

##### `FinRoutePickerSelection<T>`

`final class FinRoutePickerSelection<T> { const FinRoutePickerSelection(this.value); final T value; }`. It wraps the result so that a selected `null` value (e.g. "Any month") is distinguishable from sheet dismissal (`null` result).

##### `showFinRoutePickerSheet<T>`

```dart
Future<FinRoutePickerSelection<T>?> showFinRoutePickerSheet<T>({
  required BuildContext context,
  required String title,
  required List<FinRoutePickerOption<T>> options,
  String? subtitle,
  T? selectedValue,
  bool hasSelection = false,   // whether selectedValue should show as checked
  bool? searchable,            // null → auto: options.length > 6
  String? searchHint,
  Widget? footer,
})
```

It calls `showAppBottomSheet<FinRoutePickerSelection<T>>(title, subtitle, builder: _PickerSheetBody)`.

**`_PickerSheetBody` (stateful; holds the search controller and `_query`)**
1. **Search bar** (only if searchable): a `SizedBox(height 42)` `TextField` with `bodyMedium` text and:
   - `filled` with `p.surfaceInput`;
   - hint `searchHint ?? (isTelugu ? 'వెతకండి...' : 'Search options...')`;
   - prefix `LucideIcons.search` 16 `p.slate`;
   - suffix, when the query is non-empty, an `IconButton(LucideIcons.x 15 p.slate)` that clears the query;
   - `contentPadding h12 v9`; enabled border radius 12 in `p.glassBorder` (glass) or `p.ruleStrong`; the focused border comes from the theme.
   - It is followed by a 12 gap.
2. **Filtering:** case-insensitive `contains` on `'${label} ${subtitle ?? ''}'` after trimming the query.
3. **Empty result:** `Padding(v 28)` with a column of `LucideIcons.searchX` 28 `p.slateMuted`, an 8 gap, and the text `isTelugu ? 'ఫలితాలు కనబడలేదు' : 'No matching options'` in `bodyMedium` `p.slate`.
4. **List:** `FinRouteGroupedCard` with one `_PickerOptionRow` per filtered option. `selected = hasSelection && opt.value == selectedValue`. Tapping a row plays the `selectionClick` haptic and calls `Navigator.pop(FinRoutePickerSelection(opt.value))`.
5. **Footer** (optional): a 12 gap, then `footer`.

**`_PickerOptionRow`:** `InkWell(splash accentColor@0.08)` → `AnimatedContainer(160 ms)` with:
- `color`: if selected, `p.accentSoft @ (glass 0.55 / normal 0.72)`; otherwise transparent;
- `padding: h14 v12`.

The row contents, left to right:

| Slot | Spec |
|---|---|
| Leading icon | `FinRouteIconBadge(size 34, iconSize 16)`. Colour: `p.accent` when selected, else `accentColor` (danger if destructive, else `iconColor ?? p.accent`). Background: `p.accentSoft` when selected, else `accentSoft` (`dangerSoft` / `iconBg ?? accentSoft`). Then a 12 gap |
| or dot | 9 × 9 circle `dotColor`, then an 11 gap |
| Label | `bodyMedium` 14, max 2 lines. Colour: `p.danger` if destructive, `p.accentDark` if selected, else `p.ink`. Weight w700 selected / w600 |
| Subtitle | 1.5 gap, then `labelSmall` 11.5 w500 `p.slateMuted`, 1 line |
| Trailing chip | 8 gap, then a `Container(h8 v3, p.surfaceSubtle, radius 999)` with `labelSmall` 11 w600 `p.slate` |
| Selected check | 10 gap, then a 24 × 24 circle `p.accent` with `LucideIcons.check` 13.5 white |

```
╭ Title ─────────────────────────────── (✕) ╮   ← showAppBottomSheet header
│ Subtitle                                   │
├────────────────────────────────────────────┤
│ ╭─────────────────────────────────────╮    │
│ │ 🔍 Search options...            ✕   │    │  ← only if > 6 options
│ ╰─────────────────────────────────────╯    │
│ ╭─────────────────────────────────────╮    │
│ │ [📍] Kakinada North        (24)  ✔  │    │  ← selected: accentSoft tint
│ │      24 borrowers                   │    │
│ │   ───────────────────────────────   │    │
│ │ [📍] Rajahmundry Rural              │    │
│ │      18 borrowers                   │    │
│ ╰─────────────────────────────────────╯    │
│ [footer]                                   │
╰────────────────────────────────────────────╯
```

##### `showFinRouteActionSheet<T>`

```dart
Future<T?> showFinRouteActionSheet<T>({
  required BuildContext context, required String title,
  required List<FinRoutePickerOption<T>> options,
  String? subtitle, T? selectedValue,
})
```

A convenience wrapper for action and filter menus. It calls `showFinRoutePickerSheet` with `hasSelection: selectedValue != null`, `searchable: false`, and returns `selection?.value`.

**Used by:** `core/utils/borrower_actions.dart` (the per-borrower action menu), Ledger directory tab (2×), Quick collect.

##### `FinRoutePickerField<T>`

**Purpose:** the form trigger that opens the picker sheet. It matches `FinRouteTextField` pixel for pixel in all four modes.

| Param | Type | Default |
|---|---|---|
| `options` | `List<FinRoutePickerOption<T>>` | required |
| `value` | `T` | required |
| `onChanged` | `ValueChanged<T>?` | required (nullable → disabled) |
| `label` | `String?` | null → trigger only, no label |
| `sheetTitle` | `String?` | null → `label ?? ''` |
| `sheetSubtitle` | `String?` | null |
| `placeholder` | `String?` | null → `'—'` |
| `prefixIcon` | `IconData?` | null (overridden by the selected option's `icon`) |
| `requiredField` | `bool` | false |
| `enabled` | `bool` | true |
| `compact` | `bool` | false |
| `searchable` | `bool?` | null (auto) |
| `searchHint` | `String?` | null |
| `footer` | `Widget?` | null |

**Open logic (`_openSheet`):** returns early if disabled, `onChanged == null` or `options` is empty. Otherwise it unfocuses the current focus (closing the keyboard), plays the `selectionClick` haptic and awaits `showFinRoutePickerSheet(selectedValue: value, hasSelection: selectedOption != null, …)`. If the result is non-null it calls `onChanged(picked.value)`. The selected option is the first option whose `value == value`.

**Trigger visual:** `FinRoutePressScale(enabled: enabled && onChanged != null, pressedScale: 0.985)` → `Material`:
- `color`: `p.surfaceInput` when enabled, `p.surfaceSubtle` when disabled;
- shape radius 12 with side `p.glassBorder` (glass) or `p.ruleStrong`.

Inside it, `InkWell(radius 12, splash accent@0.08)` → `Container(minHeight: compact ? 42 : 48, padding h(compact 11 / 13) v(compact 8 / 11))` → `Row`:

| Slot | Spec |
|---|---|
| Leading | Effective icon (`selected.icon ?? prefixIcon`), size 15.5 compact / 17.5. Colour `selected.iconColor ?? p.accent` when a value is selected, else `p.slate`. Then a gap of 8 compact / 10. **Or**, if there is no icon but the selected option has a `dotColor`, an 8 × 8 dot and an 8 gap |
| Text | Selected label or placeholder. `bodyMedium`, size 13 compact / 14. Colour `p.ink` w600 with a value, `p.slateMuted` w500 without. 1 line, ellipsis |
| Subtitle | Non-compact only, when the selected option has a subtitle: 1 gap, then `labelSmall` 11 w500 `p.slateMuted` |
| Chevron | 6 gap, then `LucideIcons.chevronsUpDown`, size 15 compact / 16, `p.slate` (disabled `p.slateMuted`) |

**Label (when `label` is non-empty):** `labelMedium` w600 `p.inkSecondary`, 1 line. With `requiredField` it is a `Text.rich` with a red `' *'`. Then a 7 gap and the trigger.

**Used by:** Customer form sheets (3×), Customer quick sheet, Close period, Periods (6×), Widget gallery.

---

### 3.6 Selection controls and header utilities

#### 3.6.1 `FinRouteSegmentedControl<T>` + `FinRouteSegmentOption<T>` (`finroute_surface_kit.dart`)

`FinRouteSegmentOption<T>({required T value, required String label, IconData? icon})`.

| Param | Type | Default |
|---|---|---|
| `options` | `List<FinRouteSegmentOption<T>>` | required |
| `selectedValue` | `T` | required |
| `onChanged` | `ValueChanged<T>` | required |
| `expand` | `bool` | false → intrinsic width; true → segments share the width equally (`Expanded`) |
| `height` | `double` | 40 |

**Track**

| Mode | Spec |
|---|---|
| Normal | `Container(height, padding all(3), color p.surfaceSubtle, radius 12, Border.all(p.rule))` |
| Glass | `FinRouteGlassPill(borderRadius 12, tintColor p.surfaceSubtle, elevated: false)` → `Container(height, padding all(3))` |

**Segment (`_SegmentButton`):** `GestureDetector(opaque)` → `AnimatedContainer(210 ms easeOutCubic; 0 under reduced motion, padding h(expand 6 / 10), centered)`.

| State | Fill | Border | Shadow | Label | Icon |
|---|---|---|---|---|---|
| Selected, normal | `p.surface` | — | `AppColors.pillShadow` | `labelSmall` 12 **w700** `p.accent` | 14.5 `p.accent` |
| Selected, glass dark | white@0.22 | white@0.42 1 dp | pillShadow | same | same |
| Selected, glass light | white@0.86 | white@0.95 1 dp | pillShadow | same | same |
| Unselected | transparent | — | — | 12 w500 `p.slate` | 14.5 `p.slate` |

- Thumb radius is `AppRadii.sm - 3` = **9**.
- Icon is followed by a 5 gap.
- When `expand` is true the label sits in `Flexible(FittedBox(scaleDown))`, which keeps the control safe on 360 dp screens.
- The thumb does not slide. Each segment cross-fades its own fill.
- Tapping an unselected segment plays the `selectionClick` haptic and calls `onChanged`. Tapping the selected one does nothing.
- There is no explicit `Semantics` wrapper.

**Used by:** Weekly cash tab, Ledger shell (4×; e.g. theme / surface-style settings), Ledger directory tab, Periods, Widget gallery (Normal / Glass style switch, height 34, icons `layers` / `sparkles`).

#### 3.6.2 `LanguageToggle` (`language_toggle.dart`)

**Purpose:** a segmented `EN | తె` pill that switches the app locale.

**API:** `const LanguageToggle({Key? key, bool compact = true})`. Compact labels are `'EN'` / `'తె'`; non-compact labels are `'English'` / `'తెలుగు'`.

**State source:** `context.watch<LocaleCubit>().state.languageCode == 'te'`. A `LocaleCubit` provider is required.

**Track:** height **32**, padding all(2.5).
- Normal: `color p.surfaceSubtle`, radius 999, `Border.all(p.rule)`.
- Glass: `FinRouteGlassPill(radius 999, elevated: false)`.

**Segment:** `GestureDetector(opaque)` → `AnimatedContainer(200 ms easeOutCubic, padding h9, centered, radius 999)`.

| State | Fill | Border | Shadow | Label |
|---|---|---|---|---|
| Selected, normal | `p.surface` | — | `pillShadow` | `labelSmall` (11) w700 `p.accent` |
| Selected, glass dark | white@0.24 | white@0.45 | `pillShadow` | same |
| Selected, glass light | white@0.88 | white@0.96 | `pillShadow` | same |
| Unselected | transparent | — | — | w500 `p.slate` |

**Interaction:** tapping the non-active language plays the `selectionClick` haptic and calls `LocaleCubit.setLocale(LocaleCubit.english | LocaleCubit.telugu)`. Tapping the active one does nothing.

**Semantics:** the whole control gets a label in the current language: `'Switch language between English and Telugu'` / `'భాషను ఇంగ్లీష్ మరియు తెలుగు మధ్య మార్చండి'`.

**Used by:** Welcome, Login, Ledger shell AppBar, Guided tour (2×), Widget gallery AppBar.

#### 3.6.3 `ThemeModeButton` (`aurora_widgets.dart`)

**Purpose:** a 32 dp one-tap Light ↔ Dark switch for the AppBar.

**API:** `const ThemeModeButton({Key? key})`. It reads `ThemeCubit` with the optional lookup and returns `SizedBox.shrink()` if the cubit is missing.

**Visual:** a `SizedBox(32×32)` containing an `AnimatedSwitcher` (240 ms; 0 under reduced motion). The transition is `RotationTransition(turns: Tween(0.78 → 1))` around a `FadeTransition`. The child is `Icon(isDark ? LucideIcons.sun : LucideIcons.moon, key: ValueKey(isDark), size 15.5)`, coloured `AppColors.champagneLight #FBBF24` in dark mode and `p.accent` in light mode.
- **Glass:** `FinRouteGlassPill(radius 999, elevated: false)` → `Material(transparency)` → `InkWell(customBorder: CircleBorder)`.
- **Normal:** `Material(color p.surfaceSubtle, shape: CircleBorder(side: p.rule))` → `InkWell(CircleBorder)`.

**Interaction:** `selectionClick` haptic, then `ThemeCubit.toggle()`.

**Accessibility:** a `Tooltip` reading `'Switch to light theme'` / `'Switch to dark theme'`. These strings are hard-coded English, not localized. The tap target is 32 dp.

**Used by:** Welcome, Login, Ledger shell AppBar, Widget gallery AppBar.

#### 3.6.4 `VaultPrivacyToggleButton` (defined in `lib/core/theme/privacy_cubit.dart`, used inside vault cards)

**Purpose:** an Eye / EyeOff toggle on dark vault surfaces that masks portfolio amounts (`PrivacyCubit`, persisted).

**API:** `const VaultPrivacyToggleButton({Key? key, double size = 34})`. Returns `SizedBox.shrink()` without a `PrivacyCubit`.

**Visual:** `Material(shape: RoundedRectangleBorder(radius 11, side …))`.

| State | Fill | Border | Icon |
|---|---|---|---|
| Revealed | `AppColors.vaultSurface` (`#14FFFFFF`) | `AppColors.vaultBorder` | `LucideIcons.eye`, white, 15.5 |
| Hidden | `goldMid @0.22` | `goldHighlight @0.55` | `LucideIcons.eyeOff`, `goldHighlight`, 15.5 |

**Interaction:** `InkWell(radius 11)` plays the `selectionClick` haptic and calls `PrivacyCubit.toggle()`. Tooltip: `'Show amounts'` / `'Hide amounts'`.

**Related extension:** `context.isPrivacyMode` (watches `PrivacyCubit`; false if it is missing). Masked amounts render as the literal `'₹ ••,•••'`.

**Used by:** `RuledSummaryPanel` (size 28), Weekly cash tab vault, Quick collect vault.

---

### 3.7 Data display

#### 3.7.1 `AnimatedRupeeText` (`finroute_surface_kit.dart`)

| Param | Type | Default |
|---|---|---|
| `amount` | `num` | required (non-finite → 0) |
| `decimal` | `bool` | false → `CurrencyFormatter.formatInr`; true → `formatDecimalInr` |
| `maskable` | `bool` | true |
| `fontSize` | `double` | 26 |
| `fontWeight` | `FontWeight` | w700 |
| `color` | `Color?` | `p.ink` |
| `duration` | `Duration` | 300 ms |

**Behaviour:** the style is `AppTypography.amount(fontSize, fontWeight, color)`.
- If `maskable && context.isPrivacyMode`, it renders `Text('₹ ••,•••')`.
- Under reduced motion it renders the formatted target directly.
- Otherwise it uses `TweenAnimationBuilder<double>(Tween(end: target), duration, easeOutCubic)` and formats every frame, so the number counts up or down between values (see §3.1.4).

**Used by:** `RuledSummaryPanel`, Weekly cash tab, Quick collect hero.

#### 3.7.2 `AnimatedProgressBar` (`finroute_surface_kit.dart`)

| Param | Type | Default |
|---|---|---|
| `value` | `double` | required (clamped 0..1; non-finite → 0) |
| `height` | `double` | 5 |
| `fillColor` | `Color?` | `p.paid` (ignored if `gradient` is set) |
| `gradient` | `Gradient?` | null |
| `trackColor` | `Color?` | `p.surfaceSubtle` |

**Visual:** `ClipRRect(radius 999)` → `Container(height, full width, trackColor)` → `TweenAnimationBuilder` (420 ms easeOutCubic; 0 under reduced motion) → `FractionallySizedBox(alignment: centerLeft, widthFactor: v)` → `DecoratedBox(color or gradient, radius 999)`.

**Used by:** `RuledSummaryPanel` (`goldBarGradient`, h 5.5, track white@0.12), Customer quick sheet, Ledger shell, Ledger directory tab, Unpaid reminder queue sheet, Guided tour (step progress).

#### 3.7.3 `AuroraProgressRing` (`aurora_widgets.dart`)

**Purpose:** a radial progress ring with a percentage label, shown on the Quick Collect vault hero.

| Param | Type | Default |
|---|---|---|
| `progress` | `double` | required (clamped 0..1, non-finite → 0) |
| `size` | `double` | 56 |
| `strokeWidth` | `double` | 5 |

**Animation:** `TweenAnimationBuilder` (520 ms easeOutCubic; 0 under reduced motion). The centre label is `'${(value*100).round()}%'` in `AppTypography.amount(fontSize: size*0.24, color: white)`.

**`_AuroraRingPainter`:**

```dart
final radius = (min(w, h) - strokeWidth) / 2;
// track: full circle, white@0.14, stroke strokeWidth, round cap
final sweep = (progress <= 0 ? 0.03 : progress) * 2 * pi;  // tiny stub at 0%
// arc from -pi/2 (12 o'clock) clockwise, round cap, SweepGradient(
//   startAngle: -pi/2, endAngle: 3*pi/2,
//   colors: [goldHighlight #F6E2B3, goldMid #D6AE60, vaultEmerald #4ADE80, goldHighlight])
```

**Used by:** Quick collect tab (vault hero).

#### 3.7.4 `FinRouteAvatar` (`finroute_surface_kit.dart`)

**Purpose:** a squircle monogram for borrowers. It works for English and Telugu names because it takes the first grapheme via `characters.first`.

| Param | Type | Default |
|---|---|---|
| `name` | `String` | required (trimmed; empty → `'?'`) |
| `size` | `double` | 38 |
| `settled` | `bool` | false → sapphire; true → emerald |
| `showPaidBadge` | `bool` | false |

| | Gradient (TL→BR), light | Gradient, dark | Border | Initial colour |
|---|---|---|---|---|
| Default | `#E0ECFF → #F0F6FF` | `#152749 → #101D37` | `p.accentBorder` | `p.accentDark` |
| Settled | `#D1FAE5 → #ECFDF5` | `#0E3A2F → #09251E` | `p.paidBorder` | `p.paidDark` |

- Radius is `size * 0.30`.
- The initial is upper-cased, in `titleSmall` at size `size*0.40`, w700, `height 1`.
- Paid badge: in a `Stack(clipBehavior: none)`, positioned right -3, bottom -3. It is a 14 × 14 circle in `p.paid` with a 1.6 dp border in `p.surface`, holding `Icons.check_rounded` 9 white.
- The gradient switch uses `p.isDark`, so glass dark uses the dark gradient.

**Used by:** Archive, Ledger directory tab, Quick collect, Unpaid reminder queue sheet.

#### 3.7.5 `FinRouteIconBadge` (`finroute_surface_kit.dart`)

**Purpose:** a squircle ("jewel-cut") icon container.

| Param | Type | Default |
|---|---|---|
| `icon` | `IconData` | required |
| `color` | `Color?` | `p.accent` |
| `backgroundColor` | `Color?` | `p.accentSoft` |
| `size` | `double` | 38 |
| `iconSize` | `double` | 18 |

**Visual:** `Container(size × size, color bg, radius size*0.30, Border.all(fg @ (dark 0.22 / light 0.14)))` holding `Icon(icon, iconSize, fg)`.

**Used by:** the confirm dialog (36), picker rows (34/16), App-lock gate, Weekly cash tab, UPI QR sheet, Ledger shell (6×; "More" menu rows), Sync status bar, Unpaid reminder queue, Guided tour (2×), Welcome.

#### 3.7.6 `FinRouteSectionHeader` (`finroute_surface_kit.dart`)

**Purpose:** a header placed above a grouped sheet.

| Param | Type | Default |
|---|---|---|
| `title` | `String` | required |
| `count` | `int?` | null → no count chip |
| `leading` | `Widget?` | null (then a 6 gap) |
| `trailing` | `Widget?` | null (preceded by an 8 gap) |
| `onTap` | `VoidCallback?` | null → when set, wrapped in `InkWell(radius 10)` |

**Layout:** `Padding(LTRB 4, 14, 2, 8)` → `Row` containing:
- [leading];
- `Expanded(Row[Flexible(title), count chip])`. The title is `titleSmall` w700 `p.ink`, letterSpacing -0.15, 1 line. The count chip has a 7 gap before it, padding h7 v1.5, `p.accentSoft`, radius 999, and text `labelSmall` 11 w700 `p.accent`;
- [trailing].

**Used by:** nothing in `lib/features` at present. It is available for reuse.

#### 3.7.7 Status pills (`status_pill.dart`)

##### `StatusPill`

```dart
enum LoanStatusTone { active, paidOff, archived, deleted }
const StatusPill({required LoanStatusTone tone, Key? key, String? customLabel});
```

| Tone | Default label (l10n) | Text (fg) | Fill (bg) | Dot |
|---|---|---|---|---|
| `active` | `statusActive` | `p.waitingDark` | `p.waitingSoft` | `p.waiting` |
| `paidOff` | `statusPaidOff` | `p.paidDark` | `p.paidSoft` | `p.paid` |
| `archived` | `statusArchived` | `p.slate` | `p.surfaceSubtle` | `p.slateMuted` |
| `deleted` | `statusDeleted` | `p.dangerDark` | `p.dangerSoft` | `p.danger` |

**Visual:** `Container(padding h8 v3, color bg, radius 999)` → `Row(min)` with [a 5.5 dp dot, a 5 gap, `Text(label)`]. The label is `labelSmall` (11) w700 in fg. There is no border, no glass variant and no interaction.

##### `SyncStatusPill`

```dart
enum SyncVisualState { saved, syncing, waiting, attention }
const SyncStatusPill({required SyncVisualState state, required String label, Key? key, VoidCallback? onTap});
```

| State | fg | bg | dot |
|---|---|---|---|
| `saved` | `p.paidDark` | `p.paidSoft` | `p.paid` |
| `syncing` | `p.waitingDark` | `p.waitingSoft` | `p.waiting` |
| `waiting` | `p.waitingDark` | `p.waitingSoft` | `p.waiting` |
| `attention` | `p.dangerDark` | `p.dangerSoft` | `p.danger` |

**Row content:** `Padding(h10)` → `Row(min)` with [a 6 dp dot, a 5 gap, `Flexible(Text(label, 1 line, ellipsis, labelSmall w700 fg))`].

**Container:** height **32**.
- **Normal:** `AnimatedContainer(200 ms easeOutCubic; 0 under reduced motion, centered, bg, radius 999, Border.all(dot @ (dark 0.35 / light 0.24)))`. State changes cross-fade.
- **Glass:** `FinRouteGlassPill(radius 999, tintColor: bg, rimTint: dot @ (dark 0.55 / light 0.72), elevated: false)` → `SizedBox(height 32)` → `Center(widthFactor: 1)`.

If `onTap` is set, it is wrapped in `InkWell(radius 999)`. The ledger shell opens the sync details sheet from here.

```
 StatusPill                      SyncStatusPill (32dp)
 ╭──────────────╮               ╭────────────────────╮
 │ ● Active     │  amber        │ ● All saved        │ emerald, 1dp tinted border
 ╰──────────────╯               ╰────────────────────╯
 ╭──────────────╮               ╭────────────────────╮
 │ ● Paid off   │  emerald      │ ● 2 waiting        │ amber
 ╰──────────────╯               ╰────────────────────╯
 h8 v3, dot 5.5, gap 5          h10, dot 6, gap 5
```

**StatusPill used by:** Archive, Customer quick sheet, Ledger shell, Ledger directory tab (2×), Quick collect, Periods, Widget gallery.
**SyncStatusPill used by:** Ledger shell AppBar, Widget gallery.

#### 3.7.8 `RuledSummaryPanel` (`ruled_summary_panel.dart`)

**Purpose:** the flagship portfolio KPI block at the top of the Ledger Directory tab. A dark gold vault header shows Balance Due with a progress bar. Under it sits a **2 × 2 ruled matrix** of capital, payable, collections and net cash.

| Param | Type | Default |
|---|---|---|
| `originalCapital` | `num` | required |
| `totalPayable` | `num` | required |
| `totalCollections` | `num` | required |
| `balanceDue` | `num` | required |
| `netCashInHand` | `num` | required |
| `activeCount` | `int?` | null |
| `paidOffCount` | `int?` | null (count chips show only when both are non-null) |

**Derived values**
- `progress = totalPayable > 0 ? (totalCollections / totalPayable).clamp(0,1) : 0`;
- `pct = round(progress*100)`;
- `negativeCash = netCashInHand < 0`;
- `hideAmounts = context.isPrivacyMode`.

```
╭──────────────────────────────────────────────────╮  radius 22 (hero)
│▓ VAULT (FinRouteVaultCard, no rim, radius 0) ▓▓▓▓│  padding 16,14,16,14
│▓ Balance due                     [👁] ( 27% )   ▓│  labelMedium vaultMuted w500 | toggle 28 | gold chip
│▓ ₹11,22,000                                     ▓│  AnimatedRupeeText 28, white (emerald if ≤0)
│▓ ████████░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░  ▓│  progress h5.5 goldBarGradient, track white@.12
│▓ (● 12 Active) (● 4 Paid off)                   ▓│  optional vault chips
├────────────────────────┬─────────────────────────┤  VerticalDivider(width 1)
│ ● Original capital     │ ● Total payable         │  dot accent | dot violet
│ ₹12,01,700             │ ₹15,29,600              │  amount 15.5 ink
├────────────────────────┼─────────────────────────┤  Divider(height 1)
│ ● Total collections    │ ● Net cash in hand      │  dot paid | dot waiting (danger if <0)
│ ₹4,07,600              │ ₹4,07,600               │  paid colour | ink (danger if <0)
╰────────────────────────┴─────────────────────────╯
```

**Vault header details (`FinRouteVaultCard(borderRadius: BorderRadius.zero, showMetallicRim: false, padding: LTRB(16,14,16,14))`)**
- **Row:**
  - `Expanded(Text(l10n.kpiBalanceDue))` in `labelMedium`, `AppColors.vaultMuted #C2C8D4`, w500, 1 line;
  - 8 gap, then `VaultPrivacyToggleButton(size: 28)`;
  - 6 gap, then the percentage chip: `Container(h9 v3, goldMid@0.16, radius 999, Border.all(goldHighlight@0.44))` with `'$pct%'` in `amount(11, goldHighlight)`.
- 5 gap, then `FittedBox(scaleDown, centerLeft)` around `AnimatedRupeeText(balanceDue, fontSize 28, color: balanceDue > 0 ? white : AppColors.vaultEmerald)`. It masks itself in privacy mode.
- 10 gap, then `AnimatedProgressBar(progress, height 5.5, gradient goldBarGradient, trackColor white@0.12)`.
- If both counts are set: 9 gap, then `Wrap(spacing 8, runSpacing 6)` of two `_VaultCountChip`s:
  - `'$activeCount ${l10n.statusActive}'` with a `goldHighlight` dot;
  - `'$paidOffCount ${l10n.statusPaidOff}'` with a `vaultEmerald` dot.
  - Each chip is `Container(h8 v3, vaultSurface, radius 999, Border.all(vaultBorder))` with [a 5.5 dot, a 5 gap, text `labelSmall` 10.5 w600 white@0.88].

**Matrix:** two `IntrinsicHeight(Row(stretch))` rows separated by `Divider(height 1)`. Columns are split by `VerticalDivider(width 1)`.

`_MetricCell` = `Padding(h 14, v 11)` → `Column(spaceBetween)` with:
- a row of [a 6 dp dot, a 6 gap, `Expanded(label)`]. The label is `bodySmall` 11.5 w500 `p.slate`, 1 line;
- a 5 gap;
- `FittedBox(scaleDown, centerLeft)` around the value in `amount(15.5, valueColor)`.

The value is `'₹ ••,•••'` when hidden, otherwise `CurrencyFormatter.formatInr(x)`.

| Cell | Label key | Value colour | Dot |
|---|---|---|---|
| TL | `kpiOriginalCapital` | `p.ink` | `p.accent` |
| TR | `kpiTotalPayable` | `p.ink` | `p.violet` |
| BL | `kpiTotalCollections` | `p.paid` | `p.paid` |
| BR | `kpiNetCash` | negative → `p.danger`; else `p.ink` | negative → `p.danger`; else `p.waiting` |

**Outer frame**
- **Glass:** `FinRouteGlassSurface(borderRadius: AppRadii.hero (22), borderColor: dark ? goldMid@0.55 : p.glassBorder, shadows: p.cardShadow)`. The `borderColor` becomes the gold rim tint. The vault header uses the glass vault gradient because `showMetallicRim` is false (branch B in §3.4.3).
- **Normal:** `Container(color p.surface, radius 22, Border.all(dark ? goldMid@0.42 : p.rule), boxShadow: AppColors.heroShadow)` → `ClipRRect(22)`.

**Used by:** Ledger directory tab (portfolio header), Widget gallery (sample values 1201700 / 1529600 / 407600 / 1122000 / 407600).

---

### 3.8 Navigation dock (`aurora_widgets.dart`)

#### 3.8.1 `FloatingDockItem`

`const FloatingDockItem({required IconData icon, required String label})`. A plain data class.

#### 3.8.2 `FloatingGlassDock`

**Purpose:** the floating pill-shaped bottom navigation for the Ledger shell's main tabs. It has 4 items; the shell constructs 4 `FloatingDockItem`s.

| Param | Type | Default |
|---|---|---|
| `items` | `List<FloatingDockItem>` | required |
| `selectedIndex` | `int` | required |
| `onSelected` | `ValueChanged<int>` | required |

**Outer frame (all modes)**
- `RepaintBoundary` → `SafeArea(top: false)` → `Padding(LTRB 14, 0, 14, 10)`.
- `Container(height: glass 64 / normal 62, radius: glass 32 / normal 26)` with a shadow: `BoxShadow(color: dark 0x52000000 / glass light 0x180F172A / normal light 0x1C0B1120, blurRadius 20, offset (0,8))`.
- Then `ClipRRect(dockRadius)`.

**Normal mode inner:** `Container(padding h5 v5, color p.dockBackground, radius 26, Border.all(p.dockBorder))` → `Row` of `Expanded(_GlassDockTab)`.

**Glass mode inner:** `Stack(fit: expand)`:
1. If not reduced motion: `Positioned.fill(BackdropFilter(finRouteGlassFilter() /*σ 6*/, child: SizedBox.expand()))`.
2. `DecoratedBox(color p.dockBackground, radius 32)` + `LiquidGlassOpticalPainter(stroke 1.6, rim 1.2, gloss 1.25, caustic 1.15)` → `Padding(5)` → `LayoutBuilder` → `Stack[lens, row]`.

**Sliding "lens droplet" (glass only):**

```dart
final slotWidth = constraints.maxWidth / items.length;
final i = selectedIndex.clamp(0, max(0, items.length - 1));
AnimatedPositioned(
  duration: reduceMotion ? Duration.zero : 220.ms, curve: Curves.easeOutCubic,
  left: i * slotWidth + 1.5, top: 0, bottom: 0, width: max(0, slotWidth - 3),
  child: RepaintBoundary(child: IgnorePointer(child: DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: LinearGradient(begin: topCenter, end: bottomCenter,
        stops: [0, .48, 1],
        colors: dark ? [white@.30, white@.14, white@.20]
                     : [white@.96, white@.66, white@.84]),
      border: Border.all(color: white@(dark .44 / light .98), width: 1.25),
      boxShadow: [BoxShadow(color: dark 0x38000000 : 0x140F172A,
                            blurRadius: 8, offset: Offset(0, 2))],
    ),
  ))),
)
```

**`_GlassDockTab`:** `Semantics(selected, button: true, label: item.label)` → `GestureDetector(opaque)` → `AnimatedContainer(220 ms easeOutCubic, margin h2, padding h6 v5, decoration)` → `Column(center)`:
- `AnimatedScale(selected ? 1.07 : 1.0, 220 ms, easeOutBack)` around `Icon(item.icon, size 18.5)`;
- a 2 gap;
- `FittedBox(scaleDown)` around `Text(label, maxLines 1)` in `labelSmall` at fontSize 10.5, w700 selected / w600 unselected.

| Mode | Active fg | Inactive fg | Active capsule |
|---|---|---|---|
| Glass dark | white | white@0.66 | the sliding lens (parent) |
| Glass light | `AppColors.royalIndigo #1D4ED8` | `#28354B` | the sliding lens (parent) |
| Normal (both) | white | `p.slate` | Per-tab `BoxDecoration`: `primaryActionGradient`, radius 20, `Border.all(white@0.16)`, shadow `royalIndigo@0.36` blur 12 offset (0,4) |

**Interaction:** tapping a different tab plays the `selectionClick` haptic. `onSelected(i)` is called **on every tap**, including the current tab, so the shell can implement scroll-to-top or re-tap behaviour.

```
   ╭──────────────────────────────────────────────╮  h64, r32 (glass)
   │ ╭─────────╮                                  │
   │ │  ⌂      │    ☰         ₹          ⋯       │  ← lens glides 220ms
   │ │ Collect │  Ledger     Cash       More      │
   │ ╰─────────╯                                  │
   ╰──────────────────────────────────────────────╯
     14dp side gutters, 10dp above safe-area bottom
```

(Tab icons and labels are supplied by the shell.)

**Used by:** Ledger shell (bottom navigation).

---

### 3.9 Charts (`aurora_widgets.dart`)

Shared helper `_formatCompactAxisInr(double v)` produces compact Indian axis labels:
- `≤0` → `₹0`;
- `≥1e7` → `₹{x}Cr`;
- `≥1e5` → `₹{x}L`;
- `≥1e3` → `₹{x}k`;
- else `₹{round}`.

For Cr, L and k, one decimal is used when the scaled value is below 10 and none otherwise. Examples: `₹1.2L`, `₹15L`, `₹4.5k`.

Both charts wrap their content in `RepaintBoundary` → `FinRouteGlassSurface(shadows: p.cardShadow)` (a solid card in normal mode, glass in glass mode) → `Padding(LTRB 14, 13, 14, 11)`. Their chart animation is 350 ms (0 under reduced motion).

Both charts share these settings:
- Grid: horizontal lines only, interval `topY/2`, colour `p.rule`, width 1, dash `[3,4]`. No border.
- Left axis: `reservedSize 42`, interval `yStep`. A label is suppressed when `topY*0.96 < val < topY`. Otherwise it is `_formatCompactAxisInr` in `labelSmall` 9.5 `p.slateMuted`, right-aligned with 6 right padding.
- Bottom axis: the week label with a leading `"Week "` replaced by `"W"` (case-insensitive), in `labelSmall` 10 `p.slateMuted`, with 5 top padding.
- Top and right axes are hidden.
- Tooltip: background `AppColors.vaultDark #0E1015`, radius 10, white bold text.

#### 3.9.1 `WeeklyCollectionTrendCard`

| Param | Type |
|---|---|
| `weeks` | `List<ComputedWeekCash>` (from `features/ledger/domain/entities/ledger_models.dart`) |
| `title` | `String` |
| `subtitle` | `String` |

**Data rules**
- Hidden (`SizedBox.shrink`) if there are fewer than 2 weeks.
- Shows the last 8 weeks.
- `topY = max(collections) * 1.18`, or 1000 if the max is ≤ 0. `yStep = topY/2`.
- Delta = last − previous week collections.

**Header:**
- a 30 × 30 badge: `p.accentSoft`, radius 9, border accent@(dark .25 / light .16), `LucideIcons.chartSpline` 15 accent;
- a 10 gap;
- a column with the title (`titleSmall` w700, 1 line) and the subtitle (`labelSmall` w500 `p.slateMuted`, 1 line);
- a delta chip: `h8 v4`, radius 999. Positive deltas use `p.paidSoft`/`p.paidBorder` and negative ones `p.waitingSoft`/`p.waitingBorder`. The text is `'+'` (positive only) followed by `CurrencyFormatter.formatInr(delta)`, in `amount(11, paidDark | waitingDark)`.

**Chart:** height **100**, 12 below the header. `LineChart`, `minY 0`, `maxY topY`.
- Line: `isCurved`, `curveSmoothness 0.32`, `barWidth 2.8`, round caps, gradient `[royalIndigo #1D4ED8, auroraCyan #38BDF8, paidBright #10B981]`.
- Dots: radius 3 in `auroraCyan`. The last dot has radius 4.5 in `paidBright`. All dots have a 2 dp stroke in `p.surface`.
- Area fill below the line: a vertical gradient from `p.accent @ (dark .26 / light .16)` to `p.paid @ .01`.
- Tooltip text: `'${label}\n${formatInr(collections)}'`, 11.5 w700.

**Used by:** Ledger directory tab.

#### 3.9.2 `CashFlowOverviewChart`

| Param | Type |
|---|---|
| `weeks` | `List<ComputedWeekCash>` |
| `title` | `String` |
| `inflowLabel` | `String` |
| `outflowLabel` | `String` |

**Data rules**
- Hidden if `weeks` is empty.
- Shows the last 6 weeks.
- Outflow = `expenses + amountGiven + salaries`.
- `topY = max(collections, outflow) * 1.2`, or 1000 if that is ≤ 0.

**Header:**
- a 28 × 28 badge: `p.accentSoft`, radius 8, no border, `LucideIcons.chartColumn` 14 accent;
- an 8 gap;
- the title (`titleSmall` w700);
- two legend dots: `_LegendDot(p.paid, inflowLabel)`, a 10 gap, then `_LegendDot(p.waiting, outflowLabel)`. Each legend dot is a 7 dp circle, a 4 gap and a `labelSmall` 10 label.

**Chart:** height **112**. `BarChart` with `maxY topY`. Each group has `barsSpace 4` and 2 rods, each 12 wide with top radius 6:
- Rod 0 (inflow): `toY = collections`, vertical gradient bottom→top `[AppColors.paid #059669, vaultEmerald #4ADE80]`.
- Rod 1 (outflow): `toY = outflow`, solid `p.waiting`.

Tooltip text: `'${label} (${inflow|outflow label})\n${formatInr(rod.toY)}'`, 11 w700.

**Used by:** Weekly cash tab.

---

### 3.10 State views (`app_state_views.dart`)

#### 3.10.1 `AppEmptyState`

| Param | Type | Default |
|---|---|---|
| `icon` | `IconData` | required |
| `title` | `String` | required |
| `description` | `String` | required |
| `actionLabel` | `String?` | null |
| `onAction` | `VoidCallback?` | null (the button shows only when both are set) |

**Layout:** `Center` → `Padding(all 24)` → `ConstrainedBox(maxWidth 340)` → `Column(min, centered)`:
- an icon tile: `62 × 62`, `p.surface`, radius 22 (hero), `Border.all(p.accentBorder)`, `p.cardShadow`, with the icon at 26 in `p.accent`;
- a 12 gap, then the title (`titleMedium`, centered);
- a 4 gap, then the description (`bodySmall`, centered);
- if there is an action: a 16 gap, then `FinRouteButton(label, compact: true)` (primary).

**Used by:** Archive (2×), Weekly cash tab, Customer quick sheet, Change history (2×), Ledger directory tab (2×), Quick collect (2×), Close period (2×), Periods (5×).

#### 3.10.2 `AppErrorState`

| Param | Type | Default |
|---|---|---|
| `message` | `String` | required |
| `title` | `String?` | null → `l10n.errorGeneric` |
| `onRetry` | `VoidCallback?` | null |

Same layout as the empty state, except:
- the icon tile uses fill `p.dangerSoft` and border `p.dangerBorder`, no shadow, with `LucideIcons.circleAlert` 26 in `p.danger`;
- the retry button is `FinRouteButton(l10n.actionRetry, icon: LucideIcons.refreshCw, compact: true)`.

**Used by:** Change history.

#### 3.10.3 `AppSkeletonBox`

| Param | Type | Default |
|---|---|---|
| `height` | `double` | required |
| `width` | `double` | `double.infinity` |
| `borderRadius` | `BorderRadius?` | `circular(12)` |

**Visual:** a `Container` in `p.shimmerBase` with the radius. Unless reduced motion is on, it is wrapped in `Shimmer.fromColors(baseColor: p.shimmerBase, highlightColor: p.shimmerHighlight, period: 1300 ms)`.

#### 3.10.4 `LedgerSkeletonView`

A `const` loading placeholder shaped like the hero plus the grouped ledger. It is a `ListView(padding all 16, NeverScrollableScrollPhysics)` containing:
- skeleton h158, radius 22;
- 16 gap, then skeleton h44, radius 12;
- 12 gap, then skeleton h20 w120, radius 999;
- 8 gap, then skeleton h290, radius 18.

**Used by:** Weekly cash tab, Change history, Ledger directory tab, Quick collect (while loading).

---

### 3.11 Motion (`finroute_motion.dart`)

#### 3.11.1 `FinRouteEntrance`

**Purpose:** a calm entrance with a fade and an upward slide.

| Param | Type | Default |
|---|---|---|
| `child` | `Widget` | required |
| `delay` | `Duration` | `Duration.zero` |
| `duration` | `Duration` | 340 ms |
| `offsetY` | `double` | 12 (logical px) |

**Behaviour:**
- `SingleTickerProviderStateMixin`. The controller is curved with `easeOutCubic`.
- Opacity goes 0 → 1 and the translate goes `Offset(0, offsetY)` → zero (pixels, via `Transform.translate`).
- It starts immediately, or after `delay` via a `Timer` that checks `mounted` and is cancelled in `dispose`.
- Under reduced motion it returns `child` as is.
- It plays once, on mount.

**Used by:** Welcome (2×), Login (2×). These are staggered hero/form blocks.

#### 3.11.2 `FinRouteAnimatedReveal`

**API:** `const FinRouteAnimatedReveal({required bool visible, required Widget child})`.

**Behaviour:** `AnimatedSize(220 ms easeOutCubic, alignment topCenter)` around `AnimatedSwitcher(220 ms, switchIn easeOut, switchOut easeIn)` whose child is `visible ? child : SizedBox.shrink()`. Both durations are 0 under reduced motion. It is used for error banners, validation hints and the password strength bar.

**Used by:** Login (3×), Change password sheet (2×), Weekly cash tab, Sync status bar.

#### 3.11.3 `FinRoutePageTransitions` (abstract final)

| Factory | Duration (fwd / rev) | Effect |
|---|---|---|
| `slideFade<T>({required LocalKey key, required Widget child})` | 220 ms / 190 ms | `SlideTransition` from `Offset(1,0)` to zero, `CurvedAnimation(fastOutSlowIn, reverseCurve: easeInCubic)`. Despite the name there is **no fade**; it is a pure GPU slide with no `saveLayer` |
| `fade<T>({required LocalKey key, required Widget child})` | 220 ms / 180 ms | `FadeTransition` with `CurvedAnimation(easeOut)` |

Both return a `CustomTransitionPage<T>` and skip the transition under reduced motion.

**Route mapping (in `core/router/app_router.dart`):**
- `fade`: launch, welcome, ledger;
- `slideFade`: login, history, periods, closePeriod, archive, `/debug/gallery`.

---

### 3.12 Brand, sheets and dialogs

#### 3.12.1 `FinRouteLogo` (`finroute_logo.dart`)

**API:** `const FinRouteLogo({Key? key, double height = 32})`.

**Asset:** `Image.asset('assets/finroute_logo.png', fit: BoxFit.contain, semanticLabel: 'FinRoute logo')`.

**Brightness switch:** it uses `context.isDarkMode` (Theme brightness), not the palette.
- **Light:** the image at `height`.
- **Dark:** the image at `(height - 8).clamp(16, 44)`, framed in a platinum stadium pill so the dark-ink logo stays legible:

```dart
FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
  child: Container(
    height: (height + 4).clamp(28.0, 52.0),
    padding: EdgeInsets.symmetric(horizontal: 10),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: LinearGradient(begin: topCenter, end: bottomCenter,
                               colors: [Color(0xFFFFFFFF), Color(0xFFEEF3FA)]),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: logo));
```

**Used by:** App-lock gate, Launch (splash), Login, Ledger shell AppBar, Welcome.

#### 3.12.2 `showAppBottomSheet<T>` (`app_bottom_sheet.dart`)

```dart
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  String Function(BuildContext)? titleBuilder,      // live re-localization
  String? Function(BuildContext)? subtitleBuilder,
  bool isDismissible = true,
  bool enableDrag = true,
})
```

**`showModalBottomSheet` configuration**
- `isScrollControlled: true` and `useSafeArea: true`;
- `isDismissible` and `enableDrag` are passed through;
- `elevation: 0` and `shape: RoundedRectangleBorder(AppRadii.bottomSheet /* top 28 */)`;
- `barrierColor`: `#99030510` in dark mode (palette `isDark`), `#5E0B1120` in light mode;
- `backgroundColor`: transparent in glass mode, `p.surface` in normal mode.

**Builder:** a `Builder` that tries `innerCtx.watch<LocaleCubit>()`, so the sheet rebuilds when the language changes. It then resolves `titleBuilder?.call(ctx) ?? title`, and likewise for the subtitle.

**Sheet column:**
- `Padding(bottom: viewInsets.bottom)` lifts the sheet above the keyboard;
- `SafeArea(top: false)`;
- `ConstrainedBox(maxHeight: 90% of screen height)`;
- `Column(min, stretch)` containing:

| Part | Spec |
|---|---|
| Drag handle | `Center(Container(40 × 4.5, margin top 10 / bottom 8, radius 999))`. Colour: glass dark white@0.34; glass light `p.slateMuted@0.45`; normal `p.ruleStrong` |
| Header | `Padding(LTRB 18, 4, 12, 12)` → `Row(crossAxis start)` |
| Title | `titleLarge` w700 |
| Subtitle | If non-empty: 3 gap, then `bodySmall` `p.slate` |
| Close button | Only if `isDismissible`: 8 left padding, then `Material(color p.surfaceSubtle, CircleBorder(side: glass ? p.glassBorder : none))` → `InkWell(CircleBorder, onTap: Navigator.pop())` → `Tooltip(l10n.actionClose)` → `SizedBox(34 × 34)` → `Icon(LucideIcons.x, 17, p.inkSecondary)` |
| Divider | `Divider(height: 1)` |
| Body | `Flexible(SingleChildScrollView(padding LTRB 18, 16, 18, 24, child: builder(ctx)))` |

**Glass wrapping (only when `p.isGlass`):** `ClipRRect(top 28)` → [`BackdropFilter(finRouteGlassFilter(sigma: 20))` unless reduced motion] → `DecoratedBox(color: p.sheetSurface /* #A6F4F8FE light, #960C111E dark */, radius top 28)` → `CustomPaint(foregroundPainter: LiquidGlassOpticalPainter(stroke 1.6, rim 1.15, gloss 0.95, caustic 0.65))` → the sheet column.

```
╭──────────────────────────────────────────────╮ r28 top
│                 ▬▬▬▬ (40×4.5)                │
│  Title (titleLarge w700)               ( ✕ ) │ 34dp circle
│  subtitle (bodySmall slate)                  │
├──────────────────────────────────────────────┤ Divider 1
│  ↕16                                         │
│  builder(context) …  (scrolls)               │ h-pad 18
│  ↕24                                         │
╰──────────────────────────────────────────────╯ ≤ 90% screen height
```

**Accessibility notes:** the close button is 34 dp, below 48. The tooltip gives it an accessible label. Drag-to-dismiss and the barrier tap follow the flags.

**Used by:** `showFinRoutePickerSheet` and every feature sheet: Login (forgot/help), Change password, Customer form sheets (4×), Customer quick sheet (2×), UPI QR sheet, Ledger directory tab, Route management sheets (6×), Sync status bar, Unpaid reminder queue, Periods, Guided tour, WhatsApp inquiry sheet, Widget gallery.

#### 3.12.3 `showAppConfirmDialog` (`app_confirm_dialog.dart`)

```dart
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,   // default l10n.actionConfirm
  String? cancelLabel,    // default l10n.actionCancel
  bool isDestructive = false,
})  // returns true only on Confirm; barrier/back → false
```

**Barrier:** `#99030510` in dark mode, `#5E0B1120` in light mode (via `context.isDarkMode`).

**Body:** `Padding(LTRB 22, 22, 22, 18)` → `Column(min, stretch)`:
1. A row with:
   - `FinRouteIconBadge(size 36, iconSize 18)`. Destructive: `LucideIcons.triangleAlert`, `p.danger` on `p.dangerSoft`. Otherwise: `LucideIcons.circleHelp`, `p.accent` on `p.accentSoft`;
   - a 12 gap;
   - `Expanded(Text(title, titleLarge))`.
2. A 12 gap, then the message in `bodyMedium` `p.inkSecondary`.
3. A 20 gap, then a right-aligned row:
   - `FinRouteButton(cancel, secondary, compact)` → `pop(false)`;
   - a 10 gap;
   - `FinRouteButton(confirm, isDestructive ? danger : primary, compact)` → `pop(true)`.

**Container by mode**
- **Normal:** `Dialog(backgroundColor p.surface, surfaceTintColor transparent, shape RoundedRectangleBorder(radius 22, side p.rule))`.
- **Glass:** `Dialog(backgroundColor transparent, elevation 0)` → `ClipRRect(26)` → [`BackdropFilter(σ 20)` unless reduced motion] → `DecoratedBox(p.sheetSurface, radius 26)` → `LiquidGlassOpticalPainter(stroke 1.5, rim 1.15, gloss 0.9)` → body.

```
╭───────────────────────────────────────╮ r22 (glass r26)
│ [⚠]  Delete this week?               │ badge 36
│                                       │
│ This cannot be undone…                │ bodyMedium inkSecondary
│                                       │
│                 [ Cancel ] [ Delete ] │ compact secondary + danger
╰───────────────────────────────────────╯
```

**Used by:** Archive, Ledger shell (2×; e.g. sign-out with unsent changes), Ledger directory tab, Sync status bar, Widget gallery.

---

### 3.13 Debug widget gallery (`widget_gallery_screen.dart`)

**Route:** `AppRoutes.debugGallery = '/debug/gallery'`. It is registered **only when `kDebugMode`** and uses a `slideFade` transition. The router's redirect lets debug builds open it without the normal auth redirects. It is opened from the Ledger shell "More" sheet through a `kDebugMode`-only row titled `l10n.debugWidgetGallery`, which calls `context.push(AppRoutes.debugGallery)`.

**`WidgetGalleryScreen` (stateful)**
- State: `_amountController` (initial text `'500'`), `_markedPaid = false`, `_selectedVillage = 'v1'`.
- Layout: `FinRouteGlassBackdrop` → `Scaffold(bg: glass ? transparent : p.canvas)`.
- AppBar: title `l10n.debugWidgetGallery`; `flexibleSpace` is `FinRouteGlassAppBarBackground` in glass mode; actions are `ThemeModeButton`, a 6 gap, and `LanguageToggle` with 16 right padding.
- Body: `ListView(padding LTRB 16, 16, 16, bottomInset + 24)`.

Body contents, in order:
1. *(If a `ThemeCubit` exists)* A `FinRouteCard` with a row: `Text('UI style', titleSmall)`, then a `FinRouteSegmentedControl<UiSurfaceStyle>(height 34)` with options Normal (`LucideIcons.layers`) and Glass (`LucideIcons.sparkles`), wired to `themeCubit.setSurfaceStyle`. Then a 16 gap.
2. `RuledSummaryPanel` with sample values 1201700 / 1529600 / 407600 / 1122000 / 407600.
3. A "Collection row" demo: a `FinRouteCard(padding 14)`. Its background and border animate to `paidSoft`/`paidBorder` when `_markedPaid` is true. It contains:
   - the name `'దేవర సత్యవేణి'` (`titleMedium`) and `'CUST-403'` (`bodySmall`);
   - a `StatusPill` showing `active` or `paidOff`;
   - a `FinRouteAmountField(highlightedPaid: _markedPaid)` next to a `SizedBox(height 46)` holding a compact `FinRouteButton(l10n.actionSaveAndNext)` that toggles `_markedPaid`.
4. A `FinRouteCard` containing:
   - a `FinRoutePickerField<String>` (label `l10n.tableVillageName`, prefix `mapPin`) with options Kakinada North (24 borrowers), Rajahmundry Rural (18 borrowers) and Amalapuram (12 borrowers);
   - a `Wrap` of `SyncStatusPill(saved, l10n.syncAllSaved)`, `SyncStatusPill(waiting, l10n.syncWaitingShort(2))`, `StatusPill(active)` and `StatusPill(paidOff)`;
   - two expanded compact buttons:
     - **Add customer** opens `showAppBottomSheet` with a required `FinRouteTextField(l10n.tableCustomerName, hint 'రాము / Ramu')` and an expanded Save button;
     - **Delete week** (secondary) opens a destructive `showAppConfirmDialog` with the message `l10n.signOutUnsentMessage(2)`.

---

### 3.14 Component usage map

The screen and widget names refer to files under `lib/features/**/presentation/` unless noted otherwise. Internal library uses are listed in each subsection above.

| Component | Used in |
|---|---|
| `showAppBottomSheet` | Login; Change password sheet; Customer form sheets; Customer quick sheet; UPI QR sheet; Ledger directory tab; Route management sheets; Sync status bar; Unpaid reminder queue sheet; Periods; Guided tour; WhatsApp inquiry sheet; (picker sheets) |
| `showAppConfirmDialog` | Archive; Ledger shell; Ledger directory tab; Sync status bar |
| `AppEmptyState` | Archive; Weekly cash tab; Customer quick sheet; Change history; Ledger directory tab; Quick collect tab; Close period; Periods |
| `AppErrorState` | Change history |
| `AppSkeletonBox` | Only through `LedgerSkeletonView` |
| `LedgerSkeletonView` | Weekly cash tab; Change history; Ledger directory tab; Quick collect tab |
| `AuroraProgressRing` | Quick collect tab |
| `ThemeModeButton` | Welcome; Login; Ledger shell |
| `FloatingGlassDock` / `FloatingDockItem` | Ledger shell |
| `WeeklyCollectionTrendCard` | Ledger directory tab |
| `CashFlowOverviewChart` | Weekly cash tab |
| `FinRouteButton` | App-lock gate (`core/security`); Archive; Login; Change password sheet; Weekly cash tab; Customer form sheets; Customer quick sheet; UPI QR sheet; Ledger shell; Ledger directory tab; Quick collect tab; Route management sheets; Sync status bar; Unpaid reminder queue sheet; Close period; Periods; Guided tour; Welcome; WhatsApp inquiry sheet |
| `FinRouteCard` | Archive; Login; Change history; Close period; Periods; Guided tour; Welcome |
| `FinRouteCheckboxRow` | Login; Change password sheet; Weekly cash tab; Close period |
| `FinRouteGlassBackdrop` | App-lock gate; Archive; Login; Change history; Ledger shell; Close period; Periods; Welcome |
| `LiquidGlassOpticalPainter` | Internal (glass surface, pill, sheet, dialog, dock, vault) |
| `LiquidGlassGroupRowPainter` | Ledger directory tab; Quick collect tab |
| `FinRouteGlassSurface` | App-lock gate; UPI QR sheet; Ledger shell; Unpaid reminder queue sheet; (cards, grouped card, summary panel, charts) |
| `FinRouteGlassPill` | Ledger shell; Ledger directory tab; Quick collect tab; (theme button, language toggle, segmented control, sync pill) |
| `FinRouteGlassAppBarBackground` | Archive; Change history; Ledger shell; Close period; Periods |
| `finRouteGlassFilter` | Internal only |
| `FinRouteLogo` | App-lock gate; Launch; Login; Ledger shell; Welcome |
| `FinRouteEntrance` | Login; Welcome |
| `FinRouteAnimatedReveal` | Login; Change password sheet; Weekly cash tab; Sync status bar |
| `FinRoutePageTransitions` | `core/router/app_router.dart` (all routes) |
| `showFinRoutePickerSheet` | Quick collect tab |
| `showFinRouteActionSheet` | `core/utils/borrower_actions.dart`; Ledger directory tab; Quick collect tab |
| `FinRoutePickerField` | Customer form sheets; Customer quick sheet; Close period; Periods |
| `FinRouteVaultCard` | Weekly cash tab; Customer quick sheet; Ledger shell; Quick collect tab; Periods; Welcome; (summary panel) |
| `FinRouteGroupedCard` | Weekly cash tab; Ledger shell; Sync status bar; Periods; Guided tour; (picker sheet) |
| `FinRouteSectionHeader` | Not used yet |
| `FinRoutePressScale` | Ledger shell; Ledger directory tab; Quick collect tab; (card, picker field) |
| `FinRouteSegmentedControl` | Weekly cash tab; Ledger shell; Ledger directory tab; Periods |
| `AnimatedRupeeText` | Weekly cash tab; Quick collect tab; (summary panel) |
| `AnimatedProgressBar` | Customer quick sheet; Ledger shell; Ledger directory tab; Unpaid reminder queue sheet; Guided tour; (summary panel) |
| `FinRouteAvatar` | Archive; Ledger directory tab; Quick collect tab; Unpaid reminder queue sheet |
| `FinRouteIconBadge` | App-lock gate; Weekly cash tab; UPI QR sheet; Ledger shell; Sync status bar; Unpaid reminder queue sheet; Guided tour; Welcome; (confirm dialog, picker rows) |
| `FinRouteTextField` | Login; Change password sheet; Weekly cash tab; Customer form sheets; UPI QR sheet; Route management sheets; Periods; WhatsApp inquiry sheet |
| `FinRouteAmountField` | Weekly cash tab; Customer form sheets; Customer quick sheet; UPI QR sheet; Ledger directory tab; Periods |
| `LanguageToggle` | Login; Ledger shell; Guided tour; Welcome |
| `RuledSummaryPanel` | Ledger directory tab |
| `StatusPill` | Archive; Customer quick sheet; Ledger shell; Ledger directory tab; Quick collect tab; Periods |
| `SyncStatusPill` | Ledger shell |
| `VaultPrivacyToggleButton` (theme file) | Weekly cash tab; Quick collect tab; (summary panel) |
| `WidgetGalleryScreen` | `core/router/app_router.dart` (`/debug/gallery`, debug only) |

**File key:**

| Short name | File |
|---|---|
| Login | `auth/presentation/screens/login_screen.dart` |
| Launch | `auth/presentation/screens/launch_screen.dart` |
| Change password sheet | `auth/presentation/widgets/change_password_sheet.dart` |
| Welcome | `welcome/presentation/screens/welcome_screen.dart` |
| WhatsApp inquiry sheet | `welcome/presentation/widgets/whatsapp_inquiry_sheet.dart` |
| Ledger shell | `ledger/presentation/screens/ledger_shell_screen.dart` |
| Quick collect tab | `ledger/presentation/widgets/quick_collect_tab.dart` |
| Ledger directory tab | `ledger/presentation/widgets/ledger_directory_tab.dart` |
| Route management sheets | `ledger/presentation/widgets/route_management_sheets.dart` |
| Sync status bar | `ledger/presentation/widgets/sync_status_bar.dart` |
| Unpaid reminder queue sheet | `ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart` |
| Weekly cash tab | `cash/presentation/widgets/weekly_cash_tab.dart` |
| Customer form sheets / quick sheet / UPI QR sheet | `customers/presentation/widgets/*.dart` |
| Periods / Close period | `periods/presentation/screens/*.dart` |
| Archive | `archive/presentation/screens/archive_screen.dart` |
| Change history | `history/presentation/screens/change_history_screen.dart` |
| Guided tour | `tour/presentation/screens/guided_tour_sheet.dart` |
| App-lock gate | `core/security/app_lock_gate.dart` |

### 3.15 Implementation notes and gotchas

- **The glass radius is coerced.** `FinRouteGlassSurface` turns the default `AppRadii.card` (18) into 24. `FinRouteCard`'s `InkWell` still uses 18, which is harmless because the outer `ClipRRect` clips at 24.
- **Primary button radius mismatch in glass.** The decorated gradient box uses radius 16, but the inner `FilledButton` shape stays at 12. The ripple therefore clips at 12 inside a 16-radius gradient.
- **The danger button ignores the palette.** It always uses `#E11D48`, even in dark modes where `p.danger` is `#FB7185`.
- **The segmented control does not slide.** Despite its doc comment, each segment animates its own fill independently. Only the dock has a true sliding indicator, and only in glass mode.
- **Several strings are hard-coded instead of coming from ARB files:** the `ThemeModeButton` tooltips, the `VaultPrivacyToggleButton` tooltips, the logo `semanticLabel`, the picker search hint and the no-results text (EN/TE inline), and the language toggle semantics label (EN/TE inline).
- **Tap targets under 48 dp:** theme button 32, language toggle 32, sync pill 32, sheet close 34, compact button 42, privacy toggle 28 to 34.

---

## 4. Data Model, Persistence, Backend & Sync

This section specifies every byte that moves between the phone, its local SQLite mirror, and the two Supabase tiers. It covers schemas, payloads, formulas, retry constants and failure handling at the level needed to rebuild the data layer without the original code.

**Source files covered:** `lib/core/database/app_database.dart`, `lib/core/database/ledger_local_dao.dart`, `lib/core/sync/*`, `lib/core/network/*`, `lib/core/storage/secure_storage_service.dart`, `lib/core/error/app_failure.dart`, `lib/core/config/app_env.dart`, `lib/core/telemetry/{error_reporter,visit_tracker,device_info_service}.dart`, `lib/core/utils/week_date_utils.dart`, `lib/features/auth/**`, `lib/features/session/presentation/bloc/session_monitor_cubit.dart`, `lib/features/ledger/{data,domain}/**`, the outbox-producing methods of `lib/features/ledger/presentation/bloc/ledger_cubit.dart`, `lib/features/history/data/change_log_service.dart`, `lib/features/periods/data/period_close_service.dart`, `lib/app.dart` (lifecycle triggers), `lib/core/di/injection.dart`.

### 4.1 Two-tier backend overview

FinRoute Collect never owns a database of its own on the server side. It talks to **two kinds of Supabase project**:

| Tier | What it is | How the app reaches it | What the app uses it for |
|---|---|---|---|
| **Master project** (one, shared) | Central directory of tenants (lender businesses), operator credentials, device-session locks, telemetry sinks | Compile-time `MASTER_SUPABASE_URL` + `MASTER_SUPABASE_ANON_KEY` (publishable key only) | Edge Functions `tenant-login`, `tenant-session` (`heartbeat` / `logout` / `change_password`), `report-error`, `track`; legacy RPC `verify_tenant_login` |
| **Tenant project** (one per lender business, isolated) | The borrower ledger: villages, customers, weeks, payments, cash reconciliation, archive, periods, adjustments, audit/change logs, private storage bucket | URL + anon key returned **at runtime** by `tenant-login`; JWT session set via `auth.setSession` | All ledger reads (full pull) and writes (outbox executors), 3 RPCs, `change_log` reads, `audit_logs` insert, `period-reports` storage |

Security rules baked into the design:

1. Only the Master URL and publishable/anon key are compiled into the binary (`--dart-define-from-file=.env`). No `service_role` key, no admin secret.
2. Tenant credentials (URL, anon key, access/refresh JWT) arrive dynamically from `tenant-login` and are stored only in `flutter_secure_storage` (Android Keystore / iOS Keychain).
3. Non-sensitive UI preferences live in `SharedPreferences` (`AppPreferences`); ledger data lives in an app-private Drift SQLite file; nothing relies on HTTP caching.

```mermaid
flowchart LR
  subgraph Phone["Flutter app (FinRoute Collect)"]
    UI["Screens / Cubits"]
    LC["LedgerCubit"]
    REPO["LedgerRepository"]
    DAO["LedgerLocalDao"]
    DB[("Drift SQLite\nfinroute_collect_v1")]
    ENG["OutboxSyncEngine"]
    EXE["OutboxExecutors"]
    AUTH["SupabaseAuthRepository"]
    SMC["SessionMonitorCubit"]
    SEC[("flutter_secure_storage")]
    MSS["MasterSupabaseService"]
    TSM["TenantSupabaseManager"]
    TEL["ErrorReporter / VisitTracker"]
  end
  subgraph Master["Master Supabase project"]
    TL["fn tenant-login"]
    TS["fn tenant-session"]
    RE["fn report-error"]
    TR["fn track"]
    VR["rpc verify_tenant_login (legacy)"]
  end
  subgraph Tenant["Tenant Supabase project (per business)"]
    TBL[("villages, customers, weeks, payments,\nweekly_reconciliation, loan_archive,\ntenant_settings, periods, adjustments,\nchange_log, audit_logs, finroute_schema_version")]
    RPC["rpc finroute_renew_customer\nrpc finroute_set_row_order\nrpc finroute_close_period"]
    ST[("Storage bucket\nperiod-reports (private)")]
  end
  UI --> LC --> REPO
  REPO --> DAO --> DB
  REPO --> ENG
  ENG --> DAO
  ENG --> EXE --> TSM
  REPO -->|"fetchFullLedger"| TSM
  AUTH --> MSS
  AUTH --> TSM
  AUTH --> SEC
  TSM --> SEC
  SMC --> AUTH
  MSS --> TL
  MSS --> TS
  MSS --> VR
  TEL -->|"raw HTTP POST"| RE
  TEL -->|"raw HTTP POST"| TR
  TSM --> TBL
  TSM --> RPC
  TSM --> ST
```

#### 4.1.1 Dependency wiring (get_it)

`configureDependencies()` in `lib/core/di/injection.dart` registers everything below. It is a no-op if `AppPreferences` is already registered. Every override parameter exists for tests.

| Registration | Kind | Construction |
|---|---|---|
| `AppPreferences` | singleton | `AppPreferences(SharedPreferences.getInstance())` |
| `SecureStorageService` | singleton | default `FlutterSecureStorage` (iOS `KeychainAccessibility.first_unlock_this_device`) |
| `DeviceInfoService` | singleton | `initialize()` awaited before registration (resolves device label + app version) |
| `ReachabilityService` | singleton | wraps `connectivity_plus` |
| `MasterSupabaseService` | singleton | builds a `SupabaseClient` only when `AppEnv.isMasterConfigured` |
| `TenantSupabaseManager` | singleton | `(SecureStorageService)` |
| `VisitTracker` | singleton | `http.Client` |
| `ErrorReporter` | singleton | `deviceLabelProvider: () => DeviceInfoService.deviceLabel` |
| `AppDatabase` | singleton | `driftDatabase(name: 'finroute_collect_v1')` |
| `LedgerLocalDao` | singleton | `(AppDatabase)` |
| `OutboxSyncEngine` | singleton | `(dao, tenantManager, reachability, errorReporter)` |
| `TenantLedgerRemoteDataSource` | singleton | `(TenantSupabaseManager)` |
| `ChangeLogService` | singleton | `(TenantSupabaseManager)` |
| `LedgerExportService` | singleton | `(TenantSupabaseManager)` |
| `PeriodCloseService` | singleton | `(tenantManager, exportService)` |
| `LedgerRepository` | singleton | `(dao, remoteDataSource, syncEngine)` |
| `AuthRepository` → `SupabaseAuthRepository` | singleton | `(masterService, tenantManager, secureStorage, deviceInfo)` |
| `LocaleCubit`, `ThemeCubit`, `PrivacyCubit`, `AppLockCubit`, `AuthBloc`, `SessionMonitorCubit`, `SyncCubit`, `LedgerCubit` | factory | `app.dart` creates exactly one of each in `initState` and provides them with `BlocProvider.value` |

#### 4.1.2 App-level orchestration (`lib/app.dart`)

The root widget is a `WidgetsBindingObserver` and holds `_activeTenantEmail`.

- **Auth listener** (`listenWhen: isSignedIn or session changed`):
  - Signed in with a session → `SessionMonitorCubit.start(session)`. If the lower-cased email differs from `_activeTenantEmail`, it stores it and calls `LedgerCubit.initializeForTenant(emailKey)`.
  - Signed out → `SessionMonitorCubit.stop()`, `AppLockCubit.unlockForSignOut()`. If a tenant was active, it clears `_activeTenantEmail` and calls `LedgerCubit.clearOnSignOut()`, which calls `OutboxSyncEngine.detachTenant()` and resets the ledger state.
- **Session-monitor listener** (`listenWhen: revocationNotice != null && changed`) → `AuthBloc.add(AuthSessionRevoked(notice))`.
- **Lifecycle**:
  - `paused` / `hidden` → `AppLockCubit.noteAppBackgrounded()`.
  - `resumed` → `AppLockCubit.noteAppResumed()`, `SessionMonitorCubit.checkNow()` (heartbeat on resume) and, if a tenant is active, `SyncCubit.flushNow()` (outbox drain on resume).

> [!IMPORTANT]
> Sign-out does **not** delete the Drift mirror or the outbox. All local rows are keyed by `tenantEmail`. If the same operator signs in again, `attachTenant` reloads their queue and the cached snapshot shows instantly. Unsent changes survive a sign-out and are sent after the next sign-in.

### 4.2 Master Supabase

#### 4.2.1 Build-time configuration (`AppEnv`)

| Dart-define | Constant | Default | Notes |
|---|---|---|---|
| `MASTER_SUPABASE_URL` | `AppEnv.masterSupabaseUrl` | `''` | `normalizedMasterUrl` trims it and strips trailing `/` (regex `/+$`) |
| `MASTER_SUPABASE_ANON_KEY` | `AppEnv.masterSupabaseAnonKey` | `''` | publishable key only |
| `APP_ENV` | `AppEnv.appEnv` | `'production'` | sent in `report-error` `appVersion` |
| `APP_BUILD` | `AppEnv.appBuild` | `'1.0.0'` | sent in `report-error` `appVersion` |

`AppEnv.isMasterConfigured` is true only when both URL and key are non-blank. When it is false:

- `MasterSupabaseService` has a `null` client. Any call throws `ServerFailure('Sign-in service is not configured. Provide MASTER_SUPABASE_URL and MASTER_SUPABASE_ANON_KEY via --dart-define-from-file=.env.')`.
- `ErrorReporter.report` and `VisitTracker.track` return silently.

#### 4.2.2 `MasterSupabaseService`

```dart
class MasterSupabaseService {
  MasterSupabaseService({SupabaseClient? client});   // else SupabaseClient(normalizedMasterUrl, anonKey) if configured
  static const Duration defaultTimeout = Duration(seconds: 20);
  bool get isConfigured;
  Future<Map<String, dynamic>> invokeFunction(String functionName,
      {required Map<String, dynamic> body, Duration timeout = defaultTimeout});
  Future<dynamic> rpc(String fnName, {Map<String, dynamic>? params, Duration timeout = defaultTimeout});
  Future<void> dispose();
}
```

- `invokeFunction` calls `client.functions.invoke(name, body: body).timeout(timeout)`. It returns `response.data` as `Map<String, dynamic>` when it is a map, otherwise `{}`. **Every** thrown error, including `TimeoutException`, is rethrown as `FailureMapper.fromError(error)` (see 4.2.8).
- `rpc` does the same for `client.rpc<dynamic>(fnName, params: params)`.

#### 4.2.3 Edge function `tenant-login`

Called by `SupabaseAuthRepository.signIn(email, password, rememberMe)`.

**Request body** (JSON, POST `/functions/v1/tenant-login`, timeout 20 s):

```json
{
  "email": "<email.trim().toLowerCase()>",
  "password": "<password.trim()>",
  "deviceSessionId": "<stable per-install UUID v4 from secure storage>",
  "deviceLabel": "FinRoute App on Android 14 (Google Pixel 8)"
}
```

`deviceLabel` comes from `DeviceInfoService`:

- Android: `'FinRoute App on Android ${version.release} (${manufacturer} ${model})'`
- iOS: `'FinRoute App on iOS ${systemVersion} (${utsname.machine})'`
- Fallback: `'FinRoute Mobile'`

**Response keys read.** Both camelCase and snake_case are accepted, with the first match winning:

| Meaning | Keys tried (in order) | Default |
|---|---|---|
| success flag | `success` (must be exactly `true`) | — |
| error text | `message`, then `error` | `'Invalid email or password.'` |
| tenant URL | `tenantDbUrl`, `tenant_supabase_url` | `''` |
| tenant anon key | `tenantAnonKey`, `tenant_anon_key` | `''` |
| tenant auth required | `tenantAuthRequired == true` OR `tenant_auth_required == true` | `false` |
| must change password | `mustChangePassword == true` | `false` |
| client name | `clientName`, `client_name` | `'Valued Partner'` |
| business name | `businessName`, `business_name` | clientName |
| canonical email | `email` (lower-cased) | normalized input |
| tenant JWT | `session.access_token`, `session.refresh_token` (if `session` is a Map) | null |
| subscription expiry | `expiresAt`, `expires_at`, `subscriptionExpiresAt`, `subscription_expires_at`, `planExpiresAt`, `plan_expires_at`, then `client.expires_at`, `client.expiresAt` | null |

Subscription expiry parsing (`parseSubscriptionExpiryMs`, `@visibleForTesting static`):

```dart
return switch (rawExpires) {
  final num n when n > 1000000000000 => n.toInt(),          // already epoch ms
  final num n when n > 0            => (n * 1000).toInt(),  // epoch seconds
  final String s when s.trim().isNotEmpty =>
      (WeekDateUtils.parseFlexibleDate(s.trim()) ?? DateTime.tryParse(s.trim()))
          ?.millisecondsSinceEpoch,                          // DD/MM/YYYY, YYYY-MM-DD, ISO-8601
  _ => null,
};
```

The value is stored on the session (`subscriptionExpiresAtMs`) and is only **displayed** by the ledger shell/account sheet. The app does not enforce it; the server enforces subscription status during login.

**Sign-in algorithm:**

1. Normalize the email (trim + lower-case) and trim the password. Get or create `deviceSessionId`. Read `deviceLabel`.
2. Invoke `tenant-login`. If it throws `ServerFailure` with `code == '404'` (function not deployed), fall back to the legacy RPC (4.2.4) and set `deviceSessionManaged = false`. Any other failure is rethrown. Otherwise `deviceSessionManaged = true`.
3. If `success != true`, throw `ValidationFailure(message)`.
4. If the tenant URL or key is empty, throw `ServerFailure('Tenant database configuration is missing. Contact your FinRoute administrator.')`.
5. `TenantSupabaseManager.connect(tenantDbUrl, tenantAnonKey, accessToken, refreshToken, tenantAuthRequired)` (4.3).
6. Build `OperatorSession` with `loginTimestampMs = now` and `expiresAtMs = now + (rememberMe ? 7 days : 1 day)`. The constants are `_sevenDaysMs = 604800000` and `_oneDayMs = 86400000`.
7. Persist `jsonEncode(session.toJson())` to secure storage.
8. Fire-and-forget the login audit insert into the tenant `audit_logs` table. Errors are swallowed.

```json
[{
  "action": "USER_LOGIN",
  "entity_type": "Auth Session",
  "entity_id": "<session.email>",
  "details": {
    "clientName": "<clientName>",
    "businessName": "<businessName>",
    "device": "Mobile Device",
    "browser": "FinRoute Flutter (Android|iOS|Mobile)",
    "status": "Session Authenticated",
    "authMethod": "Master Password Gateway",
    "sessionToken": "active"
  }
}]
```

After a successful `signIn`, `AuthBloc` saves the terms-accepted preference, sends `VisitTracker.track(event: 'signin_ok', page: 'app')`, and emits `AuthStatus.passwordChangeRequired` if `mustChangePassword`, otherwise `AuthStatus.authenticated`.

#### 4.2.4 Legacy fallback RPC `verify_tenant_login`

Used only when `tenant-login` returns HTTP 404.

- Call: `masterService.rpc('verify_tenant_login', params: {'p_email': email, 'p_password': password})`.
- A non-Map result throws `ValidationFailure('Invalid email or password.')`.
- If the result has `tenant_auth_required == true`, it throws `ServerFailure('Secure sign-in service is unavailable. Please try again shortly.')`. A tenant that requires JWT auth cannot use the legacy path because the RPC returns no session.
- Otherwise the map goes through the same parsing as 4.2.3. Snake_case keys `tenant_supabase_url`, `tenant_anon_key` and `client_name` are typical. The resulting session has `deviceSessionManaged = false`, so no heartbeat runs and no single-device lock exists.

#### 4.2.5 Edge function `tenant-session`

One function handles three `action` values. All of them send the same `deviceSessionId` that was used at login.

| Action | Request body | Timeout | Response used | Caller behavior |
|---|---|---|---|---|
| `heartbeat` | `{"action":"heartbeat","email":E,"deviceSessionId":D}` | 10 s | `active` (bool; any non-bool → `null`), `reason` (string, e.g. `"suspended"`) | Returns `HeartbeatResult (active, reason)`. **Any** exception returns `(active: null, reason: null)`. Offline must never sign the operator out. |
| `logout` | `{"action":"logout","email":E,"deviceSessionId":D}` | 6 s | ignored | Fire-and-forget (`unawaited`, `catchError → {}`). Releases the single-device lock. Sent only if the session email is non-empty. |
| `change_password` | `{"action":"change_password","email":E,"deviceSessionId":D,"currentPassword":C,"newPassword":N}` | 20 s (default) | `success` (must be `true`), `message` | `success != true` throws `ValidationFailure(message ?? 'Could not change the password. Check your current password.')`. On success, writes `session.copyWith(mustChangePassword: false)` to secure storage and returns it. The UI then dispatches `AuthPasswordChanged(updated)`, which makes the status `authenticated`. |

`HeartbeatResult` is declared in `auth_repository.dart` as `typedef HeartbeatResult = ({bool? active, String? reason});`.

#### 4.2.6 Edge function `report-error` (raw HTTP)

`ErrorReporter` (singleton) posts sanitized crash and sync-failure reports with `package:http`. It does not use the Supabase client.

- **Endpoint:** `POST ${normalizedMasterUrl}/functions/v1/report-error`
- **Headers:** `Content-Type: application/json`, `apikey: <MASTER_SUPABASE_ANON_KEY>`
- **Timeout:** 8 s. All errors are swallowed.
- **Body:**

```json
{
  "kind": "save_failed | <other kind>",
  "email": "<operator email lower-cased, or null>",
  "message": "<sanitize(error.toString(), maxLength: 500)>",
  "detail": "<sanitize(stackTrace, maxLength: 4000)>",
  "page": "<page, truncated to 200 chars>",
  "device": "<DeviceInfoService.deviceLabel>",
  "appVersion": "<APP_BUILD> (<APP_ENV>)"
}
```

- **Sanitizer** (`static String sanitize(raw, {operatorEmail, maxLength = 2000})`), applied in this order:
  1. `\b(Bearer\s+)[A-Za-z0-9._-]+` (case-insensitive) → `Bearer [secret]`
  2. `\bsb_(?:secret|publishable)_[A-Za-z0-9_-]+` → `[secret]`
  3. JWTs `\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+` → `[secret]`
  4. Any email except the operator's own → `[email]`
  5. Number runs `\+?\d[\d\s-]{4,}\d` with at least 6 digits → `[number]` (borrower phones)
  6. Telugu script runs `[\u0C00-\u0C7F]+(?:\s+[\u0C00-\u0C7F]+)*` → `[text]` (borrower names)
  7. Truncate to `maxLength` and append `…`
- **Rate limit** (`allowReport`): at most **5 reports per rolling minute**. An identical sanitized message is suppressed for **10 minutes**.
- **Outbox use:** when an outbox item fails permanently, the engine calls `report(kind: 'save_failed', error: '<actionType>: <error>', page: 'outbox')`.
- `currentEmailProvider` defaults to `() => ''` in DI, so reports are sent with `email: null`.

#### 4.2.7 Edge function `track` (raw HTTP)

`VisitTracker.track({event, page, languageCode, device = 'phone', oncePerSession = false})`:

- `POST ${normalizedMasterUrl}/functions/v1/track`, same headers as 4.2.6, timeout 6 s, errors swallowed.
- Body: `{"event": E, "page": P, "source": "mobile_app", "device": "phone", "lang": "te" | "en"}`.
- When `oncePerSession` is true, the in-memory key `'$page::$event'` deduplicates for the process lifetime.
- Events used: `visit`, `signin_open` (login screen) and `signin_ok` (after successful sign-in).

#### 4.2.8 Error taxonomy (`AppFailure`) and how it reaches the UI

`sealed class AppFailure implements Exception` has the fields `message`, `code?` and `cause?`. Subtypes and their default messages:

| Subtype | Default message |
|---|---|
| `NetworkFailure` | "No internet connection. Changes stay saved on this device." |
| `TimeoutFailure` | "The request timed out. Please try again." |
| `UnauthorizedFailure` | "Please sign in again to continue." |
| `SessionRevokedFailure(isSuspended)` | suspended → "Your account has been suspended. Please contact your administrator."; else → "You were signed out because this account was opened on another device or ended by your administrator." (declared, not thrown by current code) |
| `RateLimitedFailure` | "Too many attempts. Please wait a few minutes and try again." |
| `ValidationFailure(message, code?)` | — |
| `ServerFailure(message, code?, cause?)` | — |
| `StorageFailure(message, cause?)` | — |
| `UnknownFailure` | "Something went wrong. Your saved data is safe." |

`FailureMapper.fromError(Object error)` rules, evaluated in order:

1. An `AppFailure` is returned unchanged.
2. `PostgrestException`:
   - code `42501` or message matching /permission denied/i → `UnauthorizedFailure(msg)`
   - code `PGRST301` / `PGRST303` or /jwt expired|invalid jwt/i → `UnauthorizedFailure('Your secure session expired. Please sign in again.')`
   - anything else → `ServerFailure(msg, code: code)`
3. `AuthException`: status 429 → `RateLimitedFailure`; 401/403 → `UnauthorizedFailure`; else `ServerFailure(msg, code: statusCode)`.
4. `FunctionException`: the message is `details['message'] ?? details['error'] ?? reasonPhrase ?? 'Service request failed.'`. Status 429 → `RateLimitedFailure`; 401/403 → `UnauthorizedFailure`; 408/504 → `TimeoutFailure`; else `ServerFailure(msg, code: status.toString())`. **A 404 gives `code == '404'`, which triggers the legacy login path.**
5. Text matching /SocketException|Failed host lookup|NetworkError|Failed to fetch|ClientException/i → `NetworkFailure()`.
6. Text matching /TimeoutException|timed out/i → `TimeoutFailure()`.
7. Anything else → `UnknownFailure(..., cause: error)`.

**Mapping to UI states:**

| Where | Failure | UI result |
|---|---|---|
| Login (`AuthBloc._onLoginRequested`) | any `AppFailure` | `AuthStatus.unauthenticated`, `isSubmitting=false`, `errorMessage = failure.message`. The text comes from the server (`message`/`error` in the function's JSON error body) or the defaults above. |
| Login | non-`AppFailure` | errorMessage EN "Unable to connect to sign-in service. Check internet access." / TE "లాగిన్ సేవకు కనెక్ట్ కాలేదు. ఇంటర్నెట్ కనెక్షన్ తనిఖీ చేయండి." |
| Session restore (`AuthStarted`) | any error | `AuthStatus.unauthenticated` |
| Ledger pull (`LedgerCubit.refreshFromCloud`) | `UnauthorizedFailure` (rethrown by repository) | state `sessionAuthFailed = true`, `errorMessage = failure.message` |
| Ledger pull | other | the repository falls back to the cache, sets cloud banner text, and the cubit shows cached data (see 4.9) |
| Outbox | classification by `classifyError` (4.10.6) | pending/backoff, failed, or `authBlocked` banner |

### 4.3 Tenant connection: `TenantSupabaseManager`

A singleton that holds the **one** active per-tenant `SupabaseClient`. It is created dynamically and is not `Supabase.initialize`.

```dart
class TenantSupabaseManager {
  TenantSupabaseManager(SecureStorageService secureStorage);
  SupabaseClient? get client;
  bool get isInitialized;                 // client != null
  Stream<void> get onUnexpectedSignedOut; // broadcast
  Future<SupabaseClient> connect({
    required String tenantDbUrl, required String tenantAnonKey,
    String? accessToken, String? refreshToken, bool tenantAuthRequired = false});
  Future<void> disconnect({bool clearStoredAuth = true});
  Future<void> dispose();                 // disconnect(clearStoredAuth:false) + close stream
}
```

**`connect` algorithm:**

1. `await disconnect(clearStoredAuth: false)`. This tears down any previous client but keeps the stored JWT.
2. `client = SupabaseClient(tenantDbUrl.trim() minus trailing '/', tenantAnonKey.trim())`.
3. Subscribe to `client.auth.onAuthStateChange`:
   - Any event that carries a `session` (initial, signed-in, token-refreshed…) writes `jsonEncode(session.toJson())` to secure storage key `finroute_tenant_auth_session_v1`, fire-and-forget. **This is how refreshed tokens are persisted.**
   - `AuthChangeEvent.signedOut` with no session, while `_manualSignOutInProgress` is false, adds an event to `onUnexpectedSignedOut`. This covers a revoked refresh token or a server-side sign-out.
4. **If `refreshToken` is non-empty** (fresh login): call `client.auth.setSession(refreshToken, accessToken: accessToken)` and persist `response.session`. On error:
   - `tenantAuthRequired == true` → `disconnect(clearStoredAuth:false)`, then throw `FailureMapper.fromError(error)`. Login fails.
   - otherwise ignore the error. The tenant works with the anon key only, for older tenants whose RLS allows anon.
5. **Else** (app restart / offline restore): read `finroute_tenant_auth_session_v1`. If present, `client.auth.recoverSession(storedJson)`. **All errors are swallowed** (offline launch rule): the client stays alive so the local ledger loads, and the outbox handles 401/403 later.
6. Return the client.

**`disconnect`** sets `_manualSignOutInProgress = true` (so its own sign-out is not reported as unexpected), cancels the auth subscription, nulls `_client`, calls `existing.auth.signOut()` (errors ignored), `existing.dispose()`, and clears the stored tenant JWT if `clearStoredAuth`. The `finally` block resets the flag.

**Who calls it:**

- `signIn` → `connect(... tokens ...)`.
- `restoreSession` → `connect(tenantDbUrl, tenantAnonKey, tenantAuthRequired)` with no tokens, which takes the stored-session path.
- `signOut` → `disconnect()` (clears the stored JWT), then `clearAllAuthSecrets()`.

> [!NOTE]
> `onUnexpectedSignedOut` is a broadcast stream with no replay. A sign-out that happens before `SessionMonitorCubit.start` subscribes (for example, during `recoverSession` at cold start) is not delivered. The outbox's auth-blocked path and `UnauthorizedFailure` on pull are the safety net.

### 4.4 Operator session, secure storage, device session id and single-device heartbeat

#### 4.4.1 `OperatorSession` entity (`lib/features/auth/domain/entities/operator_session.dart`)

`Equatable`, immutable. All 12 fields are in `props`.

| Field | Dart type | JSON key | `fromJson` default | Meaning |
|---|---|---|---|---|
| `email` | `String` | `email` | `''` | Lower-cased operator / tenant login. **Also the tenant partition key for all local data.** |
| `clientName` | `String` | `clientName` | `'Valued Partner'` | Contact name of the client |
| `businessName` | `String` | `businessName` | `'FinRoute Collect'` | Lender business name |
| `tenantDbUrl` | `String` | `tenantDbUrl` | `''` | Tenant Supabase URL |
| `tenantAnonKey` | `String` | `tenantAnonKey` | `''` | Tenant anon/publishable key |
| `tenantAuthRequired` | `bool` | `tenantAuthRequired` | `false` (`== true`) | Tenant RLS requires a JWT |
| `deviceSessionManaged` | `bool` | `deviceSessionManaged` | `false` | `true` when login went through `tenant-login`. Enables the heartbeat and the Change Password menu item. |
| `mustChangePassword` | `bool` | `mustChangePassword` | `false` | Forces the password-change screen |
| `rememberMe` | `bool` | `rememberMe` | `false` | Picks the 7-day or 1-day local expiry |
| `loginTimestampMs` | `int` | `loginTimestampMs` | `0` | Epoch ms of sign-in |
| `expiresAtMs` | `int` | `expiresAtMs` | `0` | Local session expiry (epoch ms) |
| `subscriptionExpiresAtMs` | `int?` | `subscriptionExpiresAtMs` | `null` | Plan expiry, display only |

Derived members:

```dart
String get displayBusinessName =>            // businessName.trim() → clientName.trim() → 'FinRoute Collect'
bool isLocallyExpired(DateTime now) => expiresAtMs > 0 && now.millisecondsSinceEpoch > expiresAtMs;
bool get hasValidTenantConfig => email.isNotEmpty && tenantDbUrl.isNotEmpty && tenantAnonKey.isNotEmpty;
OperatorSession copyWith({...all fields...});
Map<String, dynamic> toJson();              // exactly the 12 keys above
```

#### 4.4.2 Secure storage (`SecureStorageService`)

Backed by `FlutterSecureStorage` (iOS `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)`).

| Key | Content | Written by | Cleared by |
|---|---|---|---|
| `finroute_device_session_id` | UUID v4, generated once per install | `getOrCreateDeviceSessionId()` | never (survives sign-out) |
| `finroute_operator_session_v1` | `jsonEncode(OperatorSession.toJson())` | `signIn`, `changePassword` | `clearOperatorSession()` / `clearAllAuthSecrets()` |
| `finroute_tenant_auth_session_v1` | `jsonEncode(supabase Session.toJson())`, i.e. the tenant access + refresh token | `TenantSupabaseManager` on every auth event with a session | `clearTenantAuthSession()` / `clearAllAuthSecrets()` / `disconnect(clearStoredAuth:true)` |

`getOrCreateDeviceSessionId()` returns the stored value only if it matches `^[A-Za-z0-9-]{16,64}$`. Otherwise it generates `Uuid().v4()`, writes it and returns it. `clearAllAuthSecrets()` deletes the operator session and the tenant auth session in parallel and **keeps the device id**.

#### 4.4.3 Session restore (cold start) and offline launch rule

`AuthBloc` handles `AuthStarted` (droppable) → `SupabaseAuthRepository.restoreSession()`:

1. Read `finroute_operator_session_v1`. If it is null or empty, return `null` (unauthenticated).
2. `jsonDecode`. If the result is not a `Map<String, dynamic>`, or decoding throws `FormatException`, clear all secrets and return `null`.
3. `OperatorSession.fromJson`. If `!hasValidTenantConfig` or `isLocallyExpired(now)`, clear all secrets and return `null`.
4. `TenantSupabaseManager.connect(tenantDbUrl, tenantAnonKey, tenantAuthRequired)` with no tokens, so it recovers the stored JWT and swallows errors.
5. Return the session. `AuthBloc` emits `passwordChangeRequired` or `authenticated`.

**No network call is made during restore.** An operator who opens the app with no signal and holds a non-expired local session goes straight to the ledger with cached data. Server-side validity is re-checked by the heartbeat once the network is back.

#### 4.4.4 `SessionMonitorCubit` (heartbeat, expiry guard, revocation)

**State** `SessionMonitorState { bool isMonitoring = false; DateTime? lastCheckedAt; String? revocationNotice; }` has `copyWith(..., clearRevocation)`.

**Constructor defaults:** `heartbeatInterval = 60 s`, `expiryCheckInterval = 30 s`, `clock = DateTime.now`. The optional `AppPreferences` picks Telugu messages when `languageCode == 'te'`.

**`start(session)`**:

1. `stop()`, then `_activeSession = session`, then emit `SessionMonitorState(isMonitoring: true)`.
2. `Timer.periodic(30 s, _checkExpiry)`.
3. Subscribe to `authRepository.onUnexpectedTenantSignOut`. On an event (while active), `_emitRevoked` with EN "Your secure session ended. Please sign in again." / TE "మీ సురక్షిత సెషన్ ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి."
4. **Only if `session.deviceSessionManaged`**: run `checkNow()` immediately, then `Timer.periodic(60 s, checkNow)`.

**`checkNow()`**. It is also called on every app resume from `app.dart`.

```dart
if (session == null || _heartbeatInFlight) return;   // single-flight
if (_checkExpiry()) return;                           // local expiry wins
if (!session.deviceSessionManaged) return;            // legacy logins: no heartbeat
_heartbeatInFlight = true;
try {
  final result = await _authRepository.pingHeartbeat(email: session.email);
  if (_activeSession == null) return;
  if (result.active == false) {
    _emitRevoked(result.reason == 'suspended' ? SUSPENDED_MSG : OTHER_DEVICE_MSG);
    return;
  }
  emit(state.copyWith(lastCheckedAt: _clock()));     // active == true OR null (offline) → keep working
} finally { _heartbeatInFlight = false; }
```

| Trigger | Message EN | Message TE |
|---|---|---|
| `active == false`, `reason == 'suspended'` | "Your account has been suspended. Please contact your administrator." | "మీ ఖాతా తాత్కాలికంగా నిలిపివేయబడింది. దయచేసి మీ అడ్మినిస్ట్రేటర్‌ను సంప్రదించండి." |
| `active == false`, any other reason | "You were signed out because this account was opened on another device or ended by your administrator." | "ఈ ఖాతా మరొక ఫోన్‌లో తెరవబడినందున లేదా అడ్మిన్ సెషన్ ముగించినందున మీరు లాగౌట్ అయ్యారు." |
| local expiry (`isLocallyExpired`) | "Your session has expired for security. Please sign in again." | "భద్రత కోసం మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి." |
| unexpected tenant `signedOut` | "Your secure session ended. Please sign in again." | (see above) |

**Offline grace rules:**

- `pingHeartbeat` converts **every** exception (no network, DNS failure, timeout, 5xx) into `active: null`, which is treated like success. Only an explicit `active: false` from the server revokes.
- Local expiry (1 day, or 7 days with Remember me) is enforced even offline, every 30 s and before each heartbeat.
- There is no "grace period" counter. Unlimited offline work is allowed until the local expiry.

**`_emitRevoked(notice)`** calls `stop()` (cancels both timers and the subscription, nulls the session, emits a default state if it was monitoring), then emits `SessionMonitorState(revocationNotice: notice)`. `app.dart` turns this into `AuthSessionRevoked(notice)`. `AuthBloc._onSessionRevoked` then runs `signOut(session)`: best-effort `tenant-session/logout`, tenant `disconnect()`, `clearAllAuthSecrets()`. It emits `AuthState(status: unauthenticated, noticeMessage: notice)`, the router returns to Login, and the login screen shows the notice. The Drift mirror and outbox stay on the device.

**Conflict semantics (single device):** the server owns the lock. When the same account signs in on phone B, `tenant-login` registers B's `deviceSessionId` as active. Phone A's next heartbeat (≤ 60 s, or on resume) gets `active:false` and A is signed out with the "another device" message. A's unsent outbox rows remain locally under A's tenant email and sync if A signs in again later.

### 4.5 Local Drift schema (`lib/core/database/app_database.dart`)

- **Database:** `AppDatabase extends _$AppDatabase`. The file is opened with `driftDatabase(name: 'finroute_collect_v1')` from `drift_flutter`, which uses the app-private documents directory. The constructor `AppDatabase([QueryExecutor? executor])` lets tests pass `NativeDatabase.memory()`.
- **`schemaVersion => 1`.** There is **no `MigrationStrategy` override**, so drift's default `onCreate` creates all tables and no `onUpgrade` steps exist. A future schema change must bump the version and add a `migration` getter.
- **No secondary indexes are declared.** Every table only has its composite primary key, and every query filters by `tenant_email` (the first PK column, so the PK index serves it).
- **Naming:** drift snake_cases tables and columns (`LocalCustomers` → `local_customers`, `tenantEmail` → `tenant_email`).
- **SQL types:** `TextColumn` → `TEXT`, `IntColumn` → `INTEGER`, `RealColumn` → `REAL`, `BoolColumn` → `INTEGER` with `CHECK (col IN (0, 1))`. Columns are `NOT NULL` unless marked nullable.
- **Tenant key:** every write path stores `tenantEmail.trim().toLowerCase()`.

#### 4.5.1 `local_villages` (class `LocalVillages`)

PK (`tenant_email`, `id`).

| Column | Dart | SQL | Null | Default |
|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — |
| `id` | String | TEXT | no | — |
| `name` | String | TEXT | no | — |
| `display_order` | int | INTEGER | no | `0` |

> [!NOTE]
> `local_villages` is declared but **never read or written** by `LedgerLocalDao`. Village ownership is carried on customer rows (`village_name` / `village_id`) and on divider rows (`is_village_divider = 1`).

#### 4.5.2 `local_customers` (class `LocalCustomers`)

PK (`tenant_email`, `id`). Holds both borrowers and **village divider rows**.

| Column | Dart | SQL | Null | Default | Mirrors remote `customers.` |
|---|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — | — |
| `id` | String | TEXT | no | — | `id` (e.g. `CUST-101`, `VILLAGE-<ms>`) |
| `name` | String | TEXT | no | — | `name` |
| `phone` | String | TEXT | no | `''` | `phone` |
| `disbursed` | double | REAL | no | `0` | `disbursed` (total payable for the cycle) |
| `original_amount` | double | REAL | no | `0` | `original_amount` (principal) |
| `disbursed_date` | String | TEXT | no | `''` | `disbursed_date`, stored locally as display `DD/MM/YYYY` |
| `start_week_id` | String? | TEXT | yes | — | `start_week_id` |
| `is_village_divider` | bool | INTEGER (0/1) | no | `false` | `is_village_divider` |
| `village_name` | String | TEXT | no | `''` | `village_name` |
| `village_id` | String? | TEXT | yes | — | `village_id` |
| `row_order` | int | INTEGER | no | `0` | `row_order`. **Rewritten locally to `i + 1` on every `saveSnapshot`.** |
| `renewed_at_week` | String? | TEXT | yes | — | `renewed_at_week` |
| `past_cycle_payments_json` | String? | TEXT | yes | — | `past_cycle_payments` (jsonb `{weekId: amount}`); `NULL` when empty |
| `is_archived` | bool | INTEGER (0/1) | no | `false` | `is_archived` |
| `carried_paid` | double | REAL | no | `0` | `carried_paid` |

#### 4.5.3 `local_weeks` (class `LocalWeeks`)

PK (`tenant_email`, `id`).

| Column | Dart | SQL | Null | Default | Remote |
|---|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — | — |
| `id` | String | TEXT | no | — | `weeks.id` (`week_<ms>` when created on the phone) |
| `col_index` | int | INTEGER | no | `1` | `col_index` |
| `label` | String | TEXT | no | — | `label` |
| `week_date` | String | TEXT | no | `''` | `week_date`, stored locally as `DD/MM/YYYY` |

#### 4.5.4 `local_payments` (class `LocalPayments`)

PK (`tenant_email`, `customer_id`, `week_id`). There is one row per payment cell.

| Column | Dart | SQL | Null | Default |
|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — |
| `customer_id` | String | TEXT | no | — |
| `week_id` | String | TEXT | no | — |
| `amount` | double | REAL | no | `0` |

A cell set to `0` is stored as a row with `amount = 0`. Rows are never deleted individually.

#### 4.5.5 `local_reconciliations` (class `LocalReconciliations`)

PK (`tenant_email`, `week_id`).

| Column | Dart | SQL | Null | Default | Remote `weekly_reconciliation.` |
|---|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — | — |
| `week_id` | String | TEXT | no | — | `week_id` |
| `prev_cash` | double? | REAL | yes | — | `prev_cash`. `NULL` means "carry forward the previous week's closing cash". |
| `expenses` | double | REAL | no | `0` | `expenses` |
| `amount_given` | double | REAL | no | `0` | `amount_given` |
| `salaries` | double | REAL | no | `0` | `salaries` |
| `notes` | String | TEXT | no | `''` | `notes` |
| `collections_snapshot` | double? | REAL | yes | — | `collections_snapshot`. Non-null means collections are frozen (closed period). |

#### 4.5.6 `local_loan_archive` (class `LocalLoanArchive`)

PK (`tenant_email`, `id`).

| Column | Dart | SQL | Null | Default | Remote `loan_archive.` |
|---|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — | — |
| `id` | String | TEXT | no | — | `id` (`ARC-<ms>-<custId>`, `ARC-DEL-<ms>-<custId>`) |
| `original_customer_id` | String | TEXT | no | `''` | `original_customer_id` |
| `name` | String | TEXT | no | — | `name` |
| `phone` | String | TEXT | no | `''` | `phone` |
| `village_name` | String | TEXT | no | `''` | `village_name` |
| `village_id` | String? | TEXT | yes | — | `village_id` |
| `disbursed` | double | REAL | no | `0` | `disbursed` |
| `original_amount` | double | REAL | no | `0` | `original_amount` |
| `total_repaid` | double | REAL | no | `0` | `total_repaid` |
| `final_balance` | double | REAL | no | `0` | `final_balance` |
| `status` | String | TEXT | no | `'Paid Off'` | `status` (`Paid Off`, `Active`, `Archived`, `Deleted`, `Loan Renewed`) |
| `reason` | String | TEXT | no | `''` | `reason` |
| `date_archived` | String | TEXT | no | `''` | `date_archived`, stored locally as `DD/MM/YYYY` |
| `payments_snapshot_json` | String | TEXT | no | `'{}'` | `payments_snapshot` (jsonb `{weekId: amount}`) |

#### 4.5.7 `local_periods` (class `LocalPeriods`)

PK (`tenant_email`, `id`).

| Column | Dart | SQL | Null | Default |
|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — |
| `id` | String | TEXT | no | — |
| `period_no` | int | INTEGER | no | — (required) |
| `start_week_id` | String | TEXT | no | `''` |
| `end_week_id` | String | TEXT | no | `''` |
| `start_col` | int | INTEGER | no | `0` |
| `end_col` | int | INTEGER | no | `0` |
| `start_date` | String | TEXT | no | `''` (`DD/MM/YYYY`) |
| `end_date` | String | TEXT | no | `''` (`DD/MM/YYYY`) |
| `status` | String | TEXT | no | `'closed'` |
| `totals_json` | String | TEXT | no | `'{}'` |
| `pdf_path` | String? | TEXT | yes | — |
| `sheet_path` | String? | TEXT | yes | — |
| `json_path` | String? | TEXT | yes | — |
| `pdf_bytes` | int? | INTEGER | yes | — |
| `closed_at` | String? | TEXT | yes | — (raw server timestamp string) |
| `closed_by` | String | TEXT | no | `''` |
| `purged_at` | String? | TEXT | yes | — |

#### 4.5.8 `local_adjustments` (class `LocalAdjustments`)

PK (`tenant_email`, `id`).

| Column | Dart | SQL | Null | Default |
|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — |
| `id` | String | TEXT | no | — (`ADJ-<ms>-<0..998>`) |
| `week_id` | String | TEXT | no | — |
| `customer_id` | String? | TEXT | yes | — (only for `kind == 'payment'`) |
| `kind` | String | TEXT | no | — (`payment`, `expenses`, `amount_given`, `salaries`) |
| `amount` | double | REAL | no | `0` |
| `reason` | String | TEXT | no | `''` |
| `ref_period_no` | int? | INTEGER | yes | — |
| `ref_week_id` | String? | TEXT | yes | — |
| `created_by` | String | TEXT | no | `''` |
| `created_at` | String? | TEXT | yes | — (ISO-8601 UTC) |

#### 4.5.9 `local_tenant_settings` (class `LocalTenantSettings`)

PK (`tenant_email`). There is one row per tenant.

| Column | Dart | SQL | Null | Default |
|---|---|---|---|---|
| `tenant_email` | String | TEXT | no | — |
| `business_name` | String | TEXT | no | `''` |
| `lender_name` | String | TEXT | no | `''` |
| `phone` | String | TEXT | no | `''` |
| `collection_day` | String | TEXT | no | `''` |
| `notes` | String | TEXT | no | `''` |
| `period_months` | int | INTEGER | no | `4` |
| `periods_kept` | int | INTEGER | no | `3` |
| `periods_supported` | bool | INTEGER (0/1) | no | `false` |
| `last_synced_at_ms` | int? | INTEGER | yes | — |

#### 4.5.10 `outbox_queue` (class `OutboxQueue`)

PK (`id`). Holds all tenants, partitioned by `tenant_email`.

| Column | Dart | SQL | Null | Default | Meaning |
|---|---|---|---|---|---|
| `id` | String | TEXT | no | — | UUID v4 |
| `tenant_email` | String | TEXT | no | — | lower-cased tenant key |
| `action_type` | String | TEXT | no | — | one of the 15 types in 4.10.2 |
| `coalesce_key` | String? | TEXT | yes | — | dedupe key (4.10.3) |
| `label` | String | TEXT | no | `''` | human label shown in the Sync sheet |
| `payload_json` | String | TEXT | no | — | `jsonEncode(payload)` |
| `state` | String | TEXT | no | `'pending'` | `pending` / `sending` / `failed` |
| `attempts` | int | INTEGER | no | `0` | number of failed executions |
| `last_error` | String? | TEXT | yes | — | `error.toString()` of the last failure |
| `created_at_ms` | int | INTEGER | no | — | epoch ms. **FIFO order key.** |

#### 4.5.11 `LedgerLocalDao` (`lib/core/database/ledger_local_dao.dart`)

Every method lower-cases and trims `tenantEmail` before use.

| Method | Behavior |
|---|---|
| `Future<LedgerSnapshot> loadSnapshot(String tenantEmail)` | Selects all tenant rows: customers ordered by `row_order ASC`, weeks by `col_index ASC`, periods by `period_no ASC`; payments, recons, archive, adjustments and settings unordered. Groups payments into `customerId → {weekId: amount}`. Builds `LedgerCustomer` with synthetic `rowId = 'row-${id}-${i}'` (i = index in the ordered list) and decodes `past_cycle_payments_json` with `_decodeDoubleMap`. Runs `LedgerCalculator.normalizeCustomers` then `attachAdjustmentTotals(customers, adjustments, weeks)`. Builds the recon map keyed by `weekId`, the archive with `_decodeDoubleMap(payments_snapshot_json)`, and periods with `_decodeDynamicMap(totals_json)`. Settings fall back to `periodsSupported=false`, `periodMonths=4`, `periodsKept=3`, an empty `LenderProfile`, and `lastSyncedAt` from `last_synced_at_ms`. |
| `Future<void> saveSnapshot(String tenantEmail, LedgerSnapshot s, {OutboxItem? enqueueOutbox})` | **One transaction.** (1) DELETE all tenant rows from customers, weeks, payments, reconciliations, loan_archive, periods and adjustments. (2) One `batch` of `insertAll(..., InsertMode.insertOrReplace)` for each non-empty list. Customers get `row_order = i + 1` in list order. `past_cycle_payments_json` is `NULL` if the map is empty, else `jsonEncode`. Each `payments` map entry becomes a `local_payments` row. Archive `payments_snapshot_json = jsonEncode(payments)` and period `totals_json = jsonEncode(totals)`. (3) `insertOnConflictUpdate` on `local_tenant_settings` (all fields incl. `last_synced_at_ms`). (4) If `enqueueOutbox` is given, `_enqueueOutboxInTxn` **inside the same transaction**. |
| `Future<void> upsertPaymentAndEnqueue({tenantEmail, customerId, weekId, amount, outboxItem})` | One transaction: `insertOnConflictUpdate` into `local_payments`, then `_enqueueOutboxInTxn(outboxItem)`. This is the fast path for payment cells; it does not rewrite the whole snapshot. |
| `Future<void> enqueueOutbox(OutboxItem item)` | `transaction(() => _enqueueOutboxInTxn(item))` |
| `_enqueueOutboxInTxn(item)` | If `coalesceKey` is non-empty: `DELETE FROM outbox_queue WHERE tenant_email = key AND coalesce_key = item.coalesceKey AND state != 'sending'`. Then `INSERT` the new row with its own `createdAtMs` (so the replacement moves to the **tail** of the FIFO). |
| `Future<List<OutboxItem>> loadOutbox(String tenantEmail)` | Selects the tenant's queue `ORDER BY created_at_ms ASC` and maps the state string (`'sending'`, `'failed'`, anything else → `pending`). |
| `Future<void> resetInterruptedSending(String tenantEmail)` | `UPDATE ... SET state='pending' WHERE tenant_email = key AND state='sending'` (crash recovery) |
| `Future<void> updateOutboxItem(String id, {required OutboxItemState state, int? attempts, String? lastError, bool clearError = false})` | Writes `state` always; `attempts` only if non-null; `last_error` = NULL if `clearError`, the new value if non-null, else unchanged |
| `Future<void> removeOutboxItem(String id)` | DELETE by id |
| `Future<void> retryAllFailed(String tenantEmail)` | `UPDATE ... SET state='pending', last_error=NULL WHERE tenant_email = key AND state='failed'` (`attempts` kept) |
| `_decodeDoubleMap(String?)` | null/empty/invalid JSON/non-map → `const {}`; values: `num → toDouble()`, else `double.tryParse(toString())`; unparsable entries dropped |
| `_decodeDynamicMap(String?)` | null/empty/invalid/non-map → `const {}` |

### 4.6 Domain entities (`lib/features/ledger/domain/entities/ledger_models.dart`)

Every class extends `Equatable` and is immutable. Amounts are `double` (rupees, no paise rounding at the model level). Dates inside the domain are **display strings `DD/MM/YYYY`**. Conversion to ISO `YYYY-MM-DD` happens only at the Supabase boundary (`WeekDateUtils.toIsoDate` on write, `toDisplayDate` on read).

> [!NOTE]
> Except for `LenderProfile.toJson()`, these entities have **no `fromJson`/`toJson`**. JSON mapping is hand-written in three places: the remote datasource (4.8, snake_case → entity), the DAO (4.5.11, columns ↔ entity), and the cubit/executor payloads (4.10.2, camelCase payload → snake_case columns). The tables below give each field's remote column so the mapping is explicit.

#### 4.6.1 `LedgerWeek`

| Field | Type | Remote `weeks.` | Notes |
|---|---|---|---|
| `id` | `String` | `id` | |
| `colIndex` | `int` | `col_index` (default 1) | 1-based column number; used for period ranges |
| `label` | `String` | `label` | e.g. "Week 12" |
| `date` | `String` | `week_date` → `DD/MM/YYYY` | |

It has `copyWith(id, colIndex, label, date)`. `props` lists all 4 fields.

#### 4.6.2 `LedgerCustomer`

One row of the ledger list. It is either a borrower or a **village divider** (`isVillageDivider == true`). Dividers are section headers stored in the same `customers` table.

| Field | Type | Default | Remote `customers.` | Meaning |
|---|---|---|---|---|
| `id` | `String` | required | `id` | Business id, `CUST-NNN` or `VILLAGE-<ms>` |
| `rowId` | `String` | required | — (synthetic) | Stable UI key. Remote/DAO: `'row-${id}-${index}'`. New rows: `'row-${id}-${ms}-${rand0..9998}'`. |
| `name` | `String` | required | `name` | |
| `phone` | `String` | `''` | `phone` | |
| `disbursed` | `double` | `0` | `disbursed` | **Total payable** for the current cycle |
| `originalAmount` | `double` | `0` | `original_amount` | Sanctioned principal. Normalized to `disbursed` when ≤ 0. |
| `disbursedDate` | `String` | `''` | `disbursed_date` | `DD/MM/YYYY` |
| `startWeekId` | `String?` | null | `start_week_id` | |
| `isVillageDivider` | `bool` | `false` | `is_village_divider` | |
| `villageName` | `String` | `''` | `village_name` | Resolved owning village |
| `villageId` | `String?` | null | `village_id` | |
| `rowOrder` | `int` | `0` | `row_order` | |
| `renewedAtWeek` | `String?` | null | `renewed_at_week` | Week id where the current cycle began |
| `pastCyclePayments` | `Map<String,double>` | `{}` | `past_cycle_payments` | Previous-cycle payments by week (still counted in week collections) |
| `isArchived` | `bool` | `false` | `is_archived` | Archived via batch archive; hidden from tracker and KPIs |
| `carriedPaid` | `double` | `0` | `carried_paid` | Amount carried in from before (counts toward total paid) |
| `adjustmentPaid` | `double` | `0` | — (derived) | Sum of `payment` adjustments for this customer (4.7.2) |
| `payments` | `Map<String,double>` | `{}` | from `payments` table | `weekId → amount` for the **current cycle** |

Method `double paymentForWeek(String? weekId)` returns `weekId == null ? 0 : payments[weekId] ?? 0`.

`copyWith` takes all fields plus `bool clearVillageId = false`. `villageId` becomes `null` when `clearVillageId` is set. Note that nullable fields other than `villageId` (`startWeekId`, `renewedAtWeek`) cannot be cleared through `copyWith`.

#### 4.6.3 `WeeklyReconEntry`

| Field | Type | Default | Remote `weekly_reconciliation.` |
|---|---|---|---|
| `weekId` | `String` | required | `week_id` |
| `prevCash` | `double?` | null | `prev_cash` (null = auto carry-forward) |
| `expenses` | `double` | 0 | `expenses` |
| `amountGiven` | `double` | 0 | `amount_given` |
| `salaries` | `double` | 0 | `salaries` |
| `notes` | `String` | `''` | `notes` |
| `collectionsSnapshot` | `double?` | null | `collections_snapshot` (frozen collections) |

It has `copyWith(prevCash, clearPrevCash, expenses, amountGiven, salaries, notes, collectionsSnapshot)`. `weekId` is immutable.

#### 4.6.4 `ComputedWeekCash` (derived, never persisted)

Fields: `weekId`, `label`, `date`, `hasCustomPrev` (bool), `prevCash` (effective), `rawPrevCash` (double?, the stored value), `collections`, `collectionsFrozen` (bool), `expenses`, `amountGiven`, `salaries`, `netCash`. All are required.

#### 4.6.5 `ReconciliationSummary` (derived)

Fields: `computedWeeks` (`List<ComputedWeekCash>`, default `[]`), `grandTotalCollections`, `grandTotalExpenses`, `grandTotalGiven`, `grandTotalSalaries`, `rollingCash` (all default 0). `ComputedWeekCash? forWeek(String weekId)` does a linear search.

#### 4.6.6 `ArchivedLoan`

| Field | Type | Default | Remote `loan_archive.` |
|---|---|---|---|
| `id` | `String` | required | `id` |
| `originalId` | `String` | required | `original_customer_id` (falls back to `id` on read) |
| `name` | `String` | required | `name` |
| `phone` | `String` | `''` | `phone` |
| `villageName` | `String` | `''` | `village_name` |
| `villageId` | `String?` | null | `village_id` |
| `disbursed` | `double` | 0 | `disbursed` |
| `originalAmount` | `double` | 0 | `original_amount` |
| `totalRepaid` | `double` | 0 | `total_repaid` |
| `finalBalance` | `double` | 0 | `final_balance` |
| `status` | `String` | `'Paid Off'` | `status` |
| `reason` | `String` | `''` | `reason` |
| `dateArchived` | `String` | `''` | `date_archived` → `DD/MM/YYYY` |
| `payments` | `Map<String,double>` | `{}` | `payments_snapshot` |

#### 4.6.7 `ClosedPeriod`

| Field | Type | Default | Remote `periods.` |
|---|---|---|---|
| `id` | `String` | required | `id` |
| `periodNo` | `int` | required | `period_no` (default 0) |
| `startWeekId`, `endWeekId` | `String` | required | `start_week_id`, `end_week_id` |
| `startCol`, `endCol` | `int` | required | `start_col`, `end_col` (default 0) |
| `startDate`, `endDate` | `String` | required | `start_date`, `end_date` → `DD/MM/YYYY` |
| `status` | `String` | required | `status` (default `'closed'`) |
| `totals` | `Map<String,dynamic>` | `{}` | `totals` (jsonb; shape = `PeriodCloseReport.toTotalsJson()`, 4.11.2) |
| `pdfPath`, `sheetPath`, `jsonPath` | `String?` | null | `pdf_path`, `sheet_path`, `json_path` (storage object paths) |
| `pdfBytes` | `int?` | null | `pdf_bytes` |
| `closedAt` | `String?` | null | `closed_at` (raw) |
| `closedBy` | `String` | `''` | `closed_by` |
| `purgedAt` | `String?` | null | `purged_at` |

`props` contains only `id, periodNo, startWeekId, endWeekId, startCol, endCol, startDate, endDate, status, pdfPath, sheetPath, jsonPath`. `totals`, `pdfBytes`, `closedAt`, `closedBy` and `purgedAt` do not take part in equality.

#### 4.6.8 `LedgerAdjustment` (a "correction")

| Field | Type | Default | Remote `adjustments.` |
|---|---|---|---|
| `id` | `String` | required | `id` |
| `weekId` | `String` | required | `week_id` |
| `customerId` | `String?` | null | `customer_id` |
| `kind` | `String` | required | `kind` ∈ `payment` \| `expenses` \| `amount_given` \| `salaries` |
| `amount` | `double` | required | `amount` (may be negative to reverse) |
| `reason` | `String` | required | `reason` |
| `refPeriodNo` | `int?` | null | `ref_period_no` (closed period being corrected) |
| `refWeekId` | `String?` | null | `ref_week_id` |
| `createdBy` | `String` | `''` | `created_by` |
| `createdAt` | `String?` | null | `created_at` |

#### 4.6.9 `LenderProfile`

Fields `businessName`, `lenderName`, `phone`, `collectionDay`, `notes` are all `String`, default `''`. They come from `tenant_settings.business_name / lender_name / phone / collection_day / notes`. It has `copyWith`.

`toJson()` returns `{'businessName','lenderName','phone','collectionDay','notes'}` (camelCase). This is also the `lenderProfile` outbox payload and the `AppPreferences` lender-profile cache.

#### 4.6.10 `VillageOption`, `VillageSection`, `LedgerKpis`, `PeriodDueInfo` (derived)

- `VillageOption { rowId, id, name }`: one per divider row.
- `VillageSection { id, rowId?, name, isDefault, customers, weekCollected, totalPaid, balanceDue }`. `id` is `'general'` for the default section, else the divider's `rowId`.
- `LedgerKpis { originalCapital, totalPayable, totalCollections, balanceDue, netCashInHand, activeCount, paidOffCount }` (all default 0) with getter `int totalCustomers => activeCount + paidOffCount`.
- `PeriodDueInfo { bool due = false; DateTime? startDate; DateTime? dueDate; int openWeekCount = 0; }`.

#### 4.6.11 `LedgerSnapshot` (aggregate root of the cache)

| Field | Type | Default |
|---|---|---|
| `weeks` | `List<LedgerWeek>` | `[]` |
| `customers` | `List<LedgerCustomer>` | `[]` (ledger order, dividers included) |
| `weeklyReconciliation` | `Map<String, WeeklyReconEntry>` | `{}` (key = weekId) |
| `archive` | `List<ArchivedLoan>` | `[]` |
| `periods` | `List<ClosedPeriod>` | `[]` |
| `adjustments` | `List<LedgerAdjustment>` | `[]` |
| `periodsSupported` | `bool` | `false` (tenant has both `periods` and `adjustments` tables) |
| `periodMonths` | `int` | `4` |
| `periodsKept` | `int` | `3` |
| `lenderProfile` | `LenderProfile` | `const LenderProfile()` |
| `lastSyncedAt` | `DateTime?` | null (set to `DateTime.now()` on each successful cloud pull) |

`bool get isEmpty => customers.isEmpty && weeks.isEmpty && archive.isEmpty;` It has a full `copyWith`, and `lastSyncedAt` cannot be cleared through it.

#### 4.6.12 Outbox / sync entities (`lib/core/sync/outbox_models.dart`)

- `enum OutboxItemState { pending, sending, failed }`. It is stored as `state.name`.
- `OutboxItem { id, tenantEmail, actionType, coalesceKey?, label = '', payloadJson, state = pending, attempts = 0, lastError?, createdAtMs }`.
- `SyncStatusSnapshot` (the `SyncCubit` state):

| Field | Type | Default | Meaning |
|---|---|---|---|
| `entries` | `List<OutboxItem>` | `[]` | Full FIFO queue for the active tenant |
| `isSending` | `bool` | false | A drain loop is running |
| `authBlocked` | `bool` | false | Queue paused after an RLS / permission error |
| `nextRetryAtMs` | `int?` | null | Epoch ms of the scheduled backoff retry (only set for delays > 500 ms) |
| `cloudConnected` | `bool` | true | Last cloud interaction succeeded |
| `cloudError` | `String?` | null | Last error text |
| `statusBannerText` | `String?` | null | Set by the repository ("Showing data saved on this device", "Waking database (attempt n/2)…"). It is **not rendered** by the current UI; the UI uses localized strings instead. |

Derived getters:

```dart
int get pendingCount => entries.where((e) => e.state != OutboxItemState.failed).length; // pending + sending
int get failedCount  => entries.where((e) => e.state == OutboxItemState.failed).length;
bool get hasUnsent   => pendingCount > 0 || failedCount > 0;
```

`copyWith` has clear-flags `clearNextRetry`, `clearCloudError` and `clearStatusBannerText`.

### 4.7 `LedgerCalculator` (`lib/features/ledger/domain/services/ledger_calculator.dart`)

`abstract final class LedgerCalculator` holds pure static functions that port the web app's `useLedgerCalculations.js`, `periods.js` and `customerNormalization.js`. There is also `enum CustomerStatusFilter { all, active, paidOff }`.

Two conventions are used throughout:

- **Dividers contribute 0** to every money computation.
- **Effective column:** `col = week.colIndex > 0 ? week.colIndex : index + 1`.

#### 4.7.1 Per-customer money

$$\text{totalPaid}(c) = \sum_{w} c.\text{payments}[w] + c.\text{carriedPaid} + c.\text{adjustmentPaid}$$

$$\text{balanceDue}(c) = \max\left(0,\ c.\text{disbursed} - \text{totalPaid}(c)\right)$$

```dart
static String statusOf(LedgerCustomer c) {
  if (c.isVillageDivider) return '';
  if (c.isArchived) return 'Archived';
  return balanceDue(c) <= 0 ? 'Paid Off' : 'Active';
}
```

`pastCyclePayments` are **not** part of `totalPaid`. They only count toward week collections (cash book). A customer with `disbursed = 0` and no payments is therefore `Paid Off`.

There is no stored "progress %" field. Screens derive progress as `totalPaid / disbursed`, clamped by the UI, from these two functions.

#### 4.7.2 Adjustment totals (`customerAdjustmentTotal`, `attachAdjustmentTotals`)

```dart
static double customerAdjustmentTotal(List<LedgerAdjustment> adjustments, LedgerCustomer c, List<LedgerWeek> weeks) {
  if (c.isVillageDivider) return 0;
  final weekCols = {for (i, w) in weeks: w.id: (w.colIndex > 0 ? w.colIndex : i + 1)};
  final renewedCol = c.renewedAtWeek != null ? weekCols[c.renewedAtWeek] : null;
  var sum = 0.0;
  for (final adj in adjustments) {
    if (adj.kind != 'payment' || adj.customerId != c.id) continue;
    if (renewedCol != null) {
      final adjCol = weekCols[adj.weekId] ?? 1 << 30;   // unknown week counts as "after renewal"
      if (adjCol < renewedCol) continue;                // corrections before renewal belong to the old cycle
    }
    sum += adj.amount;
  }
  return sum;
}
```

`attachAdjustmentTotals(customers, adjustments, weeks)` maps each non-divider customer to `copyWith(adjustmentPaid: total)` and returns the same instance when the value is unchanged. It runs after every load (DAO and remote) and after `addAdjustment`, `deleteAdjustment` and `renewCustomer`.

#### 4.7.3 Normalization (`normalizeCustomers`)

This runs on every load, both local and remote, before `attachAdjustmentTotals`.

1. `cleanName(s) = s.trim()`, internal whitespace collapsed to a single space, lower-cased. `hasValidId(c) = c.id.isNotEmpty && c.id != 'CUST-'`.
2. **Drop empty duplicates.** A non-divider row is an *empty duplicate* when `!hasValidId && phone.isEmpty && disbursed <= 0 && no payment > 0`. Such a row is removed if its non-empty name (cleaned) equals the cleaned name of any "real" row (valid id + non-empty phone + non-empty name).
3. Walk the remaining rows with index `i`:
   - **Id repair:** if the id is empty, equals `'CUST-'`, or was already seen, replace it with `'CUST-${i + 1}'`.
   - **Divider detection:** `isDivider = c.isVillageDivider || id.startsWith('VILLAGE-') || c.name.contains('VILLAGE:')`.
   - On a divider: `currentVillageName = (villageName.isNotEmpty ? villageName : name)` with `'📍 VILLAGE:'` and `'VILLAGE:'` removed and trimmed. `currentVillageId = c.villageId ?? (id does not start with 'CUST-' ? id : null) ?? 'VIL-${i + 1}'`.
   - `villageName` = divider ? current : (own non-empty `villageName` ?? current). `villageId` = divider ? current : (own ?? current).
   - `originalAmount = originalAmount > 0 ? originalAmount : disbursed`.

Customers listed before the first divider inherit `''` / `null` (the "General" section).

#### 4.7.4 Week collections (`weekCollections(customers, weekId, archive)`)

For each non-divider customer:

- `current = payments[weekId] ?? 0`
- `past = pastCyclePayments[weekId] ?? 0`
- **Archive fallback:** if `past == 0` and the archive is non-empty, find the **first** archived loan that matches the customer and has an entry for `weekId`, and use that amount. A match is any of: `a.originalId` is non-empty and equals `c.id`; or `a.id == c.id`; or `a.name.trim()` is non-empty and equals `c.name.trim()` case-insensitively.
- `total += current + past`

Ids are compared exactly, so `CUST-1` never matches `CUST-10` (there is a regression test for this).

#### 4.7.5 Rolling cash reconciliation (`computeReconciliation`)

Inputs: `weeks` (in order), `customers`, `reconMap`, `archive`, `adjustments`.

1. Bucket adjustments by `weekId` into `{payment, expenses, amount_given, salaries}` sums. Kinds outside these four are ignored.
2. Start `rollingCash = 0`. For each week `w` in order:

```dart
final entry = reconMap[w.id] ?? WeeklyReconEntry(weekId: w.id);
final frozen = entry.collectionsSnapshot != null;
final collections = frozen
    ? entry.collectionsSnapshot!                                       // closed period: frozen, adj NOT re-added
    : weekCollections(customers, w.id, archive) + adj['payment'];
final hasCustomPrev = entry.prevCash != null;
final prevCash   = hasCustomPrev ? entry.prevCash! : rollingCash;     // carry-forward
final expenses   = entry.expenses    + adj['expenses'];
final amountGiven= entry.amountGiven + adj['amount_given'];
final salaries   = entry.salaries    + adj['salaries'];
final netCash    = prevCash + collections - expenses - amountGiven - salaries;
rollingCash = netCash;                                                // next week's default opening cash
```

3. Grand totals are the sums of `collections`, `expenses`, `amountGiven` and `salaries` across all weeks. `ReconciliationSummary.rollingCash` is the last week's `netCash` (0 when there are no weeks).

**Carry-forward rule:** a week's opening cash equals the previous week's closing cash unless the operator typed an explicit `prevCash` override. The override then also becomes the base for all later weeks.

#### 4.7.6 KPIs (`computeKpis(customers, reconciliation)`)

These are computed over customers that are neither dividers nor `isArchived`:

| KPI | Formula |
|---|---|
| `originalCapital` | Σ (`originalAmount > 0 ? originalAmount : disbursed`) |
| `totalPayable` | Σ `disbursed` |
| `totalCollections` | Σ `totalPaid(c)` |
| `balanceDue` | Σ `balanceDue(c)` |
| `netCashInHand` | `reconciliation.rollingCash` |
| `paidOffCount` / `activeCount` | count where `balanceDue <= 0` / `> 0` |

#### 4.7.7 Periods

```dart
// Weeks after the last closed period.
static List<LedgerWeek> openPeriodWeeks(List<LedgerWeek> weeks, List<ClosedPeriod> periods) {
  if (periods.isEmpty) return weeks;
  final maxEndCol = periods.fold<int>(0, (m, p) => p.endCol > m ? p.endCol : m);
  if (maxEndCol <= 0) return weeks;
  final startIdx = weeks.indexWhere((w) => (w.colIndex > 0 ? w.colIndex : weeks.indexOf(w) + 1) > maxEndCol);
  return startIdx == -1 ? const [] : weeks.sublist(startIdx);
}

static bool isWeekInClosedPeriod(LedgerWeek week, int index, List<ClosedPeriod> periods) {
  final col = week.colIndex > 0 ? week.colIndex : index + 1;
  return periods.any((p) => col >= p.startCol && col <= p.endCol);
}

// 4-month / 17-week reminder (web getPeriodDue).
static PeriodDueInfo computePeriodDue({required weeks, required periods, int periodMonths = 4, DateTime? today}) {
  final open = openPeriodWeeks(weeks, periods);
  if (open.isEmpty) return const PeriodDueInfo();
  final startDate = WeekDateUtils.parseFlexibleDate(open.first.date);
  if (startDate == null) return PeriodDueInfo(openWeekCount: open.length);
  final dueDate = WeekDateUtils.addMonthsClamped(startDate, periodMonths);
  final now = today ?? DateTime.now();
  return PeriodDueInfo(due: !now.isBefore(dueDate) || open.length >= 17,
                       startDate: startDate, dueDate: dueDate, openWeekCount: open.length);
}
```

`addMonthsClamped` clamps the day to the end of the target month, so 31 Jan + 1 month gives 28 or 29 Feb. The period is due when today ≥ start + `periodMonths` months, **or** when there are 17 or more open weeks.

#### 4.7.8 Villages, filtering and grouping

- `extractVillages(customers)` returns one `VillageOption(rowId, id, name)` per divider, in ledger order. `name` = `villageName` → `name` → `'Village'`.
- `resolveVillageName(customers, rowIdOrId)` walks in order, tracking the last divider's cleaned name. It returns the matching row's own `villageName`, else the tracked divider name, else `''`.
- `filterCustomers({customers, openWeeks, hasClosedPeriods, searchQuery = '', statusFilter = all, villageFilter = 'all'})` walks in order, starting with `currentDividerKey = '__general__'`:
  - **Divider:** set `currentDividerKey = c.rowId`. Skip it if `villageFilter != 'all'` and the key differs. Otherwise include it when the query is empty or matches the divider's `villageName` / `name` (case-insensitive contains).
  - **Borrower:** apply these rules in order:
    1. Skip if `villageFilter != 'all'` and the current key ≠ filter.
    2. Skip `isArchived`.
    3. Status filter: `active` requires `'Active'`, `paidOff` requires `'Paid Off'`.
    4. Query must match `name`, `phone`, `id` or `villageName` (lower-case contains).
    5. **Closed-period hiding:** if `hasClosedPeriods && balanceDue <= 0`, keep the row only if some open week has a non-zero payment or equals `renewedAtWeek`. Paid-off borrowers with no activity in the open period disappear.
  - Quirk: with a non-empty search, dividers that do not match are dropped, so matching borrowers end up in the default ("General") section when grouped.
- `groupByVillage({customers, selectedWeekId, generalLabel})` starts with a default section (`id 'general'`, name = `generalLabel`, `isDefault: true`). Each divider flushes the current section and starts a new one (`id = rowId`, name = `villageName` → `name` → `'Village'`). Each borrower adds `paymentForWeek(selectedWeekId)` to `weekCollected`, `totalPaid` to `totalPaid` and `balanceDue` to `balanceDue`. A section is emitted when it has customers **or** is not the default, so empty villages are shown and an empty General section is not.
- `nextCustomerId(existing)` finds the maximum `N` over upper-cased ids matching `^CUST-(\d+)$`, with a floor of 100. The candidate is `CUST-${max + 1}`, incremented until unused. An empty list gives `CUST-101`.

#### 4.7.9 Date helpers used by the data layer (`WeekDateUtils`)

| Function | Behavior |
|---|---|
| `parseFlexibleDate(raw)` | Accepts `D/M/YYYY` or `D-M-YYYY` (regex `^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$`), `YYYY-M-D` or `YYYY/M/D`, then falls back to `DateTime.tryParse`. Overflow dates such as 31/02/2026 return `null`. |
| `formatDmy(d, {separator='/'})` | `DD/MM/YYYY` |
| `formatIsoDate(d)` | `YYYY-MM-DD` |
| `toIsoDate(raw)` | parse → ISO, or `null` |
| `toDisplayDate(raw)` | parse → `DD/MM/YYYY`, or `''` |
| `recalculateWeeklyDates(weekOne, count)` | `count` dates, each 7 days apart, as `DD/MM/YYYY` |
| `addMonthsClamped(date, months)` | calendar add with end-of-month clamp |
| `nextSundayMidnight(from)` | midnight of the next Sunday strictly after `from`'s day (period reminder snooze) |

### 4.8 Remote datasource (`TenantLedgerRemoteDataSource`)

**Source:** `lib/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart` (with related remote RPC / backup calls in `lib/core/sync/outbox_executors.dart`, `lib/features/periods/data/period_close_service.dart`, and `lib/features/exports/services/ledger_export_service.dart`).

`TenantLedgerRemoteDataSource` is **read-only**. It exposes a single public method, `Future<LedgerSnapshot> fetchFullLedger()`, matching `loadTenantLedger` (`ht()`) in the web app 1:1. All tenant writes go through `OutboxExecutors` (4.10.2), `PeriodCloseService.closePeriod` (4.11.2), and the best-effort `audit_logs` insert in `SupabaseAuthRepository._recordLoginAudit` (4.2.3).

#### 4.8.1 Full ledger pull (`fetchFullLedger`)

- **Precondition:** Reads `_tenantManager.client`. If `null`, immediately throws `UnauthorizedFailure('Tenant database client is not ready.')`.
- **Timeout:** `_timeout = Duration(seconds: 25)` applied individually to every query.
- **Filters:** None. Tenant isolation is physical (one dedicated Supabase project per lender business), so every query reads the entire table without a `tenant_id` predicate.
- **Concurrency:** Issues **9 queries in parallel** via `Future.wait<dynamic>([...])`:

| # | Tenant table | Wrapper | Order / limit | Missing-table behavior | Non-missing error behavior |
|---|---|---|---|---|---|
| 1 | `villages` | `_safeSelect` | `display_order ASC` | Returns `[]` | Rethrows → `FailureMapper` |
| 2 | `customers` | **Direct (required)** | `row_order ASC` | Rethrows → `FailureMapper` | Rethrows → `FailureMapper` |
| 3 | `weeks` | **Direct (required)** | `col_index ASC` | Rethrows → `FailureMapper` | Rethrows → `FailureMapper` |
| 4 | `payments` | `_safeSelect` | none | Returns `[]` | Rethrows → `FailureMapper` |
| 5 | `weekly_reconciliation` | `_safeSelect` | none | Returns `[]` | Rethrows → `FailureMapper` |
| 6 | `loan_archive` | `_safeSelect` | `date_archived DESC` | Returns `[]` | Rethrows → `FailureMapper` |
| 7 | `tenant_settings` | `_safeSingle` | `limit(1).maybeSingle()` | Returns `null` | Swallows **any** error → `null` |
| 8 | `periods` | `_safeOptionalTable` | `period_no ASC` | `supported: false, rows: []` | Swallows **any** error → `supported: false, rows: []` |
| 9 | `adjustments` | `_safeOptionalTable` | `created_at ASC` | `supported: false, rows: []` | Swallows **any** error → `supported: false, rows: []` |

**Assembly & post-processing order:**

1. `periodsSupported = periodsResult.supported && adjResult.supported`.
2. **Payments index:** Groups `payments` rows into `Map<String, Map<String, double>>` (`customer_id -> { week_id: amount }`), skipping rows where either `customer_id` or `week_id` is empty.
3. **Villages index:** Maps `villages.name.trim().toLowerCase() -> villages.id` (skipping blanks).
4. **Weeks:** Converts each row to `LedgerWeek` (`col_index` defaults to `1`; `week_date` converted via `WeekDateUtils.toDisplayDate`).
5. **Customers & divider village inheritance:** Walks `customers` in `row_order` sequence, tracking `currentVillageName` and `currentVillageId`:
   - On a divider (`is_village_divider == true`): `currentVillageName` takes `village_name` if non-blank else `name`, strips `'📍 VILLAGE:'` and `'VILLAGE:'`, and trims. `currentVillageId` resolves `village_id ?? villageIdByName[currentVillageName.toLowerCase()] ?? 'VIL-${i + 1}'`.
   - On a borrower: `villageName` prefers its own non-blank `village_name`, else `currentVillageName`; `villageId` prefers its own `village_id`, else `villageIdByName[vName.toLowerCase()]`, else `currentVillageId`.
   - `originalAmount` falls back to `disbursed` only when `e['original_amount'] == null` (before `normalizeCustomers` also replaces `<= 0`).
   - Synthetic `rowId = 'row-$id-$i'`, `rowOrder = (e['row_order'] as num?)?.toInt() ?? (i + 1)`, `disbursedDate` via `toDisplayDate`, `pastCyclePayments` via `_asDoubleMap`, and `payments = paymentsByCustomer[id] ?? const {}`.
6. **Reconciliation map:** Keyed by `week_id` (skipping empty `week_id`); preserves `null` on `prev_cash` and `collections_snapshot`.
7. **Archive:** Maps `loan_archive` (`original_customer_id` falls back to `id`, `status` defaults to `'Paid Off'`, `date_archived` via `toDisplayDate`, `payments_snapshot` via `_asDoubleMap`).
8. **Periods & adjustments:** Maps `periods` (`period_no`, `start_col`, `end_col` default to `0`; `status` defaults to `'closed'`; `start_date`/`end_date` via `toDisplayDate`; `totals` as `Map<String, dynamic>` or `{}`) and `adjustments`.
9. **Normalization pipeline:** Runs `LedgerCalculator.normalizeCustomers(rawCustomers)` followed by `LedgerCalculator.attachAdjustmentTotals(..., adjustments, weeks)`.
10. **Settings & timestamp:** Extracts `LenderProfile` from `settingsMap`, defaults `periodMonths = 4` and `periodsKept = 3` when absent, and stamps `lastSyncedAt = DateTime.now()`.
11. **Error wrapping:** The outer `try / on Object catch (error)` converts any thrown error via `FailureMapper.fromError(error)`. Because `customers` and `weeks` are unwrapped and `_safeSelect` rethrows non-missing-relation errors, RLS (`42501`) and expired/invalid JWT (`PGRST301`/`PGRST303`) surface as `UnauthorizedFailure`, timeouts as `TimeoutFailure`, and socket failures as `NetworkFailure`.

#### 4.8.2 Schema-tolerance fallbacks

Pre-migration-006 tenants (older deployments without `periods`, `adjustments`, `tenant_settings`, or newer columns) are supported transparently:

- `_isMissingRelation(PostgrestException e)` returns `true` when `e.code` is `'42P01'` (PostgreSQL `undefined_table`), `'PGRST205'` (PostgREST table not in schema cache), `'PGRST202'` (function not found), or `e.message` matches `/does not exist|could not find/i`.
- `_safeSelect` catches `PostgrestException` and returns `[]` only for `_isMissingRelation`; every other error is rethrown.
- `_safeSingle` catches **any** `Object` and returns `null`, so missing `tenant_settings` or missing profile columns never block ledger hydration.
- `_safeOptionalTable` catches **any** `PostgrestException` or `Object` and returns `_OptionalTableResult(supported: false, rows: [])`, setting `periodsSupported = false` so period-close UI displays the "update 006 required" empty state instead of crashing.
- On the write side (4.10.2), `archiveLoans` ignores missing-column errors (`42703`, `PGRST204`, `/column .* does not exist/i`) on `customers.is_archived`, and `lenderProfile` ignores the same missing-column errors on `tenant_settings`.

#### 4.8.3 Pagination: unpaginated live pull vs 1,000-row backup export

- **`TenantLedgerRemoteDataSource.fetchFullLedger()` does NOT paginate.** Every table is fetched with a single `.select()` call. Consequently, each table in a live pull is bounded by the tenant Supabase project's PostgREST `db-max-rows` cap (default **1,000 rows** unless raised on the server; high-volume tenants with > 1,000 `payments` rows rely on either a raised PostgREST limit or periodic period-close archiving/purging).
- **`LedgerExportService.exportAndShareFullBackup()` (`lib/features/exports/services/ledger_export_service.dart`) DOES paginate** all 12 tenant tables (`tenant_settings`, `villages`, `weeks`, `customers`, `payments`, `weekly_reconciliation`, `loan_archive`, `audit_logs`, `adjustments`, `periods`, `change_log`, `finroute_schema_version`) sequentially in pages of `_backupPageSize = 1000` using `.range(from, from + 999)` with a 25 s per-page timeout, stopping when `mapped.length < 1000`. Missing tables (`42P01`, `PGRST205`, `/does not exist|could not find/i`) are recorded in the backup envelope's `missingTables` array rather than failing the export.

#### 4.8.4 Tenant RPCs (3 server functions)

None of the 3 tenant RPCs live in `TenantLedgerRemoteDataSource`; two are called by `OutboxExecutors` and one by `PeriodCloseService`. All three call `client.rpc<dynamic>(...)` and **ignore the return payload** (success = no exception thrown).

| RPC name | Caller | Exact parameter map | Return shape used | Missing-RPC / legacy fallback |
|---|---|---|---|---|
| `finroute_renew_customer` | `OutboxExecutors._renewCustomer` | `p_customer_id` (`String`), `p_new_amount` (`double`), `p_new_date` (`String?`, ISO `YYYY-MM-DD`), `p_renewed_at_week` (`String?`), `p_past_cycle_payments` (`Map<String, dynamic>`), `p_archive` (`Map<String, dynamic>?`) | `dynamic` (ignored) | On `_isMissingRpc`: (1) if `archiveRecord` is a `Map`, `upsert` into `loan_archive` (`onConflict: 'id'`, hardcoded `status: 'Loan Renewed'`, `reason: 'Loan Renewed'`, `date_archived: todayIso`), (2) `DELETE FROM payments WHERE customer_id = customerId`, (3) `UPDATE customers SET disbursed, original_amount, disbursed_date, renewed_at_week, past_cycle_payments, updated_at WHERE id = customerId`. Non-transactional; note that the legacy fallback does not reset `carried_paid`. |
| `finroute_set_row_order` | `OutboxExecutors._updateRowOrder` | `p_ids` (`List<String>`, full ordered ID list) | `dynamic` (ignored) | On `_isMissingRpc`: loops sequentially `i = 0..ids.length-1`, executing `UPDATE customers SET row_order = i + 1 WHERE id = ids[i]`. |
| `finroute_close_period` | `PeriodCloseService.closePeriod` | `p_end_week_id` (`String`), `p_collections` (`Map<String, double>`), `p_totals` (`Map<String, dynamic>` — 11 keys from `toTotalsJson()`), `p_files` (`{pdf, json, sheet, pdf_bytes, json_sha256}`) | `dynamic` (ignored; caller immediately runs `LedgerCubit.refreshFromCloud()`) | **None.** Requires tenant migration 006 (`periodsSupported == true`). |

`OutboxExecutors._isMissingRpc(PostgrestException e)` matches `code == 'PGRST202' || code == '42883'` (PostgreSQL `undefined_function`) or message `/could not find the function|does not exist/i`. Any other `PostgrestException` is rethrown directly to `OutboxSyncEngine`.

---

### 4.9 Repository (`LedgerRepository`)

**Source:** `lib/features/ledger/data/repositories/ledger_repository.dart` (coordinated by `lib/features/ledger/presentation/bloc/ledger_cubit.dart`).

`LedgerRepository` combines `LedgerLocalDao`, `TenantLedgerRemoteDataSource`, and `OutboxSyncEngine` behind four public methods:

```dart
class LedgerRepository {
  Future<LedgerSnapshot> loadLocalSnapshot(String tenantEmail);
  Future<({LedgerSnapshot snapshot, bool fromCloud, int pendingUnsent})>
      syncFromCloud(String tenantEmail);
  Future<void> savePaymentOptimistic({
    required String tenantEmail, required String customerId,
    required String customerName, required String weekId,
    required String weekLabel, required double amount,
  });
  Future<void> commitSnapshotMutation({
    required String tenantEmail, required LedgerSnapshot updatedSnapshot,
    required List<({String actionType, Map<String, dynamic> payload,
        String? coalesceKey, String label})> outboxMutations,
  });
}
```

#### 4.9.1 Hydrate & cloud pull flow (`loadLocalSnapshot` & `syncFromCloud`)

**Cold start / sign-in hydration** (`LedgerCubit.initializeForTenant(tenantEmail)`):

1. Lower-cases and trims `tenantEmail`.
2. Calls `_syncEngine.attachTenant(key)` (recovers interrupted `sending` rows, loads outbox, subscribes to connectivity).
3. Reads `periodSnoozedUntilMs` from `AppPreferences`.
4. Calls `_repository.loadLocalSnapshot(key)` — loads the Drift cache 100% offline.
5. Immediately emits `LedgerState` with the cached snapshot (`isInitialLoading: cached.isEmpty`, `isRefreshing: true`, `hasLoadedOnce: !cached.isEmpty`) so returning operators see their route immediately with zero network wait.
6. Calls `refreshFromCloud(silent: !cached.isEmpty)` → `_repository.syncFromCloud(key)`.

**`syncFromCloud(tenantEmail)` algorithm:**

1. **Pending-outbox barrier (never clobber unsent local edits):**
   - Awaits `final remaining = await _syncEngine.flushNow();`.
   - If `remaining > 0`: **skips the cloud fetch completely**, loads the local Drift snapshot, updates cloud status (`connected: false`, `bannerText: 'Showing data saved on this device'`), and returns `(snapshot: cached, fromCloud: false, pendingUnsent: remaining)`. `LedgerCubit` then shows a toast noting that `remaining` change(s) will sync when online.
   - > [!NOTE]
     > `flushNow()` returns `_state.pendingCount` (`pending` + `sending` rows, **excluding** permanently `failed` rows). If only `failed` items remain (`pendingCount == 0`, `failedCount > 0`), `syncFromCloud` proceeds with the cloud pull and replaces the local Drift mirror with server state while leaving the `failed` entries in `outbox_queue` for manual retry or discard.
2. **Full cloud pull & atomic Drift replacement:**
   - Calls `_remoteDataSource.fetchFullLedger()`. Every cloud sync is a **full snapshot pull** (there is no incremental/delta cursor or `updated_at` watermark).
   - Writes the remote snapshot via `_localDao.saveSnapshot(tenantEmail, remote)`, which deletes all 7 tenant data tables, batch-inserts the fresh rows, and upserts `local_tenant_settings` inside **one SQLite transaction** (4.5.11).
   - Calls `_syncEngine.updateCloudStatus(connected: true)` (clears `cloudError` and `statusBannerText`).
   - Returns `(snapshot: remote, fromCloud: true, pendingUnsent: 0)`.
3. **Paused-DB wake retries & failure fallback:**
   - `UnauthorizedFailure` is **rethrown immediately** (no retry, no cache fallback). `LedgerCubit.refreshFromCloud` catches it and sets `sessionAuthFailed = true`, which `LedgerShellScreen` listens to and dispatches `AuthSessionRevoked` → forced sign-out.
   - Any other `AppFailure` checks `isWakeable`: `failure is TimeoutFailure || failure is NetworkFailure || failure.code == '503' || failure.code == '504'`.
     - If `isWakeable && attempt < 2`: increments `attempt` (up to **2 retries / 3 total attempts**), sets `connected: false, bannerText: 'Waking database (attempt $attempt/2)…'`, waits **2,200 ms**, and retries. This handles Supabase free-tier databases waking from pause, matching the web app.
     - Otherwise (non-wakeable error or retries exhausted): calls `_syncEngine.updateCloudStatus(connected: false, error: failure.message, bannerText: 'Showing data saved on this device')`, reloads and returns the cached Drift snapshot `(snapshot: cached, fromCloud: false, pendingUnsent: 0)`.

#### 4.9.2 Reactivity model (Cubit state, not Drift `watch*` streams)

Neither `LedgerRepository` nor `LedgerLocalDao` exposes any Drift `watch*()` reactive SQLite streams. Instead, reactivity is split cleanly across two BLoCs:

- **Ledger domain state (`LedgerCubit`):** Acts as the single in-memory source of truth for the active tenant. On every user mutation, `LedgerCubit` computes the next immutable `LedgerSnapshot`, emits it synchronously to UI listeners first (instant 0 ms optimistic feedback), and then awaits `LedgerRepository` to persist the mirror and outbox in Drift.
- **Sync / outbox state (`SyncCubit`):** Subscribes to `OutboxSyncEngine.stream` (`StreamController<SyncStatusSnapshot>.broadcast()`), which reloads and emits from `outbox_queue` after every enqueue, state transition, retry, or discard.

#### 4.9.3 Local-first write paths

Every mutation writes the Drift mirror and enqueues its outbox entry **before** any network call is attempted:

1. **Fast path — `savePaymentOptimistic(...)`:**
   - Used by `LedgerCubit.updatePayment` (the highest-frequency field action).
   - Builds a single `'payment'` `OutboxItem` (`coalesceKey: 'payment:$customerId:$weekId'`, `label: 'Payment ₹${amount.round()} ($weekLabel) for "$customerName"'`).
   - Calls `_localDao.upsertPaymentAndEnqueue(...)`, which executes `insertOnConflictUpdate` on `local_payments` and `_enqueueOutboxInTxn(outboxItem)` inside **one atomic SQLite transaction** (without rewriting customers, weeks, or archive).
   - Calls `_syncEngine.notifyEnqueued()`.
2. **General snapshot path — `commitSnapshotMutation(...)`:**
   - Used by all other mutations (`updateCustomerDetails`, `addCustomer`, `addVillage`, `renameVillage`, `moveCustomerToVillage`, `moveRow`, `renewCustomer`, `deleteCustomerToArchive`, `batchArchive`, `restoreArchivedLoan`, `deleteArchivedLoan`, `addWeek`, `deleteLatestWeek`, `recalculateWeekOneDate`, `updateReconciliation`, `saveLenderProfile`, `addAdjustment`, `deleteAdjustment`).
   - If `outboxMutations` is empty, runs `_localDao.saveSnapshot(tenantEmail, updatedSnapshot)` and returns.
   - Otherwise, builds `firstItem` from `outboxMutations.first` and calls `_localDao.saveSnapshot(tenantEmail, updatedSnapshot, enqueueOutbox: firstItem)`, writing the full 7-table + settings mirror replacement **and** enqueuing `outboxMutations[0]` in **one atomic SQLite transaction**.
   - Any additional mutations (`outboxMutations[1..n-1]`, e.g., multi-field customer edits, `addCustomer` + `rowOrder`, `moveCustomerToVillage`, `restoreArchivedLoan`) are enqueued sequentially via `_localDao.enqueueOutbox(...)` in separate transactions.
   - Calls `_syncEngine.notifyEnqueued()`.

> [!NOTE]
> Because trailing mutations `1..n-1` in `commitSnapshotMutation` run in separate transactions after `saveSnapshot`, a process crash mid-loop could leave the local mirror updated while trailing outbox items (such as the follow-up `rowOrder` or `deleteArchived`) are not yet queued.

---

### 4.10 Outbox sync engine & `SyncCubit`

**Sources:** `lib/core/sync/outbox_models.dart`, `lib/core/sync/outbox_executors.dart`, `lib/core/sync/outbox_sync_engine.dart`, `lib/core/sync/sync_cubit.dart`, `lib/core/network/reachability_service.dart`, `lib/features/ledger/presentation/bloc/ledger_cubit.dart`, `lib/features/ledger/presentation/widgets/sync_status_bar.dart`, `lib/features/ledger/presentation/screens/ledger_shell_screen.dart`.

#### 4.10.1 Engine architecture & public API (`OutboxSyncEngine`)

Singleton registered in `get_it` (`OutboxSyncEngine(localDao, tenantManager, reachability, errorReporter, executors = const OutboxExecutors(), uuid)`).

```dart
enum OutboxErrorDisposition { auth, retry, failed }

class OutboxSyncEngine {
  SyncStatusSnapshot get currentState;
  Stream<SyncStatusSnapshot> get stream; // broadcast

  static Duration backoffForAttempt(int attempts);
  static OutboxErrorDisposition classifyError(Object error);

  Future<void> attachTenant(String tenantEmail);
  Future<void> detachTenant();
  OutboxItem buildItem({
    required String tenantEmail, required String actionType,
    required Map<String, dynamic> payload, String? coalesceKey, String label = '',
  });
  Future<void> notifyEnqueued();
  Future<int> flushNow();
  Future<void> retryAllNow();
  Future<void> discardEntry(String id);
  void updateCloudStatus({required bool connected, String? error, String? bannerText});
  Future<void> dispose();
}
```

#### 4.10.2 Outbox action types, payloads & Supabase execution (all 15 actions)

There is **no Dart `OutboxActionType` enum**; `OutboxItem.actionType` is a plain `String` matched by `switch (actionType)` in `OutboxExecutors.execute` (matching `outboxExecutors.js` 1:1). All 15 supported actions are specified below with their exact string name, `coalesceKey` generated by `LedgerRepository`/`LedgerCubit`, exact JSON payload schema, and exact Supabase execution including fallbacks:

| # | `actionType` | `coalesceKey` | Human `label` pattern | Exact JSON payload schema | Supabase execution in `OutboxExecutors` & fallbacks |
|---|---|---|---|---|---|
| 1 | `'payment'` | `'payment:<customerId>:<weekId>'` | `'Payment ₹<round(amount)> (<weekLabel>) for "<customerName>"'` or `'Payment for restored "<name>"'` | `{"customerId": String, "weekId": String, "amount": num}` | `payments.upsert({'customer_id', 'week_id', 'amount': double, 'updated_at': utcIso}, onConflict: 'customer_id,week_id')` |
| 2 | `'customerField'` | `'field:<customerId>:<field>'` | `'<FieldLabel> for "<name>"'`, `'Rename village to "<trimmed>"'`, or `'Village for "<name>"'` | `{"customerId": String, "field": String, "value": dynamic, "isVillageDivider": bool}` | Builds `patch = {'updated_at': utcIso}` + mapped column(s), then `customers.update(patch).eq('id', customerId)`. Supported `field` values: `'disbursed'` → `disbursed` (double); `'originalAmount'` → `original_amount` (double); `'disbursedDate'` → `disbursed_date` (ISO `YYYY-MM-DD`, omitted if unparseable); `'name'` → `name` (trimmed; also sets `village_name` if `isVillageDivider`); `'phone'` → `phone` (trimmed); `'villageName'` → `village_name` (trimmed; also sets `name` if `isVillageDivider`); `'villageId'`/`'village_id'` → `village_id`; `'id'` → `id` (trimmed). |
| 3 | `'recon'` | `'recon:<weekId>'` | `'Cash settlement for <weekLabel>'` | `{"weekId": String, "values": {"prevCash": num\|null, "expenses": num, "amountGiven": num, "salaries": num, "notes": String}}` | `weekly_reconciliation.upsert({'week_id', 'prev_cash': null or double, 'expenses', 'amount_given', 'salaries', 'notes', 'updated_at': utcIso}, onConflict: 'week_id')` |
| 4 | `'addCustomer'` | `null` | `'Add "<name>"'`, `'Add village "<trimmed>"'`, or `'Restore "<name>"'` | `{"customer": {"id": String, "name": String, "phone": String, "disbursed": num, "originalAmount": num, "disbursedDate": String (DD/MM/YYYY), "startWeekId": String\|null, "isVillageDivider"?: bool, "villageName": String, "villageId": String\|null, "rowOrder": int}}` | (1) Strips `'📍 VILLAGE:'`/`'VILLAGE:'` from `villageName`. If non-empty, best-effort village resolution (errors swallowed): `villages.select('id').ilike('name', villageName).limit(1).maybeSingle()`; if found reuses its `id`, else upserts `{'id': villageId ?? 'VIL-<ms>', 'name': villageName}` into `villages` (`onConflict: 'id'`). (2) `customers.upsert([{'id', 'name', 'phone', 'disbursed', 'original_amount', 'disbursed_date': isoDate, 'start_week_id', 'is_village_divider', 'village_name', 'village_id', 'row_order': col ?? 9999}], onConflict: 'id')`. *(Note: `restoreArchivedLoan` omits `isVillageDivider` → defaults `false`; `addCustomer` does not explicitly include `is_archived: false` in the upsert map.)* |
| 5 | `'deleteCustomer'` | `null` | `'Delete "<name>"'` or `'Delete village "<name>"'` | Divider: `{"customerId": String}`. Borrower adds `"archiveRecord": {"id", "originalId", "name", "phone", "villageName", "villageId", "disbursed", "originalAmount", "totalRepaid", "finalBalance", "status": "Deleted", "reason", "dateArchived", "payments": {weekId: num}}`. | (1) If `archiveRecord` is a `Map`: `loan_archive.upsert([ ... ], onConflict: 'id')` with `original_customer_id: a['originalId'] ?? customerId`, hardcoded `status: 'Deleted'`, `reason` default `'Customer deleted by user'`, `date_archived: todayIso` (execution date), `payments_snapshot: a['payments'] ?? {}`. (2) `customers.delete().eq('id', customerId)`. |
| 6 | `'renewCustomer'` | `null` | `'Renew loan for "<name>"'` | `{"customerId": String, "newAmount": num, "newDate": String (DD/MM/YYYY), "renewedAtWeek": String, "pastCyclePayments": {weekId: num}, "archiveRecord": {"id", "originalId", "name", "phone", "villageName", "villageId", "disbursed", "originalAmount", "totalRepaid", "finalBalance", "status", "dateArchived", "reason", "payments"}}` | Invokes RPC `finroute_renew_customer` (4.8.4). On missing RPC (`PGRST202`, `42883`, or missing-function message), runs 3-step fallback: `loan_archive.upsert` (`status: 'Loan Renewed'`, `reason: 'Loan Renewed'`, `date_archived: todayIso`, `onConflict: 'id'`) → `payments.delete().eq('customer_id', customerId)` → `customers.update({disbursed, original_amount, disbursed_date, renewed_at_week, past_cycle_payments, updated_at}).eq('id', customerId)`. |
| 7 | `'archiveLoans'` | `null` | `'Archive <N> loan(s)'` | `{"loans": [{"id", "originalId", "name", "phone", "villageName", "villageId", "disbursed", "originalAmount", "totalPaid", "balance", "status", "reason", "dateArchived", "payments"}]}` *(executor also accepts `totalRepaid` / `finalBalance`)* | No-op if `loans` is not a non-empty list. (1) Batch `loan_archive.upsert(rows, onConflict: 'id')` (`date_archived: todayIso`, `status` default `'Archived'`, `reason` default `'Batch Archived'`). (2) `customers.update({'is_archived': true, 'updated_at': utcIso}).inFilter('id', archivedIds)` where each ID is `originalId ?? id`. **Fallback:** ignores missing-column `PostgrestException` (`42703`, `PGRST204`, or `/column .* does not exist/i`). |
| 8 | `'addWeek'` | `null` | `'Add column "<label>"'` | `{"week": {"id": "week_<ms>", "label": String, "date": String (DD/MM/YYYY), "colIndex": int}}` | `weeks.upsert([{'id', 'col_index': colIndex ?? 1, 'label', 'week_date': toIsoDate(date) ?? todayIso}], onConflict: 'id')` |
| 9 | `'deleteWeek'` | `null` | `'Delete column "<label>"'` | `{"weekId": String}` | `weeks.delete().eq('id', weekId)` |
| 10 | `'rowOrder'` | `'row-order'` | `'Route order'` | `{"orderedIds": [String, ...]}` | No-op if `orderedIds` is not a non-empty list. Invokes RPC `finroute_set_row_order({'p_ids': ids})`. On missing RPC, sequentially runs `customers.update({'row_order': i + 1}).eq('id', ids[i])` for each ID. |
| 11 | `'weekDates'` | `'week-dates'` | `'Week dates'` | `{"weeks": [{"id": String, "colIndex": int, "label": String, "date": String (DD/MM/YYYY)}]}` | No-op if `weeks` is empty. Maps each week (`col_index` default `i + 1`, `label` default `'Week ${i + 1}'`, `week_date`: `toIsoDate(date) ?? todayIso`) and batch `weeks.upsert(rows, onConflict: 'id')`. |
| 12 | `'deleteArchived'` | `null` | `'Delete archive record "<name>"'` or `'Remove archive copy of "<name>"'` | `{"archiveId": String}` | `loan_archive.delete().or('id.eq.$archiveId,original_customer_id.eq.$archiveId')` |
| 13 | `'addAdjustment'` | `null` | `'Correction (<INR>)'` | `{"adjustment": {"id": "ADJ-<ms>-<0..998>", "weekId": String, "customerId": String\|null, "kind": "payment\|expenses\|amount_given\|salaries", "amount": num, "reason": String, "refPeriodNo": int\|null, "refWeekId": String\|null, "createdBy": String}}` | `adjustments.upsert([{'id', 'week_id', 'customer_id', 'kind', 'amount', 'reason', 'ref_period_no', 'ref_week_id', 'created_by'}], onConflict: 'id', ignoreDuplicates: true)` |
| 14 | `'deleteAdjustment'` | `null` | `'Remove correction'` | `{"id": String}` | `adjustments.delete().eq('id', id)` |
| 15 | `'lenderProfile'` | `'lender-profile'` | `'Lender profile'` | `{"businessName": String, "lenderName": String, "phone": String, "collectionDay": String, "notes": String}` | Trims blanks to `null` (`collection_day` defaults to `'Weekly'`). Reads `tenant_settings.select('id').limit(1).maybeSingle()`: if row exists with non-null `id`, runs `update(fields).eq('id', existing['id'])`; else runs `insert([{'id': 1, ...fields}])`. **Fallback:** catches and silently returns on missing-column `PostgrestException` (`42703`, `PGRST204`, `/column .* does not exist/i`). |

An unrecognized `actionType` throws `StateError('Unknown outbox change type "$actionType"')`. (Note: because `StateError` has no SQLSTATE or PostgREST code, `classifyError` treats it under the default `retry` branch rather than `failed`.)

#### 4.10.3 Coalescing rules

Coalescing happens at enqueue time inside `LedgerLocalDao._enqueueOutboxInTxn(OutboxItem item)`:

```sql
-- Only when item.coalesceKey is non-null and non-empty:
DELETE FROM outbox_queue
 WHERE tenant_email = :tenantKey
   AND coalesce_key = :coalesceKey
   AND state != 'sending';

INSERT INTO outbox_queue (...) VALUES (...);
```

- **Replacement semantics:** Replaces **both `pending` and `failed`** queued items that share the same `(tenant_email, coalesce_key)`.
- **In-flight protection (`state != 'sending'`):** Never deletes a row that is currently mid-HTTP-request (`sending`). The newer edit inserts behind it so the final value is guaranteed to execute after the in-flight request completes.
- **FIFO tail reordering:** Because the old row is deleted and a fresh row is inserted with a new UUID, `attempts = 0`, and `created_at_ms = DateTime.now().millisecondsSinceEpoch`, coalescing moves the entry to the **tail** of the queue — preserving causal order after any intervening structural mutations (for example, `addCustomer` followed by `rowOrder`).
- **What coalesces (6 idempotent state-overwrite actions):**
  - `'payment'` → `payment:<customerId>:<weekId>` (repeated edits to the same cell keep only the last amount)
  - `'customerField'` → `field:<customerId>:<field>` (repeated edits to the same field collapse; edits to *different* fields on the same customer remain separate rows)
  - `'recon'` → `recon:<weekId>` (repeated weekly cash-book edits collapse to one upsert)
  - `'rowOrder'` → `row-order` (rapid reorders/village moves collapse to the latest full `orderedIds` list)
  - `'weekDates'` → `week-dates` (repeated Week 1 date shifts collapse to the latest schedule)
  - `'lenderProfile'` → `lender-profile` (repeated profile edits collapse to the latest settings)
- **What never coalesces (`coalesceKey == null`, 9 structural / append-only / destructive actions):**
  - `'addCustomer'`, `'deleteCustomer'`, `'renewCustomer'`, `'archiveLoans'`, `'addWeek'`, `'deleteWeek'`, `'deleteArchived'`, `'addAdjustment'`, `'deleteAdjustment'`.

#### 4.10.4 FIFO drain loop & triggers

**All 6 triggers that start or schedule `_drain()`:**

| Trigger | Where called | Delay | Guard |
|---|---|---|---|
| Tenant attach | `OutboxSyncEngine.attachTenant` (after crash recovery) | `500 ms` (`_debounceDelay`) | Only if `pendingCount > 0` |
| Local write enqueued | `OutboxSyncEngine.notifyEnqueued` | `500 ms` (`_debounceDelay`) | Active tenant non-null; gives rapid edits a coalescing window |
| Connectivity restored | `ReachabilityService.onInterfaceConnectedChanged` (`Connectivity.onConnectivityChanged.map(_hasActiveInterface).distinct()`) | `Duration.zero` (immediate) | Only when `connected == true && pendingCount > 0 && !authBlocked` |
| Backoff retry timer | `_retryTimer` fired after `backoffForAttempt(attempts)` | `5s / 15s / 60s / 120s` | Single active timer (cancelled on reschedule, `flushNow`, or `detachTenant`) |
| App foreground resume | `FinRouteApp.didChangeAppLifecycleState(resumed)` → `SyncCubit.flushNow()` | Immediate | Only if `_activeTenantEmail != null` |
| Manual / gated flush | `LedgerRepository.syncFromCloud`, `ClosePeriodScreen._executeClose` (`flushNow`), or UI "Try now" / "Sync now & continue" (`retryAllNow` → `flushNow`) | Immediate | `retryAllNow` first resets `failed` → `pending` and clears `authBlocked` |

**Single-flight concurrency & `flushNow()`:**

- `_drain()` is guarded by `bool _draining`. Concurrent calls return immediately.
- `flushNow()` cancels `_retryTimer`, clears `nextRetryAtMs`, waits up to **40 × 100 ms (4.0 s max)** if `_draining` is currently true, then awaits `_drain()` and returns `_state.pendingCount`.

**Drain loop execution:**

1. Early return if `_draining`, `_activeTenantEmail == null`, `_tenantManager.client == null`, or `_state.authBlocked == true`.
2. Checks `await _reachability.hasActiveInterface()`. If `false`, calls `updateCloudStatus(connected: false)` and returns **without** modifying queue rows or scheduling a timer (waits for connectivity event or manual flush). *(Note: `ReachabilityService.isReachable()` performs a 4 s DNS lookup against `supabase.co`, but `OutboxSyncEngine` uses `hasActiveInterface()` / `onInterfaceConnectedChanged` only.)*
3. Sets `_draining = true`, emits `isSending: true`.
4. `while (_activeTenantEmail == key)`:
   - Loads tenant queue from Drift ordered by `created_at_ms ASC` (strict FIFO) and emits `entries`.
   - Finds the **first** item where `state == pending || state == sending`. Items in `state == failed` are **skipped** so one permanently broken row never head-of-line blocks subsequent edits.
   - If none exist: calls `updateCloudStatus(connected: true)` and exits.
   - Updates item to `OutboxItemState.sending` in Drift, reloads & emits.
   - Calls `_executors.execute(client, actionType: next.actionType, payloadJson: next.payloadJson)`:
     - **On success:** Deletes item (`removeOutboxItem`), reloads & emits with `cloudConnected: true, clearCloudError: true`, and continues to the next FIFO item.
     - **On exception:** Classifies via `classifyError(error)`, increments `attempts = next.attempts + 1`, sets `errText = error.toString()`, and branches on `OutboxErrorDisposition`:
       - `failed` → persists `state: failed, attempts, lastError`, emits updated entries, fires `unawaited(_errorReporter.report(kind: 'save_failed', error: '${next.actionType}: $errText', page: 'outbox'))`, and **`continue`s** draining later items.
       - `auth` → persists `state: pending, attempts, lastError`, emits `authBlocked: true, cloudConnected: false, cloudError: errText`, and **`return`s** (queue paused indefinitely with **no retry timer** until operator taps "Try now" or re-authenticates).
       - `retry` → persists `state: pending, attempts, lastError`, emits `cloudConnected: false, cloudError: errText`, calls `_scheduleDrain(backoffForAttempt(attempts))`, and **`return`s** (stops loop so later items wait behind the head item, preserving FIFO order).
5. `finally`: sets `_draining = false` and emits `isSending: false`.

#### 4.10.5 Backoff schedule, retry & poison / dead-letter handling

- **Debounce:** `_debounceDelay = Duration(milliseconds: 500)`.
- **Backoff schedule:** `_backoffSchedule = [5s, 15s, 60s, 120s]`.
- **`backoffForAttempt(int attempts)`:** returns `_backoffSchedule[(attempts - 1).clamp(0, 3)]`:
  - Attempt 1 → **5 s**
  - Attempt 2 → **15 s**
  - Attempt 3 → **60 s**
  - Attempt 4+ → **120 s** (capped)
- **`nextRetryAtMs` visibility:** `_scheduleDrain(delay)` only sets `nextRetryAtMs` when `delay > _debounceDelay` (> 500 ms), so the UI countdown does not flash during normal 500 ms debouncing.
- **No automatic max-attempts cap on `retry` errors:** Network/timeout/5xx/JWT failures retry indefinitely on the 120 s cap so multi-hour rural connectivity blackouts never drop operator collections.
- **Poison / dead-letter handling (`OutboxItemState.failed`):**
  - Any item classified as `OutboxErrorDisposition.failed` (SQL constraint/schema violation) dead-letters on its **first** failure (`attempts = 1`), emits a sanitized `save_failed` telemetry report, and stops blocking the FIFO queue.
  - Operator recovery options in `UnsentChangesSheet`:
    - **Retry all (`retryAllNow()`):** Executes `UPDATE outbox_queue SET state = 'pending', last_error = NULL WHERE tenant_email = key AND state = 'failed'` (preserves `attempts`), clears `authBlocked` and `nextRetryAtMs`, and calls `flushNow()`.
    - **Discard (`discardEntry(id)`):** Deletes the single row from `outbox_queue`. The UI only shows the discard trash icon on entries with `state == OutboxItemState.failed` and gates it behind a destructive confirmation dialog.

#### 4.10.6 Error classification (`OutboxSyncEngine.classifyError`)

Evaluated strictly in this order (ports `Wt()` from the production web app):

1. **Extract fields:**
   - `PostgrestException`: `code = error.code ?? ''`, `status = 0`, `message = error.message`.
   - `AuthException`: `code = ''`, `status = int.tryParse(error.statusCode ?? '') ?? 0`, `message = error.message`.
   - `FunctionException`: `code = ''`, `status = error.status`, `message = error.reasonPhrase ?? error.toString()`.
   - Any other `Object`: `code = ''`, `status = 0`, `message = error.toString()`.
2. **`OutboxErrorDisposition.auth`** (pauses queue with `authBlocked = true`):
   - `code == '42501'` (PostgreSQL `insufficient_privilege` / RLS denial), **OR**
   - `message` matches `/permission denied/i`.
3. **`OutboxErrorDisposition.retry`** (keeps item `pending`, schedules backoff):
   - `code == 'PGRST301'` or `code == 'PGRST303'`, **OR**
   - `status` is `401`, `408`, `429`, or `>= 500`, **OR**
   - `message` matches `/jwt expired|invalid jwt|jwt|failed to fetch|socketexception|networkerror|timed? ?out|clientexception|failed host lookup/i`.
4. **`OutboxErrorDisposition.failed`** (dead-letters item immediately, reports telemetry, continues queue):
   - `code.isNotEmpty` **AND** (`RegExp(r'^[0-9A-Z]{5}$').hasMatch(code)` — any 5-character SQLSTATE such as `23502` not-null, `23503` FK, `23505` unique, `22P02` invalid syntax — **OR** `code.startsWith('PGRST')`).
5. **Default fallback:** `OutboxErrorDisposition.retry` (unrecognized client/Dart exceptions retry rather than discarding user data).

> [!IMPORTANT]
> Unlike `FailureMapper` (4.2.8), `classifyError` intentionally classifies expired/invalid JWTs (`PGRST301`, `PGRST303`, HTTP `401`) as **`retry`** rather than `auth`. This gives the Supabase client's GoTrue auto-refresh loop a chance to refresh the access token before the next backoff retry, reserving `authBlocked` for hard RLS `42501` / `permission denied` rejections.

#### 4.10.7 Lifecycle, tenant attach/detach & disposal

- **`attachTenant(tenantEmail)`:** Cancels `_retryTimer` and `_connectivitySub`; lower-cases/trims key; runs `_localDao.resetInterruptedSending(key)` (`UPDATE outbox_queue SET state = 'pending' WHERE tenant_email = key AND state = 'sending'`) for crash recovery; loads queue and emits with `authBlocked: false, clearNextRetry: true`; subscribes to `_reachability.onInterfaceConnectedChanged`; schedules a 500 ms drain if `pendingCount > 0`.
- **`detachTenant()`:** Cancels `_retryTimer` and `_connectivitySub`, nulls `_activeTenantEmail` (which also terminates any active `while (_activeTenantEmail == key)` drain iteration cleanly), and emits a clean `const SyncStatusSnapshot()`. **Leaves all SQLite `outbox_queue` rows untouched** so unsent edits survive sign-out and resume on the next login.
- **`dispose()`:** Calls `await detachTenant()` and closes `_stateController`.

#### 4.10.8 `SyncCubit`, `SyncStatusSnapshot` & UI observation

`SyncCubit` (`lib/core/sync/sync_cubit.dart`) is a thin reactive bridge over `OutboxSyncEngine`. There is **no separate `SyncState` class or `SyncStatus` enum** — its state type is `SyncStatusSnapshot` (fields & derived getters documented in 4.6.12: `entries`, `isSending`, `authBlocked`, `nextRetryAtMs`, `cloudConnected`, `cloudError`, `statusBannerText`; getters `pendingCount`, `failedCount`, `hasUnsent`).

```dart
class SyncCubit extends Cubit<SyncStatusSnapshot> {
  SyncCubit(this._engine) : super(_engine.currentState) {
    _sub = _engine.stream.listen(emit);
  }
  Future<void> retryNow() => _engine.retryAllNow();
  Future<void> discardEntry(String id) => _engine.discardEntry(id);
  Future<int> flushNow() => _engine.flushNow();
  // close() cancels _sub
}
```

**How the UI observes `SyncCubit`:**

| UI surface | Widget / file | Precedence & behavior |
|---|---|---|
| AppBar status pill | `_HeaderSyncPill` (`ledger_shell_screen.dart`) | Maps `SyncStatusSnapshot` → `SyncVisualState`: (1) `authBlocked \|\| failedCount > 0` → `attention` (`"$n failed"` where `n = failedCount > 0 ? failedCount : pendingCount`), (2) `isSending` → `syncing`, (3) `pendingCount > 0` → `waiting`, (4) else → `saved` (`"Saved"` / `"సేవ్ ✓"`). Tap opens `UnsentChangesSheet`. |
| Top actionable banner | `SyncStatusBar` (`sync_status_bar.dart`) | Visible only when `hasUnsent \|\| authBlocked`. Priority: `authBlocked` (danger) → `failedCount > 0` (danger) → `isSending` (waiting + spinner) → `pendingCount > 0` (waiting + 1 s periodic `Timer` showing `ceil((nextRetryAtMs - now) / 1000)` countdown). Offers "Try now" (`retryNow()`) whenever `!isSending`. |
| Queue bottom sheet | `UnsentChangesSheet` (`sync_status_bar.dart`) | Displays all `entries` in FIFO order with status dot (`failed` red, `sending` emerald, `pending` amber), `label` (or `actionType`), timestamp, state label, `${attempts}x` badge, `lastError`, "Try now" button (`retryNow()`), and per-row discard trash icon **only** on `OutboxItemState.failed` rows (`discardEntry(id)` after confirmation). |
| More tab status row | `_MoreTab` (`ledger_shell_screen.dart`) | Shows `Issue` (danger) when `failedCount > 0 \|\| authBlocked`, `pendingCount` (waiting) when pending, or `Synced` (paid). |
| Sign-out confirmation | `LedgerShellScreen._confirmSignOut` | Reads `SyncCubit.state.pendingCount`; when `> 0`, warns the operator that unsent changes are waiting (while reassuring they remain saved on-device). |
| Period-close gate | `ClosePeriodScreen` (`close_period_screen.dart`) | Disables "Close Period" while `hasUnsent \|\| authBlocked`, displays an inline "Sync now & continue" (`retryNow()`) prompt, and re-runs `await syncCubit.flushNow()` inside `_executeClose`, aborting if `remaining > 0`. |

---

### 4.11 Change log & period-close backend contracts

#### 4.11.1 `ChangeLogService` (`lib/features/history/data/change_log_service.dart`)

Read-only client for the tenant's PostgreSQL trigger-populated `change_log` audit table, matching `ChangeHistoryModal` in the web app.

- **Method:** `Future<ChangeHistoryResult> fetchLatest({required List<LedgerCustomer> customers, required List<LedgerWeek> weeks, bool isTelugu = false})`
- **Precondition:** Throws `StateError('Not connected to tenant database.')` if `_tenantManager.client == null`.
- **Supabase query:**
  ```dart
  client
      .from('change_log')
      .select()
      .order('changed_at', ascending: false)
      .limit(300)
      .timeout(const Duration(seconds: 20))
  ```
- **Filters:** No server-side filters (always fetches the latest **300** rows). Search filtering happens purely client-side in `ChangeHistoryScreen` via `ChangeLogItem.matchesQuery(String query)` (case-insensitive substring match against `title`, `subject`, `who`, and every diff's `label`, `fromValue`, and `toValue`).
- **Schema tolerance:** Catches `PostgrestException` matching `code == '42P01' || code == 'PGRST205'` or `/does not exist|could not find/i` and returns `const ChangeHistoryResult(items: [], supported: false)`. All other errors propagate.
- **Expected `change_log` row schema (`parseRow`):**

| Remote column | Type | Usage |
|---|---|---|
| `id` | `text` / `uuid` | `ChangeLogItem.id` |
| `table_name` | `text` | Drives localized title (`payments`, `customers`, `weeks`, `weekly_reconciliation`, `loan_archive`, `adjustments`, `periods`, `tenant_settings`) and subject resolution |
| `action` | `text` | Upper-cased: `'INSERT'`, `'UPDATE'`, `'DELETE'` |
| `record_id` | `text` | Fallback lookup key; for `payments`, split on `RegExp('[:|]')` into `[customerId, weekId]` when absent from JSON values |
| `old_values` | `jsonb` (Map) | Before-state map for `UPDATE` and `DELETE` |
| `new_values` | `jsonb` (Map) | After-state map for `INSERT` and `UPDATE` |
| `changed_by_email` | `text` | `ChangeLogItem.who` |
| `changed_at` | `timestamptz` | Parsed via `DateTime.tryParse(...)?.toLocal()` → `ChangeLogItem.when` |

- **Subject resolution** (using `primary = newMap.isNotEmpty ? newMap : oldMap`, `customerNames` map `{id: name}`, `weekLabels` map `{id: "label (date)" or "label"}`):
  - `payments`: resolves `customer_id` and `week_id` from `primary` (falling back to `record_id` split on `:` or `|`), maps through `customerNames` and `weekLabels`, joins non-empty parts with `' — '`.
  - `customers` / `loan_archive`: `primary['name'] ?? customerNames[recordId] ?? recordId`.
  - `weeks` / `weekly_reconciliation`: `weekLabels[wid] ?? ("$label ($date)" / "$label" / wid)` where `wid = primary['week_id'] ?? recordId`.
  - `adjustments`: `"$kind ($customerName)"` when `customer_id` resolves, else `kind`.
  - Any other table: `primary['name'] ?? primary['business_name'] ?? recordId`.
- **Field diff rules (`List<ChangeFieldDiff>`):**
  - `_ignoredFields` skipped on `UPDATE`: `updated_at`, `created_at`, `row_order`, `village_id`, `past_cycle_payments`, `payments_snapshot`.
  - `_moneyFields` formatted with `CurrencyFormatter.formatInr`: `amount`, `disbursed`, `original_amount`, `prev_cash`, `expenses`, `amount_given`, `salaries`, `total_repaid`, `final_balance`, `carried_paid`.
  - Value formatting: `null`/blank → `'—'`, `bool` → `Yes`/`No` (EN) or `అవును`/`కాదు` (TE); 20 known column keys map to localized EN/TE labels (unknown keys display their raw column name).
  - `UPDATE`: iterates `newMap.entries`, skips `_ignoredFields` and entries whose formatted before/after values are identical, emits `fromValue -> toValue`.
  - `INSERT` / `DELETE` on `payments`: emits single `amount` diff (`'—' -> ₹X` on INSERT, `₹X -> '—'` on DELETE).
  - `INSERT` / `DELETE` on `adjustments`: emits `amount` diff plus `reason` diff (`'—' -> reason`) if non-blank.
  - `INSERT` on `customers`: emits `disbursed` diff (`'—' -> ₹X`) if numeric value `> 0`.

#### 4.11.2 `PeriodCloseService` (`lib/features/periods/data/period_close_service.dart`)

Implements 4-month period reporting, private Supabase Storage archival, 600-second signed report links, and the atomic `finroute_close_period` RPC, matching `periodClose-28Z4N7I-.js` 1:1.

- **Constants:** `storageBucket = 'period-reports'` (private bucket), `archiveFormat = 'finroute-period-archive'` (`formatVersion: 1`).
- **Preconditions:**
  - `ClosePeriodScreen` blocks entry if `!snapshot.periodsSupported` or `openWeeks.isEmpty`, blocks submission while `sync.hasUnsent || sync.authBlocked`, and awaits `syncCubit.flushNow()` (aborting if `remaining > 0`).
  - `PeriodCloseService.closePeriod` throws `StateError` if `_tenantManager.client == null` or `report.weekIds.isEmpty`.

**Step 1 — Deterministic report & archive generation:**

- `buildCloseReport({snapshot, fullReconciliation, endWeekId})` slices `openWeeks` from index `0` through `endWeekId` inclusive (`rangeWeeks`, `weekIds`), aggregates `openingCash` (`cashRows.first.prevCash`), `closingCash` (`cashRows.last.netCash`), `totalCollections`, `totalExpenses`, `totalGiven`, `totalSalaries`, `collectionsByWeek = {weekId: collections}`, and includes every non-divider customer with `paidInPeriod > 0 || balance > 0` (`paidBefore = (totalPaid - paidInPeriod).clamp(0, infinity)`). `periodNo = max(existing periodNo) + 1` (or `1` if none).
- `buildPeriodScopedCustomers` prunes archived customers and empty village dividers so the generated PDF and CSV match `report.rows` and KPIs.
- **PDF bytes:** `LedgerExportService.generateLedgerPdfBytes(...)` (A4 landscape; throws `StateError` if empty).
- **CSV text (optional when `includeCsv == true`):** `LedgerExportService.buildLedgerCsv(...)` (UTF-8 BOM Excel-safe CSV).
- **JSON archive (`buildPeriodArchiveJson`):** 1-space-indented UTF-8 JSON:
  ```json
  {
    "format": "finroute-period-archive",
    "formatVersion": 1,
    "createdAt": "<UTC ISO-8601>",
    "tenant": {"email": "...", "businessName": "..."},
    "period": {
      "periodNo": 1, "startWeekId": "...", "endWeekId": "...",
      "startDate": "DD/MM/YYYY", "endDate": "DD/MM/YYYY",
      "weeks": [{"id": "...", "label": "...", "date": "DD/MM/YYYY", "colIndex": 1}]
    },
    "totals": {
      "startDate": "DD/MM/YYYY", "endDate": "DD/MM/YYYY",
      "weekCount": 17, "customerCount": 42,
      "openingCash": 0.0, "collections": 0.0, "expenses": 0.0,
      "amountGiven": 0.0, "salaries": 0.0, "closingCash": 0.0,
      "outstandingBalance": 0.0
    },
    "weeklyCash": [{"weekId": "...", "label": "...", "date": "DD/MM/YYYY", "prevCash": 0.0, "collections": 0.0, "expenses": 0.0, "amountGiven": 0.0, "salaries": 0.0, "netCash": 0.0}],
    "weeklyReconciliation": {"<weekId>": {"prevCash": 0.0, "expenses": 0.0, "amountGiven": 0.0, "salaries": 0.0, "notes": ""}},
    "customers": [{"id": "CUST-101", "name": "...", "phone": "...", "village": "...", "disbursedDate": "DD/MM/YYYY", "originalAmount": 0.0, "payable": 0.0, "paidBeforePeriod": 0.0, "paidInPeriod": 0.0, "balanceAtClose": 0.0, "renewedAtWeek": null, "payments": {}, "pastCyclePayments": {}}],
    "adjustments": [{"id": "ADJ-...", "weekId": "...", "customerId": null, "kind": "payment", "amount": 0.0, "reason": "...", "createdBy": "...", "createdAt": "<ISO-8601>"}]
  }
  ```
- **Integrity hash:** `PeriodCloseService.sha256Hex(jsonContent)` computes `sha256.convert(utf8.encode(jsonContent)).toString()` — a **64-character lowercase hex SHA-256** digest of `data.json`.

**Step 2 — Private Storage uploads (`period-reports` bucket):**

Folder prefix: `periods/P<periodNo>_<startIso>_<endIso>_<epochMs>` (where `startIso`/`endIso` are `YYYY-MM-DD`, falling back to today's ISO date). Files are uploaded sequentially via `client.storage.from('period-reports').uploadBinary(path, bytes, fileOptions: FileOptions(contentType: ...))` (`upsert` defaults to `false`; uniqueness comes from `<epochMs>`):

| Artifact | Object path | MIME `contentType` | Optional? |
|---|---|---|---|
| PDF report | `periods/P<no>_<startIso>_<endIso>_<ts>/report.pdf` | `application/pdf` | Required |
| JSON archive | `periods/P<no>_<startIso>_<endIso>_<ts>/data.json` | `application/json` | Required |
| CSV spreadsheet | `periods/P<no>_<startIso>_<endIso>_<ts>/ledger.csv` | `text/csv` | Optional (`includeCsv == true`) |

**Step 3 — Atomic period-lock RPC (`finroute_close_period`):**

```json
{
  "p_end_week_id": "<report.weekIds.last>",
  "p_collections": { "<weekId>": 12500.0 },
  "p_totals": {
    "startDate": "DD/MM/YYYY", "endDate": "DD/MM/YYYY",
    "weekCount": 17, "customerCount": 42,
    "openingCash": 0.0, "collections": 0.0, "expenses": 0.0,
    "amountGiven": 0.0, "salaries": 0.0, "closingCash": 0.0,
    "outstandingBalance": 0.0
  },
  "p_files": {
    "pdf": "periods/P1_2026-01-04_2026-04-26_<ts>/report.pdf",
    "json": "periods/P1_2026-01-04_2026-04-26_<ts>/data.json",
    "sheet": "periods/P1_2026-01-04_2026-04-26_<ts>/ledger.csv | ''",
    "pdf_bytes": 48120,
    "json_sha256": "<64-char lowercase hex>"
  }
}
```

On success, `ClosePeriodScreen` immediately calls `await ledgerCubit.refreshFromCloud()` so the newly created `periods` row and frozen `weekly_reconciliation.collections_snapshot` values replace the Drift mirror, and presents the completion screen with a local share button backed by `outcome.pdfBytes`.

**Signed URL retrieval (`createSignedReportUrl`):**

```dart
Future<String> createSignedReportUrl(
  String storagePath, {
  bool download = false,
  int expiresInSeconds = 600,
})
```

- Calls `client.storage.from('period-reports').createSignedUrl(storagePath, expiresInSeconds, download: download ? DownloadBehavior.withOriginalName : null)`.
- Default TTL is **600 seconds** (10 minutes).
- `PeriodsScreen` passes `download: false` (inline `null`) for **View PDF** (`pdfPath`) and `download: true` (`DownloadBehavior.withOriginalName`, forcing attachment download with original filename) for **Spreadsheet** (`sheetPath`) and **Data file** (`jsonPath`), then opens the signed URL via `url_launcher` (`LaunchMode.externalApplication`).

**Error handling & rollback / cleanup behavior:**

- **RPC & storage error codes:** `PeriodCloseService` does **not** catch, translate, or branch on specific `finroute_close_period` SQL error codes; any `StorageException`, `PostgrestException`, or `StateError` bubbles directly to `ClosePeriodScreen`, which catches `Object` and renders `error.toString()` in an inline error banner. *(The server-side SQL definition of `finroute_close_period` and its custom error messages live on the tenant Supabase project outside this Flutter repository.)*
- **No orphan-file rollback:** If the `data.json` upload, `ledger.csv` upload, or `finroute_close_period` RPC fails after earlier files have already been uploaded to `period-reports`, `closePeriod` does **not** call `storage.remove(...)` to delete the partial uploads. Because every invocation embeds `DateTime.now().millisecondsSinceEpoch` in the folder name, retrying produces a new non-colliding folder while leaving the earlier unreferenced files in the bucket.

---

### 4.12 End-to-end sequence diagrams

#### 4.12.1 Operator login (Master `tenant-login` → SecureStorage → Tenant `setSession` → Drift hydrate → Heartbeat start)

```mermaid
sequenceDiagram
  autonumber
  participant UI as Login UI / AuthBloc
  participant Repo as SupabaseAuthRepository
  participant Sec as SecureStorageService
  participant Master as MasterSupabaseService
  participant TM as TenantSupabaseManager
  participant App as FinRouteApp
  participant SM as SessionMonitorCubit
  participant LC as LedgerCubit
  participant Eng as OutboxSyncEngine
  participant LR as LedgerRepository
  participant DAO as LedgerLocalDao / Drift
  participant TDB as Tenant Supabase DB

  UI->>Repo: signIn(email, password, rememberMe)
  Repo->>Sec: getOrCreateDeviceSessionId()
  Sec-->>Repo: deviceSessionId (UUID v4)
  Repo->>Master: invokeFunction("tenant-login", {email, password, deviceSessionId, deviceLabel})
  alt Edge function deployed (200)
    Master-->>Repo: {success: true, tenantDbUrl, tenantAnonKey, tenantAuthRequired, session: {access_token, refresh_token}, ...}
  else HTTP 404 (ServerFailure code == "404")
    Repo->>Master: rpc("verify_tenant_login", {p_email, p_password})
    Master-->>Repo: legacy credentials (deviceSessionManaged = false)
  end
  Repo->>TM: connect(tenantDbUrl, tenantAnonKey, accessToken, refreshToken, tenantAuthRequired)
  TM->>TDB: auth.setSession(refreshToken, accessToken)
  TDB-->>TM: Session (JWT)
  TM->>Sec: writeTenantAuthSessionJson(session.toJson())
  TM-->>Repo: tenantClient
  Repo->>Sec: writeOperatorSessionJson(operatorSession.toJson())
  Repo-->>TDB: (unawaited) insert audit_logs (USER_LOGIN)
  Repo-->>UI: OperatorSession
  UI->>UI: emit AuthState(authenticated / passwordChangeRequired)

  UI-->>App: AuthBloc listener (isSignedIn == true)
  App->>SM: start(session)
  SM->>SM: start 30s expiry timer + onUnexpectedTenantSignOut sub
  opt session.deviceSessionManaged == true
    SM->>Master: immediate checkNow() -> tenant-session (action: "heartbeat")
    SM->>SM: start 60s periodic heartbeat timer
  end

  App->>LC: initializeForTenant(emailKey)
  LC->>Eng: attachTenant(emailKey)
  Eng->>DAO: resetInterruptedSending(emailKey) + loadOutbox(emailKey)
  LC->>LR: loadLocalSnapshot(emailKey)
  LR->>DAO: loadSnapshot(emailKey)
  DAO-->>LC: cached LedgerSnapshot (instant UI render)
  LC->>LR: syncFromCloud(emailKey)
  LR->>Eng: flushNow()
  Eng-->>LR: remaining == 0
  LR->>TDB: fetchFullLedger() (9 parallel selects, 25s timeout)
  TDB-->>LR: remote LedgerSnapshot
  LR->>DAO: saveSnapshot(emailKey, remote) [1 atomic SQLite txn]
  LR-->>LC: (snapshot: remote, fromCloud: true, pendingUnsent: 0)
  LC->>LC: emit fresh LedgerState
```

#### 4.12.2 Offline payment write → later connectivity restore → Outbox FIFO sync

```mermaid
sequenceDiagram
  autonumber
  participant UI as QuickCollect / Ledger UI
  participant LC as LedgerCubit
  participant LR as LedgerRepository
  participant DAO as LedgerLocalDao / Drift
  participant Eng as OutboxSyncEngine
  participant Reach as ReachabilityService
  participant SC as SyncCubit / SyncStatusBar
  participant Exe as OutboxExecutors
  participant TDB as Tenant Supabase DB

  UI->>LC: updatePayment(customerRowId, weekId, amount)
  LC->>LC: emit optimistic LedgerState (KPIs + balance update immediately)
  LC->>LR: savePaymentOptimistic(tenantEmail, customerId, weekId, amount)
  LR->>Eng: buildItem(actionType: "payment", coalesceKey: "payment:C:W")
  LR->>DAO: upsertPaymentAndEnqueue(...)
  Note over DAO: Single atomic SQLite txn — (1) upsert local_payments; (2) delete outbox_queue matching coalesce_key where state != "sending"; (3) insert pending outbox row
  LR->>Eng: notifyEnqueued()
  Eng->>DAO: loadOutbox(tenantEmail)
  Eng->>SC: emit SyncStatusSnapshot(pendingCount: 1)
  Eng->>Eng: _scheduleDrain(500ms debounce)

  Note over Eng,Reach: 500ms timer fires while device is offline
  Eng->>Reach: hasActiveInterface()
  Reach-->>Eng: false
  Eng->>SC: emit SyncStatusSnapshot(cloudConnected: false, pendingCount: 1)
  Note over SC: AppBar pill shows "1 waiting"; SyncStatusBar visible

  Note over Reach,Eng: Later: mobile data / Wi-Fi reconnects
  Reach-->>Eng: onInterfaceConnectedChanged(true)
  Eng->>Eng: _scheduleDrain(Duration.zero)
  Eng->>Reach: hasActiveInterface()
  Reach-->>Eng: true
  Eng->>SC: emit SyncStatusSnapshot(isSending: true)

  loop FIFO while activeTenant == key
    Eng->>DAO: loadOutbox(key) ORDER BY created_at_ms ASC
    DAO-->>Eng: first pending item (skips failed items)
    Eng->>DAO: updateOutboxItem(id, state: sending)
    Eng->>Exe: execute(client, "payment", payloadJson)
    Exe->>TDB: payments.upsert({customer_id, week_id, amount, updated_at}, onConflict: "customer_id,week_id")
    alt Success
      TDB-->>Exe: 200 OK
      Eng->>DAO: removeOutboxItem(id)
      Eng->>SC: emit SyncStatusSnapshot(pendingCount: 0, cloudConnected: true)
    else Transient error (retry)
      TDB-->>Exe: SocketException / Timeout / 5xx / PGRST301
      Eng->>DAO: updateOutboxItem(id, state: pending, attempts + 1, lastError)
      Eng->>SC: emit SyncStatusSnapshot(cloudConnected: false, nextRetryAtMs)
      Eng->>Eng: _scheduleDrain(backoff 5s -> 15s -> 60s -> 120s) & break
    else SQL/PostgREST constraint error (failed)
      TDB-->>Exe: PostgrestException (e.g. 23502)
      Eng->>DAO: updateOutboxItem(id, state: failed, attempts + 1, lastError)
      Note over Eng: Report telemetry (save_failed) & continue to next FIFO item
    else RLS denial (42501 / permission denied)
      TDB-->>Exe: PostgrestException (42501)
      Eng->>DAO: updateOutboxItem(id, state: pending, attempts + 1, lastError)
      Eng->>SC: emit SyncStatusSnapshot(authBlocked: true) & break
    end
  end
  Eng->>SC: emit SyncStatusSnapshot(isSending: false)
```

#### 4.12.3 Single-device heartbeat conflict / revocation → local secret wipe & forced logout

```mermaid
sequenceDiagram
  autonumber
  participant PhoneB as Phone B (Second Device)
  participant Master as Master Supabase (tenant-login / tenant-session)
  participant SM as SessionMonitorCubit (Phone A)
  participant Repo as SupabaseAuthRepository
  participant App as FinRouteApp
  participant AB as AuthBloc
  participant TM as TenantSupabaseManager
  participant Sec as SecureStorageService
  participant LC as LedgerCubit / OutboxSyncEngine
  participant Router as AppRouter / LoginScreen

  PhoneB->>Master: POST /functions/v1/tenant-login (deviceSessionId = B)
  Master-->>PhoneB: 200 OK (active device lock moved from A to B)

  Note over SM: 60s heartbeat timer fires (or AppLifecycleState.resumed)
  SM->>SM: checkNow() -> _checkExpiry() == false
  SM->>Repo: pingHeartbeat(email)
  Repo->>Sec: getOrCreateDeviceSessionId() -> A
  Repo->>Master: POST /functions/v1/tenant-session {action: "heartbeat", email, deviceSessionId: A} [10s timeout]
  Master-->>Repo: {active: false, reason: "other_device" | "suspended"}
  Repo-->>SM: HeartbeatResult(active: false, reason)

  SM->>SM: _emitRevoked(localizedNotice) -> stop() cancels timers & tenant sign-out sub
  SM-->>App: SessionMonitorCubit listener (revocationNotice != null)
  App->>AB: add(AuthSessionRevoked(notice))

  AB->>Repo: signOut(session)
  Repo-->>Master: (unawaited) POST /functions/v1/tenant-session {action: "logout", email, deviceSessionId: A} [6s timeout]
  Repo->>TM: disconnect(clearStoredAuth: true)
  TM->>TM: cancel auth sub, client.auth.signOut(), client.dispose()
  TM->>Sec: clearTenantAuthSession() (deletes finroute_tenant_auth_session_v1)
  Repo->>Sec: clearAllAuthSecrets() (deletes finroute_operator_session_v1 & tenant JWT; keeps finroute_device_session_id)
  AB->>AB: emit AuthState(status: unauthenticated, noticeMessage: notice)

  AB-->>App: AuthBloc listener (isSignedIn == false)
  App->>SM: stop()
  App->>App: AppLockCubit.unlockForSignOut()
  App->>LC: clearOnSignOut() -> OutboxSyncEngine.detachTenant()
  Note over LC: Drift mirror & unsent outbox_queue rows remain intact on Phone A
  AB-->>Router: GoRouter redirect -> LoginScreen displaying noticeMessage
```

---

## 5. Features: Launch, Welcome, Login, Session, App Lock & Guided Tour

This section covers everything from a cold start up to the operator's first view of the ledger, plus the guards that stay active for the whole session: single-device heartbeat, local expiry, app lock, forced password change, and the guided tour.

**Files in scope**

| Concern | File |
|---|---|
| Auth BLoC | `lib/features/auth/presentation/bloc/auth_bloc.dart`, `auth_event.dart`, `auth_state.dart` |
| Splash | `lib/features/auth/presentation/screens/launch_screen.dart` (`LaunchScreen` + `FinRouteSplashOverlay`) |
| Login | `lib/features/auth/presentation/screens/login_screen.dart` |
| Password change | `lib/features/auth/presentation/widgets/change_password_sheet.dart`, `lib/core/utils/password_validator.dart` |
| Welcome | `lib/features/welcome/presentation/screens/welcome_screen.dart`, `.../widgets/whatsapp_inquiry_sheet.dart` |
| Session guard | `lib/features/session/presentation/bloc/session_monitor_cubit.dart` |
| App lock | `lib/core/security/app_lock_cubit.dart`, `lib/core/security/app_lock_gate.dart` |
| Guided tour | `lib/features/tour/domain/tour_data.dart`, `lib/features/tour/presentation/screens/guided_tour_sheet.dart` |
| Language pill | `lib/core/widgets/language_toggle.dart`, `lib/core/l10n/locale_cubit.dart` |
| Routing/wiring | `lib/core/router/app_router.dart`, `lib/core/router/app_routes.dart`, `lib/app.dart` |

Shared widgets used here (documented in the shared-components section): `FinRouteGlassBackdrop`, `FinRouteLogo`, `ThemeModeButton`, `LanguageToggle`, `FinRouteEntrance`, `FinRouteAnimatedReveal`, `FinRouteCard`, `FinRouteVaultCard`, `FinRouteGroupedCard`, `FinRouteIconBadge`, `FinRouteTextField`, `FinRouteCheckboxRow`, `FinRouteButton` (variants `primary`/`secondary`), `FinRouteGlassSurface`, `AnimatedProgressBar`, `showAppBottomSheet`, `context.palette` (theme palette), `context.l10n`, `context.isTelugu`.

Motion and haptic defaults that every screen in this section inherits:

| Primitive | Behaviour |
|---|---|
| `FinRouteEntrance` | Fades opacity 0→1 and slides Y +12px→0 over **340 ms**, `Curves.easeOutCubic`, with an optional `delay`. Shows the child with no animation when `MediaQuery.disableAnimationsOf` is true. |
| `FinRouteAnimatedReveal(visible:)` | `AnimatedSize` (220 ms, easeOutCubic, top-aligned) wrapping an `AnimatedSwitcher` (220 ms, in `easeOut` / out `easeIn`). Shows the child or a `SizedBox.shrink()`. Duration is 0 under reduce-motion. |
| `FinRoutePageTransitions.fade` | `FadeTransition`, 220 ms in / 180 ms reverse, `Curves.easeOut`. |
| `FinRoutePageTransitions.slideFade` | Despite the name it is a pure `SlideTransition` from `Offset(1,0)`, 220 ms in / 190 ms reverse, `fastOutSlowIn` / `easeInCubic`. |
| `FinRouteButton` | `HapticFeedback.lightImpact()` on every tap. While `isLoading` it swaps its icon for a 17×17 spinner (stroke 2.2; white on primary) with a 160 ms `AnimatedSwitcher`, and the button is disabled. Height is 50 (42 when compact). |
| `FinRouteCheckboxRow` | `HapticFeedback.selectionClick()` on toggle. |
| `LanguageToggle` | `HapticFeedback.selectionClick()` when the language actually changes. |
| `showAppBottomSheet` | Modal, `isScrollControlled`, `useSafeArea`, max height 90% of the screen, 40×4.5 drag handle, title row (`titleLarge` w700) with optional subtitle (`bodySmall`, slate), a circular 34×34 close "X" (tooltip `actionClose`) **only when `isDismissible`**, a divider, then a scrollable body padded `lg+2 / lg / lg+2 / xl`. The body is padded by `viewInsets.bottom`, so the keyboard pushes content up. In glass mode it uses a 28 px radius with a frosted backdrop (σ 20). The body rebuilds on locale change (it watches `LocaleCubit`). The title and subtitle re-localise only when `titleBuilder`/`subtitleBuilder` are passed. |

---

### 5.1 Auth flow overview & state machine

#### 5.1.1 Actors and wiring (`lib/app.dart`)

`_FinRouteAppState.initState` creates these singletons/factories from `get_it` (`sl<…>()`): `LocaleCubit`, `ThemeCubit`, `PrivacyCubit`, `AppLockCubit`, `AuthBloc` (it immediately dispatches `AuthStarted`), `SessionMonitorCubit`, `SyncCubit`, `LedgerCubit`, and `AppRouter(authBloc:, initialLocation: widget.initialLocation ?? '/')`. All of them are provided with `BlocProvider.value`.

`MaterialApp.router.builder` wraps the router output, from outermost to innermost:

```
FinRouteSplashOverlay(enabled: showLaunchSplash ?? initialLocation == null)
 └─ AppLockGate
     └─ router child (current page)
```

The root `MultiBlocListener` has two listeners:

```dart
// 1. Session lifecycle side effects
BlocListener<AuthBloc, AuthState>(
  listenWhen: (p, c) => p.isSignedIn != c.isSignedIn || p.session != c.session,
  listener: (context, state) {
    if (state.isSignedIn && state.session != null) {
      _sessionMonitor.start(state.session!);              // (re)start heartbeat/expiry guard
      final emailKey = state.session!.email.trim().toLowerCase();
      if (_activeTenantEmail != emailKey) {
        _activeTenantEmail = emailKey;
        unawaited(_ledgerCubit.initializeForTenant(emailKey)); // open the tenant's local DB
      }
    } else {
      _sessionMonitor.stop();
      _appLockCubit.unlockForSignOut();
      if (_activeTenantEmail != null) {
        _activeTenantEmail = null;
        unawaited(_ledgerCubit.clearOnSignOut());
      }
    }
  },
),
// 2. Revocation → AuthBloc
BlocListener<SessionMonitorCubit, SessionMonitorState>(
  listenWhen: (p, c) => c.revocationNotice != null && c.revocationNotice != p.revocationNotice,
  listener: (_, s) => _authBloc.add(AuthSessionRevoked(s.revocationNotice!)),
),
```

App lifecycle (`WidgetsBindingObserver.didChangeAppLifecycleState`):
- `paused` or `hidden` → `_appLockCubit.noteAppBackgrounded()`.
- `resumed` → `_appLockCubit.noteAppResumed()`, `_sessionMonitor.checkNow()`, and, if a tenant is active, `_syncCubit.flushNow()`.

#### 5.1.2 `AuthState`

```dart
enum AuthStatus { unknown, unauthenticated, authenticated, passwordChangeRequired }

class AuthState extends Equatable {
  final AuthStatus status;          // default unknown
  final OperatorSession? session;
  final bool isSubmitting;          // default false (login button spinner)
  final String? errorMessage;       // red banner on Login
  final String? noticeMessage;      // amber banner on Login (revocation reason)
  bool get isSignedIn => status == authenticated || status == passwordChangeRequired;
  // copyWith(status, session, clearSession, isSubmitting, errorMessage, clearError, noticeMessage, clearNotice)
}
```

`OperatorSession` (persisted as JSON in secure storage) has these fields: `email`, `clientName`, `businessName`, `tenantDbUrl`, `tenantAnonKey`, `tenantAuthRequired`, `deviceSessionManaged`, `mustChangePassword`, `rememberMe`, `loginTimestampMs`, `expiresAtMs`, `subscriptionExpiresAtMs?`. Helpers:
- `isLocallyExpired(now)`: true when `expiresAtMs > 0 && now > expiresAtMs`.
- `hasValidTenantConfig`: email, URL and key are all non-empty.
- `displayBusinessName`: business, then client, then `'FinRoute Collect'`.

At sign-in, `expiresAtMs = now + 7 days` when "Keep me signed in" is ticked, otherwise `now + 1 day`.

#### 5.1.3 Events and handlers (`AuthBloc`)

| Event | Transformer | Handler behaviour |
|---|---|---|
| `AuthStarted` | `droppable()` | Calls `authRepository.restoreSession()`. `null` → `unauthenticated`. A session → `passwordChangeRequired` if `mustChangePassword`, else `authenticated`, with the session attached. Any throw → `unauthenticated`. Restore works offline: it reads secure storage, discards a session that is invalid or locally expired, and connects the tenant client without a network round-trip. |
| `AuthLoginRequested(email, password, rememberMe, languageCode)` | `droppable()` (double taps ignored) | (1) Emits `isSubmitting: true`, clearing error and notice. (2) `signIn(...)`. (3) On success: `preferences.setTermsAccepted(true)`, fires telemetry `VisitTracker.track(event:'signin_ok', page:'app', languageCode)` without awaiting it, and emits a fresh `AuthState(status: mustChange ? passwordChangeRequired : authenticated, session)`. (4) On an `AppFailure`: `unauthenticated`, `isSubmitting:false`, `errorMessage: failure.message` (server text such as "Invalid email or password."). (5) On any other error: a localised connection message (see 5.4.6). |
| `AuthPasswordChanged(updatedSession)` | default | Emits `AuthState(status: authenticated, session: updatedSession)`. |
| `AuthSessionRevoked(noticeMessage)` | `droppable()` | `await authRepository.signOut(session: state.session)`, then `AuthState(status: unauthenticated, noticeMessage: notice)`. |
| `AuthLogoutRequested` | `droppable()` | `signOut(...)`, then `AuthState(status: unauthenticated)` with no notice. |
| `AuthErrorCleared` | default | `copyWith(clearError: true, clearNotice: true)`. |

`signOut` fires the master Edge Function `tenant-session {action:'logout', email, deviceSessionId}` without awaiting it (6 s timeout, errors swallowed), then disconnects the tenant client and clears every auth secret. It does **not** wipe the local Drift DB; `LedgerCubit.clearOnSignOut()` decides that (see the ledger/sync sections).

#### 5.1.4 State machine

```mermaid
stateDiagram-v2
    [*] --> unknown
    unknown --> unauthenticated : AuthStarted / no session, invalid, expired or error
    unknown --> authenticated : AuthStarted / restored and mustChangePassword false
    unknown --> passwordChangeRequired : AuthStarted / restored and mustChangePassword true
    unauthenticated --> unauthenticated : AuthLoginRequested (isSubmitting true) / failure sets errorMessage
    unauthenticated --> authenticated : login ok and mustChangePassword false
    unauthenticated --> passwordChangeRequired : login ok and mustChangePassword true
    passwordChangeRequired --> authenticated : AuthPasswordChanged
    authenticated --> authenticated : AuthPasswordChanged (voluntary)
    authenticated --> unauthenticated : AuthLogoutRequested
    authenticated --> unauthenticated : AuthSessionRevoked (noticeMessage set)
    passwordChangeRequired --> unauthenticated : AuthLogoutRequested or AuthSessionRevoked
    unauthenticated --> unauthenticated : AuthErrorCleared
```

#### 5.1.5 Router redirect (`AppRouter`)

`GoRouter(initialLocation: '/', refreshListenable: _GoRouterRefreshStream(authBloc.stream))`. The refresh stream calls `notifyListeners()` on **every** AuthBloc emission. Routes (`AppRoutes`): `/` launch, `/welcome`, `/login`, `/ledger`, `/ledger/history`, `/ledger/periods`, `/ledger/periods/close`, `/ledger/archive`, plus `/debug/gallery` in debug builds only.

```dart
redirect: (context, state) {
  final authState = authBloc.state;
  final loc = state.matchedLocation;
  if (kDebugMode && loc == AppRoutes.debugGallery) return null;
  if (authState.status == AuthStatus.unknown) {
    return loc == AppRoutes.launch ? null : AppRoutes.launch;   // hold on '/'
  }
  if (!authState.isSignedIn) {
    if (loc == AppRoutes.welcome || loc == AppRoutes.login) return null;
    if (authState.noticeMessage != null) return AppRoutes.login; // revoked → straight to Login with banner
    return AppRoutes.welcome;
  }
  if (loc == AppRoutes.launch || loc == AppRoutes.welcome || loc == AppRoutes.login) {
    return AppRoutes.ledger;                                     // includes passwordChangeRequired
  }
  return null;
}
```

Page transitions: `/` → fade (`LaunchScreen`), `/welcome` → fade, `/login` → slideFade (slides in from the right), `/ledger` → fade, and every `/ledger/*` sub-route → slideFade.

#### 5.1.6 End-to-end cold start

```mermaid
flowchart TD
    A["Native Android splash: #0B0E14 with splash_icon medallion"] --> B["FinRouteApp builds. AuthBloc gets AuthStarted"]
    B --> C["Router at '/' shows LaunchScreen. FinRouteSplashOverlay shows its own LaunchScreen on top"]
    C --> D{"restoreSession()"}
    D -- "null, expired or invalid" --> E["unauthenticated: router redirects to /welcome under the overlay"]
    D -- "ok" --> F["authenticated or passwordChangeRequired: router redirects to /ledger. SessionMonitor starts. Ledger initialises"]
    E --> G{"1400 ms reveal done AND status != unknown?"}
    F --> G
    G -- yes --> H["Overlay cross-dissolves in 320 ms and unmounts"]
    F --> I{"App lock enabled?"}
    I -- yes --> J["AppLockGate covers the app and auto-prompts biometrics"]
    F --> K{"mustChangePassword?"}
    K -- yes --> L["LedgerShell opens the forced ChangePasswordSheet"]
```

---

### 5.2 Launch / splash screen

#### 5.2.1 Purpose and entry

- `LaunchScreen` is a branded "obsidian and champagne-gold" reveal that hands off seamlessly from the Android native splash (`android/app/src/main/res/drawable*/launch_background.xml`, `drawable-nodpi/splash_icon.png`, background `#0B0E14`).
- It is used twice:
  1. as the page for route `/` (shown while `AuthStatus.unknown`), and
  2. inside `FinRouteSplashOverlay`, which sits above the whole app on a normal cold start (`FinRouteApp.initialLocation == null`, or `showLaunchSplash: true`).
- The overlay keeps the splash visible until **both** the finite 1400 ms reveal has completed **and** `AuthBloc.state.status != unknown`. It then cross-dissolves into whatever route the router has already settled on (`/welcome` or `/ledger`).
- The screen has no user interaction: no buttons, no haptics, no BLoC events.

#### 5.2.2 Palette (private constants in `_LaunchScreenState`)

| Name | Hex | Use |
|---|---|---|
| obsidianDeep | `#0B0E14` | Scaffold background, nav-bar colour, gradient edge |
| obsidianSpotlight | `#161C29` | Radial centre glow |
| champagneHighlight | `#F6E2B3` | Rule / filament highlight |
| champagneGold | `#DFBA72` | Rings, ticks, filament, shield icon |
| champagneAntique | `#A77E36` | Filament start |
| ivoryTitle | `#F7F8FA` | App title |
| platinumMist | `#A4AFC3` | Subtitle |
| mutedSlate | `#6F7B91` | Footer text |
| (AppColors) goldHighlight / goldMid / goldDeep | `#F6E2B3` / `#D6AE60` / `#966F2C` | Medallion bezel |

System UI (`AnnotatedRegion<SystemUiOverlayStyle>`): transparent status bar with light icons (`statusBarBrightness: dark` for iOS), navigation bar `#0B0E14` with light icons.

#### 5.2.3 Layout

```
┌──────────────────────────────────────┐  Scaffold bg #0B0E14
│ CustomPaint _ObsidianGuillochePainter│  (full-bleed, RepaintBoundary)
│                                      │
│            Spacer(flex 5)            │
│          ╭──── 152×152 ────╮         │  _GoldCrestMedallion
│          │  halo  ◯126 ring │         │   - radial halo
│          │   ◉110 gold bezel│         │   - 126 px outer hairline ring
│          │   white enamel + │         │   - 110 px gold bezel (2.8 pad)
│          │   emblem (pad 19)│         │   - white→#F1F5FA enamel disc
│          ╰──────────────────╯         │   - finroute_emblem.png
│              SizedBox 28             │
│          FinRoute Collect            │  appTitle (ivory, w700, 26/23 te)
│              SizedBox 12             │
│              ─────  (44 px)          │  gold gradient hairline (h 1.4)
│              SizedBox 12             │
│        Weekly collection ledger      │  13.5, platinumMist, w500
│            Spacer(flex 6)            │
│        ▬▬▬▬▬▬▬▬▬▬ (136×2.2)          │  progress filament
│              SizedBox 16             │
│       🛡 Private route ledger         │  shieldCheck 13 + labelSmall 11.5
│         (bottom padding 28)          │
└──────────────────────────────────────┘
```

Texts:
- Title: `l10n.appTitle`, which is EN "FinRoute Collect" and TE "ఫిన్‌రూట్ కలెక్ట్". Style: `headlineMedium`, size 26 (TE 23), w700, letterSpacing −0.45 (TE 0).
- Subtitle (hard-coded): EN "Weekly collection ledger", TE "వారపు వసూలు లెడ్జర్". letterSpacing 0.25 (TE 0).
- Footer (hard-coded): EN "Private route ledger", TE "సురక్షిత రూట్ ఖాతా". Icon `LucideIcons.shieldCheck` 13 px, champagneGold at α 0.78. Text 11.5 w500 mutedSlate, letterSpacing 0.2 (TE 0).

Medallion details:
- Halo: `RadialGradient` with colours `#28DFBA72 → #0CDFBA72 → #000B0E14` at stops 0.32 / 0.68 / 1.0.
- Outer ring: 126 px circle, 1 px border `goldMid` at α 0.45.
- Bezel: 110 px circle with a `LinearGradient` from top-left to bottom-right: `goldHighlight, goldMid, goldDeep, #E7C780` at stops 0 / .36 / .72 / 1. Shadow `#66000000`, blur 24, offset (0, 12).
- Inside the bezel: `ClipOval` → white→`#F1F5FA` gradient → `Image.asset('assets/finroute_emblem.png')`, padded 19. Fallback: `FinRouteLogo(height: 24)`.
- Sheen: a 34 px wide vertical band (`#00FFF8E7 → #58FFF4D6 → #00FFF8E7`), rotated −0.45 rad and translated by `sheenPosition * 116` px on X. It renders only while `-1.15 < sheenPosition < 1.35`.

Background painter (`_ObsidianGuillochePainter`):
- Centre is at (50% width, 38.5% height).
- Radial gradient `#161C29 → #0B0E14 → #06080D` at stops 0 / .56 / 1, radius 0.92.
- Three concentric gold rings with stroke 0.8, radii = width × 0.245 / 0.42 / 0.64, alphas .095 / .055 / .032.
- Four cardinal tick marks on the inner ring: 8 px long, stroke 1.1, round cap, α 0.24.
- A top vignette over the top 32% of the screen: radial gold at α 0.06 fading to transparent.

#### 5.2.4 Animation timeline (single controller, default 1400 ms)

| Property | Tween | Interval (fraction → ms) | Curve |
|---|---|---|---|
| Medallion opacity | 0 → 1 | 0–0.30 → 0–420 ms | easeOut |
| Medallion scale | 0.90 → 1.0 | 0–0.42 → 0–588 ms | easeOutCubic |
| Sheen position | −1.2 → 1.4 | 0.24–0.78 → 336–1092 ms | easeInOutCubic |
| Text block opacity | 0 → 1 | 0.18–0.56 → 252–784 ms | easeOut |
| Text block slide Y | 10 px → 0 | 0.18–0.58 → 252–812 ms | easeOutCubic |
| Gold rule width | 0 → 44 px | 0.28–0.64 → 392–896 ms | easeOutCubic |
| Bottom filament fill | 0.06 → 1.0 (widthFactor) | 0.10–0.96 → 140–1344 ms | easeInOutCubic |

The filament track is `#1B2231`. Its fill is a gradient `#A77E36 → #DFBA72 → #F6E2B3`, inside a `ClipRRect` with radius 999.

- The animation starts in `didChangeDependencies`, once only.
- **Reduce motion:** the controller jumps to 1.0 and `onRevealCompleted` fires in a post-frame callback.
- `onRevealCompleted` fires exactly once (guarded by `_notifiedComplete`).

#### 5.2.5 `FinRouteSplashOverlay` dissolve

```dart
void _maybeStartDissolve(AuthStatus authStatus) {
  if (_dismissed || _dissolving) return;
  if (!_revealDone || authStatus == AuthStatus.unknown) return;
  _dissolving = true;
  if (MediaQuery.disableAnimationsOf(context)) {
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) setState(() => _dismissed = true); });
  } else {
    unawaited(_dissolveController.forward());   // 320 ms
  }
}
```

- `build` watches `context.select<AuthBloc, AuthStatus>(...)` and calls `_maybeStartDissolve` on each rebuild. The reveal callback calls it too.
- During the dissolve, `t = easeOutCubic(controller)`. The splash gets `opacity = 1 − t` and `scale = 1 + 0.03·t`, wrapped in `IgnorePointer(ignoring: _dissolving)`.
- On completion, `_dismissed = true` and from then on the overlay returns only `child`, so the splash is fully unmounted.
- The app underneath (router plus `AppLockGate`) is built and live from the first frame. Because of that, a biometric prompt can appear while the splash is still dissolving (see 5.7).

---

### 5.3 Welcome / landing screen + WhatsApp inquiry sheet

#### 5.3.1 Purpose and entry

- This is the compact public landing screen for signed-out users (a mobile-native distillation of the web `landingContent.js`; it does **not** reproduce the full web page).
- Route `/welcome` (fade transition) is reached by the redirect whenever the user is not signed in and there is no `noticeMessage`: first launch, explicit sign-out, or cold start with an expired session.
- From Login, the back arrow calls `context.go('/welcome')`.
- `initState` fires telemetry `VisitTracker.track(event:'visit', page:'welcome', languageCode, oncePerSession:true)` without awaiting it.

#### 5.3.2 Layout

Gutter = 18 px if screen width < 380, else 24 px. `isCompactScreen = width < 380`. The page is wrapped in `FinRouteGlassBackdrop`. The Scaffold background is transparent in glass mode, else `palette.canvas`. The top `SafeArea` is on and the bottom one is off.

```
┌──────────────────────────────────────────┐
│ [FinRoute logo h28]      [☾ theme] [EN|తె]│ top bar  pad (g,12,g,8)
├──────────────────────────────────────────┤
│ ╔══════════ FinRouteVaultCard ═════════╗ │ FinRouteEntrance (0 ms)
│ ║ (● Private database per business)    ║ │  badge pill
│ ║ Weekly collection ledger for         ║ │  welcomeTitle
│ ║ microfinance routes                  ║ │
│ ║ Record village-by-village payments…  ║ │  welcomeSubtitle
│ ║ ┌───────────┬───────────┬──────────┐ ║ │  stat strip
│ ║ │ Offline   │ EN / తె   │ PDF / CSV│ ║ │
│ ║ │Field ready│ Bilingual │ Exports  │ ║ │
│ ║ └───────────┴───────────┴──────────┘ ║ │
│ ╚══════════════════════════════════════╝ │
│                16 px                     │
│ ┌──────────── FinRouteCard ────────────┐ │ FinRouteEntrance (delay 70 ms)
│ │ (☁̸) Works without signal              │ │
│ │     Saves on your phone first…       │ │
│ │ ───────────────────────── (indent 64)│ │
│ │ (文) English & Telugu                 │ │
│ │ (▣) 4-month periods                  │ │
│ │ (▯) One phone per account            │ │
│ └──────────────────────────────────────┘ │
├──────────────────────────────────────────┤ pinned dock (top border, navShadow)
│ [ ⇥  Partner sign in               ]     │ FinRouteButton primary, expand
│ [ 💬 Contact on WhatsApp           ]     │ FinRouteButton secondary, expand
└──────────────────────────────────────────┘
```

**Hero vault card:**
- Padding 16 (compact) or 20.
- Badge: a container with h-pad 10, v-pad 5, `AppColors.vaultSurface` (`#14FFFFFF`), `AppRadii.badge`, border `vaultBorder` (`#36E8CA86`). Inside: a 6.5 px dot in `champagneLight` (`#FBBF24`), a 7 px gap, then text `l10n.welcomeBadge` in `labelSmall`, white, w600.
  - EN "Private database per business"
  - TE "ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్"
- 14 px gap, then the title `l10n.welcomeTitle` in `displaySmall`, white. Size EN 25 (compact 22), TE 22 (compact 20). Line height EN 1.18, TE 1.32.
  - EN "Weekly collection ledger for microfinance routes"
  - TE "మైక్రోఫైనాన్స్ రూట్ల కోసం వారపు వసూళ్ల లెడ్జర్"
- 8 px gap, then the subtitle `l10n.welcomeSubtitle` in `bodyMedium`, `vaultMuted` (`#C2C8D4`), line height 1.45.
  - EN "Record village-by-village payments, check balances at a glance, settle weekly cash, and keep working even without signal."
  - TE: see `app_te.arb` key `welcomeSubtitle`.
- 16 px gap, then the stat strip: pad 12/10, `vaultSurface`, `AppRadii.input`, border `vaultBorder`. Three `Expanded` `_HeroStatChip`s separated by 1×24 `vaultBorder` dividers. Each chip has h-pad 6, value in `labelLarge` 12.5 w700 in the accent colour, a 2 px gap, then the label in `labelSmall` 10.5 `vaultMuted`. Both lines are max 1 line with ellipsis.

| Value (EN / TE) | Label (EN / TE) | Accent |
|---|---|---|
| Offline / ఆఫ్‌లైన్ | Field ready / ఫోన్ ఫస్ట్ | `vaultEmerald` `#4ADE80` |
| EN / తె (same in both) | Bilingual / ద్విభాషా | `vaultSky` `#EED296` |
| PDF / CSV (same) | Exports / రిపోర్టులు | white |

**Capability card:**
- `FinRouteCard(padding: zero)` holding four rows separated by `Divider(height:1, indent:64)`.
- Each row has padding h 16 (14 compact), v 14 (12 compact), and contains `FinRouteIconBadge(icon)`, a 12 px gap, the title (`titleSmall` w700 `palette.ink`), a 2 px gap, and the subtitle (`bodySmall` `palette.slate`).
- The strings are **hard-coded in the widget**. The ARB keys `welcomePoint*` exist but are not used here.

| Icon | Title EN / TE | Subtitle EN / TE |
|---|---|---|
| `cloudOff` | Works without signal / సిగ్నల్ లేకున్నా పనిచేస్తుంది | Saves on your phone first and syncs in order / ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది |
| `languages` | English & Telugu / ఇంగ్లీష్ & తెలుగు | Telugu names and Excel-ready PDF & CSV exports / తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు |
| `archive` | 4-month periods / 4 నెలల కాలాలు | Locked reports (PDF, CSV, JSON) kept permanently / నివేదికలు (PDF, CSV, JSON) శాశ్వతంగా భద్రంగా ఉంటాయి |
| `smartphone` | One phone per account / ఒకసారి ఒక ఫోన్ మాత్రమే | Prevents conflicting edits across devices / పొరపాటు మార్పులు జరగకుండా సురక్షిత లాక్ |

**Bottom dock:**
- `DecoratedBox` with colour `glassAppBar` (glass) or `surface`, a top border (`glassBorder` / `rule`), and `AppColors.navShadow`.
- Inner bottom `SafeArea`, padding (g, 12, g, 12).
- Primary button `l10n.welcomeSignIn` with icon `logIn`: EN "Partner sign in", TE "భాగస్వామి లాగిన్". Tapping calls `context.go(AppRoutes.login)`.
- Gap `AppSpacing.sm + 2`.
- Secondary button `l10n.welcomeContactWhatsApp` with icon `messageCircle`: EN "Contact on WhatsApp", TE "WhatsApp లో సంప్రదించండి". Tapping calls `WhatsAppInquirySheet.show(context)`.

**States:** the screen is static, with no loading, empty or error states. It is fully usable offline, except that launching WhatsApp needs the app to be installed.

#### 5.3.3 WhatsApp inquiry sheet (`WhatsAppInquirySheet`)

This sheet mirrors the web contact form (`landingContent.js` → `contact.customerOptions`, `submit`, `note`).

`showAppBottomSheet` (dismissible, draggable):
- Title (static, resolved at open time): EN "Tell us about your business", TE "మీ వ్యాపారం గురించి చెప్పండి".
- Subtitle: EN "Opens WhatsApp to +91 89783 88567 with your message ready.", TE "వివరాలు నింపి WhatsApp లో పంపండి."

```
┌ Tell us about your business          (X) ┐
│ Opens WhatsApp to +91 89783 88567 …       │
├───────────────────────────────────────────┤
│ Your name *            [Enter your name ] │
│ Phone number [9876543210] Town / area [e.g. Rajahmundry] │
│ Business name          [Your business name]│
│ Number of customers                       │
│ (Up to 50) (50 to 200) (200 to 500) (More than 500) │
│ Message                [Anything you would like to ask] (2 lines) │
│ [ 💬 Send on WhatsApp                   ] │
└───────────────────────────────────────────┘
```

| Field | Label EN / TE | Hint EN / TE | Keyboard / action | Validation |
|---|---|---|---|---|
| Name (`requiredField: true`) | Your name / మీ పేరు | Enter your name / పేరు నమోదు చేయండి | text / next | Error when empty after trim: EN "Please enter your name." / TE "దయచేసి మీ పేరు నమోదు చేయండి." |
| Phone (left half of row) | Phone number / ఫోన్ నంబర్ | `9876543210` | `TextInputType.phone` / next | none |
| Town (right half; gap `AppSpacing.md`) | Town / area / పట్టణం / ప్రాంతం | e.g. Rajahmundry / ఉదా. రాజమండ్రి | text / next | none |
| Business | Business name / వ్యాపారం పేరు | Your business name / మీ వ్యాపారం పేరు | text / next | none |
| Customers tier | Number of customers / కస్టమర్ల సంఖ్య (`labelMedium`, `inkSecondary`) | n/a | n/a | optional |
| Message | Message / సందేశం | Anything you would like to ask / మీరు అడగాలనుకునేది… | `maxLines: 2` | none |

Tier chips:
- A `Wrap` with spacing and run-spacing `AppSpacing.sm`, containing EN `Up to 50`, `50 to 200`, `200 to 500`, `More than 500` or TE `50 వరకు`, `50 నుండి 200`, `200 నుండి 500`, `500 కంటే ఎక్కువ`.
- Each chip is a `GestureDetector` with pad 12/7 and `AppRadii.badge`.
  - Selected: `accentSoft` background, `accent` border and text.
  - Unselected: `surfaceInput` background, border `glassBorder` (glass) or `ruleStrong`, text `inkSecondary`.
- Tapping toggles single-select; tapping the selected chip deselects it. The stored value is the displayed (localised) string.
- There is no haptic on chips.

Submit button: EN "Send on WhatsApp", TE "WhatsApp లో పంపండి", icon `messageCircle`, primary, expand. On tap:

```dart
if (!(_formKey.currentState?.validate() ?? false)) return;
final lines = <String>[
  l10n.whatsappLeadInquiry,                        // localised greeting
  'Name: ${name}',
  if (phone.isNotEmpty) 'Phone: $phone',
  if (business.isNotEmpty) 'Business: $business',
  if (town.isNotEmpty) 'Town / Area: $town',
  if (_selectedTier != null) 'Customers: $_selectedTier',
  if (message.isNotEmpty) 'Note: $message',
];
final uri = Uri.parse('https://wa.me/918978388567?text=${Uri.encodeComponent(lines.join('\n'))}');
final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
if (launched) Navigator.pop(context);
else showSnackBar('Could not open WhatsApp. Contact +91 89783 88567.'
                  /* TE: 'WhatsApp తెరవడం సాధ్యం కాలేదు (+91 89783 88567).' */);
```

`whatsappLeadInquiry` is EN "Hello! I am interested in FinRoute Collect for our collection routes." and TE "నమస్కారం, నేను FinRoute కలెక్టర్ మైక్రోఫైనాన్స్ యాప్ గురించి తెలుసుకోవాలనుకుంటున్నాను." The field prefixes (`Name:`, `Phone:` …) are always English.

---

### 5.4 Login screen

#### 5.4.1 Purpose and entry

- Operator sign-in against the master Supabase Edge Function `tenant-login`. If that returns 404, the app falls back to the legacy RPC `verify_tenant_login`, which sets `deviceSessionManaged = false`.
- Route `/login` uses the slideFade transition (enters from the right). It is reached from:
  - the Welcome "Partner sign in" button, or
  - an automatic redirect after a session revocation (`noticeMessage != null`).
- `initState`:
  - `_acceptedConsent = AppPreferences.termsAccepted`, so the consent box is pre-ticked after a first successful login.
  - Telemetry `track(event:'signin_open', page:'login', oncePerSession:true)`.
- Local state: `_formKey`, `_emailCtrl`, `_passwordCtrl`, two `FocusNode`s, `_obscurePassword = true`, `_rememberMe = true` (defaults to on), `_acceptedConsent`, `_consentError`.
- Responsive values:
  - gutter = 18 if width < 380, else 24;
  - `isCompactScreen = width < 380 || height < 680`.

#### 5.4.2 Layout

The page is wrapped in `FinRouteGlassBackdrop` → `Scaffold` (transparent in glass mode, else `canvas`) → `BlocBuilder<AuthBloc, AuthState>` → `SafeArea(bottom:false)` → `Column`.

```
┌──────────────────────────────────────────┐
│ (←)                       [☾] [EN|తె]    │ top bar pad (16|12, 10|6, g, 4)
├──────────────── scroll ──────────────────┤ SingleChildScrollView, dismiss kb on drag
│ [FinRoute logo h30|24]                   │ FinRouteEntrance (0 ms)
│ Sign in to your ledger                   │ loginTitle
│ Use your partner email and password to   │
│ open your route ledger.                  │
│ ┌ ⓘ notice banner (amber) ─────────────┐ │ AnimatedReveal (noticeMessage)
│ ┌ ⊘ error banner (red) ────────────────┐ │ AnimatedReveal (errorMessage)
│                20|12 px                  │
│ ┌──────────── FinRouteCard ────────────┐ │ FinRouteEntrance (delay 60 ms), pad 20|14
│ │ Authorized email *                   │ │
│ │ [✉ Enter your registered email     ] │ │
│ │ Access password *   Forgot password? │ │ labelTrailing link
│ │ [🔒 Enter password             👁 ]  │ │
│ │ [✓] Keep me signed in for 7 days     │ │
│ │ ┌─ consent box ────────────────────┐ │ │ AnimatedContainer 180 ms
│ │ │[ ] I accept the Terms of Service │ │ │
│ │ │    and Privacy Policy … Terms of │ │ │ links (accent, w600)
│ │ │    Service & Privacy Policy      │ │ │
│ │ │    (consent error text)          │ │ │ AnimatedReveal
│ │ └──────────────────────────────────┘ │ │
│ └──────────────────────────────────────┘ │
├──────────────────────────────────────────┤ pinned dock: surface, top rule, navShadow
│ [ 🔓 Sign in to tracker                ] │ FinRouteButton (spinner when submitting)
│     🛡 Private database per business      │ welcomeBadge, 11.5, shield in AppColors.paid
└──────────────────────────────────────────┘
```

#### 5.4.3 Widgets, labels and behaviour

**Top bar**
- Back `IconButton` (`LucideIcons.arrowLeft`, 19 px):
  - style: background `surface`, foreground `ink`, 1 px `rule` side, min size 38×38, zero padding;
  - tooltip `l10n.actionClose` (EN "Close" / TE "మూసివేయి");
  - **disabled while `isSubmitting`**; otherwise calls `context.go('/welcome')`.
- `Spacer`, `ThemeModeButton`, 8 px gap, `LanguageToggle`.

**Header** (`FinRouteEntrance`)
- `FinRouteLogo(height: 30 | 24 compact)`, then an 18 | 10 px gap.
- Title `l10n.loginTitle` in `displaySmall`: EN "Sign in to your ledger", TE "మీ లెడ్జర్‌లోకి లాగిన్ అవ్వండి". Size EN 25 (21 compact), TE 22 (19 compact). Line height EN 1.16, TE 1.28.
- 4 px gap, then the subtitle (hard-coded, `bodyMedium`, `slate`): EN "Use your partner email and password to open your route ledger.", TE "మీ వ్యాపార ఖాతా ఇమెయిల్ మరియు పాస్‌వర్డ్ నమోదు చేయండి."

**Banners** (`_StatusBanner`, each in `FinRouteAnimatedReveal` with a 12 px top pad)
- Container pad 14/12, `AppRadii.input`, 1 px border. Contents: icon 17 px (top pad 1), a 10 px gap, then `bodySmall` w500 text.
- Notice (`isError:false`, shown when `state.noticeMessage != null`): `waitingSoft` background, `waitingBorder`, `waitingDark` text, `LucideIcons.info` in `waiting`.
- Error (`isError:true`, shown when `state.errorMessage != null`): `dangerSoft`, `dangerBorder`, `dangerDark` text, `LucideIcons.circleAlert` in `danger`.

**Email field** (`FinRouteTextField`)
- Label `loginEmailLabel` (EN "Authorized email", TE "నమోదిత ఇమెయిల్"); hint `loginEmailHint` (EN "Enter your registered email", TE "మీ ఇమెయిల్ నమోదు చేయండి").
- `requiredField: true` (asterisk), prefix icon `mail`, `TextInputType.emailAddress`, `TextInputAction.next`, `autofillHints: [AutofillHints.username]`, `enabled: !isSubmitting`.
- `onChanged`: dispatches `AuthErrorCleared` if `state.errorMessage != null`, which clears both error and notice.
- `onFieldSubmitted`: focuses the password field.
- Validator (on trimmed input):
  - empty → EN "Enter your registered email address." / TE "ఇమెయిల్ చిరునామా తప్పనిసరి."
  - fails `^[^\s@]+@[^\s@]+\.[^\s@]+$` → EN "Enter a valid email address." / TE "సరైన ఇమెయిల్ నమోదు చేయండి."

**Password field**
- Label `loginPasswordLabel` (EN "Access password", TE "పాస్‌వర్డ్"); hint `loginPasswordHint` (EN "Enter password", TE "పాస్‌వర్డ్ నమోదు చేయండి").
- `labelTrailing`: the text link `loginForgotPassword` (EN "Forgot password?", TE "పాస్‌వర్డ్ మర్చిపోయారా?") in `labelMedium`, `accent`, w600, with 2 px vertical padding and an opaque hit area. It does nothing while submitting; otherwise it opens the forgot-password sheet (5.4.5).
- Prefix icon `lock`, `obscureText: _obscurePassword`, `TextInputAction.done`, `autofillHints: [AutofillHints.password]`, `onFieldSubmitted` → `_submit()`.
- Suffix eye `IconButton` (`eye` / `eyeOff`, 18 px, `slate`) toggles obscuring. Tooltip `showPasswordLabel` "Show password" / `hidePasswordLabel` "Hide password" (TE "పాస్‌వర్డ్ చూపించు" / "పాస్‌వర్డ్ దాచు").
- Validator (trimmed):
  - empty → EN "Enter your password." / TE "పాస్‌వర్డ్ తప్పనిసరి."
  - length < 4 → EN "Password must be at least 4 characters." / TE "కనీసం 4 అక్షరాలు ఉండాలి."

**Remember me** (`FinRouteCheckboxRow`, default **checked**)
- Label `loginRememberMe` in `bodyMedium`, `inkSecondary`, w500: EN "Keep me signed in for 7 days", TE "7 రోజులు లాగిన్‌లో ఉంచండి".
- Checked gives a 7-day local session; unchecked gives 1 day.

**Consent box**
- `AnimatedContainer`, 180 ms (0 ms under reduce-motion), padding h 12, v 11 (9 compact), `AppRadii.input`.
- Background `dangerSoft` and border `dangerBorder` when `_consentError != null`; otherwise `surfaceInput` and `rule`.
- `FinRouteCheckboxRow(hasError:, crossAxisAlignment: start, checkboxTopOffset: 2)`. Ticking it clears the consent error.
- Its label is a `RichText` in `bodySmall`, `inkSecondary`, height 1.45:
  `'${l10n.loginConsentPrefix} '` + **"Terms of Service"** (TE "సేవా నిబంధనలు") + `' & '` + **"Privacy Policy"** (TE "గోప్యతా విధానం").
  - The links use `accent` w600 with `TapGestureRecognizer`s that open `https://fin-route.site/terms` and `https://fin-route.site/privacy` via `launchUrl(..., LaunchMode.externalApplication)`.
  - `loginConsentPrefix`: EN "I accept the Terms of Service and Privacy Policy and consent to record this session and process collection ledger data." TE "నేను సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరిస్తున్నాను మరియు ఈ సెషన్ నమోదుకు సమ్మతిస్తున్నాను."
- Consent error text (`FinRouteAnimatedReveal`, pad top 8, left 31 to align with the label; `bodySmall` 11.5 w600 `AppColors.dangerDark`): EN "Accept the Terms of Service and Privacy Policy to continue." TE "కొనసాగడానికి సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరించండి."

**Bottom dock**
- `surface` background, top `rule` border, `navShadow`, bottom `SafeArea`, padding (g, 14|10, g, 14|10).
- `FinRouteButton`: label `loginSubmit` "Sign in to tracker" (TE "ట్రాకర్‌లోకి లాగిన్ అవ్వండి"), switching to `loginVerifying` "Verifying credentials…" (TE "వివరాలు పరిశీలిస్తోంది…") while submitting. Icon `lockOpen`, `isLoading: isSubmitting`, `expand: true`, `onPressed: _submit`.
- 10 px gap, then a centred row: `shieldCheck` 14 px in `AppColors.paid` (`#059669`), 6 px gap, `l10n.welcomeBadge` in `bodySmall` 11.5. The ARB key `loginSecurityFooter` exists but is not used.

#### 5.4.4 Submit logic

```dart
void _submit() {
  final formValid = _formKey.currentState?.validate() ?? false;   // shows field errors
  if (!_acceptedConsent) {
    setState(() => _consentError = isTe ? '…' : 'Accept the Terms of Service and Privacy Policy to continue.');
  } else if (_consentError != null) {
    setState(() => _consentError = null);
  }
  if (!formValid || !_acceptedConsent) return;
  FocusScope.of(context).unfocus();                                // hide keyboard
  context.read<AuthBloc>().add(AuthLoginRequested(
    email: _emailCtrl.text.trim(),
    password: _passwordCtrl.text.trim(),                           // NOTE: password is trimmed
    rememberMe: _rememberMe,
    languageCode: context.read<LocaleCubit>().state.languageCode,
  ));
}
```

The repository lower-cases the email and sends `{email, password, deviceSessionId, deviceLabel}`. `deviceSessionId` is a per-install UUID kept in secure storage.

#### 5.4.5 Forgot-password sheet (inline in `LoginScreen`)

`showAppBottomSheet` (dismissible) with title EN "Password reset help" / TE "పాస్‌వర్డ్ రీసెట్ సహాయం" and no subtitle. Body:

- Text (`bodyMedium`, `inkSecondary`):
  - EN: "Each business runs on a private database. Contact your FinRoute administrator or WhatsApp support to reset your password or release a lost device."
  - TE: "ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్ ఉంటుంది. పాస్‌వర్డ్ రీసెట్ కోసం మీ FinRoute అడ్మినిస్ట్రేటర్ లేదా WhatsApp సపోర్ట్ (+91 89783 88567) ను సంప్రదించండి."
- `AppSpacing.lg` gap.
- `FinRouteButton` (primary, expand, icon `messageCircle`): EN "Contact support on WhatsApp" / TE "WhatsApp సపోర్ట్‌ను సంప్రదించండి". It pops the sheet, then opens `https://wa.me/918978388567?text=<encoded>`. The message is always English:
  - email field empty: `Hello FinRoute Support, I need help resetting my FinRoute Collect login password.`
  - otherwise: `Hello FinRoute Support, I need help resetting the password for <email>.`

There is no in-app reset flow; resets are done by an admin.

#### 5.4.6 States

| State | UI |
|---|---|
| Idle | Form enabled. The button shows "Sign in to tracker". |
| Field invalid | Inline `FinRouteTextField` errors. The consent box turns red with its error text. No event is dispatched. |
| Submitting (`isSubmitting`) | Fields, checkboxes, the forgot link and the back arrow are disabled. The button shows a spinner and "Verifying credentials…". A second tap is impossible (the button is disabled, and `droppable()` would drop it anyway). |
| Server rejection (`AppFailure`) | Red banner with the server message. Default when the server sends no text: "Invalid email or password." Others: "Tenant database configuration is missing. Contact your FinRoute administrator.", "Secure sign-in service is unavailable. Please try again shortly." (legacy RPC when tenant auth is required). |
| Offline / unknown error | Red banner. EN "Unable to connect to sign-in service. Check internet access." TE "లాగిన్ సేవకు కనెక్ట్ కాలేదు. ఇంటర్నెట్ కనెక్షన్ తనిఖీ చేయండి." (language taken from `AppPreferences.languageCode`). |
| Revoked session arrival | Amber notice banner with the revocation reason (5.6). It persists until the next login attempt (`clearNotice`), or until the user edits the email while an error banner is also visible. |
| Success | `AuthState` becomes `authenticated` or `passwordChangeRequired`. The router redirects to `/ledger` (fade). The terms preference is saved as accepted. |

Keyboard:
- the scroll view dismisses the keyboard on drag;
- Email "next" moves to Password, and Password "done" submits;
- an `AutofillGroup` wraps the form so password managers can fill it.

There is no `PopScope`, so the Android system back button follows default router behaviour. Login was reached with `go`, so there is no stack to pop.

---

### 5.5 Change password sheet (voluntary & forced) + password rules

#### 5.5.1 Entry points

| Mode | Trigger | Dismissible |
|---|---|---|
| **Forced** (`forced: true`) | `LedgerShellScreen.didChangeDependencies` → `_maybeShowForcedPasswordChange()`. If `AuthBloc.state.status == passwordChangeRequired`, a session exists and `!_forcedPromptShown`, it sets the flag and opens `ChangePasswordSheet.show(context, session:, forced: true)` in a post-frame callback. The ledger is visible behind the sheet's barrier. | No: `isDismissible:false`, `enableDrag:false`, no close X, and `PopScope(canPop:false)` blocks system back. |
| **Voluntary** | More tab → "Change password" row (`l10n.actionPassword`: EN "Change password", TE "పాస్‌వర్డ్ మార్చండి"). The callback exists **only if `session.deviceSessionManaged`**; legacy-RPC sessions get no row action. | Yes: drag, barrier tap and the X all close it. |

#### 5.5.2 Sheet header

| | Forced | Voluntary |
|---|---|---|
| Title | EN "Choose a new password" / TE "కొత్త పాస్‌వర్డ్ ఎంచుకోండి" | `l10n.actionPassword` |
| Subtitle | EN "Your current password is too weak. Choose at least 10 characters to continue." / TE "కొనసాగడానికి కనీసం 10 అక్షరాల కొత్త పాస్‌వర్డ్ సెట్ చేయండి." | EN "At least 10 characters. A short phrase is easy to remember." / TE "కనీసం 10 అక్షరాలు. చిన్న వాక్యం గుర్తుంచుకోవడానికి సులభం." |

The title and subtitle are resolved once, when the sheet opens.

#### 5.5.3 Layout

```
┌ Choose a new password                     ┐  (no X when forced)
│ Your current password is too weak…        │
├───────────────────────────────────────────┤
│ Current password                          │
│ [🔒 ••••••••                            ] │
│ New password                              │
│ [🔑 ••••••••••                          ] │
│ ▬▬▬▬▬▬▬▬░░░░  (5 px strength bar)         │  AnimatedReveal when new ≠ ''
│ OK  | or the validation error in red      │
│ Type the new password again               │
│ [🛡 ••••••••••                          ] │  errorText on mismatch
│ [ ] Show passwords                        │
│ ┌ server error box (red) ───────────────┐ │  AnimatedReveal
│ [ ✓ Save new password                   ] │  disabled until valid
└───────────────────────────────────────────┘
```

| Field | Label EN / TE | Prefix icon | Notes |
|---|---|---|---|
| Current | Current password / ప్రస్తుత పాస్‌వర్డ్ | `lock` | Must be non-empty. Action next. |
| New | New password / కొత్త పాస్‌వర్డ్ | `keyRound` | Live strength meter and validation. Action next. |
| Confirm | Type the new password again / కొత్త పాస్‌వర్డ్ మళ్ళీ నమోదు చేయండి | `shieldCheck` | `errorText` when non-empty and ≠ new: EN "The two new passwords do not match." / TE "రెండు పాస్‌వర్డ్లు సరిపోలడం లేదు.". Action done → `_submit()`. |

- All three fields use `obscureText: !_showPasswords` and `enabled: !_submitting`, and call `setState` on every change so the meter and button update live.
- Spacing between fields is `AppSpacing.md + 2`; the gap before the checkbox is `AppSpacing.md`.
- Checkbox row label "Show passwords" / "పాస్‌వర్డ్లు చూపించు" (`bodySmall`, `inkSecondary`, w500) reveals all three fields.

**Strength meter** (`FinRouteAnimatedReveal`, visible when the new password is non-empty):
- A `LinearProgressIndicator` (minHeight 5, `AppRadii.badge` clip, background `AppColors.surfaceSubtle`).
- Below it (5 px gap), `bodySmall` text: the validation error in `AppColors.danger` if there is one, otherwise the strength label in `AppColors.slate`.

| `PasswordStrength` | Bar value | Colour | Label EN / TE |
|---|---|---|---|
| weak | 0.33 | `AppColors.danger` | Too short / చాలా చిన్నది |
| ok | 0.66 | `AppColors.waiting` | OK / సరిపోతుంది |
| strong | 1.0 | `AppColors.paid` | Strong / బలంగా ఉంది |

**Submit button:** EN "Save new password" / TE "కొత్త పాస్‌వర్డ్ సేవ్ చేయండి", icon `check`, primary, expand, `isLoading: _submitting`. `onPressed` is `null` (disabled) unless:

```dart
bool get _canSubmit => !_submitting && current.isNotEmpty && next.isNotEmpty && confirm.isNotEmpty
    && PasswordValidator.validate(next, email: session.email) == null && !_mismatch;
```

#### 5.5.4 Password rules (`PasswordValidator`, 1:1 with the web `password.js`)

`validate(password, {email = '', isTelugu = false})` checks the rules in order and returns the first violation, or `null`:

| # | Rule | EN message | TE message |
|---|---|---|---|
| 1 | `password.trim() != password` | Password must not start or end with a space. | పాస్‌వర్డ్ ముందు లేదా చివర ఖాళీలు ఉండకూడదు. |
| 2 | length < 10 | Use at least 10 characters. | కనీసం 10 అక్షరాలు ఉండాలి. |
| 3 | length > 72 | Use at most 72 characters. | గరిష్టంగా 72 అక్షరాలు మాత్రమే ఉండాలి. |
| 4 | matches `^(.)\1+$` (one repeated char) | Do not repeat one character. | ఒకే అక్షరాన్ని పదేపదే వాడకండి. |
| 5 | lower-case value in the common list | That password is too common. Choose something less guessable. | ఈ పాస్‌వర్డ్ చాలా సులభంగా ఉంది. దయచేసి వేరేది ఎంచుకోండి. |
| 6 | email local part (before `@`, lower-case) has ≥ 4 chars and is contained in the lower-cased password | Do not include your email name in the password. | పాస్‌వర్డ్‌లో మీ ఇమెయిల్ పేరును చేర్చకండి. |

Common list (exact): `password, password1, password12, password123, password1234, 1234567890, 12345678910, 0123456789, 9876543210, 1111111111, qwertyuiop, qwerty12345, iloveyou12, admin12345, welcome123, finroute123, finroute@123, abcdefghij, abcd123456, india12345`.

```dart
static PasswordStrength strength(String p) {
  if (p.length < 10) return PasswordStrength.weak;
  var classes = 0;                       // a-z, A-Z, digit, non-alnum
  if (RegExp('[a-z]').hasMatch(p)) classes++;
  if (RegExp('[A-Z]').hasMatch(p)) classes++;
  if (RegExp(r'\d').hasMatch(p)) classes++;
  if (RegExp('[^A-Za-z0-9]').hasMatch(p)) classes++;
  return (p.length >= 14 || classes >= 3) ? PasswordStrength.strong : PasswordStrength.ok;
}
```

Strength is advisory only: any password with no validation error can be submitted, even if the meter says "OK".

#### 5.5.5 Submit flow and states

1. `_submitting = true` and the previous error is cleared. Fields are disabled and the button shows a spinner.
2. `sl<AuthRepository>().changePassword(session, currentPassword, newPassword)` calls the master Edge Function `tenant-session {action:'change_password', email, deviceSessionId, currentPassword, newPassword}`. The values are **not** trimmed here.
3. **Success** (`success == true`): the repository saves the session with `mustChangePassword:false`. The sheet then:
   - dispatches `AuthPasswordChanged(updated)`, so `AuthStatus.authenticated`. The root listener sees the session change and restarts `SessionMonitorCubit` with the new session;
   - pops itself;
   - shows a SnackBar: EN "Password changed. Use your new password next time you sign in." / TE "పాస్‌వర్డ్ మార్చబడింది. తదుపరి లాగిన్‌కు కొత్త పాస్‌వర్డ్ వాడండి."
4. **`AppFailure`** (server says no): a red error box shows `failure.message` (server text, default "Could not change the password. Check your current password."). The box has pad 12, `dangerSoft` background, `dangerBorder`, `AppRadii.input`, and `bodySmall` text in `dangerDark`.
5. **Other error** (offline): EN "Could not change the password. Check your internet." / TE "పాస్‌వర్డ్ మార్చడం సాధ్యం కాలేదు. మీ ఇంటర్నెట్ తనిఖీ చేయండి."

Because the forced sheet cannot be dismissed, an offline operator who must change their password stays blocked until they are online. Signing out from behind the sheet is impossible while it is open.

---

### 5.6 Session monitor UX (single-device, revoked, offline grace)

#### 5.6.1 Responsibilities

`SessionMonitorCubit` (registered as a factory and created once in `app.dart`) holds `SessionMonitorState {isMonitoring, lastCheckedAt, revocationNotice}`. It has no screen of its own. The UI effect of a revocation is an automatic sign-out, followed by the Login screen showing an amber **notice banner** with the reason. There are **no dialogs**.

| Mechanism | Interval | Runs when |
|---|---|---|
| Local expiry check (`session.isLocallyExpired(now)`) | every **30 s**, plus at the start of every `checkNow()` | always, **including offline** |
| Single-device heartbeat `tenant-session {action:'heartbeat', email, deviceSessionId}` (10 s timeout) | immediately on `start()`, then every **60 s**, plus on every app resume | only if `session.deviceSessionManaged` (the `tenant-login` path) |
| Unexpected tenant sign-out (`authRepository.onUnexpectedTenantSignOut`, i.e. the tenant Supabase auth client signed out by itself, for example a refresh-token failure) | event-driven | always |

```dart
Future<void> checkNow() async {
  final session = _activeSession;
  if (session == null || _heartbeatInFlight) return;   // no overlapping pings
  if (_checkExpiry()) return;
  if (!session.deviceSessionManaged) return;
  _heartbeatInFlight = true;
  try {
    final result = await _authRepository.pingHeartbeat(email: session.email);
    if (_activeSession == null) return;
    if (result.active == false) { _emitRevoked(result.reason == 'suspended' ? suspendedMsg : otherDeviceMsg); return; }
    emit(state.copyWith(lastCheckedAt: _clock()));     // active == true OR null (offline)
  } finally { _heartbeatInFlight = false; }
}
```

**Offline grace rule:** `pingHeartbeat` catches every exception and returns `(active: null, reason: null)`. Only an explicit `active == false` from the server logs the operator out. An operator working without signal is **never** logged out by the heartbeat. They can still be logged out by the local expiry (1 day, or 7 days with remember-me, counted from login), even offline.

`_emitRevoked(notice)` calls `stop()` (cancels timers and the subscription, `_activeSession = null`), then emits `SessionMonitorState(revocationNotice: notice)`. Messages are localised using `AppPreferences.languageCode` at the moment they are emitted.

| Cause | EN notice | TE notice |
|---|---|---|
| Heartbeat `active:false`, `reason:'suspended'` | Your account has been suspended. Please contact your administrator. | మీ ఖాతా తాత్కాలికంగా నిలిపివేయబడింది. దయచేసి మీ అడ్మినిస్ట్రేటర్‌ను సంప్రదించండి. |
| Heartbeat `active:false`, any other reason (another device signed in, or admin ended the session) | You were signed out because this account was opened on another device or ended by your administrator. | ఈ ఖాతా మరొక ఫోన్‌లో తెరవబడినందున లేదా అడ్మిన్ సెషన్ ముగించినందున మీరు లాగౌట్ అయ్యారు. |
| Local expiry while running | Your session has expired for security. Please sign in again. | భద్రత కోసం మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి. |
| Unexpected tenant JWT sign-out | Your secure session ended. Please sign in again. | మీ సురక్షిత సెషన్ ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి. |
| (LedgerShell) `LedgerCubit.sessionAuthFailed` turns true (sync got 401/403) | `ledgerState.errorMessage`, or "Your session expired. Please sign in again." | `errorMessage`, or "మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి." |

#### 5.6.2 Revocation sequence

```mermaid
sequenceDiagram
    participant SM as SessionMonitorCubit
    participant App as FinRouteApp listeners
    participant AB as AuthBloc
    participant R as GoRouter
    participant L as LoginScreen
    SM->>SM: heartbeat active false / expiry / tenant sign-out
    SM->>App: state.revocationNotice = msg
    App->>AB: AuthSessionRevoked(msg)
    AB->>AB: signOut (fire-and-forget logout call, disconnect tenant, clear secrets)
    AB-->>App: unauthenticated + noticeMessage
    App->>SM: stop()
    App->>App: AppLock unlockForSignOut, Ledger clearOnSignOut
    AB-->>R: refresh → redirect (noticeMessage != null) → /login
    R->>L: slide in from right
    L->>L: amber notice banner shows msg
```

Notes for an exact rebuild:
- The single-device lock is enforced server-side by `tenant-login`: signing in on phone B makes phone A's next heartbeat (within 60 s, or immediately on resume) return `active:false`.
- On a **cold start** with a locally expired session, `restoreSession()` silently clears it. The user lands on **Welcome** (not Login) with no notice.
- Voluntary sign-out (More → Sign out) goes through `showAppConfirmDialog`. When `SyncCubit.pendingCount > 0`, it uses title `signOutUnsentTitle` ("Unsent changes on this device") and message `signOutUnsentMessage(count)`. Otherwise the title is `navLogout` ("Sign out") and the message is "Sign out of this device? You can sign back in anytime." (TE "మీరు ఖాతా నుండి లాగౌట్ అవ్వాలనుకుంటున్నారా?"). The confirm button is `navLogout` (destructive), and confirming dispatches `AuthLogoutRequested`. There is no notice, so the redirect goes to **Welcome**.

---

### 5.7 App lock (biometric / device PIN)

#### 5.7.1 Settings toggle

The toggle lives in the More tab's settings group as `_InlineAppLockRow` (inside `ledger_shell_screen.dart`):

```
(🔏)  App lock                          [ Off | 👆 On ]
      Fingerprint & PIN active
```

- Icon badge: `fingerprintPattern` with `accent` / `accentSoft` when enabled; `lockKeyholeOpen` with `slate` / `surfaceInput` when disabled. Icon size 17.5.
- Title: EN "App lock" / TE "యాప్ లాక్" (14, w700, `ink`).
- Subtitle (11.5, `slateMuted`):
  - enabled: EN "Fingerprint & PIN active" / TE "వేలిముద్ర / ఫోన్ పిన్ ఆన్";
  - disabled: EN "Fingerprint & PIN" / TE "వేలిముద్ర / పిన్ రక్షణ".
- `FinRouteSegmentedControl<bool>(height: 34)` with options Off/ఆఫ్ (`false`) and On/ఆన్ (`true`, icon `fingerprintPattern`).
- Changing the value calls `AppLockCubit.setEnabled(enabled:, localizedReason:)`. The OS prompt reason is:
  - enable: EN "Verify fingerprint or phone PIN to enable App Lock" / TE "యాప్ లాక్ ఆన్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి";
  - disable: EN "Verify fingerprint or phone PIN to turn off App Lock" / TE "యాప్ లాక్ ఆఫ్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి".
- If the outcome is `unavailable`, a SnackBar shows EN "Set up a fingerprint or screen lock in phone settings first." / TE "ముందుగా ఫోన్ సెట్టింగ్స్‌లో వేలిముద్ర లేదా స్క్రీన్ లాక్ సెట్ చేయండి."
- Turning the lock **on or off** both require a successful authentication. A cancelled prompt leaves the setting unchanged.

#### 5.7.2 `AppLockCubit` logic

- **State:** `AppLockState {enabled, isLocked, isAuthenticating, lastOutcome}`.
- **Initial state:** `enabled = isLocked = prefs.appLockEnabled` (key `finroute_app_lock_enabled`). A cold start with the lock enabled therefore starts **locked**.
- **Adapter:** `DeviceLocalAuthAdapter` wraps `local_auth`.
  - `isSupported()` returns `isDeviceSupported() || canCheckBiometrics`, and `false` on exceptions.
  - `authenticate(localizedReason, persistAcrossBackgrounding: true)` uses the default, which allows a device PIN/pattern fallback.
  - Exception codes map as follows: userCanceled, systemCanceled, timeout → `cancelled`; noBiometricsEnrolled, noCredentialsSet, noBiometricHardware, biometricHardwareTemporarilyUnavailable → `unavailable`; other codes → `failed`; `PlatformException` → `unavailable`.
- **Background / resume grace (5 s):**
  - `noteAppBackgrounded()` (on `paused` or `hidden`) records `_backgroundedAt ??= now`. It is ignored when the lock is disabled, or while authenticating, so the OS biometric dialog itself never causes a re-lock.
  - `noteAppResumed()` clears `_backgroundedAt`. If the lock is enabled, not already locked and not authenticating, and `now − bgAt ≥ 5 s`, it emits `isLocked:true`. Quick switches to the Dialer or WhatsApp therefore do not lock.
- **`unlock(localizedReason)`:**
  - Returns early if not locked, or if already authenticating (`cancelled`).
  - Emits `isAuthenticating:true`.
  - If the device is no longer supported (the user removed their screen lock in OS settings), it **disables App Lock permanently** (pref = false) and unlocks, with outcome `unavailable`. The user is never locked out.
  - Otherwise it authenticates. `authenticated` → `isLocked:false`. Anything else → still locked, with `lastOutcome` set.
- **`unlockForSignOut()`:** called by the root listener whenever the user becomes signed out. It clears the lock so the next fresh sign-in is not double-prompted.

#### 5.7.3 `AppLockGate` UI

The overlay shows only when `authState.isSignedIn && lockState.isLocked`. Signed-out screens (Welcome, Login) are never locked.

```
┌──────────────────────────────────────┐  Material(canvas | transparent in glass)
│        FinRouteGlassBackdrop         │  PopScope(canPop:false)
│   ┌──── FinRouteGlassSurface ─────┐  │  max width 360, radius AppRadii.hero
│   │      [FinRoute logo h36]       │  │  pad (24,28,24,24)
│   │            (🔒) 52px           │  │  FinRouteIconBadge lockKeyhole, accent/accentSoft, icon 24
│   │   FinRoute Collect is locked   │  │  titleLarge w800 ink, centered
│   │ Verify with your fingerprint or│  │  bodyMedium slate, centered
│   │ phone PIN to open your ledger. │  │
│   │ ┌ Verification cancelled. Tap ┐│  │  only if lastOutcome cancelled/failed
│   │ └ below to try again.         ┘│  │  waitingSoft pill, labelSmall w600 waitingDark
│   │ [ 👆 Unlock now               ]│  │  FinRouteButton, spinner while authenticating
│   └────────────────────────────────┘  │
└──────────────────────────────────────┘
```

- The app underneath stays mounted but is wrapped in `IgnorePointer`. The overlay is a `Positioned.fill` inside a `Stack`, then `SafeArea` → `Center` → `SingleChildScrollView` (padding h 24, v 28).
- Vertical gaps: logo → 18 → badge → 16 → title → 8 → body → (12 → retry pill) → 22 → button.
- Strings:
  - Title: EN "FinRoute Collect is locked" / TE "FinRoute Collect లాక్‌లో ఉంది".
  - Body: EN "Verify with your fingerprint or phone PIN to open your ledger." / TE "మీ లెడ్జర్ చూడటానికి వేలిముద్ర లేదా ఫోన్ పిన్‌తో అన్‌లాక్ చేయండి."
  - Retry pill (pad 12/7, `AppRadii.badge`, `waitingBorder`): EN "Verification cancelled. Tap below to try again." / TE "ధృవీకరణ పూర్తి కాలేదు. మళ్ళీ ప్రయత్నించండి."
  - Button: EN "Unlock now" / TE "వేలిముద్ర / పిన్‌తో తెరవండి", icon `LucideIcons.fingerprintPattern`, `isLoading: isAuthenticating`.
  - OS prompt reason: EN "Unlock FinRoute Collect with your fingerprint or phone PIN" / TE "FinRoute Collect తెరవడానికి వేలిముద్ర లేదా ఫోన్ పిన్ ఉపయోగించండి".
- **Auto-prompt:** once per lock episode (`_autoPromptedForCurrentLock`). On the first build where the lock shows and authentication is not in progress, a post-frame callback calls `unlock()` if the app is still locked. The flag resets when the overlay hides. After a cancel, the user taps **Unlock now** to retry; there is no automatic re-prompt.
- An `unavailable` outcome from `authenticate` (for example, biometrics temporarily unavailable) keeps the lock without showing the retry pill. The button remains available.
- On a cold start the splash overlay sits above the gate. The gate's auto-prompt can therefore fire as soon as `AuthBloc` becomes signed in, possibly while the splash is still on screen.
- System back is swallowed (`PopScope(canPop:false)`).
- Unlocking simply removes the overlay. There is no exit animation.

---

### 5.8 Guided tour

#### 5.8.1 UX

**Entry points** (both pass `accountEmail: session?.email ?? ''`):
1. Ledger directory tab → `onOpenGuide` (guide/help action).
2. More tab → guide row (`onOpenGuide`).

The tour **does not auto-open** after first sign-in. `writeTourProgress` stores `welcomed: true`, but no code reads it to auto-launch.

**Persistence:** `AppPreferences` key `finroute_tour_<lower-cased email>` holds the JSON `{"welcomed": bool, "done": [chapterId, …]}` (deduplicated). It is read in `initState` (`readTourProgress`) and written whenever a chapter is completed.

**Sheet:** `showAppBottomSheet` (dismissible, draggable). It uses `titleBuilder`/`subtitleBuilder`, so the header **re-localises live** when the language changes inside the sheet.
- Title: EN "FinRoute Guide" / TE "యాప్ గైడ్".
- Subtitle: EN "8 short look-only chapters — nothing is saved or changed." / TE "8 చిన్న అధ్యాయాలు — ఏదీ మార్చకుండా ప్రతి భాగాన్ని నేర్చుకోండి."

The sheet body has two modes, controlled by `_activeChapter`.

**A. Chapter picker** (`_activeChapter == null`)

```
┌ FinRoute Guide                       (X) ┐
│ 8 short look-only chapters — …           │
├──────────────────────────────────────────┤
│ 3 of 8 chapters completed       [EN|తె]  │ labelMedium slate
│ [ ▶ Start full guide                   ] │ FinRouteButton primary
│ ┌ FinRouteGroupedCard (divider indent 64)┐│
│ │ (✓) Welcome & top bar              ›  ││ done → check icon, paid/paidSoft
│ │     3 steps  (2 min)                  ││
│ │ (⚡) Quick weekly collect          ›  ││ not done → chapter icon, accent/accentSoft
│ │     2 steps  (2 min)                  ││
│ │ … 8 rows                              ││
│ └───────────────────────────────────────┘│
└──────────────────────────────────────────┘
```

- Progress text: EN `'$completed of $total chapters completed'` / TE `'$completed / $total అధ్యాయాలు పూర్తయ్యాయి'`.
- "Start full guide" (TE "పూర్తి గైడ్ ప్రారంభించండి", icon `play`) opens chapter 1, step 1.
- `_ChapterTile` is a `ListTile` with contentPadding h 14, v 2:
  - leading `FinRouteIconBadge` (36 px, icon 17);
  - title `bodyMedium` w600;
  - subtitle `labelSmall`: EN `'N steps  (M min)'` / TE `'N అంశాలు  (M నిమి)'` (note the two spaces);
  - trailing `chevronRight` 16 px in `slateMuted`.
  - Tapping opens that chapter at step 0.

**B. Step reader** (`_activeChapter != null`)

```
┌──────────────────────────────────────────┐
│ [≡ Chapters]                 2 / 3 [EN|తె]│
│ ▬▬▬▬▬▬▬▬▬▬▬▬░░░░░░ AnimatedProgressBar    │ fill AppColors.heritageEmerald (= royalIndigo)
│ ┌ FinRouteCard (surfaceInput, flat) ────┐ │ AnimatedSwitcher 220 ms, key chapterId_step
│ │ (icon 42) Welcome & top bar           │ │ chapter title labelSmall w600 heritageEmerald
│ │           Top bar                     │ │ tab hint labelSmall slate (if any)
│ │ Live save status                      │ │ titleMedium
│ │ "Saved" means every entry has …       │ │ bodyMedium height 1.5
│ └───────────────────────────────────────┘ │
│ [   Back   ] [        Next            ]   │ secondary flex1 | primary flex2
└──────────────────────────────────────────┘
```

- "Chapters" `TextButton.icon` (icon `list` 15, label "Chapters" / "అధ్యాయాలు", h-pad 8, min height 32) returns to the picker.
- Step counter `'${step+1} / ${steps}'` in `labelSmall` w600 `slate`, then an 8 px gap and a `LanguageToggle`.
- Progress = `(stepIndex + 1) / chapter.steps.length`, so it tracks the chapter, not the whole tour.
- Card padding 18. The icon badge is 42 px with a 21 px icon.
- **Back** (TE "వెనక్కి"): the previous step, or the picker when on step 0.
- **Next** (TE "తదుపరి"):
  - not on the last step → next step;
  - on a chapter's last step → mark the chapter done (persisted) and open the **next chapter** at step 0;
  - after the final chapter → return to the picker.
  - On the very last step of chapter 8 the label becomes **"Finish guide"** / "పూర్తయింది".
- The sheet stays open after finishing; the user closes it with the X or a swipe.
- Haptics come only from `FinRouteButton` (`lightImpact`) and `LanguageToggle` (`selectionClick`).

The tour is "look-only": it reads static data and never changes the ledger.

#### 5.8.2 Full content (`GuidedTourCatalog.chapters`)

Data model: `TourChapter {id, minutes, titleEn, titleTe, icon, steps}` and `TourStepItem {titleEn, titleTe, bodyEn, bodyTe, icon, tabHintEn?, tabHintTe?}`.

**Chapter 1: `welcome`. 2 min. Icon `bookOpen`. "Welcome & top bar" / "స్వాగతం మరియు పై బార్"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | bookOpen | Welcome to FinRoute Collect / FinRoute Collect కు స్వాగతం | This guide walks you through each part of the app. It is look-only: nothing is changed or saved while you browse. | ఈ గైడ్ యాప్‌లోని ప్రతి భాగాన్ని చూపిస్తుంది. ఇది చూపిస్తుంది మాత్రమే: గైడ్ నడుస్తున్నప్పుడు ఏదీ మారదు, సేవ్ కాదు. | none |
| 2 | cloudCheck | Live save status / సేవ్ స్థితి | "Saved" means every entry has reached your private database. If it turns amber or red, your changes stay safely on this phone and sync automatically once signal returns. | "సేవ్ ✓" అంటే అన్నీ మీ డేటాబేస్‌కు చేరాయి. ఇది పసుపు లేదా ఎరుపుగా మారితే, మీ మార్పులు ఈ ఫోన్‌లో భద్రంగా ఉండి సిగ్నల్ వచ్చాక స్వయంచాలకంగా పంపబడతాయి. | Top bar / పై బార్ |
| 3 | languages | Telugu or English anytime / తెలుగు లేదా ఇంగ్లీష్ | Switch between EN and తెలుగు from the top bar at any time. Your ledger data stays untouched. | పై బార్ నుండి ఎప్పుడైనా భాష మార్చుకోండి. మీ డేటా అలాగే ఉంటుంది. | Top bar / పై బార్ |

**Chapter 2: `collect`. 2 min. Icon `zap`. "Quick weekly collect" / "త్వరిత వారపు వసూలు"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | calendar | Pick your collection week / వసూలు వారం ఎంచుకోండి | Tap the week heading at the top of Collect to switch Sundays or add the next Sunday column. The progress bar tracks how many borrowers have paid this week. | ఆదివారం మార్చడానికి లేదా కొత్త వారం జోడించడానికి పైనున్న వారం పేరుపై నొక్కండి. ఈ వారం ఎంతమంది చెల్లించారో పురోగతి బార్ చూపిస్తుంది. | Collect tab / వసూలు ట్యాబ్ |
| 2 | zap | One-tap Last wk & Clear presets / గత వారం & పూర్తి బకాయి చిప్స్ | Type an amount and tap Save & next to jump straight to the next borrower, or tap "Last wk" / "Clear" chips to fill and save in one thumb tap. | మొత్తం నమోదు చేసి "సేవ్ & తదుపరి" నొక్కితే తదుపరి కస్టమర్‌కు వెళ్తుంది. లేదా "గత వారం" / "పూర్తి బకాయి" చిప్‌తో ఒకే ట్యాప్‌లో సేవ్ చేయండి. | Collect tab / వసూలు ట్యాబ్ |

**Chapter 3: `ledger`. 3 min. Icon `receiptText`. "The ledger & full matrix" / "లెడ్జర్ మరియు పూర్తి పట్టిక"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | trendingUp | Live summary KPIs / సారాంశ కార్డులు | Original capital, total payable, collected so far, balance still due, and net cash in hand update instantly as you enter payments. | అసలు మొత్తం, మొత్తం చెల్లించాల్సింది, వసూలైంది, మిగిలిన బాకీ, మరియు చేతిలో ఉన్న నగదు మీరు చెల్లింపులు నమోదు చేసినప్పుడే మారుతాయి. | Ledger tab / లెడ్జర్ ట్యాబ్ |
| 2 | table2 | Cards & sticky Full table view / జాబితా & పూర్తి పట్టిక | Browse village-by-village borrower cards or switch to Full table to scroll sideways across all weeks while keeping customer names pinned on the left. | గ్రామాల వారీగా జాబితా చూడండి లేదా పూర్తి పట్టిక (Full table) లో కస్టమర్ పేరు ఎడమవైపు స్థిరంగా ఉంచి అన్ని వారాలను చూడండి. | Ledger tab / లెడ్జర్ ట్యాబ్ |
| 3 | user | Borrower quick sheet / కస్టమర్ వివరాల షీట్ | Tap any customer to view all weekly payments, call or send a WhatsApp reminder, move them to another village, edit details, renew, or archive. | ఏ కస్టమర్ పైనైనా నొక్కి వారి వారపు చెల్లింపులు చూడండి, కాల్ లేదా WhatsApp రిమైండర్ పంపండి, గ్రామం మార్చండి, లేదా లోన్ పునరుద్ధరించండి. | Ledger tab / లెడ్జర్ ట్యాబ్ |

**Chapter 4: `adding`. 1 min. Icon `userPlus`. "Adding customers, villages & weeks" / "కస్టమర్లు, గ్రామాలు, వారాలు జోడించడం"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | userPlus | Add customers & villages / కస్టమర్ మరియు గ్రామం జోడించండి | Register new loans with name (English or Telugu), village, original capital, total payable, mobile number, and issue date. | కొత్త లోన్ నమోదు చేయండి: పేరు (తెలుగు / ఇంగ్లీష్), గ్రామం, అసలు మొత్తం, చెల్లించాల్సిన మొత్తం, ఫోన్ మరియు తేదీ. | More → Route setup / మరిన్ని → రూట్ నిర్వహణ |
| 2 | calendarRange | Weekly columns & +7 day dates / వారపు కాలమ్‌లు & +7 రోజుల తేదీలు | Add the next Sunday column anytime. Editing Week 1 automatically shifts every following week by +7 days until a period is closed. | కొత్త ఆదివారం ఎప్పుడైనా జోడించండి. వారం 1 తేదీని మార్చితే మిగతా వారాలు +7 రోజుల చొప్పున స్వయంచాలకంగా మారతాయి. | More → Route setup / మరిన్ని → రూట్ నిర్వహణ |

**Chapter 5: `cash`. 2 min. Icon `wallet`. "Weekly cash settlement" / "వారపు నగదు లెక్క"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | calculator | Rolling opening & closing cash / మునుపటి మరియు నికర చేతిలో నగదు | Collections received are added automatically from customer entries. Enter expenses, new loans given, and salaries — net cash carries into next Sunday. | వచ్చిన వసూళ్లు కస్టమర్ చెల్లింపుల నుండి స్వయంచాలకంగా వస్తాయి. ఖర్చులు, ఇచ్చిన లోన్లు, జీతాలు నమోదు చేస్తే నికర నగదు వచ్చే ఆదివారానికి బదిలీ అవుతుంది. | Cash tab / నగదు ట్యాబ్ |
| 2 | bookOpen | Cash book overview / నగదు పుస్తకం | Switch to Cash book in the Cash tab (or inside Periods) to review every week side by side. Weeks in closed periods remain locked with a shield icon. | ప్రతి వారం నగదు లెక్కను ఒకే చోట చూడటానికి నగదు ట్యాబ్ లేదా కాలాలలో "నగదు పుస్తకం" ఎంచుకోండి. మూసిన కాలం వారాలకు తాళం గుర్తు ఉంటుంది. | Cash tab / నగదు ట్యాబ్ |

**Chapter 6: `offline`. 1 min. Icon `wifiOff`. "Working without signal" / "సిగ్నల్ లేకుండా పని చేయడం"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | refreshCw | Phone-first FIFO sync / ఫోన్‌లో ముందు సేవ్, క్రమంలో సింక్ | Every payment and edit saves immediately on your phone first. Once signal returns, queued changes sync strictly in the order you made them. | ప్రతి చెల్లింపు ముందు ఫోన్‌లో సేవ్ అవుతుంది. సిగ్నల్ వచ్చాక, మీరు చేసిన క్రమంలోనే మార్పులు మీ డేటాబేస్‌కు చేరుతాయి. | none |
| 2 | shieldCheck | Safe sign-out protection / సైన్ అవుట్ చేసే ముందు రక్షణ | If unsent changes are still waiting when you sign out, the app warns you first and preserves them on this phone until your next online sign-in. | పంపాల్సిన మార్పులు ఇంకా మిగిలి ఉంటే సైన్ అవుట్ చేసే ముందు యాప్ హెచ్చరించి వాటిని ఫోన్‌లో భద్రంగా ఉంచుతుంది. | none |

**Chapter 7: `periods`. 2 min. Icon `calendarRange`. "Renewals, archive & 4-month periods" / "పునరుద్ధరణ, ఆర్కైవ్ & 4 నెలల కాలాలు"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | archive | Renewals & Loan Archive / పునరుద్ధరణ & లోన్ ఆర్కైవ్ | Renewing a loan archives the finished cycle and starts a new one. Any archived record can be restored to the active tracker if needed. | లోన్ పునరుద్ధరించినప్పుడు పాత చక్రం ఆర్కైవ్‌లో సేవ్ అయ్యి కొత్తది మొదలవుతుంది. అవసరమైతే ఆర్కైవ్ నుండి తిరిగి యాక్టివ్ జాబితాకు తేవచ్చు. | More → Loan Archive / మరిన్ని → లోన్ ఆర్కైవ్ |
| 2 | lock | Closing 4-month periods / 4 నెలల కాలాన్ని మూసివేయడం | Every 4 months, review your figures and close the period to store permanent PDF, CSV, and JSON reports in private cloud storage and start clean. | ప్రతి 4 నెలలకు సంఖ్యలు సరిచూసి కాలాన్ని మూసివేస్తే PDF, CSV, JSON నివేదికలు శాశ్వతంగా ప్రైవేట్ స్టోరేజ్‌లో భద్రపరచబడతాయి. | More → Periods / మరిన్ని → కాలాలు |

**Chapter 8: `records`. 2 min. Icon `shieldCheck`. "History, exports & security" / "చరిత్ర, ఎగుమతులు & భద్రత"**

| # | Icon | Title EN / TE | Body EN | Body TE | Tab hint |
|---|---|---|---|---|---|
| 1 | history | Immutable change history / మార్పుల చరిత్ర | Search the latest 300 changes across payments, customers, weeks, and cash — showing who changed what and exact old → new values. | చెల్లింపులు, కస్టమర్లు, వారాలు, నగదు మార్పుల తాజా 300 రికార్డులను ఎవరు ఏం మార్చారో సహా వెతకండి. | More → Change history / మరిన్ని → మార్పుల చరిత్ర |
| 2 | download | PDF, Excel CSV & full JSON backup / PDF, Excel CSV & పూర్తి JSON బ్యాకప్ | Share printable A4 Landscape PDF reports, Telugu-safe Excel CSV sheets, or a complete 12-table JSON backup copy ("My data") at any time. | ప్రింట్ చేయదగిన PDF నివేదికలు, తెలుగు పేర్లు సరిగ్గా కనిపించే Excel CSV ఫైల్స్, లేదా పూర్తి 12-టేబుల్ JSON బ్యాకప్ ఎప్పుడైనా డౌన్‌లోడ్ చేయండి. | More → Exports & backup / మరిన్ని → ఎగుమతులు & బ్యాకప్ |
| 3 | smartphone | One phone at a time / ఒకసారి ఒక ఫోన్ మాత్రమే | Your account stays active on one phone at a time to prevent conflicting route edits. Always sign out if using a shared device. | తప్పు ఎడిట్లను నివారించడానికి మీ ఖాతా ఒకసారి ఒక ఫోన్‌లో మాత్రమే తెరిచి ఉంటుంది. పంచుకునే ఫోన్‌లో పని అయ్యాక సైన్ అవుట్ చేయండి. | none |

Totals: 8 chapters, 19 steps, 15 minutes listed.

---

### 5.9 Language toggle behaviour on these screens

#### 5.9.1 Widget

`LanguageToggle({compact = true})` is a segmented pill. It shows `EN | తె` in compact mode (the default everywhere in this section) and `English | తెలుగు` otherwise.

- **Container:** height 32, padding 2.5, `AppRadii.badge`.
  - Normal theme: `surfaceSubtle` background with a 1 px `rule` border.
  - Glass theme: a `FinRouteGlassPill(elevated:false)`.
- **Segment:** `GestureDetector` (opaque) → `AnimatedContainer` (200 ms, `easeOutCubic`; 0 ms under reduce-motion), h-pad 9.
  - Selected: background `surface` (glass: white at α 0.88 light / 0.24 dark, plus a white border at α 0.96 / 0.45) and `AppColors.pillShadow`. Text in `labelSmall`, `accent`, w700.
  - Unselected: transparent background, text `slate` w500.
- **Semantics label:** EN "Switch language between English and Telugu" / TE "భాషను ఇంగ్లీష్ మరియు తెలుగు మధ్య మార్చండి".
- **Tap:** only when switching to the other language, it calls `HapticFeedback.selectionClick()` and then `LocaleCubit.setLocale(...)`. That emits the new `Locale` and persists it to `finroute_preferred_language` (`'en'` or `'te'`; the default is `'en'`). Tapping the already-selected segment does nothing.

`MaterialApp.router` sits inside `BlocBuilder<LocaleCubit, Locale>`. Switching therefore rebuilds the whole app with the new `locale` and a new `AppTheme.light/dark(locale, …)`, which includes Telugu typography metrics. Theme changes animate over 140 ms, `easeOutCubic`.

#### 5.9.2 Per-screen behaviour

| Screen | Toggle location | Effect of switching |
|---|---|---|
| Launch | none | Follows the persisted language at launch: Telugu title size 23 and letterSpacing 0. |
| Welcome | Top bar, right of `ThemeModeButton` | All copy (ARB keys and inline `isTelugu` strings) switches instantly. Title and subtitle sizes and line heights adjust. The telemetry visit is not re-fired. |
| Login | Top bar, right of `ThemeModeButton` | Labels, hints, subtitle, consent text and links switch. **Already-displayed** validator errors and the consent error keep the language they were generated in until the next validation or submit. AuthBloc error and notice banners keep their original language (they were produced as strings). The next `AuthLoginRequested` carries the new `languageCode` for telemetry. The fallback connection error language comes from `AppPreferences.languageCode`, which `setLocale` has already updated. |
| Forgot-password / WhatsApp inquiry / Change-password sheets | No toggle inside. The language can only change before opening them. | If the locale changes while the sheet is open, the body rebuilds (`showAppBottomSheet` watches `LocaleCubit`), but the static title and subtitle stay as they were. WhatsApp tier chips switch their label set. A previously selected tier stops matching, so it shows as unselected, while the old string is still sent if it was set. |
| Guided tour sheet | In the picker header row, and in the reader header next to the step counter | The header title and subtitle (via `titleBuilder`/`subtitleBuilder`), chapter titles, step titles and bodies, tab hints and button labels all switch live. The current position (chapter and step) is kept. |
| App lock overlay | none | Uses the current locale. The OS prompt reason is localised at the moment of the call. |
| Session revocation notices | n/a | Localised at emission time from `AppPreferences.languageCode`. They do not change if the language is switched afterwards. |

Telugu typographic adjustments in this section are always inline `isTelugu ? … : …` choices:
- smaller display sizes (−2 to −3 pt) and taller line heights (Telugu 1.28 to 1.32 vs English 1.16 to 1.18);
- letterSpacing set to 0 wherever English uses tracking.

---

## 6. Features: Ledger Shell, State Management & Collect Tab

This section covers the heart of the app: the single `LedgerCubit` that owns all route data, the `LedgerShellScreen` scaffold that hosts every tab, the sync status bar, the Collect tab (fast weekly entry), the WhatsApp unpaid-reminder queue, the route-management sheets (villages / weeks / week dates), and the two pure utilities used for dates and share-text.

Source files:

| File | Lines | Role |
|---|---|---|
| `lib/features/ledger/presentation/bloc/ledger_state.dart` | 212 | Immutable state + memoised derived values |
| `lib/features/ledger/presentation/bloc/ledger_cubit.dart` | 1563 | All reads/optimistic writes/outbox enqueue |
| `lib/features/ledger/presentation/screens/ledger_shell_screen.dart` | 2566 | Main scaffold, header, nav, menus, settings |
| `lib/features/ledger/presentation/widgets/quick_collect_tab.dart` | 2116 | Collect tab |
| `lib/features/ledger/presentation/widgets/sync_status_bar.dart` | 400 | Sync/offline status strip |
| `lib/features/ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart` | 301 | WhatsApp reminder queue |
| `lib/features/ledger/presentation/widgets/route_management_sheets.dart` | 1019 | Village/week/date sheets |
| `lib/core/utils/week_date_utils.dart` | 106 | Date math & `DD/MM/YYYY` formats |
| `lib/core/utils/route_summary_formatter.dart` | 140 | Share-text builders |

### 6.1 LedgerCubit & LedgerState

#### 6.1.1 Design summary

- `LedgerCubit extends Cubit<LedgerState>` is the **single source of truth** for one tenant's route ledger. It is registered in `get_it` and provided above the shell (see the DI section). Constructor dependencies:
  - `LedgerRepository repository` – Drift cache + Supabase pull + outbox enqueue.
  - `OutboxSyncEngine syncEngine` – attach/detach tenant; drains the outbox.
  - `AppPreferences preferences` – language code, period-snooze timestamp, lender-profile cache.
- It holds a private `Random _random` used for unique row ids / adjustment ids.
- **No stream subscriptions** live in the cubit. Data enters only via `initializeForTenant` → `refreshFromCloud` (pull) and via its own optimistic mutations. (Sync progress is observed separately by `SyncStatusBar`, which listens to the `OutboxSyncEngine` directly — §6.3.)
- **Every mutation is optimistic**: (1) compute the next `LedgerSnapshot` in memory, (2) `emit` it immediately so the UI updates, (3) persist atomically to Drift together with one or more outbox items via `LedgerRepository.commitSnapshotMutation(...)` (or `savePaymentOptimistic` for payments), (4) emit a toast.
- **Toasts are bilingual inside the cubit**: `_tr(en, te)` returns Telugu when `preferences.languageCode == 'te'`. Toasts are delivered by bumping `toastNonce` (so identical consecutive messages still fire): 

```dart
void _toast(String message) {
  emit(state.copyWith(toastMessage: message, toastNonce: state.toastNonce + 1));
}
```

- Ids:
  - `_uniqueRowId(id)` → `'row-$id-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(9999)}'` (local row identity; `rowId` is distinct from the business `id` such as `C-012`).
  - Village divider id → `'VILLAGE-<epochMs>'`.
  - Week id → `'week_<epochMs>'`.
  - Archive ids → `'ARC-<epochMs>-<customerId>'` (renew/batch), `'ARC-DEL-<epochMs>-<customerId>'` (delete).
  - Adjustment id → `'ADJ-<epochMs>-<rand 0..998>'`.

#### 6.1.2 Outbox plumbing (repository contract used by the cubit)

```dart
// Payment (special fast path)
Future<void> savePaymentOptimistic({tenantEmail, customerId, customerName, weekId, weekLabel, amount});
//  -> outbox item: actionType 'payment', coalesceKey 'payment:$customerId:$weekId',
//     label 'Payment ₹${amount.round()} ($weekLabel) for "$customerName"',
//     payload {customerId, weekId, amount}
//  -> _localDao.upsertPaymentAndEnqueue(...) (single Drift transaction) then syncEngine.notifyEnqueued()

// Everything else
Future<void> commitSnapshotMutation({
  required String tenantEmail,
  required LedgerSnapshot updatedSnapshot,
  required List<({String actionType, Map<String,dynamic> payload, String? coalesceKey, String label})> outboxMutations,
});
//  - empty list  -> just saveSnapshot
//  - otherwise   -> saveSnapshot(enqueueOutbox: first item) in one transaction,
//                   enqueueOutbox(rest...) sequentially, then notifyEnqueued()
```

`coalesceKey` lets the outbox replace an older pending item with the same key (e.g. repeated edits of the same payment cell collapse into one upload). `null` = never coalesce (inserts/deletes).

#### 6.1.3 State fields (`LedgerState`)

`LedgerState` is `Equatable`; **not `const`** because it has `late final` memoised getters. `enum LedgerViewMode { cards, matrix }`.

| Field | Type | Default | Meaning |
|---|---|---|---|
| `tenantEmail` | `String` | `''` | Lower-cased, trimmed tenant key |
| `snapshot` | `LedgerSnapshot` | `const LedgerSnapshot()` | All data: `customers` (incl. village divider rows), `weeks`, `weeklyReconciliation` map, `archive`, `adjustments`, `periods`, `periodMonths`, `periodsSupported`, `lenderProfile` |
| `isInitialLoading` | `bool` | `true` | True until first data (cache or cloud) is available |
| `isRefreshing` | `bool` | `false` | Cloud pull in flight |
| `hasLoadedOnce` | `bool` | `false` | At least one successful load |
| `selectedCollectWeekId` | `String?` | `null` | Week chosen on Collect tab (`null` → latest open week) |
| `selectedCashWeekId` | `String?` | `null` | Week chosen on Cash tab |
| `searchQuery` | `String` | `''` | Ledger directory search |
| `villageFilter` | `String` | `'all'` | Village divider rowId or `'all'` |
| `statusFilter` | `CustomerStatusFilter` | `.all` | Ledger directory status chip |
| `ledgerViewMode` | `LedgerViewMode` | `.cards` | Ledger tab cards vs matrix |
| `reorderMode` | `bool` | `false` | Ledger tab drag/arrow reorder mode |
| `periodSnoozedUntilMs` | `int` | `0` | Period-close reminder snoozed until (epoch ms) |
| `errorMessage` | `String?` | `null` | Last load error |
| `toastMessage` | `String?` | `null` | Last toast text |
| `toastNonce` | `int` | `0` | Incremented per toast |
| `sessionAuthFailed` | `bool` | `false` | Cloud returned `UnauthorizedFailure` (session expired) |

`copyWith` supports every field plus `clearError: true` (forces `errorMessage = null`). Note: nullable fields (`selectedCollectWeekId`, etc.) cannot be reset to null via `copyWith` (uses `??`).

#### 6.1.4 Derived values (memoised `late final`)

| Getter | Definition |
|---|---|
| `hasClosedPeriods` | `snapshot.periods.isNotEmpty` |
| `openWeeks` | `LedgerCalculator.openPeriodWeeks(snapshot.weeks, snapshot.periods)` – weeks not inside a closed period |
| `fullReconciliation` | `LedgerCalculator.computeReconciliation(weeks, customers, reconMap: weeklyReconciliation, archive, adjustments)` |
| `openReconciliation` | If no closed periods → `fullReconciliation`; else `computedWeeks` filtered to open week ids and grand totals (`collections`, `expenses`, `amountGiven`, `salaries`) re-summed; `rollingCash` kept from full |
| `kpis` | `LedgerCalculator.computeKpis(customers, fullReconciliation)` |
| `villages` | `LedgerCalculator.extractVillages(customers)` → `List<VillageOption>` |
| `filteredCustomers` | `LedgerCalculator.filterCustomers(customers, openWeeks, hasClosedPeriods, searchQuery, statusFilter, villageFilter)` |
| `openPeriodExportCustomers` | Same, without search/status/village filters (used by PDF/CSV export so exports ignore an active search) |
| `activeCollectWeek` | From `openWeeks`: the week whose id == `selectedCollectWeekId`, else `openWeeks.last`; `null` if none |
| `previousCollectWeek` | In **all** `snapshot.weeks`, the week immediately before `activeCollectWeek` (powers `Last wk` preset); `null` if first |
| `activeCashWeek` | Same rule as collect week, with `selectedCashWeekId` |
| `periodDue` | `LedgerCalculator.computePeriodDue(weeks, periods, periodMonths)` → `PeriodDueInfo` |
| `shouldShowPeriodReminder` (getter, not memoised) | `periodDue.due && snapshot.periodsSupported && now > periodSnoozedUntilMs` |

#### 6.1.5 Lifecycle methods

**`initializeForTenant(String tenantEmail)`**
1. `key = tenantEmail.trim().toLowerCase()`; return if empty.
2. `await _syncEngine.attachTenant(key)` (starts outbox draining for this tenant).
3. `snoozeMs = _preferences.getPeriodSnoozeUntilMs(key)`; `cached = await _repository.loadLocalSnapshot(key)`.
4. Emit a **fresh** `LedgerState(tenantEmail: key, snapshot: cached, isInitialLoading: cached.isEmpty, isRefreshing: true, hasLoadedOnce: !cached.isEmpty, periodSnoozedUntilMs: snoozeMs)` — this also resets all filters/selections.
5. `await refreshFromCloud(silent: !cached.isEmpty)`.
Every `await` is followed by `if (isClosed) return;`.

**`refreshFromCloud({bool silent = false})`**
- Returns if no tenant or closed. If `!silent` → emit `isRefreshing: true, clearError: true`.
- `result = await _repository.syncFromCloud(email)` (drains pending outbox first, then pulls). On success emit `snapshot: result.snapshot, isInitialLoading: false, isRefreshing: false, hasLoadedOnce: true, clearError: true`.
- If `!result.fromCloud && result.pendingUnsent > 0` → toast EN `Showing device data. {n} change(s) will sync when online.` / TE `ఫోన్‌లో సేవ్ చేసిన డేటా చూపిస్తోంది. {n} మార్పులు ఆన్‌లైన్ అయినప్పుడు సింక్ అవుతాయి.`
- `on UnauthorizedFailure` → `isInitialLoading:false, isRefreshing:false, sessionAuthFailed:true, errorMessage: failure.message` (the shell reacts by signing out — §6.2).
- `on Object` → `isInitialLoading:false, isRefreshing:false, errorMessage: error.toString()`.

**`clearOnSignOut()`** – `await _syncEngine.detachTenant()`, then emit `LedgerState(isInitialLoading: false)`.

#### 6.1.6 View & filter controls (synchronous, no persistence)

| Method | Effect |
|---|---|
| `setSearchQuery(String)` | `searchQuery` |
| `setVillageFilter(String villageRowId)` | `villageFilter` (`'all'` = none) |
| `setStatusFilter(CustomerStatusFilter)` | `statusFilter` |
| `setLedgerViewMode(LedgerViewMode)` | `ledgerViewMode` |
| `toggleReorderMode()` | flips `reorderMode` |
| `selectCollectWeek(String weekId)` | `selectedCollectWeekId` |
| `selectCashWeek(String weekId)` | `selectedCashWeekId` |
| `snoozePeriodReminder()` | `until = WeekDateUtils.nextSundayMidnight(now)`; persists `preferences.setPeriodSnoozeUntilMs(tenant, until)`; emits `periodSnoozedUntilMs` |

#### 6.1.7 Mutations (optimistic + outbox)

Each row: what it changes locally → outbox items `(actionType, coalesceKey, label)` → toast (EN). All toasts have Telugu twins in code.

**`updatePayment({customerRowId, weekId, amount})`**
- Finds customer by `rowId == id || id == id`; no-op if missing. Week found by id or a placeholder `LedgerWeek(id: weekId, colIndex: 0, label: weekId, date: '')`.
- Sets `customer.payments[weekId] = amount` (0 is stored as 0, i.e. "cleared"); emits.
- `savePaymentOptimistic(customerId: customer.id, customerName: name or id, weekId, weekLabel: week.label, amount)` → outbox `payment` / `payment:<cid>:<weekId>`.
- **No toast** (the Collect tab shows its own feedback).

**`updateCustomerDetails({original, name, phone, disbursed, originalAmount, disbursedDate, targetVillageRowId?})`**
- Builds `updatedCustomer` with trimmed strings. For each changed field queues `customerField` with payload `{customerId, field, value, isVillageDivider}`, coalesce `field:<id>:<field>`, label `"<Label> for \"<name>\""` where labels are `Customer Name`, `Phone Number`, `Payable Amount`, `Original Amount`, `Issue Date` (fields `name`, `phone`, `disbursed`, `originalAmount`, `disbursedDate`).
- Emits; commits only if any mutation.
- If `targetVillageRowId` non-empty → delegates to `moveCustomerToVillage` (which toasts); else toast `Saved details for {name}.`

**`addCustomer({name, payableAmount, originalCapital, phone, disbursedDate, startWeekId?, villageDividerRowId?})`**
- `id = LedgerCalculator.nextCustomerId(existing)`; `startWeekId ?? weeks.first.id ?? 'week_1'`.
- Resolves village divider row (if given). New `LedgerCustomer(id, rowId: _uniqueRowId(id), name, phone, disbursed: payableAmount, originalAmount: originalCapital > 0 ? originalCapital : payableAmount, disbursedDate, startWeekId, villageName, villageId: divider.villageId ?? divider.id, rowOrder: existing.length + 1)`.
- Insert position: after the divider at the end of its section (before the next divider); else append.
- Outbox: `addCustomer` (payload `{'customer': {id,name,phone,disbursed,originalAmount,disbursedDate,startWeekId,isVillageDivider:false,villageName,villageId,rowOrder: nextList.length}}`, no coalesce, label `Add "<name>"`) + (if village) `rowOrder` `{orderedIds: [...ids]}` / `row-order` / `Route order`.
- Toast `Added {name}.`

**`addVillage({villageName, insertAtBeginning})`**
- Trim; return if empty. Divider = `LedgerCustomer(id: 'VILLAGE-<ms>', name, villageName, villageId: id, isVillageDivider: true, rowOrder: begin ? 1 : len+1)`; prepended or appended.
- Outbox `addCustomer` (divider payload with `phone:''`, `disbursed:0`, `originalAmount:0`, `disbursedDate:''`, `startWeekId` first week or `week_1`, `isVillageDivider:true`), label `Add village "<name>"`; plus `rowOrder` if inserted at beginning.
- Toast `Added village "{name}".`

**`renameVillage({dividerRowId, newName})`**
- Trim; no-op if empty, divider missing, or name unchanged. Updates divider `name` + `villageName` and every following non-divider row's `villageName` until the next divider.
- Outbox **one** `customerField` `{customerId: divider.id, field: 'villageName', value, isVillageDivider: true}` / `field:<id>:villageName` / `Rename village to "<name>"` (server cascades).
- Toast `Renamed village to "{name}".`

**`moveCustomerToVillage({customerRowId, targetVillageRowId})`**
- Ignores dividers. `targetVillageRowId == '__top__'` means "General" (no village): customer moved to index 0 with `villageName: ''` and `clearVillageId: true`. Otherwise inserted at end of target section.
- Outbox `customerField` (`villageName`, coalesce `field:<id>:villageName`, label `Village for "<name>"`) + `rowOrder`.
- Toast `Moved {name} to General.` or `Moved {name} to {village}.`

**`moveRow({rowId, delta, visibleRowIds?})`** (used by reorder mode)
- Divider rows move **whole village blocks** (divider + its members): up swaps with the previous block, down swaps with the next block; bounded at ends.
- Customer rows: if `visibleRowIds` given (filtered list), target = row at `visibleIndex + delta` in that list mapped back to the full list; else `idx + delta`. Remove + insert (clamped). Then recompute owning village by scanning upward to the nearest divider; if changed, update `villageName/villageId` and queue a `customerField villageName` mutation.
- Always queue `rowOrder`. No toast.

**`renewCustomer({customer, newAmount, newDate, renewedAtWeek})`**
- Archives the current cycle: `ArchivedLoan(id: 'ARC-<ms>-<id>', originalId, name, phone, villageName (resolved via LedgerCalculator.resolveVillageName if blank), villageId, disbursed, originalAmount (fallback disbursed), totalRepaid: totalPaid(c), finalBalance: balanceDue(c), status: statusOf(c), reason: 'Loan Renewed', dateArchived: today DD/MM/YYYY, payments copy)`.
- Customer reset: `disbursed = originalAmount = newAmount`, `disbursedDate = newDate or today`, `renewedAtWeek`, `pastCyclePayments = {...old pastCyclePayments, ...payments}`, `payments = {}`, `carriedPaid = 0`, then `adjustmentPaid` recomputed with `LedgerCalculator.customerAdjustmentTotal(adjustments, reset, weeks)`.
- Archive record prepended. Outbox `renewCustomer` payload `{customerId, newAmount, newDate, renewedAtWeek, pastCyclePayments, archiveRecord: {...all archive fields}}`, label `Renew loan for "<name>"`.
- Toast `Renewed {name} with ₹{amount}.` (`CurrencyFormatter.formatInr`).

**`deleteCustomerToArchive({customer, reason})`**
- Divider: removed outright; outbox `deleteCustomer {customerId}` label `Delete village "<name>"`; toast `Deleted village "{name}".` (members stay, they just fall under the previous section).
- Customer: archive record `ARC-DEL-…` with `status: 'Deleted'`, `reason` (default `'Customer deleted by user'`); removed from list; outbox `deleteCustomer {customerId, archiveRecord:{...}}` label `Delete "<name>"`; toast `Deleted {name} and saved to archive.`

**`batchArchive({required bool paidOffOnly})`**
- For each non-divider, non-archived customer: if `!paidOffOnly || balanceDue <= 0` create `ArchivedLoan` (`status: paidOff ? 'Paid Off' : 'Active'`, `reason: paidOff ? 'Loan Completed / Paid Off' : 'Batch Archived'`).
- None → toast `No eligible customers to archive.` and return.
- Matching customers get `isArchived: true` (kept in list). Outbox one `archiveLoans {loans: [{id, originalId, name, phone, villageName, villageId, disbursed, originalAmount, totalPaid, balance, status, reason, dateArchived, payments}]}` label `Archive N loan(s)`. Toast `Archived {n} loan(s).`

**`restoreArchivedLoan(ArchivedLoan loan)`**
- Removes archive entry; `restoredId = originalId or id`; drops any `isArchived` placeholder with that id; finds owning divider by `villageId` or case-insensitive `villageName`; new customer (new rowId, `startWeekId` = first week, `payments` copied) inserted at end of that section or appended.
- Outbox, in order: `addCustomer` (label `Restore "<name>"`), one `payment` per positive payment whose week still exists (coalesce `payment:<id>:<week>`, label `Payment for restored "<name>"`), `rowOrder` (if inserted in a section), `deleteArchived {archiveId}` (label `Remove archive copy of "<name>"`).
- Toast `Restored {name} to active tracker.`

**`deleteArchivedLoan(loan)`** – removes from archive; outbox `deleteArchived {archiveId}` label `Delete archive record "<name>"`; toast `Removed archive record for {name}.`

**`addWeek({label, date})`**
- `LedgerWeek(id: 'week_<ms>', colIndex: weeks.length + 1, label: trim, date: trim)` appended. Also sets **both** `selectedCollectWeekId` and `selectedCashWeekId` to the new week.
- Outbox `addWeek {week: {id,label,date,colIndex}}` label `Add column "<label>"`. Toast `Added {label}.`

**`deleteLatestWeek()`**
- Guard 1: `weeks.length <= 1` → toast `Cannot delete the last remaining week.`
- Guard 2: `LedgerCalculator.isWeekInClosedPeriod(latest, weeks.length-1, periods)` → toast `"{label}" belongs to a closed period.`
- Removes last week (payments for it remain in customers' maps locally; the server deletes the column), selects new last week for collect & cash. Outbox `deleteWeek {weekId}` label `Delete column "<label>"`. Toast `Removed {label}.`

**`recalculateWeekOneDate(DateTime newWeekOneDate)`**
- Guard: `hasClosedPeriods` → toast `Week dates are fixed once a period has been closed.`
- `WeekDateUtils.recalculateWeeklyDates(newDate, weeks.length)` → week *i* gets date `newDate + 7i` (DD/MM/YYYY).
- Outbox `weekDates {weeks:[{id,colIndex,label,date}]}` / `week-dates` / `Week dates`. Toast `Updated Week 1 to {first date}.`

**`updateReconciliation({weekId, prevCash?, expenses, amountGiven, salaries, notes?})`**
- `notes ?? existing.notes ?? ''`; keeps existing `collectionsSnapshot`. Writes `weeklyReconciliation[weekId]`.
- Outbox `recon {weekId, values:{prevCash, expenses, amountGiven, salaries, notes}}` / `recon:<weekId>` / `Cash settlement for <weekLabel>`. Toast `Saved cash settlement for {weekLabel}.`

**`saveLenderProfile(LenderProfile profile)`**
- Emits, writes `preferences.writeLenderProfileCache(tenant, profile.toJson())`, outbox `lenderProfile` payload `profile.toJson()` / `lender-profile` / `Lender profile`. Toast `Lender details saved.`

**`addAdjustment({weekId, kind, amount, reason, createdBy, customerId?, refPeriodNo?, refWeekId?})`**
- `LedgerAdjustment(id 'ADJ-…', customerId only when kind == 'payment', reason trimmed, createdAt UTC ISO)`. Re-attaches per-customer adjustment totals via `LedgerCalculator.attachAdjustmentTotals(customers, adjustments, weeks)`.
- Outbox `addAdjustment {adjustment:{id, weekId, customerId, kind, amount, reason, refPeriodNo, refWeekId, createdBy}}` label `Correction (₹amount)`. Toast `Correction recorded.`

**`deleteAdjustment(adj)`** – removes, re-attaches totals, outbox `deleteAdjustment {id}` label `Remove correction`, toast `Correction removed.`

#### 6.1.8 Outbox action catalogue (emitted by this cubit)

| actionType | coalesceKey | Emitted by |
|---|---|---|
| `payment` | `payment:<customerId>:<weekId>` | updatePayment, restoreArchivedLoan |
| `customerField` | `field:<customerId>:<field>` | updateCustomerDetails, renameVillage, moveCustomerToVillage, moveRow |
| `addCustomer` | – | addCustomer, addVillage, restoreArchivedLoan |
| `rowOrder` | `row-order` | addCustomer, addVillage, moveCustomerToVillage, moveRow, restoreArchivedLoan |
| `renewCustomer` | – | renewCustomer |
| `deleteCustomer` | – | deleteCustomerToArchive |
| `archiveLoans` | – | batchArchive |
| `deleteArchived` | – | restoreArchivedLoan, deleteArchivedLoan |
| `addWeek` / `deleteWeek` | – | addWeek / deleteLatestWeek |
| `weekDates` | `week-dates` | recalculateWeekOneDate |
| `recon` | `recon:<weekId>` | updateReconciliation |
| `lenderProfile` | `lender-profile` | saveLenderProfile |
| `addAdjustment` / `deleteAdjustment` | – | addAdjustment / deleteAdjustment |

### 6.2 Ledger Shell Screen (`LedgerShellScreen`)

#### 6.2.1 Purpose & entry

- Route: the authenticated home route (see router section; `AppRoutes` home). Shown once `AuthBloc` is authenticated (or `passwordChangeRequired`). `LedgerCubit.initializeForTenant(email)` is triggered by the auth layer before/when this screen mounts.
- A **mobile-native 4-tab operator shell**: `Collect`, `Ledger`, `Cash`, `More`, with a logo-only AppBar, live sync pill, status banners stacked under the AppBar, and a floating glass bottom dock. There is **no FAB** on the shell itself (tabs own their own actions).
- `StatefulWidget` `_LedgerShellScreenState` local state:

| Field | Purpose |
|---|---|
| `int _selectedIndex = 0` | Current tab |
| `Set<int> _mountedTabs = {0}` | Lazy mounting: a tab is built only after first visit, then kept alive |
| `List<ScrollController> _tabScrollControllers` (4) | One per tab, for scroll-to-top on re-tap; disposed in `dispose()` |
| `DateTime? _lastBackPressAt` | Double-back-to-exit |
| `bool _forcedPromptShown` | Ensures forced password sheet shows once |
| `String? _busyExportKey` | `'pdf' \| 'csv' \| 'backup'` while an export runs (disables re-entry, shows spinner) |
| `String? _dismissedPlanDateOverride` | Immediate hide of plan banner after dismiss (before prefs read) |

#### 6.2.2 Wireframe

```
┌───────────────────────────────────────────────┐
│ [FinRoute logo h28]     (●Saved) [☀] [EN|తె] │  AppBar (titleSpacing 14)
├───────────────────────────────────────────────┤  bottom: 2px LinearProgressIndicator (accent) while
│                                               │          isRefreshing, else 1px rule line
│ SyncStatusBar (only when offline/pending/...) │  §6.3
│ Plan-expiry banner (≤7 days left / expired)   │
│ Period reminder banner (period due)           │
├───────────────────────────────────────────────┤
│                                               │
│   IndexedStack( Collect | Ledger | Cash | More)│  each child in RepaintBoundary
│                                               │
│                                               │
│   ╭──────────────────────────────────────╮    │
│   │  ⚡Collect  📖Ledger  👛Cash  ▦More   │    │  FloatingGlassDock (extendBody: true)
│   ╰──────────────────────────────────────╯    │
└───────────────────────────────────────────────┘
```

#### 6.2.3 Widget tree

```dart
MultiBlocListener(
  listeners: [toastListener, sessionRevokedListener],
  child: BlocBuilder<AuthBloc, AuthState>(builder: (ctx, authState) =>
    BlocBuilder<LedgerCubit, LedgerState>(
      buildWhen: (p, c) =>
        p.snapshot.lenderProfile.businessName != c.snapshot.lenderProfile.businessName ||
        p.isRefreshing != c.isRefreshing ||
        p.shouldShowPeriodReminder != c.shouldShowPeriodReminder ||
        p.periodDue != c.periodDue,
      builder: ... PopScope(canPop: false, child: FinRouteGlassBackdrop(child: Scaffold(...))),
    )),
);
```

- `businessName` = `lenderProfile.businessName.trim()` if non-empty, else `session.displayBusinessName`, else `l10n.appTitle` ("FinRoute Collect"). It is passed to the Collect tab, More tab, and exports.
- `Scaffold`: `backgroundColor: p.isGlass ? Colors.transparent : p.canvas`, `extendBody: true` (content scrolls under the floating dock; tab lists use ~118 px bottom padding).
- `FinRouteGlassBackdrop` paints the glass gradient backdrop when the "Glass" surface style is on (no-op in Normal).
- AppBar: `automaticallyImplyLeading: false`, `titleSpacing: 14`, transparent + `FinRouteGlassAppBarBackground()` flexibleSpace in Glass mode, `title: FinRouteLogo(height: 28)` (logo-only branding — deliberate). `actions`: `_HeaderSyncPill` (in a `BlocBuilder<SyncCubit, SyncStatusSnapshot>`), 6 px, `ThemeModeButton()`, 6 px, `LanguageToggle()`, 12 px. `bottom: PreferredSize(2)` → `LinearProgressIndicator(minHeight: 2, color: p.accent, backgroundColor: glass ? transparent : p.rule)` while `isRefreshing`, else a 1 px `p.rule` line (transparent in glass).
- Body: `Column([...statusBanners, Expanded(key: ValueKey('shell_tab_expanded'), child: tabStage)])`.
- `tabStage` = `_AnimatedTabStage` → a plain `IndexedStack(index, children)` (no cross-fade; zero `saveLayer`, state preserved). Children (each wrapped in `RepaintBoundary`), unmounted tabs are `SizedBox.shrink()`:
  0. `QuickCollectTab(businessName, scrollController: ctrl[0], onOpenCustomerSheet: _openCustomerQuickSheet, onOpenAddCustomer: _openAddCustomer, onOpenAddWeek: AddWeekSheet.show, onOpenRenewCustomer: RenewLoanSheet.show)` — always mounted.
  1. `LedgerDirectoryTab(...)` (documented in the Ledger tab section) with callbacks: open customer sheet, add customer, edit (`AddEditCustomerSheet.showEdit`), renew (`RenewLoanSheet.show`), delete (`DeleteCustomerSheet.show`), `EditWeekOneDateSheet.show`, `AddVillageSheet.show`, `AddWeekSheet.show`, `BatchArchiveRenewSheet.show`, push `AppRoutes.archive` / `AppRoutes.history` / `AppRoutes.periods`, `LenderProfileSheet.show(accountEmail, subscriptionExpiresAtMs)`, `GuidedTourSheet.show(accountEmail)`, `busyExportKey`, `onExportPdf/Csv/Backup`, and `onJumpToCashWeek(weekId)` → `cubit.selectCashWeek(weekId)` + `_selectTab(2)`.
  2. `WeeklyCashTab(scrollController: ctrl[2])` (Cash section).
  3. `_MoreTab(...)` (§6.2.8).
- `bottomNavigationBar: FloatingGlassDock(selectedIndex, onSelected: _selectTab, items: [FloatingDockItem(icon: LucideIcons.zap, label: l10n.navCollect "Collect"), (LucideIcons.bookOpen, navLedger "Ledger"), (LucideIcons.wallet, navCash "Cash"), (LucideIcons.layoutGrid, navMore "More")])`. The dock's sliding "droplet" indicator animation lives in the shared widget (see shared components section).

#### 6.2.4 Tab navigation behavior

```dart
void _selectTab(int index) {
  if (_selectedIndex == index && _mountedTabs.contains(index)) {
    _scrollTabToTop(index);   // re-tap = scroll to top
    return;
  }
  setState(() { _mountedTabs.add(index); _selectedIndex = index; });
}

void _scrollTabToTop(int index) {
  final ctrl = _tabScrollControllers[index];
  if (!ctrl.hasClients || ctrl.offset <= 4) return;
  HapticFeedback.selectionClick();
  if (MediaQuery.disableAnimationsOf(context)) ctrl.jumpTo(0);
  else ctrl.animateTo(0, duration: 340.ms, curve: Curves.easeOutCubic);
}
```

**Back button** (`PopScope(canPop: false)` → `_handleBackNavigation`):
1. If not on Collect: `HapticFeedback.selectionClick()` and switch to tab 0.
2. On Collect: if previous back press < 2 s ago → `SystemNavigator.pop()`; else record time and show SnackBar (2 s, after `hideCurrentSnackBar`) EN `Press back again to exit` / TE `నిష్క్రమించడానికి మరోసారి బ్యాక్ నొక్కండి`.

#### 6.2.5 Listeners & side effects

- **Toast listener**: `listenWhen: curr.toastNonce != prev.toastNonce && curr.toastMessage != null` → hide current, show floating `SnackBar(Text(msg), duration: 2 s)`. All cubit toasts surface here.
- **Session revoked**: `listenWhen: curr.sessionAuthFailed && !prev.sessionAuthFailed` → `AuthBloc.add(AuthSessionRevoked(state.errorMessage ?? 'Your session expired. Please sign in again.' / TE 'మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి.'))`.
- **Forced password change**: in `didChangeDependencies`, if `AuthBloc.state.status == AuthStatus.passwordChangeRequired && session != null && !_forcedPromptShown` → set flag, post-frame `ChangePasswordSheet.show(context, session, forced: true)`.

#### 6.2.6 Status banners (stacked under AppBar, in order)

1. **`SyncStatusBar(onOpenDetails: UnsentChangesSheet.show)`** – §6.3.
2. **Plan-expiry banner** (`_buildPlanExpiryBanner`):
   - Hidden if `session.subscriptionExpiresAtMs` null/≤0, or `daysLeft > 7` (date-only difference between expiry day and today), or dismissed today (`_dismissedPlanDateOverride ?? AppPreferences.getPlanBannerDismissedDate(email)` == today ISO `YYYY-MM-DD`).
   - Colors: expired (`daysLeft < 0`) → `dangerSoft` bg / `dangerBorder` bottom border / `dangerDark` text / `danger` icon; otherwise `waitingSoft/waitingBorder/waitingDark/waiting`.
   - Layout: padding `16,10,12,10`; Row [`LucideIcons.triangleAlert` 17 px, 8 px, Expanded text (bodySmall w600), close `InkWell` with `LucideIcons.x` 15 px]; 8 px; Row [`FinRouteButton(label: planRenewNow "Renew now", icon: LucideIcons.messageCircle, compact)`, 8 px, `FinRouteButton(planDismissToday "Dismiss today", variant: ghost, compact)`].
   - Text: expired → `planExpiredBanner(date)` "Your FinRoute Collect plan ended on {date}. Please renew to continue uninterrupted service."; else `planExpiringBanner(days, date)` "Your FinRoute Collect plan ends in {days} day(s) ({date}). Contact support to renew." (`date` = `DD/MM/YYYY`).
   - Close ✕ and "Dismiss today" both: `setState(_dismissedPlanDateOverride = todayIso)` + `AppPreferences.setPlanBannerDismissedDate(email, todayIso)`.
   - "Renew now" → `launchUrl(Uri.https('wa.me', '/918978388567', {'text': 'Hello FinRoute Support, I would like to renew the FinRoute Collect plan for $businessName ($email, ends $expiryLabel).'}), mode: externalApplication)`.
3. **Period reminder banner** (`_PeriodReminderBanner`, only if `shouldShowPeriodReminder`):
   - `accentSoft` bg, bottom border `accentBorder`, padding `16,12,16,12`; Row [`LucideIcons.calendarDays` 17 px accent, 10 px, text `periodsReminderBanner(startLabel, openWeekCount)` "The period from {startDate} is complete ({weekCount} weeks). Close it to save reports and start fresh." (bodySmall w600 `accentDark`; `startLabel` = `DD/MM/YYYY` or `—`)]; 10 px; Row [`FinRouteButton(periodsReviewAndClose "Review & close", compact)` → `context.push(AppRoutes.closePeriod)`, 8 px, ghost `FinRouteButton(periodsRemindNextSunday "Remind next Sunday")` → `cubit.snoozePeriodReminder()`].

#### 6.2.7 Header sync pill (`_HeaderSyncPill`)

Maps `SyncStatusSnapshot` → shared `SyncStatusPill(state, label, onTap: UnsentChangesSheet.show)`:

| Condition (first match) | `SyncVisualState` | Label EN / TE |
|---|---|---|
| `authBlocked \|\| failedCount > 0` | `attention` | `{n} failed` / `{n} దోషం` (n = failedCount if >0 else pendingCount) |
| `isSending` | `syncing` | `syncSaving(pending)` "Saving {count}…" |
| `pendingCount > 0` | `waiting` | `syncWaitingShort(pending)` "{count} waiting" |
| else | `saved` | `Saved` / `సేవ్ ✓` |

#### 6.2.8 More tab (`_MoreTab`) — profile, settings, exports, logout

There is no separate settings sheet: **all preferences are inline rows in the More tab**. `BlocBuilder<LedgerCubit>(buildWhen: snapshot changed)` → `RefreshIndicator(color: accent, onRefresh: cubit.refreshFromCloud)` → `ListView(key: ValueKey('more_tab_list'), controller: ctrl[3], padding: 16,12,16,118)`.

Derived: `recovery = totalPayable > 0 ? (totalCollections / totalPayable).clamp(0,1) : 0`, `recoveryPct = round(recovery*100)`, `archiveCount`, `periodCount`, `villageCount = state.villages.length`, `weekCount = state.openWeeks.length`.

```
┌ Vault card (tap → Lender profile) ───────────────┐
│ [AB]  Business Name                     [✎ Edit] │  monogram 44x44 gold rim
│       Lender name/email  [Collection day chip]   │
│ Portfolio recovery                       [ 62% ] │
│ ███████████░░░░░░░ (gold gradient bar h5.5)      │
│ ┌ 12 Active loans │ 3 Paid off │ 4 Villages │ 9 Weeks ┐
└──────────────────────────────────────────────────┘
  (+Customer)  (+Village)  (+Add week)  (⟳Sync now)     quick circle actions
Records & audit
┌ Loan Archive            Completed, renewed & …  [7] > ┐
│ Periods                 4-month cycles, cash …  [2] > │
│ Change history          Live audit trail of …       > │
│ Sync & offline queue    All changes saved…  [Synced] >│
└───────────────────────────────────────────────────────┘
Reports & exports
┌ [share] Share route summary [WA]   End-of-day…   (➤) ┐
┌ [pdf]   Download PDF [PDF]          Printable…   (⤓) ┐
┌ CSV  Export CSV  ┐ ┌ JSON  My data (JSON backup) ┐   two 114px cards
Route tools
┌ Edit Week 1 date / Archive & renew / Delete week(red)┐
Preferences & account
┌ Theme [Light|Dark] / UI style [Normal|Glass] /       ┐
│ Privacy mode [Show|Hide] / App lock [Off|On] /       │
│ Lender details / Guide / Change password / (debug)   │
└──────────────────────────────────────────────────────┘
[ ⎋ Sign out ]  (crimson capsule)
        FinRoute Collect
```

**1. Vault (profile) card** — `FinRoutePressScale(FinRouteVaultCard(gradient: glass ? null : AppColors.profileCardGradient, accentGlow: AppColors.goldMid, padding: 16,15,16,14, onTap: onOpenLenderProfile))`:
- Monogram: 44×44 container, `AppColors.goldRimGradient`, radius 14, padding 1.2, shadow `goldMid@0.22 blur 10 offset (0,3)`; inner radius 12.8 gradient `#1F222B → #0E1016` (topLeft→bottomRight); text `_businessInitials(businessName)` titleMedium 15 w800 `goldHighlight` letterSpacing 0.6. Initials: split on whitespace; none → `FR`; one word → first 2 chars uppercased; else first char of first two words.
- Business name: titleMedium 16.5 w800 white, letterSpacing −0.2, 1 line ellipsis. Below (2.5 px): lender name (or session email) bodySmall w500 `AppColors.vaultMuted`; if `profile.collectionDay` non-empty a gold chip (padding 7×1.5, `goldMid@0.14` bg, `goldHighlight@0.35` border, `AppRadii.badge`, labelSmall 10 w700 goldHighlight).
- Trailing "Edit" chip: `LucideIcons.pencil` 12 + `l10n.actionEdit` "Edit" (11 w700 goldHighlight), padding 10×6, `goldMid@0.14` bg, `goldHighlight@0.42` border.
- 13 px; Row ["Portfolio recovery" / TE "రికవరీ పురోగతి" labelSmall w600 vaultMuted, `{pct}%` badge (`AppTypography.amount` 11 goldHighlight, bg goldMid@0.16)]; 6 px; `AnimatedProgressBar(value: recovery, height: 5.5, gradient: AppColors.goldBarGradient, trackColor: white@0.10)`; 12 px.
- Stats strip: container padding 11×9, bg `#A608090D`, radius `AppRadii.input`, border goldHighlight@0.22; `IntrinsicHeight(Row)` of 4 `_RouteStatPill` separated by `VerticalDivider(width 14, goldHighlight@0.18)`: `kpiActiveLoans` "Active loans" = `kpis.activeCount` (white); `statusPaidOff` "Paid off" = `paidOffCount` (`AppColors.vaultEmerald`); "Villages"/"గ్రామాలు" = villageCount (goldHighlight); "Weeks"/"వారాలు" = weekCount. `_RouteStatPill`: value `AppTypography.amount` 15, 2 px, label labelSmall 10.5 in `FittedBox(scaleDown)`.

**2. Quick circle actions** (Row of 4 `Expanded(_QuickCircleAction)`, horizontal padding 4): each is `FinRoutePressScale(GestureDetector)`: Normal → 46×46 circle `p.surface` with `p.rule` border + `p.cardShadow` containing a 34×34 tinted circle with 17 px icon; Glass → `FinRouteGlassPill(radius 999)` 48×48 with the same inner circle. Label below (5 px) labelSmall 11 w600 ink, 1 line.

| Icon | Label | Accent / bg | Action |
|---|---|---|---|
| `userPlus` | "Customer" / "కస్టమర్" | accent / accentSoft | `_openAddCustomer()` → `AddEditCustomerSheet.showAdd` |
| `mapPinPlus` | "Village" / "గ్రామం" | violet / villageTint | `AddVillageSheet.show` |
| `calendarPlus` | `actionAddWeek` "Add week" | paid / paidSoft | `AddWeekSheet.show` |
| `refreshCw` | `actionSyncNow` "Sync now" | waiting / waitingSoft | `cubit.refreshFromCloud()` |

**3. "Records & audit"** (`_SectionLabel`: labelMedium w700 `inkSecondary`, letterSpacing 0.1) → `FinRouteGroupedCard(dividerIndent: 64)` of `_ExecutiveRowTile`s (InkWell, padding 14×10, `FinRouteIconBadge` iconSize 17.5, title bodyMedium 14 w700, subtitle bodySmall 11.5 slateMuted, optional pill badge `AppTypography.amount` 11, `LucideIcons.chevronRight` 16):

| Icon | Title | Subtitle (EN) | Pill | Tap |
|---|---|---|---|---|
| `archive` (violet) | `navArchive` "Loan Archive" | Completed, renewed & deleted loans | archiveCount if >0 | push `AppRoutes.archive` |
| `calendarRange` (accent) | `actionPeriods` "Periods" | 4-month cycles, cash book & locks | periodCount if >0 | push `AppRoutes.periods` |
| `history` (paid) | `actionHistory` "Change history" | Live audit trail of edits & payments | – | push `AppRoutes.history` |
| `cloud` | "Sync & offline queue" | issue: "Action required to finish syncing"; pending: "{n} pending cloud updates"; else "All changes saved to cloud" | "Issue" (danger) / "{n}" (waiting) / "Synced" (paid) | `UnsentChangesSheet.show` |

(The sync row is inside `BlocBuilder<SyncCubit, SyncStatusSnapshot>`; `hasSyncIssue = failedCount > 0 || authBlocked`; accent colors danger / waiting / paid accordingly.)

**4. "Reports & exports"**:
- `_FeaturedReportCard` (glass surface, radius `AppRadii.card`, padding 14, 42 px icon badge, title titleSmall 14 w700 + format tag chip (amount font 9.5, radius 5), subtitle 11.5, trailing 34 px circle with icon or 15 px spinner when busy; tap disabled while busy):
  - "Share route summary" / "రోజువారీ వసూలు సారాంశం", tag `WA`/`షేర్`, icon `share2`, trailing `send`, subtitle "End-of-day collection & village totals" → `RouteSummaryFormatter.shareSummary(businessName, activeWeek: activeCollectWeek, customers: openPeriodExportCustomers, kpis, generalLabel: l10n.quickCollectGeneral "General", isTelugu)` (§6.7).
  - `actionExportPdf` "Download PDF", tag `PDF`, icon `fileText`, trailing default `arrowDownToLine`, danger accent, subtitle "Printable ledger & cash report", busy when key `pdf`.
- Row of two `_SecondaryReportCard` (height 114, padding 13: tag chip top-left + icon/spinner top-right, Spacer, title 12.5 w700 2 lines, subtitle 10.5):
  - `CSV` – `actionExportCsv` "Export CSV" – "Excel & Sheets" – `fileSpreadsheet`, paid.
  - `JSON` – `actionMyData` "My data (JSON backup)" – "Full route backup" – `download`, accent.

**Export plumbing** (`_runExport(key, task, {successMessage})`): ignores taps while `_busyExportKey != null`; sets key; awaits; on success optional floating SnackBar; on error floating SnackBar `Export failed: $error` / `ఎగుమతి విఫలమైంది: $error`; finally clears key. Tasks (via `sl<LedgerExportService>()`):
- PDF: `sharePdfReport(businessName, customers: openPeriodExportCustomers, weeks: openWeeks, kpis, reconciliation: openReconciliation)`.
- CSV: `shareCsvExport(businessName, customers: openPeriodExportCustomers, weeks: openWeeks, reconciliation: openReconciliation)`.
- Backup: `exportAndShareFullBackup(email, businessName, clientName)`.

**5. "Route tools"** (grouped card):
- `calendarDays` (waiting) "Edit Week 1 date" — "Recalculate all weekly dates by +7 days" → `EditWeekOneDateSheet.show`.
- `refreshCw` (violet) `actionArchiveRenew` "Archive & renew" — "Batch archive or renew paid-off borrowers" → `BatchArchiveRenewSheet.show`.
- `calendarMinus` (danger, red title) `actionDeleteWeek` "Delete week" — "Remove the most recent week column" → `_confirmDeleteLatestWeek`:
  - If ≤1 week: SnackBar "Cannot delete the last remaining week."
  - Else `showAppConfirmDialog(title: actionDeleteWeek, message: 'Delete "{label}" ({date}) from your tracker?' / TE '"{label}" ({date}) ను తొలగించాలా?', confirmLabel: actionDelete "Delete", isDestructive: true)` → `cubit.deleteLatestWeek()`.

**6. "Preferences & account"** (grouped card). Each inline row: padding 14×11, icon badge, title 14 w700 + subtitle 11.5, trailing `FinRouteSegmentedControl<T>(height: 34)`. Each row reads its cubit via `context.watch` in a try/catch and renders `SizedBox.shrink()` if the provider is missing.

| Row | Title | Subtitle | Segments | Action |
|---|---|---|---|---|
| `_InlineThemeRow` | "Theme" / "యాప్ థీమ్" | dark+glass "Midnight Glass", dark "Obsidian Dark", light+glass "Daylight Glass", light "Platinum Light" | Light (sun) / Dark (moon) | `ThemeCubit.setThemeMode(mode)`; icon moon (`AppColors.champagneLight` on waitingSoft) / sun (accent) |
| `_InlineSurfaceStyleRow` | "UI style" / "UI శైలి" | "Liquid Glass" / "Classic" | Normal (layers) / Glass (sparkles) | `ThemeCubit.setSurfaceStyle(UiSurfaceStyle)` |
| `_InlinePrivacyRow` | "Privacy mode" / "ప్రైవసీ మోడ్" | "Totals masked" / "Totals visible" | Show (eye) / Hide (eyeOff) | `PrivacyCubit.setEnabled(enabled: v)` (masks ₹ amounts app-wide) |
| `_InlineAppLockRow` | "App lock" / "యాప్ లాక్" | "Fingerprint & PIN active" / "Fingerprint & PIN" | Off / On (fingerprintPattern) | see below |

App lock toggle: `AppLockCubit.setEnabled(enabled, localizedReason: 'Verify fingerprint or phone PIN to enable App Lock'` / `'…to turn off App Lock'`) — biometric/PIN prompt required both ways. If outcome `AppLockAuthOutcome.unavailable` → SnackBar "Set up a fingerprint or screen lock in phone settings first." Icon `fingerprintPattern` (accent) when on, `lockKeyholeOpen` (slate on `surfaceInput`) when off.

Then tiles: `store` `actionLenderDetails` "Lender details" — "Business name, operator & collection day" → `LenderProfileSheet.show(accountEmail, subscriptionExpiresAtMs)` (§6.6); `bookOpen` `actionGuide` "Guide" — "Quick walkthrough & gesture shortcuts" → `GuidedTourSheet.show(accountEmail)`; `keyRound` `actionPassword` "Change password" — "Update operator sign-in password" (only when `session.deviceSessionManaged`) → `ChangePasswordSheet.show(session)`; debug only (`kDebugMode`): `palette` `debugWidgetGallery` "Design system gallery" — "Component & theme showcase" → push `AppRoutes.debugGallery`.

**7. Sign-out capsule**: `FinRoutePressScale(Material(color: dangerSoft, shape: RoundedRectangleBorder(AppRadii.card, side dangerBorder)))` → InkWell, vertical padding 13, centered `LucideIcons.logOut` 16 + `navLogout` "Sign out" (labelLarge w700 danger). 14 px, centered `appTitle` "FinRoute Collect" (labelSmall 11 slateMuted).

**Logout flow** (`_confirmSignOut`):
- `pendingCount = SyncCubit.state.pendingCount`.
- `showAppConfirmDialog(title: pending ? signOutUnsentTitle "Unsent changes on this device" : navLogout "Sign out", message: pending ? signOutUnsentMessage(n) "{count} change(s) have not reached the server yet. They stay on this device and will be sent next time you sign in online. Sign out anyway?" : "Sign out of this device? You can sign back in anytime." / TE 'మీరు ఖాతా నుండి లాగౌట్ అవ్వాలనుకుంటున్నారా?', confirmLabel: "Sign out", isDestructive: true)`.
- Confirm → `AuthBloc.add(const AuthLogoutRequested())` (auth layer then calls `LedgerCubit.clearOnSignOut()` and routes to login; outbox rows remain on the device).

#### 6.2.9 Customer sheet & add-customer helpers

- `_openCustomerQuickSheet(customer)` → `CustomerQuickSheet.show(customer, onEditCustomer: AddEditCustomerSheet.showEdit, onRenewCustomer: RenewLoanSheet.show, onDeleteCustomer: DeleteCustomerSheet.show)` (Customers section).
- `_openAddCustomer({villageRowId, villageName})` → `AddEditCustomerSheet.showAdd(initialVillageRowId, initialVillageName)`.

### 6.3 Sync Status Bar & Unsent Changes Sheet (`sync_status_bar.dart`)

Two public widgets: `SyncStatusBar` (strip under the AppBar) and `UnsentChangesSheet` (the "Sync & offline queue" bottom sheet opened from the strip's chevron, the header pill, and the More tab row). Both listen to `SyncCubit` (state `SyncStatusSnapshot`), **not** to `LedgerCubit`.

`SyncStatusSnapshot` (from `core/sync/outbox_models.dart`): `entries: List<OutboxItem>`, `isSending`, `authBlocked`, `nextRetryAtMs?`, `cloudConnected`, `cloudError?`, `statusBannerText?`; getters `pendingCount` (entries not failed), `failedCount`, `hasUnsent = pendingCount > 0 || failedCount > 0`. `SyncCubit.retryNow()` → `engine.retryAllNow()`; `SyncCubit.discardEntry(id)`.

#### 6.3.1 `SyncStatusBar`

- `StatefulWidget` with a `Timer.periodic(1 s)` that calls `setState` only when `nextRetryAtMs != null` (drives the live countdown); cancelled in `dispose`.
- **Visibility**: `visible = sync.hasUnsent || sync.authBlocked`. Wrapped in `FinRouteAnimatedReveal(visible)` = `AnimatedSize(220 ms, easeOutCubic, alignment topCenter)` + `AnimatedSwitcher(220 ms, in easeOut / out easeIn)`; duration zero when `MediaQuery.disableAnimationsOf`. When everything is synced the bar collapses to nothing (the header pill then shows "Saved").

```
┌──────────────────────────────────────────────────────────┐
│ ☁↑  3 change(s) waiting for internet. They are kept…     │ [Try now]  >
│     Next try in 12s                                       │
└──────────────────────────────────────────────────────────┘
```

- Container full width, padding 16×10, bottom border. Colors: `isDanger = failedCount > 0 || authBlocked` → `dangerSoft / dangerBorder / dangerDark text / danger icon`; else `waitingSoft / waitingBorder / waitingDark / waiting`.
- Leading: while `isSending` a 15×15 `CircularProgressIndicator(strokeWidth: 2)`; else icon 16 px `LucideIcons.circleAlert` (danger) or `LucideIcons.cloudUpload`.
- Message (bodySmall w600, max 2 lines), priority order:

| Condition | l10n key | English |
|---|---|---|
| `authBlocked` | `syncAuthBlocked(pending)` | {count} change(s) cannot be sent: please sign out and sign in again. They are kept on this device. |
| `failedCount > 0` | `syncFailed(failed)` | {count} change(s) could not be saved and need your attention. |
| `isSending` | `syncSaving(pending)` | Saving {count}… |
| else | `syncWaiting(pending)` | {count} change(s) waiting for internet. They are kept on this device and will be sent automatically. |

- Countdown line (labelSmall, fg @0.8): only when `nextRetryAtMs != null && !isSending && !isDanger` and positive → `syncNextTry(ceil(diff/1000))` "Next try in {seconds}s".
- "Try now" `TextButton` (hidden while sending): `l10n.syncTryNow`, fg colour on `p.surface`, padding 10×6, min height 32, `AppRadii.button` with border colour → `SyncCubit.retryNow()`.
- Trailing `IconButton(LucideIcons.chevronRight 18, compact, tooltip: syncDetails "Details")` → `onOpenDetails` (shell passes `UnsentChangesSheet.show`).
- There is no tap on the strip body itself; only the two buttons are interactive.

#### 6.3.2 `UnsentChangesSheet.show(context)`

`showAppBottomSheet(title: 'Sync & offline queue' / 'సింక్ స్థితి', subtitle: 'Changes stay safely on this phone and sync in FIFO order.' / 'ఇంటర్నెట్ రాగానే మీ మార్పులు క్రమంలో సర్వర్‌కు చేరుతాయి.')`. Content is a `BlocBuilder<SyncCubit>` (live updates while open).

- **Empty** (`entries.isEmpty`): a card padding 16, `paidSoft` bg, `paidBorder`, `AppRadii.card`: `FinRouteIconBadge(LucideIcons.cloudCheck, paid on surface, iconSize 19)` + `syncAllSaved` "All changes saved ✓" (titleSmall w700 paidDark). If `cloudError != null`, below it (`AppSpacing.md`) the error text in bodySmall.
- **Non-empty**:
  - Row: "{n} queued change(s)" / "{n} మార్పులు క్యూలో ఉన్నాయి" (titleSmall) + `FinRouteButton(syncTryNow "Try now", icon refreshCw, compact, isLoading: isSending)` → `retryNow()`.
  - `FinRouteGroupedCard` of `_OutboxEntryTile` per entry (FIFO order as provided by the engine).
- `_OutboxEntryTile` (padding 14×12): 8 px status dot (top 5) — failed `AppColors.danger`, sending `AppColors.heritageEmerald`, pending `AppColors.champagne`; title = `item.label` (e.g. `Payment ₹500 (Week 3) for "Lakshmi"`) or `actionType`, bodyMedium w600; meta line `"{dd MMM, hh:mm a}  {state}  {attempts}x"` (two-space separated; attempts only if >0; state "Failed"/"Sending"/`statusPending` "Pending"); `lastError` in 11 px `dangerDark` if present; trailing trash `IconButton(LucideIcons.trash2 16 danger, tooltip "Delete")` **only for failed items**.
- Discard confirm: `showAppConfirmDialog(title: 'Discard this change?' / 'ఈ మార్పును తొలగించాలా?', message: 'This unsent change will be removed from the queue and will not sync to the server.' / 'ఇది సర్వర్‌కు సేవ్ అవ్వదు. తర్వాత మళ్ళీ నమోదు చేయవచ్చు.', confirmLabel: "Delete", isDestructive)` → `SyncCubit.discardEntry(item.id)`.

### 6.4 Collect Tab (`QuickCollectTab`)

#### 6.4.1 Purpose & inputs

The default tab: fast, one-handed Sunday collection entry for the selected week. Each borrower row has an amount capsule with **Save & next**, quick-fill presets, swipe actions (right = Quick Pay with Undo; left = Call / WhatsApp / Info), and long-press menu.

Constructor (all from the shell): `businessName`, `scrollController` (shell's tab 0 controller), `onOpenCustomerSheet(LedgerCustomer)`, `onOpenAddCustomer({villageRowId, villageName})`, `onOpenAddWeek()`, `onOpenRenewCustomer(LedgerCustomer)`.

Local state (`_QuickCollectTabState`):
- `TextEditingController _searchCtrl` — kept in sync with `state.searchQuery` on every build (if text differs, value replaced with caret at end). **Search is shared with the Ledger tab** (both use `LedgerCubit.searchQuery`, `villageFilter`, `statusFilter`).
- `Map<int, FocusNode> _cardFocusNodes` — one `FocusNode` per visible card index (`_focusNodeFor(i)` lazily creates); all disposed in `dispose()`.
- `bool _unpaidOnlyThisWeek = false` — local-only filter (not in cubit).

#### 6.4.2 Build pipeline

`BlocBuilder<LedgerCubit, LedgerState>` (rebuilds on any change):

1. **Loading**: `state.isInitialLoading && state.snapshot.isEmpty` → `const LedgerSkeletonView()` (shared shimmer skeleton).
2. **No weeks**: `openWeeks.isEmpty || activeCollectWeek == null` → `RefreshIndicator(onRefresh: refreshFromCloud)` → `ListView(AlwaysScrollable)` [80 px gap, `AppEmptyState(icon: LucideIcons.calendar, title: quickCollectTitle "Weekly quick collect", description: quickCollectAddWeekFirst "Add a week column first to start collecting.", actionLabel: actionAddWeek "Add week", onAction: onOpenAddWeek)`].
3. Otherwise compute from `state.filteredCustomers` (search + status + village filters, archived excluded; when closed periods exist, settled customers with no open-week activity are hidden):
   - `sections = LedgerCalculator.groupByVillage(customers: filtered, selectedWeekId: activeWeek.id, generalLabel: l10n.quickCollectGeneral "General")` → `VillageSection{id, rowId?, name, isDefault, customers, weekCollected, totalPaid, balanceDue}`. Customers before the first divider form the default "General" section (emitted only if non-empty); every divider starts a new section (emitted even if empty).
   - Flatten:

```dart
for (final section in sections) {
  final visible = <LedgerCustomer>[];
  for (final cust in section.customers) {
    final amt = cust.paymentForWeek(activeWeek.id);
    if (amt > 0) paidCount++;
    else if (PhoneFormatter.hasWhatsAppPhone(cust.phone)) unpaidWithWhatsApp.add(cust);
    totalWeekCollected += amt;
    totalBorrowers++;
    if (!_unpaidOnlyThisWeek || amt <= 0) visible.add(cust);
  }
  if (visible.isEmpty) continue;
  final showHeader = !section.isDefault || sections.length > 1;
  if (showHeader) flatEntries.add(_CollectSectionHeaderItem(section));
  for (var i = 0; i < visible.length; i++) {
    // remember first unpaid (entry index + card index) for "Next unpaid"
    flatEntries.add(_CollectCustomerItem(visible[i], visibleCardIndex,
        isFirstInGroup: i == 0, isLastInGroup: i == visible.length - 1));
    visibleCardIndex++;
  }
}
progress = totalBorrowers > 0 ? (paidCount / totalBorrowers).clamp(0, 1) : 0;
```

   Note: counters (`paidCount`, `totalBorrowers`, collected total, remind list) are computed over the *filtered* list but **before** the local "Unpaid this week" filter, so the header stays accurate while that chip is on.
   - `_CollectListItem` is a `sealed class` with `_CollectSectionHeaderItem(section)` and `_CollectCustomerItem(customer, flatIndex, isFirstInGroup, isLastInGroup)`.

4. Scaffold of the list:

```dart
RefreshIndicator(color: p.accent, onRefresh: cubit.refreshFromCloud,
  child: SlidableAutoCloseBehavior(            // opening one row's pane closes others
    child: CustomScrollView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: AlwaysScrollableScrollPhysics(),
      slivers: [vaultHeader, searchAndFilters, list or empty])));
```

#### 6.4.3 Wireframe

```
┌────────────────────────────────────────────────────┐
│ ╔════════════════════════════════════════════════╗ │  FinRouteVaultCard (dark "aurora" card)
│ ║ Sri Lakshmi Finance [Sunday]     (👁)(⇪)(+)     ║ │  privacy, share summary, add week (28px)
│ ║ [Week 12  23/11/2026 ⌄]                         ║ │  tap → week picker
│ ║ ₹ 12,450.00                          ◯ 62%      ║ │  AnimatedRupeeText 25 + AuroraProgressRing 54
│ ║ [8/13 paid] [5 pending]                         ║ │
│ ╚════════════════════════════════════════════════╝ │  ← swipe horizontally to change week
│ [🔍 Search customer (తెలుగు / Eng), phone, ID… ✕] [⚙ All statuses ⇕] │
│ (⏱ Unpaid this week)(↘ Next unpaid)(➤ Remind (4))(All villages)(📍 V1)(📍 V2)… │
│                                                    │
│ 📍 Kondapur [6] ⇄                 Wk ₹ 3,000  [👤+] │  village header
│                                   Due ₹ 41,200     │
│ ┌──────────────────────────────────────────────┐   │
│ ┃(LS) Lakshmi S ›                       ₹ 4,500 │   │  3px left rail: green=paid this week
│ ┃     CUST-104 [📞] [✓ ₹ 500]              Due  │   │                 amber=paid off
│ ┃ ┌ ₹                          500 [✓ Save & next] │
│ ┃ [Last wk ₹ 500] [Clear ₹ 5,000]               │   │  presets (conditional)
│ ├──────────────────────────────────────────────┤   │  1px divider indent 56
│ ┃ (RK) Ramesh K ›  ...                          │   │
│ └──────────────────────────────────────────────┘   │
│                         (114 px bottom padding)    │
└────────────────────────────────────────────────────┘
```

#### 6.4.4 Vault header (week selector + progress)

- `SliverToBoxAdapter` padding `16,10,16,8`; `GestureDetector(onHorizontalDragEnd)` (only when `openWeeks.length > 1`): ignore if `|primaryVelocity| < 240`; velocity > 0 (swipe right) → previous week (`delta -1`), < 0 → next week. `_stepCollectWeek` bounds-checks, fires `HapticFeedback.selectionClick()`, calls `cubit.selectCollectWeek(id)`.
- `FinRouteVaultCard(padding: 16,12,16,12)` → Row:
  - **Left column** (Expanded):
    - Row: `businessName` (labelMedium w500 `AppColors.vaultMuted`, 1 line) + optional collection-day chip (`vaultSurface` bg, `vaultBorder`, `AppRadii.badge`, padding 8×1.5, labelSmall 10 w600 `AppColors.vaultSky`).
    - 6 px; **week chip** `InkWell(borderRadius: badge)` → `_showWeekPicker`; container padding 10×3.5 `vaultSurface/vaultBorder`: week label (labelLarge w700 white) + date (labelSmall w500 vaultMuted, if non-empty) + `LucideIcons.chevronDown` 14 vaultSky.
    - 8 px; `FittedBox(scaleDown)` → `AnimatedRupeeText(amount: totalWeekCollected, decimal: true, fontSize: 25, color: white)` (counting animation; respects privacy masking — shared widget).
    - 5 px; `Wrap(spacing 6, runSpacing 4)`: paid chip `quickCollectPaidCount(paid,total)` "{paid}/{total} paid" (emerald `vaultEmerald@0.14` bg / `@0.42` border / emerald text when paidCount > 0, else vaultSurface / vaultMuted), padding 9×3, labelSmall w700; pending chip (only if `total > paid`) "{n} pending" / TE "{n} మిగిలాయి" (w600 vaultMuted).
  - 12 px; **Right column** (end-aligned): Row [`VaultPrivacyToggleButton(size: 28)`, 5, share button, 5, add-week button]; 10 px; `AuroraProgressRing(progress, size: 54)` (animated radial ring with % — shared widget).
    - Share button: 28×28 `Material(vaultSurface, radius 10, side vaultBorder)` + `InkWell` + `Tooltip('Share route summary' / 'రోజు సారాంశం షేర్ చేయండి')` + `LucideIcons.share2` 13.5 white → `RouteSummaryFormatter.shareSummary(businessName, activeWeek, customers: openPeriodExportCustomers, kpis, generalLabel, isTelugu)`.
    - Add week button: same style, `LucideIcons.plus` 14.5, tooltip `actionAddWeek` → `onOpenAddWeek` (`AddWeekSheet`, §6.6).

**Week picker** (`_showWeekPicker`): `showFinRoutePickerSheet<String>(title: 'Select collection week' / 'వారం ఎంచుకోండి', subtitle: '{n} collection weeks available', options: openWeeks newest→oldest, selectedValue: activeWeek.id, hasSelection: true, searchHint: 'Search week or date...' / 'వారం లేదా తేదీ వెతకండి...', footer: FinRouteButton(actionAddWeek "Add week", variant: secondary, icon: plus, expand: true → pops sheet then onOpenAddWeek))`. Each option: `label = week.label`, `subtitle = week.date` (if any), icon `LucideIcons.calendar`; the latest week gets accent icon on `accentSoft` and trailing text "Latest" / "తాజాది", others slate on `surfaceSubtle`. Picked → `selectCollectWeek(value)`. (Only **open-period** weeks are listed; closed-period weeks are unreachable here.)

#### 6.4.5 Search & filter bar

`SliverToBoxAdapter` padding `16,0,16,4`:
- Row: Expanded search field (height 44) + 8 px + `_StatusCycleButton`.
  - Search `TextField(controller: _searchCtrl, onChanged: cubit.setSearchQuery, style: bodyMedium)`, hint `toolbarSearchPlaceholder` "Search customer (తెలుగు / Eng), phone, ID…", prefix `LucideIcons.search` 17 slate, suffix (when query non-empty) `IconButton(LucideIcons.x 16)` → clear controller + `setSearchQuery('')`. Normal mode: filled `p.surface`, `OutlineInputBorder(AppRadii.input, p.rule)`, content padding 12×10. Glass mode: inside `FinRouteGlassPill(radius 20)`, unfilled, no borders, padding 12×11.
  - Matching (in `LedgerCalculator.filterCustomers`): case-insensitive substring of name, phone, id, or villageName; a divider is kept if its name matches (so the section header may still appear).
  - `_StatusCycleButton`: 44 px tall, padding 11 h: `LucideIcons.slidersHorizontal` 14.5 + label (`toolbarAllStatuses` "All statuses" / `statusActive` "Active" / `statusPaidOff` "Paid off") + `LucideIcons.chevronsUpDown` 13.5; accent coloured with `accentSoft` bg + accent border when filter ≠ all. Wrapped in `FinRoutePressScale`; Glass → `FinRouteGlassPill(radius 20, tint accentSoft/glassSurface, rimTint accent when active)`; Normal → `Material(radius AppRadii.input)`. Tap → `showFinRouteActionSheet<CustomerStatusFilter>(title: 'Filter by status' / 'స్థితి ద్వారా ఫిల్టర్ చేయండి', selectedValue, options: [all: toolbarAllStatuses "All statuses" — "Show active and paid-off borrowers" (dot accent); active: toolbarActiveOnly "Active loans only" — "Borrowers with remaining balance" (dot waiting); paidOff: toolbarPaidOffOnly "Paid off only" — "Loans settled in full" (dot paid)])` → `setStatusFilter`.
- 8 px; horizontal `ListView` height 33 of `_FilterChipPill`s (6 px gaps):
  1. `quickCollectUnpaid` "Unpaid this week" (icon `clock`) — toggles local `_unpaidOnlyThisWeek`.
  2. "Next unpaid" / "తదుపరి బాకీ" (icon `arrowDownRight`, never selected) — shown if a first unpaid card exists → `_jumpToNextUnpaid`.
  3. "Remind ({n})" / "రిమైండ్ ({n})" (icon `send`) — shown if `unpaidWithWhatsApp` non-empty → `UnpaidReminderQueueSheet.show(unpaidCustomers, activeWeek, previousWeek)` (§6.5).
  4. If villages exist: `toolbarAllVillages` "All villages" (selected when `villageFilter == 'all'`) → `setVillageFilter('all')`; then one chip per village (`LucideIcons.mapPin`, `v.name`), selected when `villageFilter == v.rowId`; tapping a selected village toggles back to `'all'`.
- `_FilterChipPill` look: padding 12 h, icon 13 (selected `vaultSky`, else slate), label labelSmall w600 (selected white, else `inkSecondary`). Normal: `AnimatedContainer(170 ms, easeOutCubic)` with `AppColors.primaryActionGradient` + `AppColors.pillShadow` when selected, else `p.surface` + `p.rule` border, `AppRadii.badge`. Glass: `FinRouteGlassPill(tint: selected ? royalIndigo@0.86 : glassSurface, rimTint: white if selected, elevated: false)`.

**Next unpaid** (`_jumpToNextUnpaid(flatEntryIndex, cardIndex)`): `HapticFeedback.selectionClick()`; if the target card's `FocusNode` has a built context → `Scrollable.ensureVisible(ctx, 280 ms, easeOutCubic, alignment: 0.25)` then `requestFocus()` (opens keyboard on that amount field). Otherwise (not yet built in the lazy list) estimate offset `210 + flatEntryIndex * 66` clamped to max extent, `animateTo(300 ms, easeOutCubic)`, then post-frame request focus.

#### 6.4.6 List & empty state

- `flatEntries.isEmpty` → `SliverFillRemaining(hasScrollBody: false, AppEmptyState(icon: LucideIcons.search, title: tableNoCustomersFound "No customers match your search.", description: 'Try clearing your search or add a new borrower to this route.' / TE 'వేరే పేరు లేదా గ్రామాన్ని ఎంచుకోండి, లేదా కొత్త కస్టమర్‌ను చేర్చండి.', actionLabel: actionAddCustomer "Add customer", onAction: onOpenAddCustomer()))`. (Same state appears when "Unpaid this week" is on and everyone has paid.)
- Else `SliverPadding(16,4,16,114)` → `SliverList.builder` over `flatEntries`.

**Village header** (`_VillageEditorialHeader`, padding `2,10,0,6`): `LucideIcons.mapPin` 14 accent, 6, name (titleSmall w700 ink, letterSpacing −0.15), 6, count badge (`accentSoft`, labelSmall 11 w700 accent, padding 7×1.5), and on the very first list entry only (`showSwipeHint: idx == 0`) a `LucideIcons.arrowLeftRight` 12 slateMuted swipe hint. Right column: `"Wk ₹ X"` (TE `వారం`; amount font 11 `paidDark`) and `"Due ₹ Y"` (TE `బాకీ`; 10.5 w600 slate) from section sums. If the section is a real village (`rowId != null`): 30×30 add-customer button (`p.surface`, radius 9, `p.rule`, `LucideIcons.userPlus` 14 accent) → `onOpenAddCustomer(villageRowId, villageName)`. (Note: the count shown is the section's full filtered count, not the unpaid-only count.)

**Row wiring** (per `_CollectCustomerItem`):

```dart
final currPaid = cust.paymentForWeek(activeWeek.id);
final prevPaid = cust.paymentForWeek(prevWeek?.id);
final due = LedgerCalculator.balanceDue(cust);
final swipePayAmt = prevPaid > 0 ? prevPaid : (due > 0 ? due + currPaid : 0.0);
_QuickPaymentRow(
  key: ValueKey('${cust.rowId}_${activeWeek.id}'),   // new state per week
  focusNode: _focusNodeFor(flatIndex),
  swipeQuickPayAmount: swipePayAmt > 0 && swipePayAmt != currPaid ? swipePayAmt : null,
  onSwipeQuickPay: (same condition) ? () => _handleSwipeQuickPay(prev: currPaid, next: swipePayAmt) : null,
  onSavePayment: (amount) => _handleInlineSaveWithReceipt(amount),
  onLongPress: () => BorrowerActions.showLongPressMenu(...),
  onAdvanceFocus: () => _focusNext(flatIndex, visibleCardIndex /*total*/),
  onCall: PhoneFormatter.hasDialablePhone(phone) ? launch tel:digits : null,   // ≥7 digits
  onWhatsApp: PhoneFormatter.hasWhatsAppPhone(phone) ? _whatsAppReminder : null, // last 10 digits
  onOpenDetails: () => onOpenCustomerSheet(cust),
  onRenew: () => onOpenRenewCustomer(cust),
);
```

#### 6.4.7 Borrower row (`_QuickPaymentRow`)

`StatefulWidget` with `_ctrl` (initial text `CurrencyFormatter.formatEditable(currentWeekPaid)` → `''` for 0, `500`, or `500.50`), `_justSavedPulse`, `_pulseTimer`. `didUpdateWidget`: if this week's amount changed externally (sync, swipe, undo) **and the field is not focused**, rewrite the text.

Derived per build: `balance = balanceDue(c)`, `isPaidOff = statusOf(c) == 'Paid Off'`, `paidThisWeek = currentWeekPaid > 0`, `prevWeekAmt`, `clearAmount = balance + currentWeekPaid` (i.e. the amount that would settle the loan if entered for this week), `displayName = name or id`.

Visuals:
- Grouped "inset list" look: corner radius `p.isGlass ? 22 : AppRadii.md` only on first (top) / last (bottom) rows; non-first rows start with `Divider(height 1, indent 56, endIndent 14)`. Last row in a group has 10 px bottom padding. A single-row group gets `p.cardShadow`.
- Row background: `_justSavedPulse ? paidSoft : (paidThisWeek ? paidRowBg : baseRowBg)` where base = `glassSurface` (glass) / `surface`; paid = `p.paidRowTint` (normal) or `alphaBlend(paid@(dark?0.22:0.15), glassSurface)` (glass).
- 3 px **left rail**: `paid` (paid this week) → `waiting` (paid off) → transparent.
- Normal container: left/right borders `p.rule`, top border only first, bottom only last; `ClipRRect`. Glass: middle rows only get 1.4 px vertical white borders (`white@0.32` dark / `@0.88` light) for performance; first/last rows `ClipRRect` + `CustomPaint(foregroundPainter: LiquidGlassGroupRowPainter(isFirst, isLast, cornerRadius, isDark))`.

Content (padding `12,10,14,11`):
1. **Header** `InkWell(onTap: onOpenDetails, onLongPress: onLongPress, radius 10)`: `FinRouteAvatar(name, size 34, settled: paidThisWeek || isPaidOff, showPaidBadge: paidThisWeek)`, 10, column [name (titleSmall 14.5 w700) + `chevronRight` 13.5 slateMuted; 2.5; Wrap: customer id (labelSmall 10.5 w600 slate), call mini-button (if `onCall`: padding 3, `accentSoft`, radius 6, `LucideIcons.phone` 11 accent), paid badge (if paid: `paidSoft`/`paidBorder`, `check` 10.5 + `formatInr(currentWeekPaid)` amount font 10.5 paidDark)], 8, right column [balance `formatInr(balance)` amount 15 (ink if >0 else paid); below either `StatusPill(tone: LoanStatusTone.paidOff)` or "Due"/"బాకీ" labelSmall 10].
2. 8 px; **Amount capsule** (height 42, padding left 12 right 4, radius 12; `paidSoft/paidBorder` if paid else `surfaceInput/ruleStrong`): `₹` (amount 14.5) + 6 + `TextField`:
   - `focusNode` from parent, `textAlign: right`, `textInputAction: TextInputAction.next`, `keyboardType: numberWithOptions(decimal: true)`, `inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$'))]` (digits, one dot, ≤2 decimals; no negatives), hint `0`, amount font 15.5, dense, no borders, padding 6×8.
   - `onSubmitted(raw)` → `_commit(double.tryParse(raw.trim()) ?? 0, advance: true)`.
   - 6 px; **Save & next** button: `Material` colour paid (if paid) / `accentSoft` (dark) / `#DE131824` (glass light) / `ink` (light); radius `glass ? 12 : 9`; border none (paid) / `accentBorder` (dark) / white@0.42 (glass) / transparent; content height 33, padding 11 h: icon `check` (paid) or `arrowRight`, 13 px + `actionSaveAndNext` "Save & next" labelSmall 11.5 w700 (white, or `accentDark` in dark unpaid). Tap → `_commit(parse(_ctrl.text) ?? 0, advance: true)`.
3. **Presets** (if any shown; 6 px gap, `Wrap(6, 5)`) — `_PresetChip` (padding 9×3.5, `AppRadii.badge`, labelSmall 10.5 w700, optional 11.5 icon):
   - `showLastWk = prevWeekAmt > 0 && prevWeekAmt != currentWeekPaid` → `quickCollectLastWeek(formatInr(prev))` "Last wk ₹ 500" (accentDark on accentSoft/accentBorder) → `_applyPreset(prevWeekAmt)`.
   - `showClear = clearAmount > 0 && clearAmount != prevWeekAmt && clearAmount != currentWeekPaid` → `quickCollectClear(formatInr(clearAmount))` "Clear ₹ 5,000" (paidDark on paidSoft/paidBorder) → `_applyPreset(clearAmount)`. ("Clear" means *clear the loan*, i.e. pay off the full remaining balance — it does not blank the field.)
   - `isPaidOff` → `actionRenewLoan` "Renew loan" with `refreshCw` icon (waiting colours) → `onRenew` (`RenewLoanSheet`).

Commit logic:

```dart
void _commit(double amount, {bool advance = false}) {
  final safe = amount < 0 ? 0.0 : amount;
  if (safe != _currentWeekPaid) {            // unchanged values are not re-saved
    HapticFeedback.lightImpact();
    _triggerSavedPulse();                    // paidSoft flash for 520 ms (skipped if reduce-motion)
    widget.onSavePayment(safe);
  }
  if (advance) widget.onAdvanceFocus();
}
void _applyPreset(double amount) {
  _ctrl.text = CurrencyFormatter.formatEditable(amount);
  _commit(amount, advance: true);
}
```

- **Validation**: none beyond the input formatter; empty/invalid parses to 0. Entering 0 (or clearing the field) and saving **clears** that week's payment (`updatePayment(amount: 0)`). Partial payments are just any amount below the instalment — there is no "expected instalment" check and no confirmation dialog; overpayment beyond balance is allowed (balance displays as paid / negative handled by calculator).
- **Focus advancement** (`_focusNext(currentIndex, totalCount)`): next card index; if beyond last → `FocusScope.unfocus()` (keyboard closes); else if the next node can request focus → `requestFocus()`; else unfocus (next row not built yet). Keyboard also dismisses on list drag.

**Saving side effects** (`_handleInlineSaveWithReceipt`): computes `updatedDue = (balanceDue + prevPaidThisWeek − amount).clamp(0, ∞)`; calls `cubit.updatePayment(rowId, weekId, amount)`; if `amount <= 0` stop (no snackbar). Else SnackBar `Saved ₹ 500 for Lakshmi` / `Lakshmi కోసం ₹ 500 సేవ్ అయింది` (replaces current), with action **Receipt** / `రసీదు` only if the phone is WhatsApp-capable → `BorrowerActions.launchWhatsAppReceipt(customer, paidAmount, weekDate: activeWeek.date, balanceDueOverride: updatedDue)` → wa.me link with `whatsappPaymentReceipt` "Namaste {name} garu, thank you! Received payment of {amount} towards your loan on {date}. Remaining loan balance: {balance}. - FinRoute".

#### 6.4.8 Swipe & long-press gestures (flutter_slidable)

`Slidable(key: ValueKey('slidable_collect_${rowId}_${weekId}'), groupTag: 'collect_rows')` inside `SlidableAutoCloseBehavior` (only one open row at a time).

- **Start pane (swipe right) — Quick Pay**: present only when `swipeQuickPayAmount != null` (i.e. last week's amount, or else the full remaining balance, and different from the current value). `ActionPane(motion: DrawerMotion(), extentRatio: 0.34)` with one `SlidableAction(backgroundColor: AppColors.paid, white, icon: LucideIcons.zap, label: formatInr(amount), padding 6 h)` → `_triggerSavedPulse()` + `_handleSwipeQuickPay`:
  - `HapticFeedback.mediumImpact()`, `updatePayment(nextAmount)`, SnackBar `Saved ₹ X for {name}` with action **Undo** / `వెనక్కి` → `updatePayment(previousAmount)` (restores exactly the prior value, including 0).
- **End pane (swipe left)**: `DrawerMotion`, `extentRatio` 0.62 (3 actions) / 0.44 (2) / 0.25 (1):
  - Call (if dialable) — `AppColors.royalIndigo`, `LucideIcons.phone`, `actionCall` "Call" → `launchUrl(Uri(scheme: 'tel', path: digitsOnly(phone)))`.
  - WA (if WhatsApp-capable) — `AppColors.paid`, `LucideIcons.messageCircle`, label `WA` → `_whatsAppReminder`: message `whatsappPaymentReminder(name, formatInr(prevWeekAmt > 0 ? prevWeekAmt : due), formatInr(due))` "Namaste {name} garu, reminder from FinRoute: Your weekly installment of {amount} is due. Remaining loan balance: {balance}. Thank you!" → `https://wa.me/91<10 digits>?text=…` (external app).
  - Info — `AppColors.auroraViolet`, `LucideIcons.chevronRight`, "Info" / "వివరాలు" → `onOpenDetails` (`CustomerQuickSheet`).
- **Tap** on header → customer quick sheet. **Long-press** on header → `BorrowerActions.showLongPressMenu` (medium haptic; `showFinRouteActionSheet` titled with the name, subtitle `"{id}, Due ₹ X"`): options (conditional) "Send WhatsApp receipt" (`receiptAmt` = this-week amount or total paid; if WhatsApp and > 0), "Send WhatsApp reminder" (if WhatsApp and due > 0), "Call" + "Copy phone number" (if dialable; copy shows SnackBar "Phone number copied: {digits}"), "Open full details", "Renew loan". (No "Edit" from Collect — `onEdit` not passed.)
- No drag-reorder on this tab (reorder lives in the Ledger tab).

#### 6.4.9 Offline behavior

Everything is local-first: `updatePayment` emits immediately and writes Drift + outbox; the sync strip/pill (§6.3) reflects pending uploads. Pull-to-refresh calls `refreshFromCloud()` (which drains the outbox first). No explicit offline UI inside the tab.


### 6.5 Unpaid Reminder Queue Sheet (`unpaid_reminder_queue_sheet.dart`)

A guided, one-borrower-at-a-time modal bottom sheet for rapid Sunday-evening WhatsApp follow-ups across borrowers who have not paid in the active week and have a WhatsApp-reachable Indian mobile number.

- Source: `lib/features/ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart` (301 lines)
- Helper dependency: `lib/core/utils/borrower_actions.dart` (`BorrowerActions.launchWhatsAppReminder`, `BorrowerActions.launchDialer`) and `lib/core/utils/formatters.dart` (`PhoneFormatter`, `CurrencyFormatter`)
- Tests: `test/features/ledger/unpaid_reminder_queue_sheet_test.dart` (98 lines; verifies EN multi-borrower step-through + completion card and TE localized copy)

#### 6.5.1 Purpose, entry point & constructor

- **Single entry point**: the `Remind ({n})` / `రిమైండ్ ({n})` filter chip (`LucideIcons.send`) in `QuickCollectTab`'s horizontal filter strip (§6.4.5). The chip is hidden whenever `unpaidWithWhatsApp.isEmpty`.
- **Static launcher**:
  ```dart
  static Future<void> show(
    BuildContext context, {
    required List<LedgerCustomer> unpaidCustomers,
    required LedgerWeek activeWeek,
    required LedgerWeek? previousWeek,
  })
  ```
  Opens `showAppBottomSheet<void>` (dismissible, draggable, 90% max height, drag handle + close `✕` button, frosted Liquid Glass `BackdropFilter(sigma: 20)` in Glass mode unless reduce-motion is on) with:
  - `title`: EN `'Unpaid reminder queue'` / TE `'బాకీ రిమైండర్ క్యూ'`
  - `subtitle`: EN `'${activeWeek.label} — Step through unpaid borrowers on WhatsApp'` / TE `'${activeWeek.label} — WhatsApp లో ఒక్కొక్కరికి త్వరగా పంపండి'`

#### 6.5.2 Borrower eligibility filtering

Filtering happens **upstream in `QuickCollectTab`**, not inside the sheet. The sheet receives a static snapshot `List<LedgerCustomer>` and does not subscribe to `LedgerCubit` while open.

1. Starts from `state.filteredCustomers` (via `LedgerCalculator.filterCustomers`):
   - Archived rows (`isArchived`) are excluded; village dividers are stripped into section headers by `LedgerCalculator.groupByVillage`.
   - When closed periods exist (`hasClosedPeriods`), settled borrowers (`balanceDue <= 0`) with no open-week payment or renewal are excluded.
   - **Active tab filters apply**: `searchQuery`, `statusFilter`, and `villageFilter` all narrow the queue (e.g., selecting one village chip on Collect builds a reminder queue for that village only).
2. Iterates `sections → section.customers` in route order **before** applying Collect's local `_unpaidOnlyThisWeek` visual toggle:
   ```dart
   final amt = cust.paymentForWeek(activeWeek.id);
   if (amt > 0) {
     paidCount++;
   } else if (PhoneFormatter.hasWhatsAppPhone(cust.phone)) {
     unpaidWithWhatsApp.add(cust);
   }
   ```
3. **WhatsApp phone check**: `PhoneFormatter.hasWhatsAppPhone(phone)` strips all non-digits (`\D`) and requires `indianTenDigits(phone).length >= 10` (taking the last 10 digits when `>= 10`, so `+91 98765 43210` and `09876543210` both pass; shorter numbers are excluded).
4. **Edge case**: eligibility checks `paymentForWeek(activeWeek.id) <= 0` rather than `LedgerCalculator.balanceDue(cust) > 0`. If `statusFilter` includes `Paid Off` rows that are still visible in the open period and have `0` paid in `activeWeek` plus a 10-digit phone, they are included unless the operator filters to `Active`.

#### 6.5.3 Wireframes

Active queue state (`total > 0 && _index < total`):

```
┌────────────────────────────────────────────────────┐
│                       ────                         │  showAppBottomSheet chrome
│ Unpaid reminder queue                          (✕) │
│ Week 2 — Step through unpaid borrowers on WhatsApp │
├────────────────────────────────────────────────────┤
│ 1 of 2 unpaid                           [ 1 sent ] │  sent pill shown only if _sentCount > 0
│ ███████████░░░░░░░░░░░                             │  AnimatedProgressBar (royalIndigo → paidBright)
│                                                    │
│ ┌────────────────────────────────────────────────┐ │  FinRouteGlassSurface (padding 15)
│ │ (RK)  Ravi Kumar                          (📞) │ │  FinRouteAvatar 42 + dialer IconButton
│ │       C001, 9876543210                         │ │
│ │ ────────────────────────────────────────────── │ │  Divider(height: 1)
│ │ Balance due                         Last week  │ │  Last week column only if prevPaid > 0
│ │ ₹ 4,500                                 ₹ 500  │ │  AppTypography.amount (18 / default)
│ └────────────────────────────────────────────────┘ │
│                                                    │
│ [    Skip    ]  [ 💬  WhatsApp & next            ] │  Row: flex 1 (secondary) + 10px + flex 2 (primary)
└────────────────────────────────────────────────────┘
```

Empty / Completed state (`total == 0 || _index >= total`):

```
┌────────────────────────────────────────────────────┐
│ ┌────────────────────────────────────────────────┐ │  FinRouteGlassSurface (padding 18)
│ │                     ( ✓ )                      │ │  FinRouteIconBadge 48 (circleCheck, paid/paidSoft)
│ │                 All caught up                  │ │  titleMedium w700 p.ink
│ │   Opened 2 WhatsApp reminder(s) in this        │ │  bodySmall p.slate, center aligned
│ │                   session.                     │ │
│ └────────────────────────────────────────────────┘ │
│ [                     Close                      ] │  FinRouteButton(expand: true) → pop()
└────────────────────────────────────────────────────┘
```

#### 6.5.4 Queue state tracking & interactions

`_UnpaidReminderQueueSheetState` holds two ephemeral local counters (reset on reopen; never persisted to Drift, `AppPreferences`, or outbox):

| Field | Init | Meaning |
|---|---|---|
| `int _index` | `0` | Current 0-based index in `unpaidCustomers`. Strictly forward-only (no Back button). |
| `int _sentCount` | `0` | Count of `WhatsApp & next` taps in this sheet session. |

Derived per build: `total = unpaidCustomers.length`, `progress = (_index + 1) / total` (starts at `1/N`, reaches `1.0` on the final item), `name = cust.name.isNotEmpty ? cust.name : cust.id`, `due = LedgerCalculator.balanceDue(cust)`, `prevPaid = cust.paymentForWeek(previousWeek?.id)`. Skipped count (`_index - _sentCount`) is not tracked or displayed explicitly.

Card & button behavior:
- **Progress header**: left label `'{index+1} of {total} unpaid'` / `'{index+1} / {total} మిగిలినవారు'` (`labelMedium w700 p.inkSecondary`); right pill (hidden while `_sentCount == 0`) `'{sent} sent'` / `'{sent} పంపారు'` (`p.paidSoft` bg, `p.paidBorder`, `AppRadii.badge`, padding 8×3, `labelSmall w700 p.paidDark`).
- **Progress bar**: `AnimatedProgressBar(value: progress, gradient: LinearGradient([AppColors.royalIndigo, AppColors.paidBright]))`.
- **Borrower identity**: `FinRouteAvatar(name, size: 42)`, display name (`titleMedium w700 p.ink`, 1 line ellipsis), subtitle `'${cust.id}, ${PhoneFormatter.digitsOnly(cust.phone)}'` (`bodySmall p.slate`).
- **Dial button** (`IconButton`, `LucideIcons.phone` 17 `p.accent` on `p.accentSoft`, tooltip `l10n.actionCall`): calls `unawaited(BorrowerActions.launchDialer(cust.phone))` → checks `PhoneFormatter.hasDialablePhone(phone)` (`>= 7` digits) and opens `tel:<digitsOnly>`. Does **not** advance `_index` and does **not** trigger haptics.
- **Amounts**: `Balance due` renders `CurrencyFormatter.formatInr(due)` (`AppTypography.amount` 18 `p.ink`); `Last week` column is omitted when `prevPaid <= 0` (`previousWeek == null` or unpaid last week), otherwise end-aligned `formatInr(prevPaid)` (`p.accent`). Note: amounts here are plain `Text` and do **not** mask under Privacy Mode.
- **Skip** (`Expanded(flex: 1)`, `FinRouteButtonVariant.secondary`): fires `HapticFeedback.selectionClick()`, increments `_index++` (leaves `_sentCount` unchanged).
- **WhatsApp & next** (`Expanded(flex: 2)`, primary `FinRouteButton`, `LucideIcons.messageCircle`): fires `HapticFeedback.lightImpact()`, calls `unawaited(BorrowerActions.launchWhatsAppReminder(context, customer: cust, prevWeek: widget.previousWeek))`, then immediately increments both `_sentCount++` and `_index++` so the next borrower is ready when the operator returns from WhatsApp.
  - Because `launchUrl` cannot detect whether the user hit Send inside WhatsApp, `_sentCount` counts *opened* chats (accurately worded in the done screen as `"Opened N WhatsApp reminder(s) in this session."`).
- **Done / empty state**: triggered identically when `unpaidCustomers` is empty (`total == 0`) or after stepping past the last borrower (`_index >= total`). `Close` (`l10n.actionClose`) pops the sheet.
- **Snackbars**: none emitted by this sheet or by `BorrowerActions.launchWhatsAppReminder` / `launchDialer`; failed URL launches silently return `false` (discarded by `unawaited`).

#### 6.5.5 WhatsApp launch flow & message composition

`BorrowerActions.launchWhatsAppReminder(context, customer: cust, prevWeek: prevWeek)` (`lib/core/utils/borrower_actions.dart`, lines 26–45):
1. Extracts `ten = PhoneFormatter.indianTenDigits(customer.phone)`. Returns `false` if `ten.length < 10`.
2. Computes `due = LedgerCalculator.balanceDue(customer)` and `prevAmt = customer.paymentForWeek(prevWeek?.id)`.
3. Suggested installment = `prevAmt > 0 ? prevAmt : due` (uses last week's paid amount as the expected installment; falls back to the full remaining balance when no prior payment exists).
4. Composes localized text via ARB `l10n.whatsappPaymentReminder(name, formatInr(installment), formatInr(due))`:
   - **EN**: `Namaste {name} garu, reminder from FinRoute: Your weekly installment of {amount} is due. Remaining loan balance: {balance}. Thank you!`
   - **TE**: `నమస్కారం {name} గారు, FinRoute నుండి రిమైండర్: మీ వారం లోన్ వాయిదా మొత్తం {amount} చెల్లించవలసి ఉంది. మిగిలిన మొత్తం బకాయి: {balance}. ధన్యవాదాలు!`
5. Launches `Uri.https('wa.me', '/91$ten', {'text': msg})` with `LaunchMode.externalApplication` (always prefixes India `+91`).

#### 6.5.6 Bilingual copy inventory

| Element | Source | English | Telugu |
|---|---|---|---|
| Sheet title | inline | `Unpaid reminder queue` | `బాకీ రిమైండర్ క్యూ` |
| Sheet subtitle | inline | `{week} — Step through unpaid borrowers on WhatsApp` | `{week} — WhatsApp లో ఒక్కొక్కరికి త్వరగా పంపండి` |
| Counter | inline | `{i} of {n} unpaid` | `{i} / {n} మిగిలినవారు` |
| Sent badge | inline | `{n} sent` | `{n} పంపారు` |
| Call tooltip | `l10n.actionCall` | `Call` | `కాల్ చేయండి` |
| Balance label | inline | `Balance due` | `మిగిలిన బాకీ` |
| Last week label | inline | `Last week` | `గత వారం` |
| Skip CTA | inline | `Skip` | `దాటవేయి` |
| Send CTA | inline | `WhatsApp & next` | `WhatsApp & తదుపరి` |
| Done heading | inline | `All caught up` | `అన్ని రిమైండర్లు పూర్తయ్యాయి` |
| Done summary | inline | `Opened {n} WhatsApp reminder(s) in this session.` | `{n} WhatsApp రిమైండర్లు తెరవబడ్డాయి.` |
| Close CTA | `l10n.actionClose` | `Close` | `మూసివేయి` |

---

### 6.6 Route Management Sheets (`route_management_sheets.dart`)

`lib/features/ledger/presentation/widgets/route_management_sheets.dart` (1,019 lines) houses **6 public modal bottom sheets** plus **1 private shared radio-card helper** (`_OptionRadioCard`). Every sheet mounts inside `showAppBottomSheet<void>` (scroll-controlled, keyboard-inset padded, safe-area aware, Normal/Glass adaptive) and writes optimistically through `LedgerCubit` (all toasts surface on `LedgerShellScreen`'s global toast listener, §6.2.5).

| Sheet class | Lines | Purpose | Outbox actionType(s) |
|---|---|---|---|
| `AddVillageSheet` | 21–127 | Add a village divider at end or top of route | `addCustomer`, optional `rowOrder` |
| `RenameVillageSheet` | 130–218 | Rename a village divider & cascade to members | `customerField` (`villageName`) |
| `AddWeekSheet` | 221–343 | Append `Week N+1` with auto `+7d` date | `addWeek` |
| `EditWeekOneDateSheet` | 346–508 | Change Week 1 date & shift all weeks by `+7d` | `weekDates` |
| `BatchArchiveRenewSheet` | 511–592 | Batch-archive Paid Off or all active borrowers | `archiveLoans` |
| `LenderProfileSheet` | 596–951 | View account/plan, edit business/lender/UPI/day/notes | `lenderProfile` (+ device-local UPI pref) |

> **Where other route actions live** (not in this file):
> - **Delete latest week**: no custom sheet — `LedgerShellScreen._confirmDeleteLatestWeek` opens `showAppConfirmDialog` and calls `LedgerCubit.deleteLatestWeek()` (§6.2.8, §6.1.7).
> - **Delete / reorder villages**: handled directly in `LedgerDirectoryTab` (Card view village action sheet `_openVillageActions` → Move up / Move down / Delete; Matrix view inline controls) calling `LedgerCubit.moveRow` and `LedgerCubit.deleteCustomerToArchive`.
> - **Rename existing week column**: not implemented in the app.
> - **Automated tests**: there are currently no dedicated widget tests for any sheet in `route_management_sheets.dart`.

**Shared private helper `_OptionRadioCard`** (lines 953–1019, used by `AddVillageSheet` and `BatchArchiveRenewSheet`): `InkWell(borderRadius: AppRadii.card)` wrapping an `AnimatedContainer(160 ms, padding: 14)` — selected: `p.accentSoft` bg + `1.5 px p.accent` border + `LucideIcons.circleDot` (18 px, `p.accent`) + `titleSmall` in `p.accentDark`; unselected: `p.surfaceInput` bg + `1 px p.rule` border + `LucideIcons.circle` (18 px, `p.slateMuted`) + `titleSmall` in `p.ink`; `bodySmall` subtitle 2 px below.

#### 6.6.1 `AddVillageSheet`

- **Entry points**:
  1. `More` tab → Quick circle actions → **Village** (`LucideIcons.mapPinPlus`).
  2. `Ledger` tab → Quick Actions ribbon → **Add village** (`l10n.actionAddVillage`).
- **Launcher**: `AddVillageSheet.show(context)` → title `l10n.actionAddVillage` (`'Add village'` / `'కొత్త గ్రామం'`), subtitle EN `'Add a village divider section to organize borrowers on your route.'` / TE `'మీ రూట్‌లో కొత్త గ్రామం విభాగాన్ని జోడించండి.'`.

```
┌────────────────────────────────────────────────────┐
│ Add village                                    (✕) │
│ Add a village divider section to organize ...      │
├────────────────────────────────────────────────────┤
│ Village name *                                     │
│ [ 📍 e.g. Rampuram                               ] │
│                                                    │
│ Placement on route                                 │
│ ╭────────────────────────────────────────────────╮ │
│ │ ◉  Add at end of route                         │ │  selected by default
│ │    Appears after existing villages             │ │
│ ╰────────────────────────────────────────────────╯ │
│ ╭────────────────────────────────────────────────╮ │
│ │ ○  Add at beginning of route                   │ │
│ │    Appears at the top of the ledger            │ │
│ ╰────────────────────────────────────────────────╯ │
│                                                    │
│ [ 📍+  Add village                               ] │  primary, expand, isLoading
└────────────────────────────────────────────────────┘
```

- **State & fields**:
  - `Village name` (`FinRouteTextField`, `requiredField: true`, `LucideIcons.mapPin`, hint EN `'e.g. Rampuram'` / TE `'ఉదా: రామపురం'`). Validation: rejects null/whitespace-only (`'Village name is required'` / `'గ్రామం పేరు తప్పనిసరి'`). No duplicate-name or length validation.
  - `Placement on route` / `స్థానం`: `_insertAtBeginning` toggled via two `_OptionRadioCard`s:
    - End (default, `false`): `'Add at end of route'` / `'రూట్ చివరలో జోడించు'` — `'Appears after existing villages'` / `'చివరి గ్రామం తర్వాత చూపబడుతుంది'`.
    - Beginning (`true`): `'Add at beginning of route'` / `'రూట్ ప్రారంభంలో జోడించు'` — `'Appears at the top of the ledger'` / `'జాబితా పైభాగంలో చూపబడుతుంది'`.
- **Submit & mutations**:
  - Validates form → `FocusScope.of(context).unfocus()` → `_saving = true` → awaits `LedgerCubit.addVillage(villageName: trim, insertAtBeginning)` → pops. No confirmation dialog.
  - Cubit creates divider `LedgerCustomer(id: 'VILLAGE-<epochMs>', isVillageDivider: true, name: trimmed, villageName: trimmed, villageId: id, rowOrder: begin ? 1 : len + 1)`, prepends or appends, commits to Drift, and enqueues:
    1. `addCustomer` (`coalesceKey: null`, label `'Add village "$trimmed"'`, `isVillageDivider: true`, `startWeekId: weeks.first.id ?? 'week_1'`).
    2. If `insertAtBeginning`: `rowOrder` (`coalesceKey: 'row-order'`, label `'Route order'`, payload `{'orderedIds': [...]}`).
  - Toast: EN `'Added village "$trimmed".'` / TE `'"$trimmed" గ్రామం జోడించబడింది.'`.

#### 6.6.2 `RenameVillageSheet`

- **Entry points**:
  1. `Ledger` tab (Cards view) → `_CollapsibleVillageHeader` overflow menu → `'Rename village'` / `'గ్రామం పేరు మార్చండి'`.
  2. `Ledger` tab (Full table / Matrix view) → tapping the village divider row's name/pencil cell (column 0).
- **Launcher**: `RenameVillageSheet.show(context, required String dividerRowId, required String currentName)` → title EN `'Rename village'` / TE `'గ్రామం పేరు మార్చండి'`, subtitle `currentName`.

```
┌────────────────────────────────────────────────────┐
│ Rename village                                 (✕) │
│ Rampuram                                           │
├────────────────────────────────────────────────────┤
│ Village name *                                     │
│ [ 📍 Rampuram                                    ] │  pre-filled with currentName
│                                                    │
│ [                     Save                       ] │  l10n.actionSave, expand, isLoading
└────────────────────────────────────────────────────┘
```

- **State & fields**: `_nameCtrl` pre-filled with `currentName`; single required `FinRouteTextField` (`l10n.tableVillageName`, `LucideIcons.mapPin`), rejects blank with EN `'Village name is required'` / TE `'గ్రామం పేరు తప్పనిసరి'`.
- **Submit & mutations**:
  - Validates → `_saving = true` → awaits `LedgerCubit.renameVillage(dividerRowId, newName: trim)` → pops (note: does not call `FocusScope.unfocus()` prior to awaiting; captures `Navigator.of(context)` beforehand).
  - Cubit no-ops silently (no emit, no outbox, no toast) if trimmed name is empty, divider is missing, or `divider.villageName == trimmed && divider.name == trimmed`.
  - Otherwise updates divider's `name` + `villageName` and cascades `villageName` locally to every following non-divider row until the next divider.
  - Outbox: single `customerField` (`coalesceKey: 'field:<divider.id>:villageName'`, label `'Rename village to "$trimmed"'`, payload `{'customerId': divider.id, 'field': 'villageName', 'value': trimmed, 'isVillageDivider': true}`); server cascades the rename.
  - Toast: EN `'Renamed village to "$trimmed".'` / TE `'గ్రామం పేరు "$trimmed" గా మారింది.'`.

#### 6.6.3 `AddWeekSheet`

- **Entry points** (5 triggers):
  1. `Collect` tab → Vault header `+` icon button.
  2. `Collect` tab → Week picker sheet footer button `'Add week'`.
  3. `Collect` tab → Empty-weeks `AppEmptyState` action button `'Add week'`.
  4. `Ledger` tab → Quick Actions ribbon → `'Add week'` (`LucideIcons.calendarPlus`).
  5. `More` tab → Quick circle actions → `'Add week'` (`LucideIcons.calendarPlus`).
- **Launcher**: `AddWeekSheet.show(context)` → title `l10n.actionAddWeek` (`'Add week'` / `'వారం చేర్చండి'`), subtitle EN `'Append the next weekly collection column.'` / TE `'వచ్చే వారం వసూలు తేదీని జోడించండి.'`.

```
┌────────────────────────────────────────────────────┐
│ Add week                                       (✕) │
│ Append the next weekly collection column.          │
├────────────────────────────────────────────────────┤
│ Week label *                                       │
│ [ 📅 Week 13                                     ] │  auto 'Week ${weeks.length + 1}'
│                                                    │
│ Collection date                                    │
│ [ 📆 30/11/2026                             📅   ] │  readOnly; tap field/icon → date picker
│                                                    │
│ [  +  Add week                                   ] │  primary, expand, isLoading
└────────────────────────────────────────────────────┘
```

- **Pre-fill logic (`initState`)**:
  - Reads full `snapshot.weeks` (including closed-period weeks): `_labelCtrl` defaults to `'Week ${weeks.length + 1}'` (editable; always English prefix).
  - `_dateCtrl` defaults to `WeekDateUtils.formatDmy(suggestedDate)` where `suggestedDate` = `DateTime(last.year, last.month, last.day + 7)` when `weeks.isNotEmpty` and `WeekDateUtils.parseFlexibleDate(weeks.last.date)` succeeds, else `DateTime.now()`.
- **Fields & validation**:
  - `Week label` / `వారం పేరు`: `requiredField: true`, `LucideIcons.calendarRange`. Validator rejects empty (`'Week label is required'` / `'వారం పేరు తప్పనిసరి'`).
  - `Collection date` / `వసూలు తేదీ`: `readOnly: true`, `LucideIcons.calendar` prefix + `LucideIcons.calendarDays` suffix `IconButton`, both field tap and icon tap open Material `showDatePicker(initialDate: parseFlexibleDate(_dateCtrl.text) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035))` and format the picked date as `DD/MM/YYYY`. No explicit validator.
- **Submit & mutations**:
  - Validates → unfocuses → `_saving = true` → awaits `LedgerCubit.addWeek(label: trim, date: trim)` → pops.
  - Cubit appends `LedgerWeek(id: 'week_<epochMs>', colIndex: weeks.length + 1, label, date)` and selects it as **both** `selectedCollectWeekId` and `selectedCashWeekId`.
  - Outbox: `addWeek` (`coalesceKey: null`, label `'Add column "<label>"'`, payload `{'week': {'id', 'label', 'date', 'colIndex'}}`). Server executor converts `date` via `WeekDateUtils.toIsoDate` (fallback today ISO) and upserts into `weeks`.
  - Toast: EN `'Added <label>.'` / TE `'<label> జోడించబడింది.'`.

#### 6.6.4 `EditWeekOneDateSheet`

- **Entry points**:
  1. `More` tab → Route tools → `'Edit Week 1 date'` (`LucideIcons.calendarDays`).
  2. `Ledger` tab (Full table / Matrix view) → tapping the **Week 1** column header (`col == 3 && !hasClosedPeriods`).
- **Launcher**: `EditWeekOneDateSheet.show(context)` → title EN `'Edit Week 1 date'` / TE `'వారం 1 తేదీని మార్చండి'`, subtitle EN `'All following weeks automatically shift by +7 days.'` / TE `'మిగిలిన అన్ని వారాల తేదీలు +7 రోజుల చొప్పున స్వయంచాలకంగా మారతాయి.'`.

```
Unlocked (!hasClosedPeriods):                        Locked (hasClosedPeriods):
┌──────────────────────────────────────────────────┐ ┌──────────────────────────────────────────────────┐
│ Edit Week 1 date                             (✕) │ │ Edit Week 1 date                             (✕) │
│ All following weeks automatically shift by +7... │ │ All following weeks automatically shift by +7... │
├──────────────────────────────────────────────────┤ ├──────────────────────────────────────────────────┤
│ ┌──────────────────────────────────────────────┐ │ │ ┌──────────────────────────────────────────────┐ │
│ │ 📅  Week 1 start date                     ✎ │ │ │ │ Week dates are locked once a 4-month period  │ │
│ │     01/11/2026                               │ │ │ │ has been closed.                             │ │
│ └──────────────────────────────────────────────┘ │ │ └──────────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────────┐ │ └──────────────────────────────────────────────────┘
│ │ Preview (4 weeks): 01/11/2026 → 22/11/2026   │ │  (preview banner only when weeks > 1)
│ └──────────────────────────────────────────────┘ │
│ [                     Save                     ] │
└──────────────────────────────────────────────────┘
```

- **State & locked guard**:
  - `initState` parses `weeks.first.date` via `WeekDateUtils.parseFlexibleDate` (fallback `DateTime.now()`).
  - Watches `LedgerCubit` live. If `state.hasClosedPeriods`, hides the picker and Save button entirely and renders an amber notice (`AppColors.waitingSoft` / `waitingBorder` / `waitingDark`, padding 14, `AppRadii.card`): EN `'Week dates are locked once a 4-month period has been closed.'` / TE `'కాలం ముగించిన తర్వాత వారం తేదీలను మార్చలేము.'`.
- **Unlocked controls**:
  - **Date card** (`InkWell` → `showDatePicker(firstDate: 2020, lastDate: 2035)`): `p.surfaceInput`, `AppRadii.card`, border `glassBorder`/`ruleStrong`, `LucideIcons.calendarDays` (19, `p.accent`), `'Week 1 start date'` / `'వారం 1 తేదీ'` (`labelSmall`), `WeekDateUtils.formatDmy(_selectedDate)` (`titleMedium`), trailing `LucideIcons.pencil` (16, `AppColors.slate`).
  - **Cascade preview** (shown only if `previewDates.length > 1`, computed with `WeekDateUtils.recalculateWeeklyDates(_selectedDate, weeks.length.clamp(1, 52))`): `AppColors.routeBlueSoft` box (`padding: 12`, `AppRadii.input`), `bodySmall w600 AppColors.routeBlueDark`: EN `'Preview ({n} weeks): {first} → {last}'` / TE `'వారాలు 1–{n}: {first} → {last}'`. (Note: preview clamps display at 52 weeks; the actual cubit call recalculates all `weeks.length` entries. Also note the amber/blue preview boxes use static `AppColors` light constants rather than dark-adaptive `context.palette` tokens.)
- **Submit & mutations**:
  - `Save` (`l10n.actionSave`, no confirm dialog) → awaits `LedgerCubit.recalculateWeekOneDate(_selectedDate)` → pops.
  - Cubit guards `hasClosedPeriods` (toast EN `'Week dates are fixed once a period has been closed.'` / TE `'కాలం ముగిసిన తర్వాత వారం తేదీలను మార్చలేము.'`) and `weeks.isEmpty` (silent no-op).
  - Replaces `date` on every week using `WeekDateUtils.recalculateWeeklyDates(newDate, weeks.length)`, emits, and enqueues `weekDates` (`coalesceKey: 'week-dates'`, label `'Week dates'`, payload `{'weeks': [{id, colIndex, label, date}, ...]}`).
  - Toast: EN `'Updated Week 1 to {firstDate}.'` / TE `'వారం 1 తేదీ {firstDate} కు మారింది.'`.

#### 6.6.5 `BatchArchiveRenewSheet`

- **Entry points**:
  1. `More` tab → Route tools → `'Archive & renew'` (`l10n.actionArchiveRenew`, `LucideIcons.refreshCw`).
  2. `Ledger` tab → Quick Actions ribbon → `'Archive & renew'` (`l10n.actionArchiveRenew`, `LucideIcons.refreshCw`).
- **Launcher**: `BatchArchiveRenewSheet.show(context)` → title `l10n.actionArchiveRenew` (`'Archive & renew'` / `'ఆర్కైవ్ & పునరుద్ధరణ'`), subtitle EN `'Move completed or all active loans into Loan Archive.'` / TE `'పూర్తయిన లోన్‌లను ఆర్కైవ్‌లోకి తరలించండి.'`.
  - **Scope note**: despite the label "Archive & renew", this sheet only performs **batch archiving** (moving loans to `Loan Archive`); loan renewal is per-borrower via `RenewLoanSheet`.

```
┌────────────────────────────────────────────────────┐
│ Archive & renew                                (✕) │
│ Move completed or all active loans into Loan Ar... │
├────────────────────────────────────────────────────┤
│ ╭────────────────────────────────────────────────╮ │
│ │ ◉  Archive Paid Off only (3)                   │ │  default selected (_paidOffOnly = true)
│ │    Archives borrowers with ₹ 0 balance remain… │ │
│ ╰────────────────────────────────────────────────╯ │
│ ╭────────────────────────────────────────────────╮ │
│ │ ○  Archive all active customers (15)           │ │
│ │    Saves every active customer snapshot into … │ │
│ ╰────────────────────────────────────────────────╯ │
│                                                    │
│ [                    Confirm                     ] │  disabled when selected option count == 0
└────────────────────────────────────────────────────┘
```

- **Live counts**: watches `LedgerCubit`; filters non-divider, non-archived customers:
  - `paidOffCount`: `LedgerCalculator.balanceDue(c) <= 0`
  - `totalCount`: all active (non-divider, non-archived) customers
- **Options (two `_OptionRadioCard`s)**:
  1. `_paidOffOnly == true` (default): EN `'Archive Paid Off only ($paidOffCount)'` / TE `'చెల్లింపు పూర్తయినవి మాత్రమే ($paidOffCount)'` — subtitle EN `'Archives borrowers with ₹ 0 balance remaining'` / TE `'బ్యాలెన్స్ ₹ 0 ఉన్న కస్టమర్లు మాత్రమే ఆర్కైవ్ అవుతారు'`.
  2. `_paidOffOnly == false`: EN `'Archive all active customers ($totalCount)'` / TE `'అందరు యాక్టివ్ కస్టమర్లు ($totalCount)'` — subtitle EN `'Saves every active customer snapshot into Loan Archive'` / TE `'మొత్తం ప్రస్తుత జాబితాను ఆర్కైవ్‌లో సేవ్ చేస్తుంది'`.
- **Disabled state, submit & mutations**:
  - `Confirm` (`l10n.actionConfirm`, `expand: true`, `isLoading: _saving`) sets `onPressed: null` when `(_paidOffOnly ? paidOffCount == 0 : totalCount == 0)`.
  - **No secondary confirmation dialog** (executes immediately on tap; individual loans can be restored later from Loan Archive).
  - Calls `LedgerCubit.batchArchive(paidOffOnly: _paidOffOnly)` → pops.
  - Cubit snapshots matching customers into `ArchivedLoan` (`id: 'ARC-<epochMs>-<cid>'`, `status: paidOff ? 'Paid Off' : 'Active'`, `reason: paidOff ? 'Loan Completed / Paid Off' : 'Batch Archived'`, `dateArchived: formatDmy(now)`), marks those customer rows `isArchived: true`, prepends to `snapshot.archive`, and enqueues one `archiveLoans` (`coalesceKey: null`, label `'Archive {n} loan(s)'`, payload `{'loans': [...]}`).
  - Defensive empty toast: EN `'No eligible customers to archive.'` / TE `'ఆర్కైవ్ చేయడానికి అర్హులైన కస్టమర్లు లేరు.'`. Success toast: EN `'Archived {n} loan(s).'` / TE `'{n} లోన్లు ఆర్కైవ్ చేయబడ్డాయి.'`.

#### 6.6.6 `LenderProfileSheet`

- **Entry points**:
  1. `More` tab → Vault profile card (entire card / `[✎ Edit]` chip).
  2. `More` tab → Preferences & account → `'Lender details'` (`l10n.actionLenderDetails`, `LucideIcons.store`).
  3. `Ledger` tab → Quick Actions ribbon → `'Lender details'` (`l10n.actionLenderDetails`, `LucideIcons.store`).
- **Launcher**: `LenderProfileSheet.show(context, required String accountEmail, int? subscriptionExpiresAtMs)` → title `l10n.actionLenderDetails` (`'Lender details'` / `'లెండర్ వివరాలు'`), subtitle `accountEmail`.

```
┌────────────────────────────────────────────────────┐
│ Lender details                                 (✕) │
│ partner@route.in                                   │
├────────────────────────────────────────────────────┤
│ ┌────────────────────────────────────────────────┐ │  Account/plan card (if email or plan present;
│ │ Account email                                  │ │  amber waitingSoft/Border when daysLeft <= 7)
│ │ partner@route.in                               │ │
│ │ ────────────────────────────────────────────── │ │
│ │ Subscription plan              [ 💬 Renew now ]│ │  Renew button shown when daysLeft <= 14
│ │ Ends 25/12/2026                                │ │
│ └────────────────────────────────────────────────┘ │
│ Business name *                                    │
│ [ 🏪 Sri Lakshmi Finance                         ] │
│ Lender / owner name                                │
│ [ 👤 Venkat Rao                                  ] │
│ Mobile number                                      │
│ [ 📞 9876543210                                  ] │
│ UPI ID (for QR collect)                            │
│ [ ⊞ yourname@okaxis                              ] │  device-local AppPreferences only
│ Collection day                                     │
│ [Weekly] [■Sunday■] [Monday] [Tuesday] [Wednesday] │  9 animated gradient/pill chips (Wrap)
│ [Thursday] [Friday] [Saturday] [Daily]             │
│ Route / office notes                               │
│ ┌────────────────────────────────────────────────┐ │  maxLines: 3
│ │ Optional route schedule or office details      │ │
│ └────────────────────────────────────────────────┘ │
│ [                     Save                       ] │  l10n.actionSave, expand, isLoading
└────────────────────────────────────────────────────┘
```

- **Account & subscription overview card** (omitted only if `accountEmail.isEmpty && (subscriptionExpiresAtMs == null || subscriptionExpiresAtMs <= 0)`):
  - `daysLeft` = local calendar-day difference between `DateTime.fromMillisecondsSinceEpoch(expMs)` and today (date-only).
  - Highlighted with `p.waitingSoft` / `p.waitingBorder` and `p.waitingDark` date text when `daysLeft <= 7`; otherwise `p.surfaceInput` / `glassBorder` or `rule` / `p.ink`.
  - Labels: `l10n.lenderAccountEmail` (`'Account email'` / `'ఖాతా ఇమెయిల్'`), `l10n.lenderSubscriptionPlan` (`'Subscription plan'` / `'సబ్‌స్క్రిప్షన్ ప్లాన్'`), `l10n.lenderPlanEnds(formatDmy(expDate))` (`'Ends {date}'` / `'ముగింపు తేదీ: {date}'`).
  - **Renew now button** (shown when `daysLeft != null && daysLeft <= 14` — wider 14-day window than the shell banner's 7-day window): `FinRouteButton(label: l10n.planRenewNow "Renew now" / "ఇప్పుడే పునరుద్ధరించండి", icon: LucideIcons.messageCircle, variant: secondary, compact: true)` → launches `https://wa.me/918978388567?text=Hello FinRoute Support, I would like to renew the plan for <businessCtrl> (<accountEmail>, ends <DD/MM/YYYY>).` (`LaunchMode.externalApplication`).
- **Fields & validation**:

| Field | Label (EN / TE) | Init source | Keyboard / icon | Validation |
|---|---|---|---|---|
| Business name | `Business name` / `వ్యాపార పేరు` (`requiredField: true`) | `lenderProfile.businessName` | default / `store` | Required (non-empty after trim): `'Business name is required'` / `'వ్యాపార పేరు తప్పనిసరి'` |
| Lender / owner name | `Lender / owner name` / `యజమాని / లెండర్ పేరు` | `lenderProfile.lenderName` | default / `user` | Optional (none) |
| Mobile number | `l10n.tableMobileNumber` (`Mobile number` / `ఫోన్ నంబర్`) | `lenderProfile.phone` | `TextInputType.phone` / `phone` | Optional (none) |
| UPI ID | `UPI ID (for QR collect)` / `UPI ID (QR వసూలు కోసం)` | `AppPreferences.getOperatorUpiId(_upiEmailKey)` | `TextInputType.emailAddress` / `qrCode`, hint `'yourname@okaxis'` | Optional; if non-empty must pass `UpiPaymentUri.isValidUpiId`: no spaces + `^[a-zA-Z0-9._-]{2,}@[a-zA-Z0-9.-]{2,}$`. Error: `'Enter a valid UPI ID (e.g. name@upi)'` / `'సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi)'` |
| Collection day | `Collection day` / `వసూలు రోజు` | `lenderProfile.collectionDay` if in list, else `'Sunday'` | 9-chip `Wrap` | Always valid (single-select; selected = `primaryActionGradient` + `pillShadow` + white w700) |
| Notes | `Route / office notes` / `రూట్ / ఆఫీస్ నోట్స్` | `lenderProfile.notes` | `maxLines: 3`, hint `'Optional route schedule or office details'` / `'ఐచ్ఛిక గమనికలు'` | Optional (none) |

- **Collection day canonical values → Telugu labels**: `'Weekly'` (`వారానికి ఒకసారి`), `'Sunday'` (`ఆదివారం`), `'Monday'` (`సోమవారం`), `'Tuesday'` (`మంగళవారం`), `'Wednesday'` (`బుధవారం`), `'Thursday'` (`గురువారం`), `'Friday'` (`శుక్రవారం`), `'Saturday'` (`శనివారం`), `'Daily'` (`ప్రతి రోజు`).
- **Dual persistence on Save** (`_save()`):
  1. Validates form → unfocuses → `_saving = true`.
  2. **Device-local UPI storage**: if `sl.isRegistered<AppPreferences>()`, saves `_upiCtrl.text.trim()` via `AppPreferences.setOperatorUpiId(_upiEmailKey, ...)` under `SharedPreferences` key `finroute_upi_id_<lowercased_email_or_default>`. **Important**: UPI ID is **not** part of `LenderProfile`, is **not** persisted to Drift, and is **not** synced to Supabase `tenant_settings` (re-installing or switching phones requires re-entering it, or setting it inline in `UpiQrSheet`).
  3. **Synced profile storage**: calls `LedgerCubit.saveLenderProfile(LenderProfile(businessName, lenderName, phone, collectionDay, notes))` (all trimmed) → emits immediately (refreshes shell/Collect/More `businessName` and collection-day pill), updates `AppPreferences.writeLenderProfileCache(tenantEmail, profile.toJson())`, commits snapshot to Drift, and enqueues outbox `lenderProfile` (`coalesceKey: 'lender-profile'`, label `'Lender profile'`, payload `{businessName, lenderName, phone, collectionDay, notes}`; executor writes `tenant_settings` with `collection_day` fallback `'Weekly'`).
  4. Toast: EN `'Lender details saved.'` / TE `'లెండర్ వివరాలు సేవ్ అయ్యాయి.'`. Pops sheet.

---

### 6.7 Week Date Utilities & Route Summary Formatter

Two pure `abstract final` utility classes in `lib/core/utils/` shared across the shell, Collect tab, outbox executors, exports, and period closing.

#### 6.7.1 `WeekDateUtils` (`lib/core/utils/week_date_utils.dart`, 106 lines)

Matches the FinRoute web app's date conventions: **`DD/MM/YYYY`** for UI display/input and **`YYYY-MM-DD`** for Supabase `date` columns, export filename slugs, and preference keys. Tests: `test/core/utils/week_date_utils_test.dart` (62 lines, 5 test cases).

**Regex patterns**:
```dart
static final RegExp _dmyRegex = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$');
static final RegExp _ymdRegex = RegExp(r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})$');
```

**Public API**:

| Method signature | Behavior & math | Edge cases & examples |
|---|---|---|
| `DateTime? parseFlexibleDate(String? raw)` | Returns `null` for null/blank. Trims string, tries `_dmyRegex` (day-first), then `_ymdRegex` (year-first); both build local `DateTime(y, m, d)` and verify round-trip `dt.year == y && dt.month == m && dt.day == d` to reject calendar overflows. Falls back to `DateTime.tryParse(trimmed)` for full ISO-8601 timestamps. | `'01/11/2026'`, `'23-11-2026'`, `'2026-11-30'` all parse; `'31/02/2026'`, `'not-a-date'`, `''`, `null` → `null`. Always day-first (`DD/MM`), never US `MM/DD`. Regex allows mixed `-`/`/` separators (e.g. `1-2/2026`). Fallback `DateTime.tryParse` returns UTC if `Z` suffix is present. |
| `String formatDmy(DateTime date, {String separator = '/'})` | Zero-pads `day` and `month` to 2 digits → `'$dd$separator$mm$separator${date.year}'`. | `formatDmy(DateTime(2026, 6, 7))` → `'07/06/2026'`; `separator: '-'` → `'07-06-2026'`. Year is unpadded. |
| `String formatIsoDate(DateTime date)` | Zero-pads `day` and `month` to 2 digits → `'${date.year}-$mm-$dd'`. | `formatIsoDate(DateTime(2026, 11, 1))` → `'2026-11-01'`. Used for Supabase writes, plan-dismiss key, and export filenames. |
| `String? toIsoDate(String? raw)` | `parseFlexibleDate(raw)` → `null` if invalid, else `formatIsoDate(parsed)`. | `'14/06/2026'` → `'2026-06-14'`; invalid → `null`. Used by `outbox_executors.dart` and `period_close_service.dart`. |
| `String toDisplayDate(String? raw)` | `parseFlexibleDate(raw)` → `''` (empty string, never null) if invalid, else `formatDmy(parsed)`. | `'2026-06-14'` → `'14/06/2026'`; `null`/bad → `''`. Used by `TenantLedgerRemoteDataSource` on cloud pull. |
| `List<String> recalculateWeeklyDates(DateTime weekOneDate, int count)` | `List.generate(count, (i) => formatDmy(DateTime(y, m, d + i * 7)))`. Uses calendar constructor arithmetic (DST-safe; handles month/year/leap-year rollover). | `(DateTime(2026, 11, 1), 4)` → `['01/11/2026', '08/11/2026', '15/11/2026', '22/11/2026']`. `count == 0` → `[]`; negative `count` throws `RangeError`. |
| `DateTime addMonthsClamped(DateTime date, int months)` | `targetYear = y + ((m - 1 + months) ~/ 12)`, `targetMonth = ((m - 1 + months) % 12) + 1`, `lastDay = DateTime(targetYear, targetMonth + 1, 0).day`, `clampedDay = min(d, lastDay)` → local `DateTime(targetYear, targetMonth, clampedDay)` (time stripped to `00:00`). | `(2026-01-31, 1)` → `2026-02-28`; `(2024-01-31, 1)` → `2024-02-29`; `(2026-10-31, 4)` → `2027-02-28`. Designed for positive `months` (`periodMonths = 4` in `LedgerCalculator.computePeriodDue`); Dart truncating `~/` means negative `months` across a year boundary is unsupported. |
| `DateTime nextSundayMidnight(DateTime from)` | Strips time to `startOfDay = DateTime(y, m, d)`; `daysUntilSunday = DateTime.sunday - startOfDay.weekday` (`7 - weekday`); `offset = daysUntilSunday <= 0 ? daysUntilSunday + 7 : daysUntilSunday`; returns `startOfDay.add(Duration(days: offset))`. Strictly in the future (`1..7` days ahead). | Tue `2026-12-08 14:30` → Sun `2026-12-13 00:00`; Sun `2026-12-13 09:00` → Sun `2026-12-20 00:00`. Used by `LedgerCubit.snoozePeriodReminder()`. |

#### 6.7.2 `RouteSummaryFormatter` (`lib/core/utils/route_summary_formatter.dart`, 140 lines)

Pure bilingual plain-text formatter and native OS share launcher for the 1-tap End-of-Day Route Collection Summary. Tests: `test/core/utils/route_summary_formatter_test.dart` (109 lines, 2 test cases covering multi-village EN and TE output).

**Entry points (2)**:
1. `Collect` tab (`QuickCollectTab`) → Vault header top-right share icon button (`LucideIcons.share2`).
2. `More` tab (`_MoreTab`) → Reports & exports → `Share route summary` / `రోజువారీ వసూలు సారాంశం` featured card (`WA` / `షేర్` tag).

Both callers pass `customers: state.openPeriodExportCustomers` (full open-period list, intentionally bypassing active Collect/Ledger search, status, and village filters), `activeWeek: state.activeCollectWeek`, `kpis: state.kpis`, and `generalLabel: l10n.quickCollectGeneral`.

**Public API**:

1. **`buildSummary`**:
   ```dart
   static String buildSummary({
     required String businessName,
     required LedgerWeek? activeWeek,
     required List<VillageSection> sections,
     required LedgerKpis kpis,
     required bool isTelugu,
   })
   ```
   - Aggregates `weekCollected` (`sum(sec.weekCollected)`), `totalCount` (`sum(sec.customers.length)`), `paidCount` (customers with `activeWeek != null && c.paymentForWeek(activeWeek.id) > 0`), and `pendingCount = (totalCount - paidCount).clamp(0, totalCount)`.
   - `weekLabel`:
     - `activeWeek == null` → `WeekDateUtils.formatDmy(DateTime.now())`
     - `activeWeek.date.isNotEmpty` → `'${activeWeek.label} (${activeWeek.date})'`
     - else → `activeWeek.label`
   - Village breakdown block is included **only when `sections.length > 1`** (omitted for single-section or empty routes).
   - Every currency figure uses `CurrencyFormatter.formatInr(...)` (whole rupees, Indian `en_IN` grouping, `₹ ` prefix, `- ₹ ` for negative net cash). Horizontal rule is 20 × `─` (`U+2500`). Final line uses `buf.write` (no trailing newline).

2. **`shareSummary`**:
   ```dart
   static Future<void> shareSummary({
     required String businessName,
     required LedgerWeek? activeWeek,
     required List<LedgerCustomer> customers,
     required LedgerKpis kpis,
     required String generalLabel,
     required bool isTelugu,
   })
   ```
   - Calls `LedgerCalculator.groupByVillage(customers: customers, selectedWeekId: activeWeek?.id, generalLabel: generalLabel)`, formats via `buildSummary(...)`, and triggers the OS share sheet via `SharePlus.instance.share(ShareParams(text: text, subject: isTelugu ? '$businessName వసూలు సారాంశం' : '$businessName Collection Summary'))`.
   - Uses `share_plus` (not a `wa.me` link) so operators can share into any WhatsApp group, partner chat, SMS, or clipboard.

**Exact formatted output templates (concrete examples matching unit tests)**:

English (`isTelugu: false`):
```text
📊 Sunday Collect — Collection Summary
📅 Week 2 (14/06/2026)
────────────────────
✅ Collected this week: ₹ 1,800
👥 Paid: 2 / 3 (1 pending)

📍 By village:
• Rampuram: ₹ 1,000 (1/2 paid)
• Kothapeta: ₹ 800 (1/1 paid)

💼 Portfolio totals:
• Balance due: ₹ 21,200
• Net cash in hand: ₹ 4,800
• Active loans: 3 | Paid off: 0
```

Telugu (`isTelugu: true`):
```text
📊 Sunday Collect — వసూలు సారాంశం
📅 Week 2 (14/06/2026)
────────────────────
✅ ఈ వారం వసూలు: ₹ 1,800
👥 చెల్లించినవారు: 2 / 3 (1 మిగిలాయి)

📍 గ్రామాల వారీగా:
• Rampuram: ₹ 1,000 (1/2)
• Kothapeta: ₹ 800 (1/1)

💼 మొత్తం ఖాతా స్థితి:
• మిగిలిన బాకీ: ₹ 21,200
• చేతిలో నగదు: ₹ 4,800
• యాక్టివ్ లోన్లు: 3 | పూర్తయినవి: 0
```
*(Subtle EN vs TE template difference: English village lines render `({vPaid}/{n} paid)` while Telugu omits a trailing word and renders `({vPaid}/{n})`.)*

**Privacy & optional-field behavior**:
- **No Privacy Mode masking**: `RouteSummaryFormatter` is decoupled from `PrivacyCubit`; sharing while Privacy Mode (`Totals masked`) is active still emits real, unmasked `₹` figures.
- **No borrower PII**: includes only aggregate counts, village names, and totals — never individual borrower names, IDs, or mobile numbers.
- **Optional fields**: `activeWeek == null` falls back to today's `DD/MM/YYYY` with `0` paid/collected; blank `activeWeek.date` omits `(...)`; `sections.length <= 1` omits the village block; `businessName` is pre-resolved by `LedgerShellScreen` (`lenderProfile.businessName` → `session.displayBusinessName` → `l10n.appTitle`).

---

## 7. Features: Ledger Directory, Customers & Weekly Cash

This section covers the **Ledger** tab (`LedgerDirectoryTab`), its two display modes (village **Cards** and the 2D sticky **Full table**), every customer sheet (add/edit, renew, delete, quick detail, UPI QR), the shared borrower action helpers (call / WhatsApp / receipts / long-press menu), the formatters, and the **Cash** tab (`WeeklyCashTab`: weekly settlement + Cash book).

Source files:

| File | Lines | Role |
|---|---|---|
| `lib/features/ledger/presentation/widgets/ledger_directory_tab.dart` | 2795 | Ledger tab: KPI panel, trend chart, quick actions, filters, village cards, Full table |
| `lib/core/widgets/ruled_summary_panel.dart` | 337 | KPI summary panel (`RuledSummaryPanel`) |
| `lib/core/widgets/aurora_widgets.dart` (L520–1009) | – | `WeeklyCollectionTrendCard` (fl_chart line) and `CashFlowOverviewChart` (fl_chart bars) |
| `lib/features/customers/presentation/widgets/customer_form_sheets.dart` | 822 | `AddEditCustomerSheet`, `RenewLoanSheet`, `DeleteCustomerSheet` |
| `lib/features/customers/presentation/widgets/customer_quick_sheet.dart` | 897 | `CustomerQuickSheet` (borrower detail sheet) |
| `lib/features/customers/presentation/widgets/upi_qr_sheet.dart` | 430 | `UpiPaymentUri` and `UpiQrSheet` |
| `lib/core/utils/borrower_actions.dart` | 219 | `BorrowerActions`: dialer, WhatsApp reminder/receipt, copy phone, long-press menu |
| `lib/core/utils/formatters.dart` | 72 | `CurrencyFormatter`, `PhoneFormatter` |
| `lib/features/cash/presentation/widgets/weekly_cash_tab.dart` | 1072 | `WeeklyCashTab` (settlement form and Cash book) |
| `lib/features/ledger/presentation/widgets/route_management_sheets.dart` (L510–592) | – | `BatchArchiveRenewSheet` (opened from the Ledger quick actions) |
| `test/features/customers/upi_qr_sheet_test.dart` | 124 | UPI URI and QR sheet tests |

Conventions used below:
- `p` = `context.palette` (theme palette: `ink`, `inkSecondary`, `slate`, `slateMuted`, `accent`, `accentSoft`, `accentDark`, `paid`, `paidSoft`, `paidDark`, `paidBorder`, `waiting`, `waitingSoft`, `waitingDark`, `danger`, `dangerSoft`, `dangerDark`, `dangerBorder`, `violet`, `villageTint`, `villageText`, `surface`, `surfaceSubtle`, `surfaceInput`, `canvas`, `rule`, `ruleStrong`, `glassSurface`, `glassBorder`, `isGlass`, `isDark`, `cardShadow`). Static colours come from `AppColors` (`vaultDark`, `vaultSurface`, `vaultBorder`, `vaultMuted`, `vaultSky`, `vaultEmerald`, `royalIndigo`, `paidBright`, `auroraCyan`, `goldMid`, `goldHighlight`, `champagneLight`, `primaryActionGradient`, `pillShadow`, `heroShadow`, `goldBarGradient`, …).
- Telugu/English inline strings are written as **EN / TE**. Strings from ARB files are cited as `l10nKey` = "English" / "Telugu".
- `₹` amounts are always rendered with `CurrencyFormatter.formatInr` (whole rupees, Indian grouping, e.g. `₹ 12,01,700`) unless noted.
- All sheets open through the shared `showAppBottomSheet<T>(context:, title:, subtitle:, builder:)` modal (see the shared components section). All pickers use `showFinRouteActionSheet` / `FinRoutePickerField` with `FinRoutePickerOption(value, label, subtitle?, icon?, iconColor?, iconBg?, dotColor?, isDestructive?)`.

### 7.1 Ledger tab overview & modes

#### 7.1.1 Purpose and entry

`LedgerDirectoryTab` is the first tab of `LedgerShellScreen` (index 0). It's the portfolio overview and route directory. Two display modes are driven by `LedgerState.ledgerViewMode` (`enum LedgerViewMode { cards, matrix }`, default `cards`):

- **Cards** (`LedgerViewMode.cards`): a scrolling page with the KPI panel, weekly trend chart, quick-action ribbon, controls, then collapsible village groups of borrower rows.
- **Full table** (`LedgerViewMode.matrix`): a compact quick-action ribbon and controls pinned at the top, then a 2D sticky-header spreadsheet that fills the rest of the screen.

The widget is a `StatefulWidget` with only **local UI state**:

```dart
final TextEditingController _searchCtrl = TextEditingController();
final Set<String> _collapsedVillages = {}; // section ids (cards) / divider rowIds (table)
```

Everything else comes from `BlocBuilder<LedgerCubit, LedgerState>`.

#### 7.1.2 Constructor (callbacks wired by the shell)

All navigation is delegated to the shell through callbacks:

| Parameter | Type | Shell wiring (`ledger_shell_screen.dart`) |
|---|---|---|
| `onOpenCustomerSheet` | `ValueChanged<LedgerCustomer>` | `_openCustomerQuickSheet` → `CustomerQuickSheet.show` (§7.7) |
| `onOpenAddCustomer` | `void Function({String? villageRowId, String? villageName})` | `_openAddCustomer` → `AddEditCustomerSheet.showAdd` (§7.6) |
| `onOpenEditCustomer` | `ValueChanged<LedgerCustomer>` | `AddEditCustomerSheet.showEdit(context, customer: c)` |
| `onOpenRenewCustomer` | `ValueChanged<LedgerCustomer>` | `RenewLoanSheet.show(context, customer: c)` |
| `onOpenDeleteCustomer` | `ValueChanged<LedgerCustomer>` | `DeleteCustomerSheet.show(context, customer: c)` |
| `onOpenEditWeekOneDate` | `VoidCallback` | `EditWeekOneDateSheet.show(context)` |
| `onOpenAddVillage` | `VoidCallback` | `AddVillageSheet.show(context)` |
| `onOpenAddWeek` | `VoidCallback` | `AddWeekSheet.show(context)` |
| `onOpenBatchArchive` | `VoidCallback` | `BatchArchiveRenewSheet.show(context)` (§7.5.3) |
| `onOpenArchive` / `onOpenHistory` / `onOpenPeriods` / `onOpenLenderProfile` / `onOpenGuide` | `VoidCallback` | Loan archive, change history, periods, lender profile, guide (other sections) |
| `onExportPdf` / `onExportCsv` / `onExportBackup` | `VoidCallback` | `_runExport('pdf'|'csv'|'backup', …)` via `LedgerExportService` |
| `onJumpToCashWeek` | `ValueChanged<String>` | `cubit.selectCashWeek(weekId); _selectTab(2);` (jumps to Cash tab) |
| `busyExportKey` | `String?` | `'pdf'`, `'csv'` or `'backup'` while that export runs (chip shows a spinner) |
| `scrollController` | `ScrollController?` | Per-tab controller (used for scroll-to-top on tab re-tap). Only attached in Cards mode. |

#### 7.1.3 Derived state used

From `LedgerState` (all `late final` memoised getters):

- `kpis` → `LedgerCalculator.computeKpis(snapshot.customers, fullReconciliation)` (§7.2).
- `openWeeks` → `LedgerCalculator.openPeriodWeeks(weeks, periods)`: only the weeks after the last closed period's `endCol` (all weeks if no periods).
- `filteredCustomers` → `LedgerCalculator.filterCustomers(...)` using `searchQuery`, `statusFilter`, `villageFilter`, `hasClosedPeriods`. Rules:
  - Village dividers are kept if `villageFilter == 'all'` or matches their `rowId`, and (if a query exists) if the divider's `villageName`/`name` contains the query.
  - Borrowers under a non-selected village are skipped; archived (`isArchived`) skipped.
  - Status filter: `active` keeps `statusOf == 'Active'`; `paidOff` keeps `'Paid Off'`.
  - Query (lower-cased, trimmed) must match `name`, `phone`, `id` or `villageName` (substring).
  - When closed periods exist, a paid-off borrower is hidden unless they have a non-zero payment in an open week, or `renewedAtWeek` is an open week.
- `villages` → `extractVillages(customers)`: `VillageOption(rowId, id, name)` for each divider in ledger order (`name` falls back to `name` then `'Village'`).
- `activeCollectWeek` (selected collect week or last open week), `previousCollectWeek` (week before it in *all* weeks), `openReconciliation` (reconciliation restricted to open weeks; `rollingCash` is still the full value), `hasClosedPeriods`, `reorderMode`, `snapshot.archive.length`.

`hasFilter` = query non-blank OR status ≠ all OR village ≠ `'all'`. When true, `visibleBorrowerRowIds` = the rowIds of non-divider rows in `filtered`; this list is passed to `moveRow` so ↑/↓ swaps with the *visible* neighbour (§7.5).

The search controller is kept in sync with the cubit on every build: if `_searchCtrl.text != state.searchQuery`, the controller value is replaced and the caret placed at the end.

#### 7.1.4 Loading state

If `state.isInitialLoading && state.snapshot.isEmpty` → `const LedgerSkeletonView()` (shimmer skeleton, shared widget). Applies to both modes.

#### 7.1.5 Cards-mode layout

```
┌──────────────────────────────────────────────┐
│ RefreshIndicator (accent) → refreshFromCloud │
│ ┌──────────────────────────────────────────┐ │ ← padding 16,10,16,10
│ │ RuledSummaryPanel (KPI vault + 2×2 grid) │ │   §7.2
│ └──────────────────────────────────────────┘ │
│ ┌──────────────────────────────────────────┐ │ ← only if ≥2 computed weeks
│ │ WeeklyCollectionTrendCard (line chart)   │ │   padding 16,0,16,10
│ └──────────────────────────────────────────┘ │
│ [+Add customer][Add week][Add village][Arch…]→│ ← quick-action ribbon, h=44, h-scroll
│ [ Cards | Full table ]  [⇅]  [≡ All statuses ⇕]│ ← controls row, h=36
│ [🔍 Search customer (తెలుగు / Eng), phone, ID… ✕]│ ← h=40
│ [All villages (N)] [Village A] [Village B] → │ ← mini chips, h=32 (only if villages)
│ ▾ Village A  (3)            Paid ₹ 4,500  [👤+][⋮]│
│                              Due ₹ 12,000     │
│ ╭──────────────────────────────────────────╮ │
│ │ (AV) Name                       ₹ 3,000  │ │ ← grouped rows, first/last rounded
│ │      CUST-101  01/02/2026  Cap ₹ 10,000 ●Active│
│ │      ▬▬▬▬▬▬▬▬▬▬░░░░░   ₹ 7,000 / ₹ 10,000 │ │
│ │      [Week 5: ₹ 500]          (📞) (💬)   │ │
│ ├──────────────────────────────────────────┤ │ ← Divider indent 62, endIndent 14
│ │ …                                        │ │
│ ╰──────────────────────────────────────────╯ │
│                     … bottom padding 114     │
└──────────────────────────────────────────────┘
```

Implementation: `RefreshIndicator(color: p.accent, onRefresh: cubit.refreshFromCloud)` → `SlidableAutoCloseBehavior` (opening one slidable closes any other) → `CustomScrollView(controller: widget.scrollController, keyboardDismissBehavior: onDrag, physics: AlwaysScrollableScrollPhysics())` with slivers in this order:

1. `SliverToBoxAdapter` → `Padding(16,10,16,10)` → `RuledSummaryPanel(originalCapital, totalPayable, totalCollections, balanceDue, netCashInHand, activeCount, paidOffCount)` from `kpis`.
2. If `state.openReconciliation.computedWeeks.length >= 2`: `Padding(16,0,16,10)` → `WeeklyCollectionTrendCard(weeks: computedWeeks, title: 'Weekly collections' / 'వారపు వసూళ్ల ధోరణి', subtitle: 'Tap any week to inspect' / 'వివరాలు చూడటానికి నొక్కండి')` (§7.1.9).
3. `_buildQuickActionsStrip(context, state)` (§7.1.7).
4. `_buildControlsBar(context, state, villages)` (§7.1.8).
5. If no entries: `SliverFillRemaining(hasScrollBody: false)` → `AppEmptyState(icon: LucideIcons.bookOpen, title: l10n.tableNoCustomersFound, description: …, actionLabel: l10n.actionAddCustomer, onAction: widget.onOpenAddCustomer())`.
   - `tableNoCustomersFound` = "No customers match your search." / "మీరు వెతికిన వివరాలు కనుగొనబడలేదు."
   - description: "Add your first borrower or adjust your search filters." / "కొత్త కస్టమర్‌ను చేర్చండి లేదా ఫిల్టర్ మార్చండి."
   - `actionAddCustomer` = "Add customer" / "కస్టమర్‌ని చేర్చండి"
6. Otherwise `SliverPadding(16,4,16,114)` → `SliverList.builder(addAutomaticKeepAlives: false, itemCount: flatEntries.length)` building either `_CollapsibleVillageHeader` or `_BorrowerDirectoryRow` (§7.3).

#### 7.1.6 Full-table-mode layout

```
┌──────────────────────────────────────────────┐
│ [+Add customer][Add week][Add village]…  →   │ ← ribbon (compact: top 6, bottom 6)
│ [ Cards | Full table ]  [≡ All statuses ⇕]   │ ← no reorder button in table mode
│ [🔍 Search …                              ]  │
│ [All villages (N)] [Village A] …        →    │
│ ┌──────────────────────────────────────────┐ │ ← Expanded; margin 12,0,12,92
│ │ _FullMatrixGrid (TableView, §7.4)        │ │
│ └──────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

`Column(children: [quickActions(compact: true), controlsBar, Expanded(child: …)])`. In table mode there's no KPI panel and no chart. If `filtered.isEmpty`, the Expanded area shows `RefreshIndicator` → `CustomScrollView(AlwaysScrollable)` → `SliverFillRemaining(hasScrollBody: false)` → the same `AppEmptyState` as in Cards mode. Otherwise `_FullMatrixGrid` (no pull-to-refresh on the grid itself).

#### 7.1.7 Quick-actions ribbon (`_buildQuickActionsStrip`)

`Padding(top: compact ? 6 : 0, bottom: 6)` → `SizedBox(height: 44)` → horizontal `ListView(padding: h16 v4)` of `_QuickActionChip`s separated by `SizedBox(width: 8)`:

| # | Icon (Lucide) | Label EN / TE | Action | Notes |
|---|---|---|---|---|
| 1 | `userPlus` | "Add customer" / "కస్టమర్" | `widget.onOpenAddCustomer()` | `primary: true` (gradient chip) |
| 2 | `calendarPlus` | `actionAddWeek` = "Add week" / "వారం చేర్చండి" | `onOpenAddWeek` | |
| 3 | `mapPinPlus` | `actionAddVillage` = "Add village" / "కొత్త గ్రామం" | `onOpenAddVillage` | |
| 4 | `archive` | "Archive (N)" / "ఆర్కైవ్ (N)" (N = `snapshot.archive.length`) | `onOpenArchive` | |
| 5 | `refreshCw` | `actionArchiveRenew` = "Archive & renew" / "ఆర్కైవ్ & పునరుద్ధరణ" | `onOpenBatchArchive` | |
| 6 | `history` | `actionHistory` = "Change history" / "మార్పుల చరిత్ర" | `onOpenHistory` | |
| 7 | `calendarRange` | `actionPeriods` = "Periods" / "కాలాలు" | `onOpenPeriods` | |
| 8 | `fileText` | "PDF" | `onExportPdf` | `busy: busyExportKey == 'pdf'` |
| 9 | `fileSpreadsheet` | "CSV" | `onExportCsv` | `busy: busyExportKey == 'csv'` |
| 10 | `download` | "My data" / "బ్యాకప్" | `onExportBackup` | `busy: busyExportKey == 'backup'` |
| 11 | `store` | `actionLenderDetails` = "Lender details" / "లెండర్ వివరాలు" | `onOpenLenderProfile` | |
| 12 | `bookOpen` | `actionGuide` = "Guide" / "గైడ్" | `onOpenGuide` | |

`_QuickActionChip` visuals:
- Wrapped in `FinRoutePressScale(enabled: !busy, pressedScale: 0.96)` (scale-down press animation) → `InkWell(onTap: busy ? null : onTap, borderRadius: AppRadii.badge)`.
- Container: `padding h13`, centred; `gradient: AppColors.primaryActionGradient` when primary, else `color: p.isGlass ? p.glassSurface : p.surface`; radius `AppRadii.badge`; border = primary ? (glass ? white α0.42 : transparent) : (glass ? `p.glassBorder` : `p.rule`), width 1.2 (glass) / 1.0; `boxShadow: AppColors.pillShadow` when primary.
- Row: icon 14 px (colour `AppColors.vaultSky` if primary else `p.accent`) or, when busy, a 13×13 `CircularProgressIndicator(strokeWidth: 2)` in the same colour; gap 6; label `labelSmall`, w600, colour white (primary) or `p.ink`.

#### 7.1.8 Controls bar (`_buildControlsBar`)

`Padding(16,0,16,8)` → `Column(start)`:

**Row 1 (command toolbar):**
1. `Expanded(FinRouteSegmentedControl<LedgerViewMode>(height: 36, expand: true, selectedValue: state.ledgerViewMode, onChanged: cubit.setLedgerViewMode))` with options:
   - `cards`: "Cards" / "కార్డులు", icon `LucideIcons.layoutList`
   - `matrix`: "Full table" / "పూర్తి పట్టిక", icon `LucideIcons.table2`
2. **Cards mode only:** gap 7 + reorder `IconButton` (`LucideIcons.arrowUpDown`, size 15), tooltip "Reorder route" / "క్రమం మార్చు", `onPressed: cubit.toggleReorderMode()`. Style: `minimumSize 36×36`, `padding zero`; when `reorderMode` is on: icon `p.accent`, background `p.accentSoft`, border `p.accent`; when off: icon `p.slate`, background `glassSurface`/`surface`, border `glassBorder`/`rule`.
3. Gap 7 + `_LedgerStatusFilterButton(filter: state.statusFilter, onSelected: cubit.setStatusFilter)`.

`_LedgerStatusFilterButton`: `FinRoutePressScale` → `Material(color: active ? p.accentSoft : glassSurface/surface, shape: RoundedRectangleBorder(AppRadii.input, side: active ? p.accent : glassBorder/rule))` → `InkWell` → `SizedBox(height: 36)` → `Padding(h9)` → Row: `LucideIcons.slidersHorizontal` 13.5 (accent/slate), gap 5, label (max width 74, 1 line, ellipsis, `labelSmall` 11.5 w600, accent/ink), gap 3, `LucideIcons.chevronsUpDown` 13 (accent/slateMuted). "Active" means filter ≠ all. Label:
- all → `toolbarAllStatuses` = "All statuses" / "అన్ని రకాలు"
- active → `statusActive` = "Active" / "యాక్టివ్"
- paidOff → `statusPaidOff` = "Paid off" / "పూర్తయింది"

Tapping opens `showFinRouteActionSheet<CustomerStatusFilter>(title: 'Filter by status' / 'స్థితి ద్వారా ఫిల్టర్ చేయండి', selectedValue: filter, options: …)`:

| Value | Label | Subtitle EN / TE | Dot |
|---|---|---|---|
| `all` | `toolbarAllStatuses` | "Show active and paid-off borrowers" / "అన్ని యాక్టివ్ & పూర్తయిన లోన్లు" | `p.accent` |
| `active` | `toolbarActiveOnly` = "Active loans only" / "యాక్టివ్ లోన్లు మాత్రమే" | "Borrowers with remaining balance" / "ఇంకా బాకీ ఉన్న కస్టమర్లు మాత్రమే" | `p.waiting` |
| `paidOff` | `toolbarPaidOffOnly` = "Paid off only" / "పూర్తయినవి మాత్రమే" | "Loans settled in full" / "పూర్తిగా చెల్లించిన లోన్లు మాత్రమే" | `p.paid` |

A non-null pick calls `onSelected(picked)`.

**Row 2 (search), after an 8 px gap**, height 40:
- Glass theme: `FinRouteGlassPill(borderRadius: 18)` wrapping a borderless `TextField` (`filled: false`, all borders `InputBorder.none`).
- Other themes: plain `TextField` with `filled: true, fillColor: p.surface`, `enabledBorder: OutlineInputBorder(AppRadii.input, BorderSide(p.rule))`.
- Common: `controller: _searchCtrl`, `onChanged: cubit.setSearchQuery` (live filtering on every keystroke, no debounce), `style: bodyMedium`, `hintText: l10n.toolbarSearchPlaceholder` = "Search customer (తెలుగు / Eng), phone, ID…" / "కస్టమర్ పేరు (తెలుగు / Eng), ఫోన్, ఐడీ తో వెతకండి…", prefix `LucideIcons.search` 16 slate, contentPadding h12 v9. When the query is non-empty, a suffix `IconButton(LucideIcons.x, 15, slate)` clears the controller and calls `setSearchQuery('')`.
- The scroll view uses `keyboardDismissBehavior: onDrag`, so scrolling the list hides the keyboard (Cards mode).

**Row 3 (village chips)**, only when `villages.isNotEmpty`, after 8 px: `SizedBox(height: 32)` → horizontal `ListView`:
- First chip `_MiniChip(label: '${l10n.toolbarAllVillages} (${state.kpis.totalCustomers})', selected: villageFilter == 'all', onTap: setVillageFilter('all'))`. `toolbarAllVillages` = "All villages" / "అన్ని గ్రామాలు".
- Then for each village (6 px gaps): `_MiniChip(label: v.name, selected: villageFilter == v.rowId)`; tap toggles: if already selected → `'all'`, else `v.rowId`.

`_MiniChip`: `InkWell(AppRadii.badge)` → `AnimatedContainer(duration 170 ms easeOutCubic, or zero when `MediaQuery.disableAnimationsOf`)`, padding h12, centred; selected → `primaryActionGradient` + `pillShadow` + transparent border + white text; unselected → `p.surface`, border `p.rule`, text `p.inkSecondary`; text `labelSmall` w600.

#### 7.1.9 Weekly collection trend card (Cards mode)

`WeeklyCollectionTrendCard` (in `aurora_widgets.dart`) returns `SizedBox.shrink()` when fewer than 2 weeks. It shows the **last 8** computed weeks:

- `RepaintBoundary` → `FinRouteGlassSurface(shadows: p.cardShadow)` → padding 14,13,14,11.
- Header row: 30×30 icon tile (`p.accentSoft`, radius 9, border accent α0.25 dark / 0.16 light) with `LucideIcons.chartSpline` 15 accent; title (`titleSmall` w700) and subtitle (`labelSmall` slateMuted w500); trailing delta badge = latest − previous week collections, text `'+₹ 1,200'` (or `'- ₹ 300'`), paid colours if ≥ 0 else waiting colours (`paidSoft/paidBorder/paidDark` vs `waitingSoft/waitingBorder/waitingDark`), `AppTypography.amount` 11.
- 100 px `LineChart` (fl_chart), animation 350 ms (zero if animations disabled): `minY 0`, `maxY = max == 0 ? 1000 : max × 1.18`, horizontal dashed grid every `maxY/2` (`p.rule`, dash [3,4]), no border, left titles (reserved 42) using compact INR (`₹0`, `₹950`, `₹1.2k`, `₹12k`, `₹1.5L`, `₹2.3Cr`; one decimal below 10 units), bottom titles = week label with leading "Week " replaced by "W" (e.g. `W5`), tooltip on `AppColors.vaultDark` radius 10: `"<label>\n₹ 12,000"` white 11.5 w700. Line: curved (smoothness 0.32), width 2.8, round caps, gradient `royalIndigo → auroraCyan → paidBright`; dots radius 3 (`auroraCyan`), last dot radius 4.5 (`paidBright`), stroke 2 in `p.surface`; area fill gradient top accent α0.26 (dark)/0.16 → bottom paid α0.01.

#### 7.1.10 Call and WhatsApp helpers in the tab

```dart
Future<void> _callCustomer(BuildContext context, String phone) async {
  final digits = PhoneFormatter.digitsOnly(phone);
  if (digits.isEmpty) return;
  await launchUrl(Uri(scheme: 'tel', path: digits));
}

Future<void> _whatsAppCustomer(BuildContext context, LedgerCustomer customer,
    List<LedgerWeek> openWeeks) async {
  final ten = PhoneFormatter.indianTenDigits(customer.phone);
  if (ten.length < 10) return;
  var suggested = 0.0;               // latest non-zero open-week payment
  for (var i = openWeeks.length - 1; i >= 0; i--) {
    final paid = customer.paymentForWeek(openWeeks[i].id);
    if (paid > 0) { suggested = paid; break; }
  }
  final due = LedgerCalculator.balanceDue(customer);
  final msg = context.l10n.whatsappPaymentReminder(
    customer.name.isNotEmpty ? customer.name : customer.id,
    CurrencyFormatter.formatInr(suggested > 0 ? suggested : due),
    CurrencyFormatter.formatInr(due),
  );
  await launchUrl(Uri.https('wa.me', '/91$ten', {'text': msg}),
      mode: LaunchMode.externalApplication);
}
```

No error snackbar is shown here when the launch fails (unlike the quick sheet). The message template is in §7.9.

### 7.2 KPI summary panel (`RuledSummaryPanel`)

#### 7.2.1 Metrics and formulas

All values come from `LedgerState.kpis` = `LedgerCalculator.computeKpis(snapshot.customers, fullReconciliation)`. The loop skips village dividers and archived rows (`isVillageDivider || isArchived`). It uses **all** customers, ignoring search/status/village filters and closed periods.

| Metric | l10n key = EN / TE | Formula |
|---|---|---|
| Balance due (hero) | `kpiBalanceDue` = "Balance due" / "మిగిలిన బకాయి" | Σ `balanceDue(c)` where `balanceDue = max(0, c.disbursed − totalPaid(c))` |
| Collection % badge | – | `round(clamp(totalCollections / totalPayable, 0, 1) × 100)` + `%` (0 when payable = 0) |
| Original capital | `kpiOriginalCapital` = "Original capital" / "అసలు మొత్తం" | Σ (`c.originalAmount > 0 ? c.originalAmount : c.disbursed`) |
| Total payable | `kpiTotalPayable` = "Total payable" / "మొత్తం చెల్లించవలసినది" | Σ `c.disbursed` (the payable amount incl. interest) |
| Total collections | `kpiTotalCollections` = "Total collections" / "మొత్తం వసూలు అయినది" | Σ `totalPaid(c)` where `totalPaid = Σ payments.values + carriedPaid + adjustmentPaid` |
| Net cash in hand | `kpiNetCash` = "Net cash in hand" / "చేతిలో ఉన్న నగదు" | `fullReconciliation.rollingCash` = net cash of the last week in the rolling cash chain (§7.11.2) |
| Active count | `statusActive` = "Active" | count where balance > 0 |
| Paid-off count | `statusPaidOff` = "Paid off" | count where balance ≤ 0 |

`LedgerKpis.totalCustomers` = `activeCount + paidOffCount` (used in the "All villages (N)" chip).

#### 7.2.2 Layout

```
╭──────────────────────────────────────────────╮  AppRadii.hero
│ (obsidian vault, FinRouteVaultCard)          │
│ Balance due                    [👁] [ 62% ]  │  labelMedium vaultMuted · privacy toggle 28 · gold badge
│ ₹ 1,24,500                                   │  AnimatedRupeeText 28 (white / vaultEmerald if 0)
│ ▬▬▬▬▬▬▬▬▬▬▬▬▬▬░░░░░░░░                       │  AnimatedProgressBar h5.5 goldBarGradient, track white α0.12
│ [• 12 Active] [• 4 Paid off]                 │  _VaultCountChip ×2
├──────────────────────┬───────────────────────┤
│ • Original capital   │ • Total payable       │  _MetricCell (dot accent | dot violet)
│ ₹ 1,50,000           │ ₹ 1,80,000            │
├──────────────────────┼───────────────────────┤
│ • Total collections  │ • Net cash in hand    │  (dot paid, value paid | dot waiting/danger)
│ ₹ 55,500             │ ₹ 8,250               │
╰──────────────────────┴───────────────────────╯
```

Details:
- Top: `FinRouteVaultCard(borderRadius: BorderRadius.zero, showMetallicRim: false, padding: 16,14,16,14)`.
  - Row: `Expanded(Text(kpiBalanceDue, labelMedium, AppColors.vaultMuted, w500, 1 line))`, gap 8, `VaultPrivacyToggleButton(size: 28)` (toggles global privacy mode), gap 6, percent badge (padding h9 v3, `goldMid α0.16` fill, `goldHighlight α0.44` border, radius `AppRadii.badge`, text `AppTypography.amount` 11 `goldHighlight`).
  - Gap 5, `FittedBox(scaleDown, centerLeft)` → `AnimatedRupeeText(amount: balanceDue, fontSize: 28, color: balanceDue > 0 ? white : AppColors.vaultEmerald)` (animated count-up; hides amounts itself in privacy mode).
  - Gap 10, `AnimatedProgressBar(value: progress, height: 5.5, gradient: AppColors.goldBarGradient, trackColor: white α0.12)`.
  - If both counts are non-null: gap 9, `Wrap(spacing 8, runSpacing 6)` of two `_VaultCountChip`s: `'$activeCount ${statusActive}'` (dot `goldHighlight`) and `'$paidOffCount ${statusPaidOff}'` (dot `vaultEmerald`). Chip: padding h8 v3, `vaultSurface` fill, `vaultBorder` border, 5.5 px dot, gap 5, `labelSmall` 10.5 white α0.88 w600.
- Grid: two `IntrinsicHeight(Row(stretch))` rows split by `VerticalDivider(width: 1)`, separated by `Divider(height: 1)`. `_MetricCell`: padding h `AppSpacing.md + 2`, v11; row of 6 px dot + gap 6 + label (`bodySmall` 11.5 slate w500, ellipsis); gap 5; value in `FittedBox(scaleDown)` with `AppTypography.amount` 15.5.
  - Original capital: value `p.ink`, dot `p.accent`.
  - Total payable: value `p.ink`, dot `p.violet`.
  - Total collections: value and dot `p.paid`.
  - Net cash: if negative, value and dot `p.danger`; else value `p.ink`, dot `p.waiting`.
- **Privacy mode** (`context.isPrivacyMode`): the four grid values show `'₹ ••,•••'`.
- Container: glass theme → `FinRouteGlassSurface(borderRadius: AppRadii.hero, borderColor: dark ? goldMid α0.55 : p.glassBorder, shadows: p.cardShadow)`; else `Container(color: p.surface, radius AppRadii.hero, border: dark ? goldMid α0.42 : p.rule, boxShadow: AppColors.heroShadow)` + `ClipRRect`.

### 7.3 Village cards view (Cards mode)

#### 7.3.1 Grouping

```dart
final sections = LedgerCalculator.groupByVillage(
  customers: filtered,
  selectedWeekId: state.activeCollectWeek?.id,
  generalLabel: l10n.quickCollectGeneral, // "General" / "సాధారణ జాబితా"
);
```

`groupByVillage` walks the ordered list. Customers before the first divider go into a default section (`id: 'general'`, `rowId: null`, `isDefault: true`, name = "General"). Each divider starts a new section (`id = rowId = divider.rowId`, name = `villageName` → `name` → `'Village'`). Each section holds `customers`, `weekCollected` (Σ payment for the selected week), `totalPaid` (Σ `totalPaid`), `balanceDue` (Σ `balanceDue`). An empty default section is dropped. A non-default section is kept even when empty.

The tab flattens sections into a sealed list `_DirectoryItem`:

```dart
for (final sec in sections) {
  final showHeader = !sec.isDefault || sections.length > 1;
  final collapsed = _collapsedVillages.contains(sec.id);
  if (showHeader) flatEntries.add(_DirectorySectionItem(sec, collapsed: collapsed));
  if (!collapsed) {
    for (var i = 0; i < sec.customers.length; i++) {
      flatEntries.add(_DirectoryCustomerItem(sec.customers[i],
          isFirstInGroup: i == 0, isLastInGroup: i == sec.customers.length - 1));
    }
  }
}
```

So a header is hidden only when the ledger has nothing but General customers. Collapse state is local (`_collapsedVillages`, keyed by section id; not persisted, and shared with the table which keys by divider rowId; the ids match for real villages).

#### 7.3.2 Village header (`_CollapsibleVillageHeader`)

```
▾ Village A  ( 3 )                 Paid ₹ 4,500  [👤+] [⋮]
                                    Due ₹ 12,000
```

- `Padding(2,12,0,6)` → `InkWell(onTap: onToggle, radius 10)` → `Padding(v4)` → Row:
  - Chevron 16 `p.accent`: `chevronRight` when collapsed, `chevronDown` when expanded. Gap 5.
  - Expanded row: village name (`titleSmall`, `p.ink`, w700, letterSpacing −0.15, ellipsis) + gap 6 + count badge (`'${section.customers.length}'`, padding h7 v1.5, `p.accentSoft`, `AppRadii.badge`, `labelSmall` 11 accent w700).
  - Gap 6, right-aligned column: `'Paid ₹ 4,500'` / `'చెల్లింపు ₹ …'` (`AppTypography.amount` 11 `p.paidDark`) and `'Due ₹ 12,000'` / `'బాకీ ₹ …'` (amount 10.5 w600 `p.slate`).
  - If `onAddHere != null` (section has a `rowId`, i.e. any real village): gap 6 + 28×28 square button (radius 8, `glassSurface`/`surface`, border `glassBorder`/`rule`) with `LucideIcons.userPlus` 13.5 accent → `widget.onOpenAddCustomer(villageRowId: section.rowId, villageName: section.name)`.
  - If a menu exists (divider found in `dividerByRowId`): gap 4 + 28×28 button with `LucideIcons.ellipsisVertical` 15 slate → `_openVillageActions`.
- Tapping anywhere else on the header toggles collapse (`setState` add/remove section id). No animation; rows simply appear/disappear.

`_openVillageActions` → `showFinRouteActionSheet<String>(title: section.name, subtitle: 'Village actions' / 'గ్రామ నిర్వహణ చర్యలు')`:

| Value | Label EN / TE | Icon | Action |
|---|---|---|---|
| `rename` | "Rename village" / "గ్రామం పేరు మార్చండి" | `pencil` (accent on accentSoft) | `RenameVillageSheet.show(context, dividerRowId, currentName: section.name)` |
| `up` | "Move up" / "పైకి జరపండి" | `arrowUp` (ink on surfaceSubtle) | `cubit.moveRow(rowId: divider.rowId, delta: -1)` (moves the whole village block) |
| `down` | "Move down" / "కిందకు జరపండి" | `arrowDown` | `cubit.moveRow(rowId: divider.rowId, delta: 1)` |
| `delete` | "Delete village" / "గ్రామం తొలగించండి" | `trash2`, `isDestructive: true` | `_confirmDeleteVillage` |

`_confirmDeleteVillage(divider)` → `showAppConfirmDialog(title: 'Delete village heading' / 'గ్రామం శీర్షిక తొలగించు', message: 'Delete the "<name>" village divider? Customers below it will stay in the ledger.' / '"<name>" శీర్షికను తొలగించాలా? దాని కింద ఉన్న కస్టమర్లు అలాగే ఉంటారు.', confirmLabel: l10n.actionDelete ("Delete" / "తొలగించు"), isDestructive: true)`. On confirm → `cubit.deleteCustomerToArchive(customer: divider, reason: 'Village divider deleted')`. For a divider, the cubit only removes the divider row (no archive record), queues outbox `deleteCustomer {customerId}`, and toasts "Deleted village "<name>"." / ""<name>" గ్రామం తొలగించబడింది." The customers below it then belong to the previous village (or General).

#### 7.3.3 Borrower row (`_BorrowerDirectoryRow`)

Computed values:
- `paid = totalPaid(c)`, `due = balanceDue(c)`, `isPaidOff = statusOf(c) == 'Paid Off'`.
- `progress = c.disbursed > 0 ? clamp(paid / c.disbursed, 0, 1) : 0`.
- `origCap = c.originalAmount > 0 ? c.originalAmount : c.disbursed`.
- `latestWeekLabel` / `latestWeekAmt` = the latest open week (scanning backwards) with a payment > 0.
- `displayName = name.isNotEmpty ? name : id`.

Layout (padding h14 v12, `Row(crossAxisAlignment: start)`):

```
(AV)  Ravi Kumar                               ₹ 3,000
      CUST-101  01/02/2026  Cap ₹ 10,000      ● Active
      ▬▬▬▬▬▬▬▬▬▬▬▬▬░░░░░░  ₹ 7,000 / ₹ 10,000
      [Week 5: ₹ 500] [⟳ Renew loan]     (📞)  (💬)
```

1. Leading: normal mode → `FinRouteAvatar(name: displayName, settled: isPaidOff)` + gap 11. Reorder mode → column of two `InkWell`s with `LucideIcons.chevronUp` / `chevronDown` (18, accent, padding 4) calling `onMoveUp` / `onMoveDown`, + gap 8.
2. Line 1: name (`titleMedium`, ink, w700, ellipsis) + gap 8 + due amount (`AppTypography.amount` 15, `p.ink` if due > 0 else `p.paid`).
3. Gap 4, line 2: `Wrap(spacing 8, runSpacing 2)` of `customer.id` (`bodySmall` 11.5 slate w600), `disbursedDate` if non-empty (11.5 slateMuted), `'Cap ₹ 10,000'` / `'అసలు ₹ …'` (11.5 slate); trailing `StatusPill(tone: isPaidOff ? paidOff : active)`.
4. Gap 8, line 3: `Expanded(AnimatedProgressBar(value: progress, height: 4.5, gradient: royalIndigo → paidBright))` + gap 10 + `'₹ 7,000 / ₹ 10,000'` (paid / disbursed; amount 11 w600 slate).
5. Line 4 (gap 8), only if any of: call possible, WhatsApp possible, a latest week payment, or paid off:
   - Latest payment badge `'<weekLabel>: ₹ 500'` (padding h8 v3.5, `p.paidSoft`, badge radius, amount 11 `p.paidDark`).
   - If paid off: (gap 6 if a badge precedes) a tappable renew badge (`p.waitingSoft`, `refreshCw` 11.5 + gap 4 + `l10n.actionRenewLoan` = "Renew loan" / "లోన్ పునరుద్ధరించు", `labelSmall` w700 `p.waitingDark`) → `onRenew`.
   - `Spacer()`, then `_CardIconAction` call (30 px circle, `LucideIcons.phone` 14, accent on accentSoft, tooltip `actionCall` = "Call") if `onCall != null`; gap 6 + WhatsApp (`LucideIcons.messageCircle`, paid on paidSoft, tooltip `actionWhatsApp` = "WhatsApp") if `onWhatsApp != null`.

Availability: `onCall` exists when `PhoneFormatter.hasDialablePhone(phone)` (≥ 7 digits); `onWhatsApp` when `hasWhatsAppPhone(phone)` (last 10 digits are 10 long).

A `Divider(height: 1, indent: 62, endIndent: 14)` is drawn above every row except the first in its group.

#### 7.3.4 Row gestures

- **Tap** → `widget.onOpenCustomerSheet(cust)` (quick sheet, §7.7).
- **Long-press** (disabled in reorder mode) → `BorrowerActions.showLongPressMenu(context, customer, activeWeek: state.activeCollectWeek, previousWeek: state.previousCollectWeek, onOpenDetails, onEdit, onRenew)` with a medium haptic (§7.9.4).
- **Swipe (flutter_slidable)**, only when not in reorder mode. `Slidable(key: ValueKey('slidable_dir_${rowId}'), groupTag: 'directory_rows')`:
  - **Start pane** (swipe right), `DrawerMotion`, `extentRatio 0.44`: `SlidableAction` Edit (`AppColors.royalIndigo`, white, `LucideIcons.pencil`, `l10n.actionEdit` = "Edit" / "సవరించు") → `onEdit`; Renew (`AppColors.waiting`, `refreshCw`, "Renew" / "పునరు.") → `onRenew`. Both have padding h6.
  - **End pane** (swipe left), only if at least one action exists, `DrawerMotion`, `extentRatio` 0.44 for two actions and 0.25 for one: Call (`royalIndigo`, `phone`, `actionCall`), WA (`AppColors.paid`, `messageCircle`, label "WA").
  - `SlidableAutoCloseBehavior` around the list closes other open rows.

#### 7.3.5 Group surface styling

Corners: `corner = p.isGlass ? 22 : AppRadii.md`. First row rounds top corners, last row rounds bottom corners (a single-row group rounds all four).

- **Non-glass:** `Padding(bottom: isLast ? 10 : 0)` → `Container(color: p.surface, borderRadius, border: left/right always p.rule; top only on first; bottom only on last; boxShadow: p.cardShadow only when the row is both first and last)` → `ClipRRect`.
- **Glass:** middle rows → `DecoratedBox(color: glassSurface, vertical border white α0.32 (dark) / α0.88 (light), width 1.4)`. First/last rows → `Padding(bottom: isLast ? 10 : 0)` → `Container(radius, shadow if single)` → `ClipRRect` → `DecoratedBox(glassSurface)` → `CustomPaint(foregroundPainter: LiquidGlassGroupRowPainter(isFirst, isLast, cornerRadius: corner, isDark))` (draws the glass rim on the group's outer edge).

### 7.4 Full table (`_FullMatrixGrid`)

A spreadsheet view built with `two_dimensional_scrollables`' `TableView.builder`. It shows the **filtered** customer list (search/status/village filters apply) and the **open-period** weeks only.

#### 7.4.1 Container and scrolling

```dart
Container(
  margin: const EdgeInsets.fromLTRB(12, 0, 12, 92),   // 92 clears the bottom nav
  decoration: BoxDecoration(color: p.surface, borderRadius: AppRadii.card,
      border: Border.all(color: p.rule), boxShadow: p.cardShadow),
  clipBehavior: Clip.antiAlias,
  child: TableView.builder(
    pinnedRowCount: 1,      // header row sticks while scrolling vertically
    pinnedColumnCount: 1,   // "# + Customer name" column sticks while scrolling horizontally
    columnCount: colCount, rowCount: rowCount,
    columnBuilder: …, rowBuilder: …, cellBuilder: …,
  ),
)
```

It scrolls in both directions with default `TableView` physics. No pull-to-refresh, no keyboard on the grid (editing happens in a bottom sheet).

#### 7.4.2 Columns

`colCount = 3 + weeks.length + 7`. Let `W = weeks.length` and `T = col − (3 + W)` (the tail index).

| Col | Header label (EN / TE) | Width (px) | Header align | Body content |
|---|---|---|---|---|
| 0 (pinned) | `tableCustomerName` = "Customer name" / "కస్టమర్ పేరు" | 164 (142 when screen width < 380) | left | serial # + name + ⓘ |
| 1 | `tableCustomerId` = "Customer ID" / "కస్టమర్ ఐడీ" | 86 | left | `id` |
| 2 | `kpiTotalPayable` = "Total payable" | 104 | right | `formatInr(disbursed)` |
| 3 … 3+W−1 | week label + date | 116 each | right | weekly payment cell |
| T=0 | `tableTotalPaid` = "Total paid" / "చెల్లించినది" | 104 | right | total paid |
| T=1 | `tableRemainingDue` = "Remaining due" / "మిగిలిన బకాయి" | 104 | right | balance due |
| T=2 | "Status" / "స్థితి" | 112 | right | `StatusPill` (tap = renew when paid off) |
| T=3 | `tableMobileNumber` = "Mobile number" / "ఫోన్ నంబర్" | 152 | right | phone + call + WhatsApp icons |
| T=4 | `tableGivenDate` = "Given date" / "ఇచ్చిన తేదీ" | 98 | right | `disbursedDate` or "—" |
| T=5 | `kpiOriginalCapital` = "Original capital" | 122 | right | original capital |
| T=6 (last) | "Actions" / "చర్యలు" | 136 | left | ↑ ↓ ⟳ 🗑 |

Header labels: `labelSmall` white w700, max 2 lines, ellipsis.

#### 7.4.3 Rows

```
row 0                     header (pinned)                   54 px
rows 1..V                 visibleRows (dividers 40 px, customers 48 px)
row V+1  (totalsRowIndex) Totals                            46 px
row V+2  (cashHeaderRowIndex) "Weekly cash settlement" hdr  38 px   ┐ only if W > 0
rows V+3..V+8             6 cash rows                       42 px   ┘
```

`rowCount = visibleRows.length + 2 + (weeks.isNotEmpty ? 7 : 0)`.

#### 7.4.4 Pre-pass: serials, subtotals, totals, collapse

Totals and village subtotals are computed over **all filtered rows**, including rows hidden by a collapsed village. Collapsed villages keep their divider row but hide their customers:

```dart
var serial = 0; String? activeDividerRowId; var isSectionCollapsed = false;
for (final c in customers) {
  if (c.isVillageDivider) {
    activeDividerRowId = c.rowId;
    isSectionCollapsed = collapsedVillageRowIds.contains(c.rowId);
    villageCounts[c.rowId] = 0; villagePaid[c.rowId] = 0; villageDue[c.rowId] = 0;
    visibleRows.add(c);
    continue;
  }
  final custPaid = LedgerCalculator.totalPaid(c);
  final custDue = LedgerCalculator.balanceDue(c);
  serial++; rowSerial[c.rowId] = serial;          // 1-based serial over borrowers only
  if (activeDividerRowId != null) {               // village subtotals
    villageCounts[activeDividerRowId] = (villageCounts[activeDividerRowId] ?? 0) + 1;
    villagePaid[activeDividerRowId]   = (villagePaid[activeDividerRowId] ?? 0) + custPaid;
    villageDue[activeDividerRowId]    = (villageDue[activeDividerRowId] ?? 0) + custDue;
  }
  sumPayable += c.disbursed; sumPaid += custPaid; sumDue += custDue;
  sumOriginal += c.originalAmount > 0 ? c.originalAmount : c.disbursed;
  for (final w in weeks) sumByWeek[w.id] = (sumByWeek[w.id] ?? 0) + c.paymentForWeek(w.id);
  if (!isSectionCollapsed) visibleRows.add(c);
}
```

Note: the weekly totals use the current-cycle `payments` only (not prior-cycle amounts).

#### 7.4.5 Shared cell (`_gridCell`)

```dart
Widget _gridCell({required BuildContext context, required Color bg,
    required Alignment alignment, required Widget child,
    bool isPinnedCol = false, bool darkHeader = false}) {
  final p = context.palette;
  final rightColor = darkHeader ? AppColors.vaultBorder : (isPinnedCol ? p.ruleStrong : p.rule);
  final bottomColor = darkHeader ? AppColors.vaultBorder : p.rule;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    alignment: alignment,
    decoration: BoxDecoration(
      color: bg,
      border: Border(right: BorderSide(color: rightColor, width: isPinnedCol ? 1.5 : 1),
                     bottom: BorderSide(color: bottomColor)),
      boxShadow: isPinnedCol && !darkHeader
          ? const [BoxShadow(color: Color(0x1417153B), blurRadius: 6, offset: Offset(2, 0))]
          : null,
    ),
    child: child,
  );
}
```

The pinned column gets a thicker `ruleStrong` right border and a soft right shadow so it reads as floating over the scrolled columns.

`_MatrixActionIcon(icon, onTap, color = AppColors.slate)` = `InkWell(radius 6)` → `Padding(5)` → `Icon(size 15)`.

#### 7.4.6 Header row (row 0)

All header cells: `bg: AppColors.vaultDark`, `darkHeader: true`.
- Fixed columns: the label text from §7.4.2. Alignment is left for cols 0, 1 and the last column, right for the rest. Col 0 also has `isPinnedCol: true`.
- **Week columns** (right-aligned `Column(end)`): week label (`labelSmall` white w700, 1 line); if `w.date` non-empty, a row of the date (10 px) + gap 3 + icon 9.5 px.
  - `isWeek1 = col == 3 && !hasClosedPeriods`. The Week 1 date is shown in `AppColors.vaultSky` with `LucideIcons.pencil`, and the cell is wrapped in `InkWell(onTap: onTapWeekOneDate)` → `EditWeekOneDateSheet` (recalculates all week dates from a new Week 1 date).
  - Every other week shows its date in `AppColors.vaultMuted` with `LucideIcons.lock` and isn't tappable.

#### 7.4.7 Customer rows

Zebra background: `zebra = row.isEven ? p.canvas : p.surface` (row index includes the header, so the first data row, row 1, uses `surface`).

| Column | Cell | Tap |
|---|---|---|
| 0 | Row: 22 px serial `'$numLabel'` (`labelSmall` 10.5 slateMuted; `rowSerial` or row index fallback) · name (`bodySmall` ink w600, ellipsis; falls back to id) · gap 3 · `LucideIcons.info` 12.5 accent. `isPinnedCol: true`, bg zebra | `onTapCustomer` → quick sheet |
| 1 | `cust.id` (`labelSmall`), left | `onTapEditCustomer` → edit sheet |
| 2 | `formatInr(disbursed)` (amount 12.5), right | edit sheet |
| weeks | payment cell (below) | `onTapWeekCell(cust, week, prevWeek)` → payment editor (§7.4.10) |
| T=0 Paid | `formatInr(paid)` amount 12.5 `p.paidDark`; bg `p.paidSoft` α0.65 (dark) / α0.45 (light) | none |
| T=1 Due | `formatInr(due)` amount 12.5, `p.dangerDark` if due > 0 else `p.paidDark`; bg `p.dangerSoft` α0.65/0.45 | none |
| T=2 Status | centred `StatusPill(paidOff | active)` | when Paid Off → `onTapRenewCustomer` (renew sheet); otherwise not tappable |
| T=3 Mobile | Row: `Expanded(InkWell → phone or "—", bodySmall, ellipsis)`; if ≥ 7 digits: call icon (`phone`, accent) + WhatsApp icon (`messageCircle`, `p.paid`) | text → edit sheet; icons → `_callCustomer` / `_whatsAppCustomer` (§7.1.10) |
| T=4 Given date | `disbursedDate` or "—" (`bodySmall`), right | edit sheet |
| T=5 Original capital | `formatInr(originalAmount > 0 ? originalAmount : disbursed)`, amount 12.5 w500 `p.inkSecondary` | edit sheet |
| T=6 Actions | `_MatrixActionIcon`s: `arrowUp` → `onMoveRow(rowId, -1)`; `arrowDown` → `onMoveRow(rowId, 1)`; `refreshCw` (accent) → renew sheet; `trash2` (`p.danger`) → delete sheet | as listed |

**Weekly payment cell, colour rules:**

```dart
final paid = cust.paymentForWeek(week.id);
final pastPaid = cust.pastCyclePayments[week.id] ?? 0;   // previous loan cycle (before renewal)
final showPast = paid <= 0 && pastPaid > 0;
bg:   paid > 0 ? p.paidSoft : (showPast ? p.surfaceSubtle : zebra)
text: paid > 0 ? formatInr(paid) : (showPast ? formatInr(pastPaid) : '—')
style: AppTypography.amount(context, fontSize: 12.5,
         fontWeight: paid > 0 ? FontWeight.w700 : FontWeight.w400,
         color: paid > 0 ? p.paidDark : p.slateMuted)
       .copyWith(decoration: showPast ? TextDecoration.lineThrough : TextDecoration.none)
```

| State | Background | Text |
|---|---|---|
| Paid this cycle (> 0) | `p.paidSoft` (green tint) | `₹ 500`, bold w700, `p.paidDark` |
| Unpaid, but a prior cycle paid this week | `p.surfaceSubtle` (grey) | `₹ 500` **struck through**, w400, `p.slateMuted` |
| Unpaid | zebra | `—` slateMuted |

There's no separate "partial" colour: any amount > 0 is shown as paid green.

#### 7.4.8 Village divider rows

All cells have `bg: p.villageTint`, row height 40.

| Column | Content | Tap |
|---|---|---|
| 0 (pinned) | Row: collapse chevron (`chevronRight`/`chevronDown` 14 `p.villageText`, padding 2, InkWell radius 6) → `onToggleVillageCollapse(divider)`; gap 3; `Expanded(InkWell(Row(Expanded(Text('$vName ($count)', labelMedium villageText w700)), Icon(pencil 11 slate))))` → rename | chevron toggles; name opens `RenameVillageSheet` |
| 1 | `'+ Add'` / `'+ చేర్చు'` (`labelSmall` accent w700) | `onAddCustomerInVillage` → add sheet pre-set to this village |
| T=0 | village paid subtotal (amount 12 `p.paidDark`) | – |
| T=1 | village due subtotal (amount 12 `p.dangerDark`) | – |
| last | `arrowUp` / `arrowDown` → `onMoveRow(divider.rowId, ±1, isDivider: true)`; `trash2` (danger) → `_confirmDeleteVillage` | as listed |
| others | empty | – |

`vName = villageName.isNotEmpty ? villageName : name`; `count = villageCounts[rowId]` (borrowers under it after filtering).

#### 7.4.9 Totals row and the weekly cash footer

**Totals row** (bg `p.surfaceSubtle`, height 46; col 0 pinned and left-aligned, others right-aligned; `AppTypography.amount` 12.5):
- col 0: `'${l10n.tableTotals} ($serial)'` → "Totals (24)" (`tableTotals` = "Totals" / "మొత్తాలు").
- col 1: "—"; col 2: Σ payable; week cols: Σ week payments; T=0: Σ paid (`p.paidDark`); T=1: Σ due (`p.dangerDark`); T=5: Σ original capital; other tail cols: "—". Colour is `p.ink` unless stated.

**Cash footer** (only when weeks exist), aligned under the week columns, values from `state.openReconciliation`:

- Header row (offset 0, bg `p.accentSoft`, 38 px): col 0 = `l10n.cashTitle` = "Weekly cash settlement" / "వారపు నగదు లెక్క" (`labelSmall` accent w700); col `3+W` (Paid column) = "Summary" / "మొత్తం"; others empty.
- Six rows (42 px; bg `p.canvas`, except the net row which uses `p.paidSoft`):

| Offset | Col 0 label | Week cell value (`ComputedWeekCash`) | Summary (col 3+W) |
|---|---|---|---|
| 1 | `cashPreviousInHand` = "Previous cash in hand" | `prevCash` | "—" |
| 2 | `'+ ' + cashCollectionsReceived` = "+ Collections received" | `collections` | `grandTotalCollections` |
| 3 | `'- ' + cashExpenses` = "- Expenses & adjustments" | `expenses` | `grandTotalExpenses` |
| 4 | `'- ' + cashAmountGiven` = "- Loan amounts given" | `amountGiven` | `grandTotalGiven` |
| 5 | `'- ' + cashSalaries` = "- Salaries" | `salaries` | `grandTotalSalaries` |
| 6 | `'= ' + cashNetClosing` = "= Net cash in hand" | `netCash` | `rollingCash` |

Styling: col 0 labels `labelSmall` (w700 `p.paidDark` on the net row, else w600 `p.ink`). Week values use amount 12, w700 + `p.paidDark` for the collections and net rows, else w500 `p.ink`. Summary values use amount 12, `p.paidDark` for collections and net, else ink. Every week cash cell is wrapped in `InkWell(onTap: () => onTapCashWeek(w.id))`, which calls `cubit.selectCashWeek(weekId)` and switches to the Cash tab (index 2). All other footer cells are empty.

#### 7.4.10 Cell payment editor (`_openCellPaymentEditor`)

Opened by tapping a weekly payment cell:

```dart
final current = customer.paymentForWeek(week.id);
final prevAmt = prevWeek != null ? customer.paymentForWeek(prevWeek.id) : 0.0;
final clearAmt = LedgerCalculator.balanceDue(customer) + current; // amount that settles the loan
final ctrl = TextEditingController(text: CurrencyFormatter.formatEditable(current)); // '' when 0
```

`showAppBottomSheet(title: name (or id), subtitle: week.date.isNotEmpty ? '${week.label} (${week.date})' : week.label)`:

```
┌ Ravi Kumar ───────────────────────────────┐
│ Week 5 (02/03/2026)                       │
│ Payment amount (₹)                        │
│ [ ₹                                 500 ] │ ← FinRouteAmountField (paid highlight if current > 0)
│ (Last wk ₹ 500) (Clear ₹ 3,500)           │ ← ActionChips, Wrap spacing 8
│ [               Save                    ] │ ← FinRouteButton expand
└───────────────────────────────────────────┘
```

- `FinRouteAmountField(label: 'Payment amount (₹)' / 'చెల్లింపు మొత్తం (₹)', controller: ctrl, highlightedPaid: current > 0, onSubmitted: saveAndClose(parse))`. The field accepts digits with up to 2 decimals (`^\d*\.?\d{0,2}`), right-aligned, 46 px tall, decimal keyboard, `TextInputAction.done`. Pressing the keyboard's done key saves.
- Preset chips (shown if `prevAmt > 0 || clearAmt > 0`, after a 10 px gap):
  - `quickCollectLastWeek(amount)` = "Last wk {amount}" / "గత వారం {amount}". Shown if `prevAmt > 0 && prevAmt != current`. Bg `p.accentSoft`, text `p.accentDark` 12 w600. Saves `prevAmt` immediately.
  - `quickCollectClear(amount)` = "Clear {amount}" / "పూర్తి బకాయి {amount}". Shown if `clearAmt > 0 && clearAmt != current`. Bg `p.paidSoft`, text `p.paidDark`. Saves `clearAmt`.
- `FinRouteButton(label: l10n.actionSave ("Save" / "భద్రపరచు"), expand: true)` → saves `double.tryParse(ctrl.text.trim()) ?? 0`.
- `saveAndClose(amt)`: `cubit.updatePayment(customerRowId, weekId, amount: amt < 0 ? 0 : amt)` (fire-and-forget), then pops the sheet. The controller is disposed in `whenComplete`. An empty field saves 0, which clears the cell.

`LedgerCubit.updatePayment` optimistically sets `payments[weekId] = amount` on the matching customer, emits, then calls `_repository.savePaymentOptimistic(tenantEmail, customerId, customerName, weekId, weekLabel, amount)` (Drift write + outbox; see the data/sync section). No validation error is possible.

### 7.5 Row reorder and batch archive/renew

#### 7.5.1 Reorder mode (Cards)

- Toggle: the ⇅ icon button in the controls row → `cubit.toggleReorderMode()` (flips `state.reorderMode`; not persisted). The button is hidden in table mode, which always shows ↑/↓ in its Actions column.
- In reorder mode each borrower row replaces its avatar with ↑/↓ chevrons, long-press is disabled, and the row isn't wrapped in `Slidable`. Tapping the row still opens the quick sheet.
- There's **no drag-and-drop**. Reordering is step-by-step via ↑/↓ (borrowers) or the village ⋮ menu / table actions (village blocks).

#### 7.5.2 `LedgerCubit.moveRow({rowId, delta, visibleRowIds})`

- **Village divider:** moves the whole contiguous block (the divider plus every row until the next divider).
  - Up (`delta < 0`): no-op at index 0. Otherwise find the previous divider index (scan back to 0) and re-insert the block there, so it jumps over the whole previous block (or over General rows, to index 0).
  - Down: no-op if the block is last. Otherwise remove the next block and insert it before this block.
  - The table always passes `visibleRowIds: null` for dividers.
- **Borrower:**
  - If `visibleRowIds` is given (a filter is active): the target is the visible neighbour at `vIdx + delta`. No-op at the visible edges. The item is removed and inserted at that neighbour's full-list index.
  - Otherwise: `targetIdx = idx + delta`, with bounds checks.
  - After inserting, it recomputes the owning village by scanning upward for the nearest divider. If the village changed (the row crossed a divider), it updates `villageName`/`villageId` (or clears `villageId`) and queues an outbox `customerField` mutation for `villageName` (coalesce key `field:<id>:villageName`).
- It always queues `rowOrder {orderedIds: [all ids]}` (coalesce key `row-order`, label "Route order"), emits the new order optimistically, then `commitSnapshotMutation`. No toast.

#### 7.5.3 Batch archive / renew (`BatchArchiveRenewSheet`)

Opened by the "Archive & renew" quick-action chip (and from the shell's tools menu).

`showAppBottomSheet(title: l10n.actionArchiveRenew ("Archive & renew"), subtitle: 'Move completed or all active loans into Loan Archive.' / 'పూర్తయిన లోన్‌లను ఆర్కైవ్‌లోకి తరలించండి.')`.

Counts are computed live (`context.watch<LedgerCubit>()`) over customers that aren't dividers and aren't archived:
- `paidOffCount` = those with `balanceDue ≤ 0`
- `totalCount` = all of them

```
┌ Archive & renew ──────────────────────────┐
│ ◉ Archive Paid Off only (4)               │ ← _OptionRadioCard (selected by default)
│   Archives borrowers with ₹ 0 balance remaining
│ ○ Archive all active customers (24)       │
│   Saves every active customer snapshot into Loan Archive
│ [               Confirm                 ] │
└───────────────────────────────────────────┘
```

- Option 1: "Archive Paid Off only (N)" / "చెల్లింపు పూర్తయినవి మాత్రమే (N)"; subtitle "Archives borrowers with ₹ 0 balance remaining" / "బ్యాలెన్స్ ₹ 0 ఉన్న కస్టమర్లు మాత్రమే ఆర్కైవ్ అవుతారు".
- Option 2: "Archive all active customers (N)" / "అందరు యాక్టివ్ కస్టమర్లు (N)"; subtitle "Saves every active customer snapshot into Loan Archive" / "మొత్తం ప్రస్తుత జాబితాను ఆర్కైవ్‌లో సేవ్ చేస్తుంది".
- `_OptionRadioCard`: `AnimatedContainer(160 ms)`, padding 14, radius `AppRadii.card`. Selected → `accentSoft` fill, accent border 1.5, `circleDot` icon (accent). Unselected → `surfaceInput`, `rule` border 1, `circle` icon (slateMuted). Title is `titleSmall` (accentDark when selected); subtitle is `bodySmall`. Cards are separated by 10 px.
- `FinRouteButton(label: l10n.actionConfirm ("Confirm" / "నిర్ధారించండి"), expand: true, isLoading: _saving)`. Disabled (`onPressed: null`) when the chosen option's count is 0. On press: `_saving = true` → `await cubit.batchArchive(paidOffOnly: _paidOffOnly)` → pop.

`LedgerCubit.batchArchive`: for each eligible customer (paid-off only, or all) it creates an `ArchivedLoan(id: 'ARC-<ms>-<custId>', originalId, name, phone, villageName, villageId, disbursed, originalAmount, totalRepaid, finalBalance, status: paidOff ? 'Paid Off' : 'Active', reason: paidOff ? 'Loan Completed / Paid Off' : 'Batch Archived', dateArchived: dd/MM/yyyy today, payments)`. If none qualify, it toasts "No eligible customers to archive." / "ఆర్కైవ్ చేయడానికి అర్హులైన కస్టమర్లు లేరు." Otherwise it marks those customers `isArchived: true`, prepends the records to `archive`, emits, queues one outbox `archiveLoans {loans: [...]}` mutation, and toasts "Archived N loan(s)." / "N లోన్లు ఆర్కైవ్ చేయబడ్డాయి." Archived rows disappear from the ledger because `filterCustomers` skips `isArchived`.

There's no multi-select checkbox mode in the ledger. "Batch" means this two-option sheet.

### 7.6 Customer forms (`customer_form_sheets.dart`)

Three sheets: add/edit customer, renew loan, delete-to-archive. All use `showAppBottomSheet` and the shared form widgets `FinRouteTextField`, `FinRouteAmountField`, `FinRoutePickerField` and `FinRouteButton` (variants `primary` (default), `secondary`, `ghost`, `danger`; `isLoading` shows a spinner and blocks taps).

#### 7.6.1 Add / Edit customer (`AddEditCustomerSheet`)

**Entry points**
- `AddEditCustomerSheet.showAdd(context, {initialVillageRowId, initialVillageName})`: title `l10n.actionAddCustomer` ("Add customer"), subtitle = village name when given. Opened from the "Add customer" chip, empty states, a village header's 👤+ button, and a table divider's "+ Add" cell.
- `AddEditCustomerSheet.showEdit(context, customer:)`: title "Edit customer details" / "కస్టమర్ వివరాలను సవరించండి", subtitle `customer.id`. Opened from the swipe Edit action, the long-press "Edit" item, the quick sheet's Edit button, and taps on table cells (ID, payable, phone text, given date, original capital).

**Initial values (`initState`)**

| Controller | Add | Edit |
|---|---|---|
| `_nameCtrl` | `''` | `c.name` |
| `_payableCtrl` | `''` | `formatEditable(c.disbursed)` if > 0 |
| `_capitalCtrl` | `''` | `formatEditable(c.originalAmount)` if > 0 |
| `_phoneCtrl` | `''` | `c.phone` |
| `_dateCtrl` | today `dd/MM/yyyy` (`WeekDateUtils.formatDmy(DateTime.now())`) | `c.disbursedDate`, or today if empty |
| `_selectedVillageRowId` | `initialVillageRowId ?? '__top__'` | the village whose `id == c.villageId` or whose name matches `c.villageName` (case-insensitive), else `'__top__'` |
| `_selectedStartWeekId` | `activeCollectWeek?.id ?? openWeeks.last.id` (null if no weeks) | `c.startWeekId` (not editable) |

`'__top__'` is the sentinel for the "General" (no village) group.

**Layout** (`Form` → `Column(stretch)`, 12 px (`AppSpacing.md`) between fields):

```
Customer name *
[👤 Enter full name                         ]
Village name
[📍 General                               ▾ ]  ← searchable picker
Total payable *              Original capital
[₹                     0 ]   [₹      Optional ]
Mobile number
[📞 10-digit mobile number                  ]
Given date
[📅 01/03/2026                         [🗓] ]  ← read-only, opens date picker
Starting week                                   ← Add mode only, when weeks exist
[📅 Week 5 · 02/03/2026                   ▾ ]
                                                (24 px)
[  Cancel  ] [        Add customer / Save    ]  ← 1 : 2 flex
```

Fields:
1. **Name**: `FinRouteTextField(label: l10n.tableCustomerName ("Customer name"), requiredField: true, prefixIconData: LucideIcons.user, hintText: 'Enter full name' / 'కస్టమర్ పేరు నమోదు చేయండి', textInputAction: next)`. Validator: blank → "Customer name is required" / "పేరు తప్పనిసరి".
2. **Village**: `FinRoutePickerField<String>(label & sheetTitle: l10n.tableVillageName ("Village name" / "గ్రామం పేరు"), prefixIcon: mapPin, searchHint: 'Search village...' / 'గ్రామం వెతకండి...')`. Options: `'__top__'` → `l10n.quickCollectGeneral` ("General", icon `layers`), then each village (`v.rowId` → `v.name`, icon `mapPin`).
3. **Payable and capital** side by side (`Row(start)`, gap 12):
   - `FinRouteAmountField(label: '${l10n.kpiTotalPayable} *', textInputAction: next)`. Validator: `double.tryParse` null or ≤ 0 → "Enter amount" / "చెల్లుబాటు మొత్తం".
   - `FinRouteAmountField(label: l10n.kpiOriginalCapital, hintText: 'Optional' / 'ఐచ్ఛికం')`. No validator.
4. **Mobile**: `FinRouteTextField(label: l10n.tableMobileNumber, prefixIconData: phone, keyboardType: TextInputType.phone, hintText: '10-digit mobile number' / '10 అంకెల మొబైల్ నంబర్', inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s]'))])`. Only digits, `+`, `-` and spaces are allowed. Optional, with no length validation.
5. **Given date**: `FinRouteTextField(label: l10n.tableGivenDate, readOnly: true, prefixIconData: calendar, suffixIcon: IconButton(LucideIcons.calendarDays, 17), onTap: _pickDate)`. `_pickDate` → `showDatePicker(initialDate: parsed field or now, firstDate: 2020-01-01, lastDate: 2035-01-01)` → writes `dd/MM/yyyy`.
6. **Starting week** (add only, if `openWeeks` isn't empty): `FinRoutePickerField(label: 'Starting week' / 'ప్రారంభ వారం', prefixIcon: calendar, searchHint: 'Search week...' / 'వారం వెతకండి...')`. Options are the open weeks **newest first** (label, subtitle = date, icon calendar).
7. Buttons (after 24 px, `AppSpacing.xl`): Cancel (`secondary`, disabled while saving, pops) and primary (flex 2) labelled `l10n.actionSave` (edit) or `l10n.actionAddCustomer` (add), `isLoading: _saving`.

**Submit (`_submit`)**
1. Validate the form (an error shows under the field); unfocus; `_saving = true`.
2. `payable = double.tryParse(payableText) ?? 0`, `capital = double.tryParse(capitalText) ?? payable`. If `capital ≤ 0` (e.g. blank), the payable amount is used as original capital.
3. **Edit** → `cubit.updateCustomerDetails(original, name, phone, disbursed: payable, originalAmount: capital > 0 ? capital : payable, disbursedDate, targetVillageRowId: villageChanged ? _selectedVillageRowId : null)`. `villageChanged` compares the picked value with the customer's current village rowId (or `'__top__'`).
   - The cubit updates the row optimistically and queues one `customerField` outbox mutation per changed field (`name`, `phone`, `disbursed`, `originalAmount`, `disbursedDate`; coalesce key `field:<id>:<field>`; labels like `Customer Name for "<name>"`).
   - If the village changed, it calls `moveCustomerToVillage` (see §7.7.6, which toasts "Moved X to Y."). Otherwise it toasts "Saved details for <name>." / "<name> వివరాలు సేవ్ అయ్యాయి."
4. **Add** → `cubit.addCustomer(name, payableAmount, originalCapital, phone, disbursedDate, startWeekId, villageDividerRowId: '__top__' → null)`.
   - The cubit generates the ID with `LedgerCalculator.nextCustomerId`: the highest `CUST-NNN` + 1, starting at `CUST-101`, skipping any IDs already taken.
   - `startWeekId` defaults to the first week (or `'week_1'`). `rowOrder` = list length + 1.
   - The new row goes at the end of the chosen village's block (just before the next divider), or at the end of the list for General.
   - Outbox: `addCustomer {customer: {...}}`, plus a `rowOrder` mutation when inserted into a village. Toast: "Added <name>." / "<name> జోడించబడ్డారు."
5. Pop the sheet if still mounted.

#### 7.6.2 Renew loan (`RenewLoanSheet`)

`RenewLoanSheet.show(context, customer:)`: title `l10n.actionRenewLoan` ("Renew loan" / "లోన్ పునరుద్ధరించు"), subtitle = name or id.

Defaults: amount = `customer.disbursed.round().toString()` (blank if 0); date = today `dd/MM/yyyy`; renewal week = `activeCollectWeek?.id ?? openWeeks.last.id`.

```
╭ The current loan cycle will be saved to Archive and a fresh cycle will begin. ╮
│ Total payable       Total paid        Remaining due                          │
│ ₹ 10,000            ₹ 10,000 (green)  ₹ 0                                    │
╰──────────────────────────────────────────────────────────────────────────────╯
New payable amount (₹) *
[₹                                   10000 ]
New issue date
[📅 05/03/2026                         [🗓] ]
Renewal start week
[📅 Week 5 · 02/03/2026                   ▾ ]
[  Cancel  ] [      ⟳ Renew loan             ]
```

- Info box: padding 14, `surfaceInput` fill, `rule` border, radius `AppRadii.card`. Text: "The current loan cycle will be saved to Archive and a fresh cycle will begin." / "ప్రస్తుత లోన్ ఆర్కైవ్‌లో సేవ్ చేయబడి కొత్త లోన్ ప్రారంభమవుతుంది." (`bodySmall`). Then a row of three `_SummaryMini`s (label `labelSmall` + amount 13): `kpiTotalPayable` = disbursed; `tableTotalPaid` = total paid (colour `AppColors.paidDark`); `tableRemainingDue` = balance.
- Amount: `FinRouteAmountField(label: 'New payable amount (₹) *' / 'కొత్త చెల్లించవలసిన మొత్తం (₹) *')`. Validator: invalid or ≤ 0 → "Enter a valid amount" / "కొత్త మొత్తం నమోదు చేయండి".
- Date: read-only text field "New issue date" / "కొత్త లోన్ తేదీ" with the same date picker (2020–2035).
- Week picker (if weeks exist): "Renewal start week" / "పునరుద్ధరణ వారం", open weeks newest first, search hint "Search week...".
- Buttons: Cancel (`secondary`) and "Renew loan" (`icon: refreshCw`, flex 2, loading).

Submit → `cubit.renewCustomer(customer, newAmount, newDate, renewedAtWeek: selectedWeekId ?? '')`:
- Creates `ArchivedLoan(id: 'ARC-<ms>-<id>', reason: 'Loan Renewed', status: statusOf(c), totalRepaid, finalBalance, payments: copy, dateArchived: today)` and prepends it to `archive`.
- Resets the customer: `disbursed = originalAmount = newAmount`, `disbursedDate = newDate` (or today), `renewedAtWeek`, `pastCyclePayments = {...pastCyclePayments, ...payments}` (so old amounts show struck through in week cells and chips), `payments = {}`, `carriedPaid = 0`, `adjustmentPaid` recomputed (only payment adjustments from the renewal week onward count).
- Outbox `renewCustomer {...archiveRecord}`. Toast "Renewed <name> with ₹ 10,000." / "<name> లోన్ ₹ 10,000 కు పునరుద్ధరించబడింది."

#### 7.6.3 Delete & save to archive (`DeleteCustomerSheet`)

`DeleteCustomerSheet.show(context, customer:)`: title "Delete & save to archive" / "కస్టమర్ తొలగించండి", subtitle = name or id. Opened from the table's 🗑 action and the quick sheet's ghost button.

```
╭ "Ravi" will be removed from the active route and preserved in Loan Archive with their full payment history. ╮ (danger box)
Quick reasons
(Loan fully paid off) (Duplicate entry) (Customer relocated) (Settled & closed early) (Entered by mistake)
Reason / notes *
[Enter reason or note                        ]
[                                            ]
[  Cancel  ] [          🗑 Delete            ]  ← danger variant
```

- Warning box: padding 14, `p.dangerSoft` fill, `p.dangerBorder` border, radius card. Text (`bodySmall`, `p.dangerDark`): `"<name>" will be removed from the active route and preserved in Loan Archive with their full payment history.` / `"<name>" యాక్టివ్ ట్రాకర్ నుండి తొలగించబడి లోన్ ఆర్కైవ్‌లో భద్రపరచబడతారు.`
- "Quick reasons" / "కారణం ఎంచుకోండి" (`labelMedium` inkSecondary w600), then a `Wrap(8,8)` of preset chips (EN / TE):
  1. Loan fully paid off / లోన్ పూర్తిగా చెల్లించబడింది
  2. Duplicate entry / డూప్లికేట్ నమోదు
  3. Customer relocated / కస్టమర్ వేరే ఊరికి వెళ్లారు
  4. Settled & closed early / ముందే సెటిల్ చేసి ముగించారు
  5. Entered by mistake / పొరపాటున నమోదైంది

  A chip is selected when the text field equals its text. Chip: `AnimatedContainer(160 ms)`, padding h12 v7, selected → `dangerSoft` fill, `danger` border, text `dangerDark` w700; unselected → `surfaceInput`, `glassBorder`/`ruleStrong` border, `inkSecondary` w600. Tapping fills the field and clears the error.
- `FinRouteTextField(label: l10n.archiveReasonNotes ("Reason / notes" / "కారణం / వివరాలు"), requiredField: true, maxLines: 2, errorText: _errorText, hintText: 'Enter reason or note' / 'కారణం లేదా నోట్ నమోదు చేయండి')`. Typing clears the error.
- Delete (`danger` variant, icon `trash2`, `isLoading: _deleting`). If the reason is blank, it sets the error "Please pick or type a reason before deleting." / "దయచేసి కారణం ఎంచుకోండి లేదా నమోదు చేయండి." and doesn't submit.
- On submit → `cubit.deleteCustomerToArchive(customer, reason)`: creates `ArchivedLoan(id: 'ARC-DEL-<ms>-<id>', status: 'Deleted', reason, totalRepaid, finalBalance, payments, dateArchived)`, removes the row, queues outbox `deleteCustomer {customerId, archiveRecord}`, and toasts "Deleted <name> and saved to archive." / "<name> ఆర్కైవ్‌లో భద్రపరచబడ్డారు." Then pop.

### 7.7 Customer quick sheet (`CustomerQuickSheet`)

#### 7.7.1 Entry and shell

`CustomerQuickSheet.show(context, customer, onEditCustomer, onRenewCustomer, onDeleteCustomer)` → `showAppBottomSheet(title: name or id, subtitle: '${customer.id}   $village')` (three spaces; `village` = `villageName` or `l10n.quickCollectGeneral`). Opened by tapping a card row, tapping a table name cell, or "Open full details" in the long-press menu (and from other tabs).

The sheet stores only `customerRowId` and rebuilds through `BlocBuilder<LedgerCubit, LedgerState>`, so edits made inside it (week payments, village move) show live. If the row can't be found (deleted or archived), it shows `AppEmptyState(icon: circleAlert, title: 'Customer no longer active' / 'కస్టమర్ కనబడలేదు', description: 'This record was archived or removed from the active route.' / 'ఈ రికార్డ్ తొలగించబడింది లేదా ఆర్కైవ్ చేయబడింది.')`.

Derived: `paid`, `due`, `status` → tone (`'Paid Off'` → paidOff, `'Archived'` → archived, else active), `hasPhone = hasDialablePhone`, `progress = disbursed > 0 ? clamp(paid/disbursed, 0, 1) : 1.0` (no payable means 100%).

#### 7.7.2 Layout

```
[● Active] [📅 Given date: 01/02/2026] [📞 98765 43210] [⟳ Renewed: Week 3]
╭──────────────────────────────────────────────╮
│ Repayment progress                   [ 70% ] │ ← vault (accent glow gold, or emerald at 100%)
│ ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬░░░░░░                       │
├──────────────────────┬───────────────────────┤
│ Original capital     │ Total payable         │
│ ₹ 8,000              │ ₹ 10,000              │
├──────────────────────┼───────────────────────┤
│ Total paid           │ Remaining due         │
│ ₹ 7,000 (green)      │ ₹ 3,000 (red)         │
╰──────────────────────┴───────────────────────╯
[ 📞 Call            ] [ 💬 WhatsApp         ]   ← only if dialable phone
[ ▣ Collect via UPI QR] [ 🧾 Send receipt    ]   ← receipt only if phone && paid > 0
Weekly payments                 Tap any week to edit
[Prior cycles +₹ 2,000] [Week 1 ₹ 500] [Week 2 —] [Week 3 ~~₹ 500~~] … [Corrections +₹ 100]
Move to village
[📍 Village A                    ▾ ] [ Move ]
[ ✎ Edit             ] [ ⟳ Renew loan        ]
[ 🗑 Delete & save to archive (ghost)        ]
```

1. **Metadata strip**: `Wrap(spacing 8, runSpacing 8)`:
   - `StatusPill(tone)`.
   - If `disbursedDate` is set: `_MetaChip(calendar, '${l10n.tableGivenDate}: <date>')`.
   - If `phone` is set: `_MetaChip(phone, phone)`.
   - If `renewedAtWeek` is set: `_MetaChip(refreshCw, 'Renewed: <weekLabel or id>' / 'పునరుద్ధరణ: …')`.

   `_MetaChip`: padding h9 v5, `surfaceInput` fill, `rule` border, badge radius, icon 13 accent, gap 5, `labelSmall` inkSecondary w500.
2. Gap 12. **Vault and 2×2 grid** in a `Container(surface, AppRadii.hero, rule border, cardShadow, antiAlias)`:
   - `FinRouteVaultCard(borderRadius: zero, showMetallicRim: false, padding: 16,14,16,14, accentGlow: progress >= 1 ? vaultEmerald : goldMid)`.
   - Row: "Repayment progress" / "చెల్లింపు పురోగతి" (`labelSmall` vaultMuted) and a % badge (padding h9 v2.5, `vaultSurface`, border emerald/sky α0.45, text amount 11.5 emerald if 100% else sky).
   - Gap 8, `AnimatedProgressBar(value: progress, gradient: auroraCyan → vaultEmerald, trackColor: vaultSurface)`.
   - Grid rows (each an `IntrinsicHeight` row with `VerticalDivider(1)`, separated by `Divider(1)`): `kpiOriginalCapital` (original or disbursed), `kpiTotalPayable` (disbursed), `tableTotalPaid` (`paidDark`), `tableRemainingDue` (`dangerDark` if due > 0 else `paidDark`).
   - Local `_MetricCell`: padding h14 v12, label `labelSmall`, gap 4, value `AppTypography.amount` (default size).
3. Gap 12. **Contact row** (if `hasPhone`): two `FinRouteButton(variant: secondary, compact: true, expand: true)`:
   - `l10n.actionCall` (icon `phone`) → `_callCustomer`: `tel:<digits>`. On failure, a SnackBar "Could not open phone dialer." / "డయలర్ తెరవడం సాధ్యం కాలేదు."
   - `l10n.actionWhatsApp` (icon `messageCircle`) → `_sendWhatsAppReminder`: same logic as §7.1.10 (latest non-zero open-week payment, else balance). On failure, a SnackBar "Could not open WhatsApp." / "WhatsApp తెరవడం సాధ్యం కాలేదు."

   Gap 8 after the row.
4. **Collect row**:
   - "Collect via UPI QR" / "UPI QR వసూలు" (icon `qrCode`, secondary, compact, expanded) → see §7.7.3.
   - If `hasPhone && paid > 0`: gap 8 + `l10n.actionSendReceipt` ("Send receipt" / "రసీదు పంపండి", icon `receiptText`) → `_sendWhatsAppReceipt` (§7.7.4).
5. **Weekly payments**: shown if there are open weeks, or `carriedPaid != 0`, or `adjustmentPaid != 0`. Gap 16 (`AppSpacing.lg`), then a header row: "Weekly payments" / "వారపు చెల్లింపుల చరిత్ర" (`titleSmall`) and the trailing hint "Tap any week to edit" / "సవరించడానికి నొక్కండి" (`labelSmall`). Gap 10, then `Wrap(8,8)`:
   - `_BreakdownPill('Prior cycles' / 'గత కాలాల చెల్లింపు', carriedPaid)` if `carriedPaid != 0`.
   - A `_WeekPaymentChip` for every open week.
   - `_BreakdownPill('Corrections' / 'సవరణలు', adjustmentPaid)` if `adjustmentPaid != 0`.
6. **Move to village** (if any villages exist): gap 16, title "Move to village" / "గ్రామానికి మార్చండి" (`titleSmall`), gap 8, then a row:
   - `Expanded(FinRoutePickerField(compact: true, sheetTitle: 'Move to village', prefixIcon: mapPin, value: dropdownValue, searchHint: 'Search village...', options: General + villages))`.
   - Gap 10, `FinRouteButton(l10n.actionMove ("Move" / "మార్చు"), secondary, compact, isLoading: _moving)` → `cubit.moveCustomerToVillage(customerRowId, targetVillageRowId: dropdownValue)`.

   `dropdownValue = _selectedVillageRowId ?? currentVillageOption?.rowId ?? '__top__'`.
7. **Management**: gap 24.
   - Row: Edit (`secondary`, icon `pencil`) → pop, then `onEditCustomer(customer)`; gap 10; Renew loan (primary, icon `refreshCw`) → pop, then `onRenewCustomer`.
   - Gap 10: "Delete & save to archive" / "తొలగించి ఆర్కైవ్‌లో సేవ్ చేయండి" (`ghost`, icon `trash2`, expanded) → pop, then `onDeleteCustomer`.

#### 7.7.3 UPI QR launch logic

```dart
final activeWeek = state.activeCollectWeek;
final prevWeek = state.previousCollectWeek;
final prevAmt = customer.paymentForWeek(prevWeek?.id);
final suggestedAmt = prevAmt > 0 ? prevAmt : due;            // last week's instalment, else full due
var email = '';
try { email = context.read<AuthBloc>().state.session?.email ?? ''; } on Object { email = ''; }
final biz = state.snapshot.lenderProfile.businessName.trim();
UpiQrSheet.show(context,
  accountEmail: email,
  businessName: biz.isNotEmpty ? biz : 'FinRoute Collect',
  customer: customer,
  initialAmount: suggestedAmt > 0 ? suggestedAmt : 0,
  activeWeekLabel: activeWeek?.label);
```

The UPI sheet stacks on top of the quick sheet (the quick sheet isn't popped).

#### 7.7.4 Receipt and reminder logic (quick sheet versions)

- **Reminder**: amount = latest open-week payment > 0, else balance; balance = `balanceDue`. Uses `whatsappPaymentReminder(name, amount, balance)`.
- **Receipt**:

```dart
var receiptAmount = totalPaid; var receiptDate = '';
for (var i = openWeeks.length - 1; i >= 0; i--) {
  final paid = customer.paymentForWeek(openWeeks[i].id);
  if (paid > 0) { receiptAmount = paid; receiptDate = openWeeks[i].date; break; }
}
final effectiveDate = receiptDate.isNotEmpty
    ? receiptDate
    : (openWeeks.isNotEmpty ? openWeeks.last.date : 'today'); // literal 'today'
final message = l10n.whatsappPaymentReceipt(name, formatInr(receiptAmount),
    effectiveDate, formatInr(balanceDue));
launchUrl(Uri.https('wa.me', '/91$ten', {'text': message}), mode: externalApplication);
```

#### 7.7.5 Week chip editing

`_WeekPaymentChip` (min width 92, padding h10 v8, radius `AppRadii.input`):
- Paid (> 0): bg `paidSoft`, border `paidBorder`, label colour `paidDark`.
- Prior-cycle only: bg `surfaceSubtle`, border `rule`.
- Unpaid: bg `surfaceInput`, border `rule`.

Content: week label (`labelSmall` w600; `paidDark` or `slate`), date (10 px slateMuted) if present, gap 3, amount (amount 13; `₹ 500` paidDark / struck-through prior-cycle amount slateMuted / `—`).

Tap → `_editWeekPayment`: `showAppBottomSheet(title: week.label, subtitle: week.date or customer name)` with a `FinRouteAmountField('Payment amount (₹)' / 'చెల్లింపు మొత్తం (₹)', highlightedPaid: current > 0)` (keyboard done saves) and a Save button. Both call `cubit.updatePayment(customerRowId, weekId, amount: max(0, parsed))` and pop. Unlike the table editor, there are **no** Last wk / Clear preset chips here.

`_BreakdownPill`: same size as a week chip. Positive amounts use `AppColors.routeBlueSoft` / `routeBlueBorder` / `routeBlueDark` and show `'+₹ 2,000'`. Negative amounts use the danger colours and show `'- ₹ 100'` (the formatter adds the minus).

#### 7.7.6 `moveCustomerToVillage`

Removes the row and re-inserts it: for `'__top__'` it goes to **index 0** (top of General) with `villageName = ''` and `villageId` cleared; for a village it goes at the end of that village's block with that `villageName` and `villageId`. It queues `customerField villageName` and `rowOrder` outbox mutations, then toasts "Moved <name> to General." / "<name> సాధారణ జాబితాలోకి మార్చబడ్డారు." or "Moved <name> to <village>." / "<name> — <village> లోకి మార్చబడ్డారు." The sheet stays open and `_moving` resets afterwards.


### 7.8 UPI QR sheet (`upi_qr_sheet.dart`)

#### 7.8.1 Purpose, entry points & UPI ID storage

`UpiQrSheet` renders a live, scannable NPCI UPI payment QR code pre-filled with the operator's VPA, business name, borrower installment amount, and transaction note so a borrower can scan and pay directly from GPay, PhonePe, Paytm, BHIM, or any bank UPI app.

- **Entry point:** `CustomerQuickSheet` Collect row (`"Collect via UPI QR"` / `"UPI QR వసూలు"`, §7.7.3) → `UpiQrSheet.show(context, accountEmail:, businessName:, customer:, initialAmount:, activeWeekLabel:)`.
- **Modal shell:** `showAppBottomSheet<void>(title: 'Collect via UPI QR' / 'UPI QR ద్వారా వసూలు', subtitle: customer.name.isNotEmpty ? customer.name : customer.id)`. Stacks on top of `CustomerQuickSheet` (the quick sheet stays open underneath).
- **Pre-filled `initialAmount`:** `CustomerQuickSheet` supplies `prevAmt > 0 ? prevAmt : due` (clamped to `0` if `≤ 0`), where `prevAmt` is the payment from `state.previousCollectWeek`.
- **UPI ID storage (local per account):** Persisted in `SharedPreferences` via `AppPreferences.getOperatorUpiId(emailKey)` / `setOperatorUpiId(emailKey, upiId)` under key `'finroute_upi_id_<email.trim().toLowerCase()>'` (`'default'` if `accountEmail.trim().isEmpty`). Not synced to Supabase (`LenderProfile` does not carry a UPI ID field).
- **Shared configuration with Lender Profile:** `LenderProfileSheet` (`route_management_sheets.dart`, L676/L701/L857–875) reads and writes the exact same `AppPreferences` key (`"UPI ID (for QR collect)"` / `"UPI ID (QR వసూలు కోసం)"`) using `UpiPaymentUri.isValidUpiId`. When no valid UPI ID is saved, `UpiQrSheet` does **not** redirect to Lender Profile — it switches automatically to an **inline one-time setup form** (`_editingUpi = !UpiPaymentUri.isValidUpiId(_savedUpiId)`).
- **Testability:** Constructor accepts an optional `AppPreferences? preferences` override (defaults to `sl<AppPreferences>()`).

#### 7.8.2 UPI URI specification & VPA validation (`UpiPaymentUri`)

Pure `abstract final class UpiPaymentUri`:

```dart
static final RegExp _vpaPattern = RegExp(
  r'^[a-zA-Z0-9._-]{2,}@[a-zA-Z0-9.-]{2,}$',
);

static bool isValidUpiId(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.contains(' ')) return false;
  return _vpaPattern.hasMatch(trimmed);
}
```

- Requires ≥ 2 chars from `[A-Za-z0-9._-]` before `@`, ≥ 2 chars from `[A-Za-z0-9.-]` after `@`, and zero internal spaces (leading/trailing whitespace is trimmed).
- `UpiPaymentUri.build({required upiId, required payeeName, double? amount, String? transactionNote})` returns `Uri(scheme: 'upi', host: 'pay', queryParameters: params)`:

| Query param | Always present? | Value & formatting rule |
|---|---|---|
| `pa` | Yes | `upiId.trim()` (payee VPA) |
| `pn` | Yes | `payeeName.trim()`, falling back to `'FinRoute Collect'` if blank |
| `cu` | Yes | Hardcoded `'INR'` |
| `am` | Only when `amount != null && amount > 0` | Rounded to 2 decimals: `rounded = (amount * 100).round() / 100`. Whole rupees emit no decimals (`500` → `'500'`); fractional values emit 2 fixed decimals (`250.5` → `'250.50'`). Omitted when `amount` is null or `≤ 0` (open-amount QR so the payer enters the amount in their UPI app). |
| `tn` | Only when `transactionNote?.trim()` is non-empty | Trimmed note, hard-truncated to **50 characters** (`substring(0, 50)`). |

- **Encoding:** Dart's `Uri(scheme: 'upi', host: 'pay', queryParameters: params)` handles standard query percent-encoding (spaces become `+`, `@` becomes `%40`, Telugu/UTF-8 characters percent-encoded).
- **Transaction note built by `UpiQrSheet._paymentUri`:**
  ```dart
  '$name (${widget.customer.id})$weekPart'
  // name = customer.name.isNotEmpty ? customer.name : customer.id
  // weekPart = activeWeekLabel non-blank ? ' - ${activeWeekLabel.trim()}' : ''
  // e.g. 'Ravi Kumar (C001) - Week 3'
  ```

#### 7.8.3 Wireframes & two UI modes

**Mode A — One-time UPI ID setup / edit (`_editingUpi == true`):**

```
┌ Collect via UPI QR ───────────────────────┐
│ Ravi Kumar                                │
│ ╭───────────────────────────────────────╮ │
│ │ [▣] Add your UPI ID once (e.g.        │ │ ← FinRouteGlassSurface, p=14
│ │     name@okaxis) so borrowers can     │ │
│ │     scan and pay into your account.   │ │
│ ╰───────────────────────────────────────╯ │
│ Your UPI ID *                             │
│ [@ yourname@okaxis                      ] │ ← FinRouteTextField (emailAddress)
│                                           │ (16 px)
│ [ Cancel ] [    ▣ Save & show QR        ] │ ← Cancel only if valid ID already saved
└───────────────────────────────────────────┘
```

- Info banner: `FinRouteGlassSurface` → `Padding(14)` → `Row`: `FinRouteIconBadge(LucideIcons.qrCode, color: p.accent, backgroundColor: p.accentSoft)` + gap 12 + `Expanded(bodySmall, p.inkSecondary)`.
- Input (after `AppSpacing.md` = 12 px): `FinRouteTextField(requiredField: true, prefixIconData: LucideIcons.atSign, hintText: 'yourname@okaxis', keyboardType: TextInputType.emailAddress)`. Validator calls `UpiPaymentUri.isValidUpiId(v ?? '')`.
- Buttons (after `AppSpacing.lg` = 16 px):
  - `Cancel` (`l10n.actionCancel`, `secondary`, `expand: true`) + 10 px gap: rendered **only** when `UpiPaymentUri.isValidUpiId(_savedUpiId)` is already true (i.e. editing an existing VPA); tapping sets `_editingUpi = false`.
  - `"Save & show QR"` / `"QR చూపించు"` (primary, icon `LucideIcons.qrCode`, `expand: true`) → `_saveUpiId()`: validates `_upiFormKey`, unfocuses keyboard, saves trimmed VPA via `_prefs.setOperatorUpiId(_emailKey, cleaned)`, fires `HapticFeedback.selectionClick()`, updates `_savedUpiId`, and sets `_editingUpi = false`.

**Mode B — Live QR display (`_editingUpi == false`):**

```
┌ Collect via UPI QR ───────────────────────┐
│ Ravi Kumar                                │
│ Amount to collect (₹)                     │
│ [ ₹                                 500 ] │ ← FinRouteAmountField (paid tint if > 0)
│                                           │ (16 px)
│        ╭─────────────────────────╮        │
│        │  ▄▄▄▄▄   █▄▀▄  ▄▄▄▄▄   │        │ ← opaque Colors.white pad (p=16),
│        │  █   █  ▀▄█▄▀  █   █   │        │   AppRadii.hero, p.rule border,
│        │  █▄▄▄█  ▄▀ ▀▄  █▄▄▄█   │        │   p.cardShadow (196×196 QrImageView)
│        │                         │        │
│        │     Sunday Collect      │        │ ← labelLarge #0B1120 w800
│        │      sunday@okaxis      │        │ ← amount 12 #475569
│        │        ( ₹ 500 )        │        │ ← emerald pill (only if amount > 0)
│        ╰─────────────────────────╯        │
│                                           │ (12 px)
│              ✎ Change UPI ID              │ ← TextButton.icon (accent)
│                                           │ (8 px)
│ [ ❐ Copy UPI ID  ] [ ↗ Open UPI app     ] │ ← secondary | primary, compact
└───────────────────────────────────────────┘
```

- **Editable amount (`FinRouteAmountField`):**
  - Initialized with `CurrencyFormatter.formatEditable(widget.initialAmount)` when `initialAmount > 0`, else `''`.
  - Accepts non-negative decimals (`^\d*\.?\d{0,2}` via `FinRouteAmountField`). `highlightedPaid: _parsedAmount > 0` tints fill/border/prefix emerald when positive.
  - Every `onChanged` calls `setState(() {})`, recomputing `_parsedAmount` (`double.tryParse(...) ?? 0`, clamped `> 0 ? val : 0`) and immediately re-rendering the QR matrix and amount pill. Clearing the box omits `am` (open-amount QR) and hides the pill.
  - There are **no amount preset chips** in `UpiQrSheet` (unlike the cell payment editor in §7.4.10).
- **`qr_flutter` (`^4.1.0`) rendering details:**
  - Always mounted on an **opaque pure-white card (`Colors.white`)** with `padding: 16`, `borderRadius: AppRadii.hero`, `border: Border.all(color: p.rule)`, `boxShadow: p.cardShadow` — intentionally non-glass and light-only even in Dark/Glass modes so phone cameras maintain maximum module contrast.
  - `QrImageView(data: _paymentUri.toString(), size: 196, backgroundColor: Colors.white)`:
    - Version & error correction: package defaults (`QrVersions.auto`, `QrErrorCorrectLevel.L` — not overridden).
    - `eyeStyle`: `QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF0B1120))`.
    - `dataModuleStyle`: `QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF0B1120))`.
  - Caption inside the white pad: gap 10 → business name (`'FinRoute Collect'` fallback, `labelLarge`, `#0B1120`, w800); gap 2 → `_savedUpiId` (`AppTypography.amount` 12, `#475569`); if `_parsedAmount > 0`, gap 6 → emerald pill (`padding h10 v3`, bg `#ECFDF5`, border `#A7F3D0`, `AppRadii.badge`, text `CurrencyFormatter.formatInr(_parsedAmount)` — note whole-rupee rounding on the display pill while the encoded `am` parameter preserves paise — `amount` 13.5 `#047857`).
- **Actions & feedback:**
  - **Change UPI ID:** `TextButton.icon(LucideIcons.pencil 13.5, p.accent)` → pre-fills `_upiCtrl.text = _savedUpiId` and sets `_editingUpi = true`.
  - **Copy UPI ID** (`secondary`, `compact`, `LucideIcons.copy`): copies `_savedUpiId` (just the VPA, not the full URI) to clipboard, fires `HapticFeedback.selectionClick()`, replaces any active SnackBar with `"Copied UPI ID: $_savedUpiId"` / `"UPI ID కాపీ అయింది: $_savedUpiId"`.
  - **Open UPI app** (primary, `compact`, `LucideIcons.externalLink`): fires `HapticFeedback.lightImpact()`, calls `launchUrl(_paymentUri, mode: LaunchMode.externalApplication)`. If `launchUrl` returns `false`, shows SnackBar `"No UPI app found on this phone. Ask the borrower to scan the QR."` / `"ఈ ఫోన్‌లో UPI యాప్ కనబడలేదు. QR స్కాన్ చేయండి."`.
  - There is **no** QR image/link share button (`share_plus` is not used here).

#### 7.8.4 Bilingual copy & test coverage (`upi_qr_sheet_test.dart`)

| Element | English | Telugu |
|---|---|---|
| Sheet title | Collect via UPI QR | UPI QR ద్వారా వసూలు |
| Setup banner | Add your UPI ID once (e.g. name@okaxis) so borrowers can scan and pay into your account. | మీ వ్యాపార UPI ID (ఉదా: name@okaxis) నమోదు చేయండి. కస్టమర్లు నేరుగా స్కాన్ చేసి చెల్లించవచ్చు. |
| UPI ID field label | Your UPI ID | మీ UPI ID |
| Validation error | Enter a valid UPI ID (e.g. name@upi) | సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi) |
| Save setup CTA | Save & show QR | QR చూపించు |
| Amount label | Amount to collect (₹) | వసూలు మొత్తం (₹) |
| Edit VPA link | Change UPI ID | UPI ID మార్చండి |
| Copy CTA / SnackBar | Copy UPI ID / Copied UPI ID: `<vpa>` | UPI ID కాపీ / UPI ID కాపీ అయింది: `<vpa>` |
| Launch CTA | Open UPI app | UPI యాప్ తెరువు |
| No UPI app SnackBar | No UPI app found on this phone. Ask the borrower to scan the QR. | ఈ ఫోన్‌లో UPI యాప్ కనబడలేదు. QR స్కాన్ చేయండి. |

`test/features/customers/upi_qr_sheet_test.dart` (124 lines) verifies: `UpiPaymentUri.isValidUpiId` against valid/invalid VPAs; `UpiPaymentUri.build` for whole (`500`), decimal (`250.5` → `'250.50'`), fallback payee (`'FinRoute Collect'`), and open-amount (`0` → `am` omitted); and a widget test exercising first-run VPA setup → invalid-VPA error → persistence to `AppPreferences` → live `QrImageView` + business name + VPA + `₹ 500` badge + `"Open UPI app"`.

---

### 7.9 Borrower actions & message templates (`borrower_actions.dart`)

#### 7.9.1 Public API & phone normalization

`abstract final class BorrowerActions` (`lib/core/utils/borrower_actions.dart`, 219 lines) provides five shared static helpers for field-operator outreach and quick actions. All phone sanitization delegates to `PhoneFormatter` (§7.10):

- **Dialable check:** `PhoneFormatter.hasDialablePhone(phone)` → `digitsOnly(phone).length >= 7`.
- **WhatsApp normalization:** `PhoneFormatter.indianTenDigits(phone)` strips non-digits and takes the **last 10 digits** (so `+91 98765-43210`, `09876543210`, and `9876543210` all produce `9876543210`). `hasWhatsAppPhone` requires `length >= 10`, and WhatsApp URLs prepend country code `91` (`/91$ten`).

#### 7.9.2 Dialer, WhatsApp reminder, WhatsApp receipt & copy phone

| Method | Signature & guard | URL / system action | Error handling & feedback |
|---|---|---|---|
| `launchDialer` | `Future<bool> launchDialer(String phone)` — returns `false` if `!hasDialablePhone(phone)` | `launchUrl(Uri(scheme: 'tel', path: digitsOnly(phone)))` (default `platformDefault` mode) | Returns `bool`; **no** SnackBar or haptic |
| `launchWhatsAppReminder` | `Future<bool> launchWhatsAppReminder(context, {required customer, LedgerWeek? prevWeek})` — returns `false` if `indianTenDigits.length < 10` | `launchUrl(Uri.https('wa.me', '/91$ten', {'text': msg}), mode: LaunchMode.externalApplication)` | Returns `bool`; **no** SnackBar |
| `launchWhatsAppReceipt` | `Future<bool> launchWhatsAppReceipt(context, {required customer, required double paidAmount, String? weekDate, double? balanceDueOverride})` — returns `false` if `ten.length < 10` | `launchUrl(Uri.https('wa.me', '/91$ten', {'text': msg}), mode: LaunchMode.externalApplication)` | Returns `bool`; **no** SnackBar |
| `copyPhone` | `Future<void> copyPhone(context, {required String phone})` — no-op if `digitsOnly` is empty | `Clipboard.setData(ClipboardData(text: digits))` | `HapticFeedback.lightImpact()` + 2 s SnackBar (replaces current): `"Phone number copied: $digits"` / `"ఫోన్ నంబర్ కాపీ అయింది: $digits"` |

**Placeholder calculation details:**
- `launchWhatsAppReminder`:
  - `name` = `customer.name.isNotEmpty ? customer.name : customer.id`
  - `due` = `LedgerCalculator.balanceDue(customer)`
  - `prevAmt` = `customer.paymentForWeek(prevWeek?.id)` (`0` if `prevWeek == null`)
  - `{amount}` = `CurrencyFormatter.formatInr(prevAmt > 0 ? prevAmt : due)` (last week's installment if paid, otherwise full remaining balance)
  - `{balance}` = `CurrencyFormatter.formatInr(due)`
- `launchWhatsAppReceipt`:
  - `name` = `customer.name.isNotEmpty ? customer.name : customer.id`
  - `due` = `balanceDueOverride ?? LedgerCalculator.balanceDue(customer)`, clamped to `due < 0 ? 0 : due`
  - `effectiveDate` = trimmed `weekDate` when non-empty, else `WeekDateUtils.formatDmy(DateTime.now())` (`DD/MM/YYYY`)
  - `{amount}` = `CurrencyFormatter.formatInr(paidAmount)`, `{date}` = `effectiveDate`, `{balance}` = `CurrencyFormatter.formatInr(max(0, due))`

#### 7.9.3 Exact WhatsApp message templates (EN & TE)

Defined in `lib/core/l10n/app_en.arb` (L223–239) and `lib/core/l10n/app_te.arb` (L161–162). Both use whole-rupee `CurrencyFormatter.formatInr` values (e.g. `₹ 500`, `₹ 3,000`).

**Payment reminder (`whatsappPaymentReminder(name, amount, balance)`):**
- **EN:**
  ```text
  Namaste {name} garu, reminder from FinRoute: Your weekly installment of {amount} is due. Remaining loan balance: {balance}. Thank you!
  ```
- **TE:**
  ```text
  నమస్కారం {name} గారు, FinRoute నుండి రిమైండర్: మీ వారం లోన్ వాయిదా మొత్తం {amount} చెల్లించవలసి ఉంది. మిగిలిన మొత్తం బకాయి: {balance}. ధన్యవాదాలు!
  ```

**Payment receipt (`whatsappPaymentReceipt(name, amount, date, balance)`):**
- **EN:**
  ```text
  Namaste {name} garu, thank you! Received payment of {amount} towards your loan on {date}. Remaining loan balance: {balance}. - FinRoute
  ```
- **TE:**
  ```text
  నమస్కారం {name} గారు, ధన్యవాదాలు! మీ లోన్ ఖాతాకు {amount} మొత్తం {date} న జమ అయింది. మిగిలిన మొత్తం బకాయి: {balance}. - FinRoute
  ```

*(The ARB files also define `whatsappLeadInquiry` for marketing/support inquiries on the welcome screen; `BorrowerActions` uses only the two borrower templates above.)*

#### 7.9.4 Long-press quick menu (`showLongPressMenu`)

```dart
static Future<void> showLongPressMenu(
  BuildContext context, {
  required LedgerCustomer customer,
  required VoidCallback onOpenDetails,
  required VoidCallback onRenew,
  VoidCallback? onEdit,
  LedgerWeek? activeWeek,
  LedgerWeek? previousWeek,
})
```

Fires `HapticFeedback.mediumImpact()`, then opens `showFinRouteActionSheet<String>`:
- **Title:** `displayName` (`customer.name.isNotEmpty ? customer.name : customer.id`).
- **Subtitle:** `'${customer.id}, ${isTelugu ? 'బాకీ' : 'Due'} ${CurrencyFormatter.formatInr(due)}'`.
- Pre-computed receipt amount: `weekPaid = activeWeek != null ? customer.paymentForWeek(activeWeek.id) : 0.0`; `receiptAmt = weekPaid > 0 ? weekPaid : LedgerCalculator.totalPaid(customer)`.

Options appear in this exact order (filtered by condition):

| # | Value | Visibility condition | Label EN / TE | Subtitle EN / TE | Icon (fg on bg) | Dispatched action |
|---|---|---|---|---|---|---|
| 1 | `receipt` | `hasWhatsApp && receiptAmt > 0` | "Send WhatsApp receipt" / "WhatsApp రసీదు పంపండి" | `"₹ X  payment confirmation"` / `"₹ X  చెల్లింపు ధృవీకరణ"` | `receiptText` (`p.paid` on `p.paidSoft`) | `launchWhatsAppReceipt(customer:, paidAmount: receiptAmt, weekDate: activeWeek?.date)` |
| 2 | `reminder` | `hasWhatsApp && due > 0` | "Send WhatsApp reminder" / "WhatsApp రిమైండర్ పంపండి" | `"Reminder for ₹ X due"` / `"బాకీ ₹ X సందేశం"` | `messageCircle` (`p.paid` on `p.paidSoft`) | `launchWhatsAppReminder(customer:, prevWeek: previousWeek)` |
| 3 | `call` | `hasPhone` | `l10n.actionCall` ("Call" / "కాల్ చేయండి") | `PhoneFormatter.digitsOnly(phone)` | `phone` (`p.accent` on `p.accentSoft`) | `launchDialer(customer.phone)` |
| 4 | `copy_phone` | `hasPhone` | "Copy phone number" / "ఫోన్ నంబర్ కాపీ చేయండి" | — | `copy` (`p.inkSecondary` on `p.surfaceSubtle`) | `copyPhone(context, phone: customer.phone)` |
| 5 | `details` | Always | "Open full details" / "పూర్తి వివరాలు చూడండి" | — | `userRound` (`p.accent` on `p.accentSoft`) | `onOpenDetails()` |
| 6 | `edit` | `onEdit != null` | `l10n.actionEdit` ("Edit" / "సవరించు") | — | `pencil` (`p.violet` on `p.villageTint`) | `onEdit?.call()` |
| 7 | `renew` | Always | `l10n.actionRenewLoan` ("Renew loan" / "లోన్ పునరుద్ధరించు") | — | `refreshCw` (`p.waitingDark` on `p.waitingSoft`) | `onRenew()` |

Guards `if (!context.mounted || action == null) return;` before dispatching.

#### 7.9.5 Call sites & behavioral divergences

- **Direct `BorrowerActions` callers:**
  - `LedgerDirectoryTab` (Cards row long-press, disabled in reorder mode): `showLongPressMenu` with `onEdit`, `activeWeek: state.activeCollectWeek`, `previousWeek: state.previousCollectWeek`.
  - `QuickCollectTab`: `showLongPressMenu` (**without** `onEdit`, so the Edit row is omitted), plus `launchWhatsAppReceipt` from the post-save SnackBar action (`"Receipt"` / `"రసీదు"`, passing `balanceDueOverride: updatedDue` so the balance reflects the just-saved payment immediately).
  - `UnpaidReminderQueueSheet`: `launchDialer` (card call icon) and `launchWhatsAppReminder` (`"WhatsApp & next"`, passing `prevWeek: widget.previousWeek`).
- **Local inline helpers that diverge from `BorrowerActions`:**
  - `LedgerDirectoryTab` (§7.1.10) and `CustomerQuickSheet` (§7.7.4) do not call `BorrowerActions.launchWhatsAppReminder` / `launchWhatsAppReceipt` / `launchDialer`; they invoke `launchUrl` directly with two subtle differences:
    1. For reminders, they scan `openWeeks` backwards for the **latest non-zero open-week payment** (rather than checking only `previousWeek`).
    2. `CustomerQuickSheet` displays failure SnackBars (`"Could not open phone dialer."` / `"డయలర్ తెరవడం సాధ్యం కాలేదు."`, `"Could not open WhatsApp."` / `"WhatsApp తెరవడం సాధ్యం కాలేదు."`), whereas `BorrowerActions` and `LedgerDirectoryTab` fail silently. Its receipt date also falls back to `openWeeks.last.date` or literal `'today'` instead of today's `DD/MM/YYYY`.

---

### 7.10 Formatters (`formatters.dart`)

`lib/core/utils/formatters.dart` (72 lines) defines two pure `abstract final` classes: `CurrencyFormatter` and `PhoneFormatter`.

#### 7.10.1 `CurrencyFormatter`

Uses `intl` (`^0.20.2`) `NumberFormat` configured with the Indian numbering pattern and `'en_IN'` locale (last 3 digits grouped, then pairs of 2: `12,34,56,789`):

```dart
static final NumberFormat _wholeFormat   = NumberFormat('#,##,##0', 'en_IN');
static final NumberFormat _decimalFormat = NumberFormat('#,##,##0.00', 'en_IN');
```

| Method | Signature | Behavior & edge cases |
|---|---|---|
| `formatInr` | `String formatInr(num amount)` | Rounds finite input via `amount.round()` (half away from zero); non-finite (`NaN`, `±Infinity`) → `0`. Negative values format as `'- ₹ <grouped>'` (ASCII hyphen, space, `₹`, space); non-negative as `'₹ <grouped>'`. Because rounding happens before the `< 0` check, `-0.4` → `'₹ 0'` (no negative zero) while `-0.5` → `'- ₹ 1'`. |
| `formatDecimalInr` | `String formatDecimalInr(num amount)` | Converts finite input to `double` (non-finite → `0.0`). Negative (`safe < 0`) formats as `'- ₹ <grouped.00>'`; non-negative as `'₹ <grouped.00>'`. Edge case: tiny negative `-0.001` passes `safe < 0` and formats as `'- ₹ 0.00'`; IEEE `-0.0` is not `< 0`, so formats as `'₹ 0.00'`. |
| `formatPaiseWhole` | `String formatPaiseWhole(int paise)` | `formatInr(paise / 100.0)` — converts integer paise to whole rupees. |
| `formatPaiseDecimal` | `String formatPaiseDecimal(int paise)` | `formatDecimalInr(paise / 100.0)` — converts integer paise to 2-decimal rupees. |
| `rupeesToPaise` | `int rupeesToPaise(num rupees)` | Returns `0` if `!rupees.isFinite`, else `(rupees * 100).round()`. Avoids binary float drift when persisting/comparing amounts as integer paise. |
| `paiseToRupees` | `double paiseToRupees(int paise)` | `paise / 100.0` (used for Supabase numeric writes). |
| `formatEditable` | `String formatEditable(num amount, {bool blankWhenZero = true})` | Plain numeric string for `TextEditingController`s (no `₹`, no commas). Non-finite → `0.0`. When `0`, returns `''` if `blankWhenZero` is true, else `'0'`. Whole values (`safe == safe.roundToDouble()`) emit `safe.round().toString()`; fractional values emit `safe.toStringAsFixed(2)`. Preserves leading `-` on negatives. |

#### 7.10.2 `PhoneFormatter`

Uses `static final RegExp _nonDigits = RegExp(r'\D')`:

| Method | Signature | Behavior & edge cases |
|---|---|---|
| `digitsOnly` | `String digitsOnly(String phone)` | Strips every non-ASCII-digit character (`+`, `-`, spaces, parens, letters). |
| `indianTenDigits` | `String indianTenDigits(String phone)` | Calls `digitsOnly(phone)`; if `length >= 10`, returns the **last 10 digits** (`substring(length - 10)`) to strip `+91`, `91`, or leading `0`. If `< 10` digits, returns all digits unchanged. |
| `hasDialablePhone` | `bool hasDialablePhone(String phone)` | `digitsOnly(phone).length >= 7` (permits local 7-digit landlines as well as 10-digit mobiles). |
| `hasWhatsAppPhone` | `bool hasWhatsAppPhone(String phone)` | `indianTenDigits(phone).length >= 10` (strictly requires 10 digits for `wa.me/91<10>`). |

#### 7.10.3 Companion formatting outside `formatters.dart`

To avoid duplicating or misplacing helpers during a rebuild, note where related formatters live:
- **Compact Indian currency (charts):** File-private `_formatCompactAxisInr(double value)` in `lib/core/widgets/aurora_widgets.dart` (L17–32), used by both `WeeklyCollectionTrendCard` and `CashFlowOverviewChart` Y-axes: `≤ 0` → `'₹0'`; `≥ 1,00,00,000` → `'₹<n>Cr'`; `≥ 1,00,000` → `'₹<n>L'`; `≥ 1,000` → `'₹<n>k'` (0 decimals when scaled unit `≥ 10`, else 1 decimal); `< 1,000` → `'₹${value.round()}'`.
- **Privacy masking:** Handled in presentation widgets via `context.isPrivacyMode` (`PrivacyCubit`), not inside `CurrencyFormatter`: `AnimatedRupeeText` and `RuledSummaryPanel` display `'₹ ••,•••'`; `WeeklyCashTab`'s 3-way formula strip displays `'₹ ••••'`.
- **Number parsing:** No dedicated parser in `formatters.dart`; fields use `FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))` (or `^-?\d*\.?\d{0,2}` when `allowNegative: true`) followed by `double.tryParse(ctrl.text.trim()) ?? 0`.
- **Date parsing & formatting:** Lives in `lib/core/utils/week_date_utils.dart` (`WeekDateUtils`: `parseFlexibleDate` rejecting calendar overflows like `31/02/2026`, `formatDmy` → `DD/MM/YYYY`, `formatIsoDate` → `YYYY-MM-DD`, `toIsoDate`, `toDisplayDate`, `recalculateWeeklyDates`, `addMonthsClamped`, `nextSundayMidnight`).

#### 7.10.4 Input → output examples (verified by `test/core/utils/formatters_test.dart`)

| Method | Input | Output |
|---|---|---|
| `CurrencyFormatter.formatInr` | `0` | `'₹ 0'` |
| `CurrencyFormatter.formatInr` | `500` | `'₹ 500'` |
| `CurrencyFormatter.formatInr` | `12600` | `'₹ 12,600'` |
| `CurrencyFormatter.formatInr` | `123456` | `'₹ 1,23,456'` |
| `CurrencyFormatter.formatInr` | `1529600` | `'₹ 15,29,600'` |
| `CurrencyFormatter.formatInr` | `-500` / `-123456` | `'- ₹ 500'` / `'- ₹ 1,23,456'` |
| `CurrencyFormatter.formatInr` | `double.nan` / `double.infinity` / `-0.4` | `'₹ 0'` |
| `CurrencyFormatter.formatDecimalInr` | `12600` / `407600.5` | `'₹ 12,600.00'` / `'₹ 4,07,600.50'` |
| `CurrencyFormatter.formatDecimalInr` | `-99.9` | `'- ₹ 99.90'` |
| `CurrencyFormatter.rupeesToPaise` | `12600.50` / `double.nan` | `1260050` / `0` |
| `CurrencyFormatter.paiseToRupees` | `1260050` | `12600.5` |
| `CurrencyFormatter.formatPaiseWhole` | `112200000` | `'₹ 11,22,000'` |
| `CurrencyFormatter.formatPaiseDecimal` | `1260050` | `'₹ 12,600.50'` |
| `CurrencyFormatter.formatEditable` | `0` (`blankWhenZero: true` / `false`) | `''` / `'0'` |
| `CurrencyFormatter.formatEditable` | `500.0` / `500.5` / `-250` / `double.nan` | `'500'` / `'500.50'` / `'-250'` / `''` |
| `PhoneFormatter.digitsOnly` | `'+91 98765-43210'` | `'919876543210'` |
| `PhoneFormatter.indianTenDigits` | `'+91 98765-43210'` / `'1234567'` | `'9876543210'` / `'1234567'` |
| `PhoneFormatter.hasDialablePhone` | `'1234567'` / `'12345'` | `true` / `false` |
| `PhoneFormatter.hasWhatsAppPhone` | `'+91 98765 43210'` / `'1234567'` | `true` / `false` |
| `_formatCompactAxisInr` (`aurora_widgets.dart`) | `0` / `950` / `1200` / `12000` / `150000` / `23000000` | `'₹0'` / `'₹950'` / `'₹1.2k'` / `'₹12k'` / `'₹1.5L'` / `'₹2.3Cr'` |

---

### 7.11 Weekly cash tab & Cash book (`weekly_cash_tab.dart`)

#### 7.11.1 Purpose, entry points & local state

`WeeklyCashTab` (`lib/features/cash/presentation/widgets/weekly_cash_tab.dart`, 1072 lines) is the **Cash** tab (index 2 of `LedgerShellScreen`: `FloatingDockItem(icon: LucideIcons.wallet, label: l10n.navCash)` = `"Cash"` / `"నగదు"`). It lets the operator reconcile each open collection week's cash in hand (opening balance + inflows − outflows + notes) and review an open-period **Cash book** with an inflow-vs-outflow bar chart.

- **Entry points:**
  1. Bottom navigation dock tab 2 (lazily mounted inside `RepaintBoundary` when first visited, receiving `scrollController: _tabScrollControllers[2]` for scroll-to-top on re-tap).
  2. Tapping any week's cash cell in the Ledger **Full table** 6-row cash footer (§7.4.9) → `onJumpToCashWeek(weekId)` calls `cubit.selectCashWeek(weekId)` and switches to tab 2.
- **Local `State` fields:**
  - `bool _showCashBook = false` (Weekly vs Cash book segmented toggle; local only, not persisted).
  - `String? _loadedWeekId` + `_lastRawPrev` (`double?`), `_lastRawExpenses`, `_lastRawGiven`, `_lastRawSalaries` (`double`), `_lastRawNotes` (`String`) for dirty/external-change sync.
  - `bool _customPrevEnabled = false` (manual previous-cash override toggle).
  - `ScrollController _weekScrollCtrl` + `Map<String, GlobalKey> _weekChipKeys` (auto-scroll active week pill into view).
  - Five `TextEditingController`s + five `FocusNode`s (`_prevCashCtrl`, `_expensesCtrl`, `_givenCtrl`, `_salariesCtrl`, `_notesCtrl`). `_anyFocused` is true if any of the five has focus.

#### 7.11.2 Rolling cash carry-forward reconciliation model & formulas

Computed purely by `LedgerCalculator.computeReconciliation` (`ledger_calculator.dart`, L186–266) across **all** `snapshot.weeks` in chronological order (`LedgerState.fullReconciliation`), starting from `rollingCash = 0.0`.

First, `snapshot.adjustments` (`LedgerAdjustment`) are summed per `weekId` into four buckets: `'payment'`, `'expenses'`, `'amount_given'`, `'salaries'`. Then for each week `w`:

```text
entry         = reconMap[w.id] ?? WeeklyReconEntry(weekId: w.id)
frozen        = entry.collectionsSnapshot != null

collections   = frozen
                  ? entry.collectionsSnapshot!
                  : weekCollections(customers, w.id, archive) + adj[w.id]['payment']

hasCustomPrev = entry.prevCash != null
prevCash      = hasCustomPrev ? entry.prevCash! : rollingCash

expenses      = entry.expenses    + adj[w.id]['expenses']
amountGiven   = entry.amountGiven + adj[w.id]['amount_given']
salaries      = entry.salaries    + adj[w.id]['salaries']

netCash       = prevCash + collections - expenses - amountGiven - salaries
rollingCash   = netCash   // carried forward as next week's default prevCash
```

Key model properties:
- **Gross week collections (`weekCollections`):** For every non-divider customer, sums `c.payments[w.id] + past`, where `past = c.pastCyclePayments[w.id]`. If `past == 0` and `archive` is non-empty, scans `archive` for the first `ArchivedLoan` matching `originalId == c.id`, `a.id == c.id`, or case-insensitive trimmed `name` that contains `w.id` in `a.payments`. Renewing a borrower therefore never erases their historical weekly cash inflow.
- **Manual carry-forward override:** When `entry.prevCash != null` (`hasCustomPrev = true`), the rolling chain resets to that manual value at week `w` (which may be negative) and cascades forward from `netCash` to all subsequent weeks that lack their own override. Saving with `prevCash: null` restores automatic carry-forward from the preceding week's `netCash` (or `0` for Week 1).
- **Open-period slicing (`LedgerState.openReconciliation`):**
  - When no closed periods exist, `openReconciliation` is `fullReconciliation`.
  - When closed periods exist, `openReconciliation` filters `computedWeeks` to `openWeeks` IDs (preserving each week's already-carried-forward `prevCash` from the last closed week!) and sums `grandTotalCollections`, `grandTotalExpenses`, `grandTotalGiven`, `grandTotalSalaries` across open weeks only, while keeping `rollingCash = fullReconciliation.rollingCash`.
- **Closed / locked weeks:** Because `WeeklyCashTab` reads exclusively from `state.openWeeks` and `state.openReconciliation`, weeks belonging to a `ClosedPeriod` (`col ≤ maxEndCol`) never appear in the week selector, swipe carousel, or tab Cash book — they are immutable by exclusion rather than rendered with a read-only lock state. Historical closed weeks are inspected read-only in **Periods → Cash book** (`PeriodsScreen._buildCashBookTab`), and corrections to closed weeks are booked forward as `LedgerAdjustment`s on an open week.
- **Frozen snapshot nuance:** If an open week has a non-null `WeeklyReconEntry.collectionsSnapshot`, `ComputedWeekCash.collectionsFrozen` is `true` and `collections` stays frozen at that snapshot (preserved across saves in `LedgerCubit.updateReconciliation`), while outflow fields remain editable.
- **Live-preview vs adjustment nuance:** While editing in Weekly mode, `liveExp`, `liveGiven`, `liveSal` are parsed directly from the raw `WeeklyReconEntry` text controllers, whereas `liveCollections` comes from `computed.collections` (which includes `'payment'` adjustments). If an open week has non-zero `'expenses'`, `'amount_given'`, or `'salaries'` `LedgerAdjustment`s, those adjustments appear in `ComputedWeekCash` (Cash book & Full table footer) but are not added into the Weekly vault's live preview while typing.

#### 7.11.3 Loading, empty states & pull-to-refresh

- **Initial loading:** `state.isInitialLoading && state.snapshot.isEmpty` → `const LedgerSkeletonView()`.
- **No open weeks:** `state.openWeeks.isEmpty || state.activeCashWeek == null` → `AppEmptyState(icon: LucideIcons.wallet, title: l10n.cashTitle, description: l10n.quickCollectAddWeekFirst)` (no CTA button).
- **Pull-to-refresh:** Outer `RefreshIndicator(color: p.accent)` wraps `ListView(controller: widget.scrollController, padding: EdgeInsets.fromLTRB(16, 12, 16, 134), physics: AlwaysScrollableScrollPhysics())`. On refresh: sets `_loadedWeekId = null` (so refreshed values repopulate the fields) and awaits `context.read<LedgerCubit>().refreshFromCloud()`.

#### 7.11.4 Weekly mode layout & controls (`_showCashBook == false`)

```
┌──────────────────────────────────────────────┐
│ Treasury                  [ Weekly | Cash book ] │ ← header + height-36 toggle
│ Weekly cash settlement                       │
│ (Week 3  15/02)(Week 4  22/02)(Week 5  01/03)│ ← h=34 h-scroll pills (auto-scroll)
│ ╭──────────────────────────────────────────╮ │ ← FinRouteVaultCard (swipe ←/→ weeks)
│ │ Net cash in hand         [👁] [ In hand ]│ │   emerald glow; Deficit (red) if < 0
│ │ ₹ 14,000.00                              │ │   AnimatedRupeeText 29, decimal: true
│ │ ┌──────────┬──────────┬──────────┐       │ │   vaultSurface 3-way formula strip
│ │ │ Opening  │ + Inflow │ − Outflow│       │ │   whole-rupee formatInr
│ │ │ ₹ 10,500 │ ₹ 4,500  │ ₹ 1,000  │       │ │   (masks as '₹ ••••' in privacy mode)
│ │ └──────────┴──────────┴──────────┘       │ │
│ ╰──────────────────────────────────────────╯ │
│ ╭──────────────────────────────────────────╮ │ ← FinRouteGroupedCard (dividerIndent 58)
│ │ [☐] Override previous cash manually      │ │   reveals signed AmountField + Reset link
│ │   ┌ Previous cash in hand              ┐ │ │   (FinRouteAnimatedReveal when checked)
│ │   │ [ ₹                       10500 ]  │ │ │   allowNegative: true
│ │   └           ↺ Use auto carry-forward ┘ │ │
│ ├──────────────────────────────────────────┤ │
│ │ [🧾] Expenses & adjustments  [ ₹   200 ] │ │   Deduction · w=122 h=38 input box
│ ├──────────────────────────────────────────┤ │
│ │ [💵] Loan amounts given      [ ₹     0 ] │ │   Disbursement
│ ├──────────────────────────────────────────┤ │
│ │ [👥] Salaries                [ ₹   800 ] │ │   Payroll
│ ├──────────────────────────────────────────┤ │
│ │ Cash notes (optional)                    │ │   FinRouteTextField (maxLines: 2)
│ │ [ Field expenses or settlement remarks ] │ │
│ ╰──────────────────────────────────────────╯ │
│ [          ✓ Save cash settlement          ] │ ← FinRouteButton expand (explicit save)
│                   … bottom padding 134       │
└──────────────────────────────────────────────┘
```

1. **Header & view toggle:** Left column shows `"Treasury"` / `"నగదు"` (`titleMedium` 17 px w700) and `"Weekly cash settlement"` / `"వారపు నగదు లెక్క"` (`labelSmall` `p.slateMuted` w500). Right side (`gap 10`): `FinRouteSegmentedControl<bool>(height: 36)` switching between `false` (`"Weekly"` / `"వారం"`) and `true` (`l10n.periodsCashBook` = `"Cash book"` / `"నగదు పుస్తకం"`).
2. **Week timeline pills:** `SizedBox(height: 34)` → horizontal `SingleChildScrollView(controller: _weekScrollCtrl, padding: right 8)` over `state.openWeeks` (8 px gaps).
   - Label: `w.date.isNotEmpty ? '${w.label}  ${w.date}' : w.label` (two spaces).
   - `AnimatedContainer(170 ms easeOutCubic, zero if animations disabled)`, padding h13, `AppRadii.badge`. Selected → `AppColors.primaryActionGradient`, transparent border, `AppColors.pillShadow`, white w700 `labelSmall`. Unselected → `p.surface`, border `p.rule`, `p.inkSecondary` w500.
   - Tap resets `_loadedWeekId = null` and calls `cubit.selectCashWeek(w.id)`.
   - Active week defaults to `state.activeCashWeek` (selected week if still in `openWeeks`, else `openWeeks.last`).
   - Post-frame auto-scroll on week change: calls `Scrollable.ensureVisible(targetCtx, alignment: 1, duration: 180 ms)` via `_weekChipKeys[w.id]`; if unmounted/off-tree, falls back to proportional `_weekScrollCtrl.jumpTo((idx / (weeks.length - 1)) * maxScrollExtent)`.
3. **Obsidian Treasury Waterfall Vault:**
   - Wrapped in `GestureDetector(onHorizontalDragEnd)` when `weeks.length > 1`: horizontal fling with `|primaryVelocity| >= 240` steps to `curIdx - 1` (swipe right, `vx > 0`) or `curIdx + 1` (swipe left, `vx < 0`), triggers `HapticFeedback.selectionClick()`, resets `_loadedWeekId = null`, and calls `cubit.selectCashWeek(weeks[nextIdx].id)`.
   - `FinRouteVaultCard(padding: 16,15,16,14, accentGlow: AppColors.vaultEmerald)`:
     - Header row: `l10n.cashNetClosing` (`labelMedium` `AppColors.vaultMuted` w500), `VaultPrivacyToggleButton(size: 28)`, gap 6, status pill (`padding h8 v3`, `AppRadii.badge`):
       - `liveNet < 0`: `"Deficit"` / `"లోటు"`, fill `AppColors.danger` α0.16, border α0.42, text `#FDA4AF` 10 px w700.
       - `liveNet >= 0`: `"In hand"` / `"సమతుల్యం"`, fill `AppColors.vaultEmerald` α0.16, border α0.42, text `vaultEmerald` 10 px w700.
     - Hero figure (gap 5): `FittedBox(scaleDown, centerLeft)` → `AnimatedRupeeText(amount: liveNet, decimal: true, fontSize: 29, color: liveNet < 0 ? Color(0xFFFCA5A5) : Colors.white)`. Renders **2 decimal places** (`formatDecimalInr`) and masks as `'₹ ••,•••'` in privacy mode.
     - 3-way Live Accounting Formula Strip (gap 13): `Container(padding h11 v10, color: vaultSurface, AppRadii.input, border: vaultBorder)` → `IntrinsicHeight(Row)` with three `_MiniStat(onDark: true)` separated by `VerticalDivider(width: 14, thickness: 1, color: vaultBorder)`:
       - `"Opening"` / `"ప్రారంభం"`: `formatInr(livePrev)` (white)
       - `"+ Inflow"` / `"+ వసూళ్లు"`: `formatInr(liveCollections)` (`AppColors.vaultEmerald`)
       - `"− Outflow"` / `"− ఖర్చులు"`: `formatInr(totalOutflow)` (`AppColors.champagneLight` if `> 0`, else `vaultMuted`)
       - When `context.isPrivacyMode` is true, all three values render `'₹ ••••'`.
4. **Invoice-Style Outflow Ledger Sheet (`FinRouteGroupedCard(dividerIndent: 58)`):**
   - **Row 1 — Manual opening cash override** (`padding 14,11,14,11`):
     - `FinRouteCheckboxRow(value: _customPrevEnabled)` labelled `"Override previous cash manually"` / `"మునుపటి నగదును మాన్యువల్‌గా మార్చు"` (`bodySmall` `p.inkSecondary` w600). Unchecking immediately resets `_prevCashCtrl.text = CurrencyFormatter.formatEditable(computed.prevCash)`.
     - `FinRouteAnimatedReveal(visible: _customPrevEnabled)` (top padding 10):
       - `FinRouteAmountField(label: l10n.cashPreviousInHand, controller: _prevCashCtrl, focusNode: _prevFocus, allowNegative: true, onChanged: (_) => setState(() {}))` — `allowNegative: true` permits signed decimals (`^-?\d*\.?\d{0,2}`) for opening deficits.
       - Right-aligned `TextButton.icon(LucideIcons.rotateCcw 13.5, label: l10n.cashResetManual)` (when `computed != null`): unchecks `_customPrevEnabled` and restores `_prevCashCtrl.text`. Changes still require tapping Save to persist `prevCash: null`.
   - **Rows 2–4 — Outflow line items (`_TreasuryLineItemRow`, padding h14 v11):**

     | Row | Icon badge (34 px, icon 16 px) | Label (ARB) | Subtitle EN / TE | Controller |
     |---|---|---|---|---|
     | Expenses | `receipt` (`p.waiting` on `p.waitingSoft`) | `cashExpenses` | Deduction / తగ్గింపు | `_expensesCtrl` |
     | Loans given | `banknoteArrowUp` (`p.accent` on `p.accentSoft`) | `cashAmountGiven` | Disbursement / కొత్త లోన్లు | `_givenCtrl` |
     | Salaries | `users` (`p.violet` on `p.villageTint`) | `cashSalaries` | Payroll / సిబ్బంది | `_salariesCtrl` |

     Each row has a trailing `122 × 38` input box (`p.surfaceInput`, radius 10, border `p.ruleStrong`, leading `'₹'` 13.5 `p.slate`, right-aligned borderless `TextField` with `decimal: true`, `FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$'))`, hint `'0'`, `AppTypography.amount` 14.5 `p.ink`). Every keystroke triggers `setState(() {})` to recalculate the Vault card live.
   - **Row 5 — Cash notes** (`padding 14,12,14,14`): `FinRouteTextField(label: l10n.cashNotesLabel, hintText: l10n.cashNotesHint, controller: _notesCtrl, focusNode: _notesFocus, maxLines: 2)`.
5. **Save button (gap 14):** `FinRouteButton(label: 'Save cash settlement' / 'నగదు లెక్క సేవ్ చేయండి', icon: LucideIcons.check, expand: true)` → `_saveSettlement(context, activeWeek.id)`.

#### 7.11.5 Controller sync, live preview & persistence (`LedgerCubit`)

- **Sync guard (`_syncControllers`):** Called during `build` whenever `computed != null`. It reloads the five controllers from `state.snapshot.weeklyReconciliation[computed.weekId]` **only** when either:
  1. `weekChanged` (`_loadedWeekId != computed.weekId`), or
  2. `externalChanged`: `!_anyFocused` AND any raw persisted field (`prevCash`, `expenses`, `amountGiven`, `salaries`, `notes`) changed since `_lastRaw*` (e.g. cloud refresh).
  Active user typing is therefore never overwritten by background rebuilds.
- **Explicit save (no auto-save):** Typing updates only the local preview in the vault card. Switching weeks or pulling to refresh before tapping Save discards unsaved edits.
- **Live formula in `build`:**
  ```dart
  livePrev        = _customPrevEnabled ? (double.tryParse(_prevCashCtrl.text.trim()) ?? 0) : (computed?.prevCash ?? 0);
  liveCollections = computed?.collections ?? 0;
  totalOutflow    = liveExp + liveGiven + liveSal;
  liveNet         = livePrev + liveCollections - totalOutflow;
  ```
- **Persistence (`_saveSettlement` → `LedgerCubit.updateReconciliation`):**
  1. Unfocuses keyboard (`FocusScope.of(context).unfocus()`).
  2. Parses `prev = _customPrevEnabled ? (double.tryParse(_prevCashCtrl.text.trim()) ?? 0) : null`, `exp`, `given`, `sal` (each defaulting to `0`), and `notes = _notesCtrl.text.trim()`.
  3. Calls `context.read<LedgerCubit>().updateReconciliation(weekId:, prevCash: prev, expenses: exp, amountGiven: given, salaries: sal, notes: notes)`.
  4. `LedgerCubit.updateReconciliation` (`ledger_cubit.dart`, L1359–1420):
     - Builds a new `WeeklyReconEntry` preserving `existing?.collectionsSnapshot`.
     - Optimistically updates `state.snapshot.weeklyReconciliation[weekId]` and emits.
     - Commits atomically to Drift + offline outbox via `_repository.commitSnapshotMutation` with:
       - `actionType: 'recon'`
       - `payload: {'weekId': weekId, 'values': {'prevCash': prevCash, 'expenses': expenses, 'amountGiven': amountGiven, 'salaries': salaries, 'notes': effectiveNotes}}`
       - `coalesceKey: 'recon:$weekId'` (multiple offline edits to the same week collapse into one queued mutation)
       - `label: 'Cash settlement for $weekLabel'`
     - Emits toast: `"Saved cash settlement for $weekLabel."` / `"$weekLabel నగదు లెక్క సేవ్ అయ్యింది."`

#### 7.11.6 Cash book mode (`_CashBookList` & `CashFlowOverviewChart`)

Switching the header segmented control to **Cash book** (`_showCashBook == true`) renders `_CashBookList(summary: state.openReconciliation)`:

```
┌──────────────────────────────────────────────┐
│ Treasury                  [ Weekly | Cash book ] │
│ Weekly cash settlement                       │
│ ╭──────────────────────────────────────────╮ │ ← FinRouteVaultCard (p=16, emerald glow)
│ │ Total collections     Net cash in hand   │ │
│ │ ₹ 45,000 (emerald)    ₹ 14,000           │ │
│ │ ┌──────────┬──────────────┬────────────┐ │ │   vaultSurface 3-column strip
│ │ │ Expenses │ Loans given  │ Salaries   │ │ │
│ │ │ ₹ 2,000  │ ₹ 25,000     │ ₹ 4,000    │ │ │
│ │ └──────────┴──────────────┴────────────┘ │ │
│ ╰──────────────────────────────────────────╯ │
│ ╭──────────────────────────────────────────╮ │ ← CashFlowOverviewChart (fl_chart BarChart)
│ │ [📊] Weekly cash flow  ● Inflow ● Outflow│ │   last 6 open weeks, h=112
│ │ ₹15k ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │ │   paired 12 px bars (green / amber)
│ │ ₹7.5k   █▄   █▄   █▄   █▄   █▄   █▄      │ │   tap bar → dark tooltip
│ │   ₹0    W1   W2   W3   W4   W5   W6      │ │
│ ╰──────────────────────────────────────────╯ │
│ ╭──────────────────────────────────────────╮ │ ← FinRouteGroupedCard (newest week first)
│ │ Week 6                       ₹ 14,000    │ │   read-only rows
│ │ 08/03/2026                      Closing  │ │
│ │ [Open ₹ 10,500] [+ In ₹ 4,500] [− Out ₹ 1,000]│ ← _FlowPill Wrap (Out hidden if 0)
│ ├──────────────────────────────────────────┤ │
│ │ Week 5                       ₹ 10,500    │ │
│ │ …                                        │ │
│ ╰──────────────────────────────────────────╯ │
└──────────────────────────────────────────────┘
```

1. **Summary vault (`FinRouteVaultCard`, padding 16, `accentGlow: AppColors.vaultEmerald`):**
   - Top 2-column row: `kpiTotalCollections` = `summary.grandTotalCollections` (`vaultEmerald`) and `cashNetClosing` = `summary.rollingCash` (`#FCA5A5` if `< 0` else white).
   - Gap 12 + inner `vaultSurface` 3-column strip: `"Expenses"` / `"ఖర్చులు"` (`grandTotalExpenses`), `"Loans given"` / `"ఇచ్చిన లోన్లు"` (`grandTotalGiven`), `"Salaries"` / `"జీతాలు"` (`grandTotalSalaries`), all white.
   - *Note:* Unlike Weekly mode, `_CashBookList` does **not** check `context.isPrivacyMode` — amounts here remain unmasked when privacy mode is active.
2. **Weekly cash flow bar chart (`CashFlowOverviewChart`, `aurora_widgets.dart` L782–983):**
   - Returns `SizedBox.shrink()` if `weeks.isEmpty`. Slices to the **last 6** open weeks (`weeks.length > 6 ? weeks.sublist(weeks.length - 6) : weeks`).
   - Container: `RepaintBoundary` → `FinRouteGlassSurface(shadows: p.cardShadow)` → padding `14,13,14,11`.
   - Header: 28×28 icon tile (`p.accentSoft`, radius 8, `LucideIcons.chartColumn` 14 `p.accent`), title `"Weekly cash flow"` / `"వారపు నగదు ప్రవాహం"` (`titleSmall` w700), legend dots (`7 px` circles) for `p.paid` `"Inflow"` / `"వసూళ్లు"` and `p.waiting` `"Outflow"` / `"ఖర్చులు"`.
   - `fl_chart` `BarChart` (height 112 px, animation 350 ms, zero if animations disabled):
     - `maxY = maxVal <= 0 ? 1000.0 : maxVal * 1.2` over all visible `collections` and total outflows (`expenses + amountGiven + salaries`).
     - Horizontal dashed grid (`p.rule`, dash `[3, 4]`) every `topY / 2`; no vertical lines, no border.
     - Left titles (`reservedSize: 42`, interval `topY / 2`): `_formatCompactAxisInr(val)` (omits top-edge label if `val > topY * 0.96 && val < topY`).
     - Bottom titles: week label with leading `"Week "` (case-insensitive) shortened to `"W"` (10 px `p.slateMuted`).
     - Paired bars (`barsSpace: 4`, width 12 px, top radius 6): rod 0 (Inflow) vertical gradient `AppColors.paid` → `AppColors.vaultEmerald`; rod 1 (Outflow) solid `p.waiting`.
     - Touch tooltip (`AppColors.vaultDark`, radius 10): `"<label> (<Inflow|Outflow>)\n₹ X"` (white 11 px w700).
3. **Chronological week rows (`FinRouteGroupedCard`, only when `summary.computedWeeks.isNotEmpty`):**
   - Iterates `summary.computedWeeks.reversed` (**newest week first**). Rows are **read-only** (not tappable).
   - Header row (`padding h14 v12`): left = `w.label` (`titleSmall` w700) + `w.date` (10.5 `p.slateMuted`, if non-empty); right = `formatInr(w.netCash)` (`amount` 15, `p.danger` if `< 0` else `p.ink`) + `"Closing"` / `"ముగింపు"` (10 px `p.slateMuted`).
   - Pill strip (`Wrap(spacing: 6, runSpacing: 6)`, gap 9 above): `_FlowPill` (`padding h8 v3.5`, radius 8, `amount` 10.5 w600):
     - `"Open"` / `"ప్రారంభం"` + `w.prevCash` (`p.inkSecondary` on `p.surfaceSubtle`) — always shown.
     - `"+ In"` / `"వసూళ్లు"` + `w.collections` (`p.paidDark` on `p.paidSoft`) — always shown.
     - `"− Out"` / `"ఖర్చులు"` + `(w.expenses + w.amountGiven + w.salaries)` (`p.waitingDark` on `p.waitingSoft`) — shown only when outflow `> 0`.
   - Manual-override flags and cash notes are not rendered in Cash book rows.
4. **Relation to Periods Cash Book:** `WeeklyCashTab`'s Cash book covers **open-period weeks only**, with **no year filter** and **no link** to the Periods screen. The full all-time Cash book (combining closed periods and open weeks, with multi-year filter chips when weeks span > 1 calendar year) lives in `PeriodsScreen._buildCashBookTab` (`periods_screen.dart` L468+), reached from the Ledger quick-actions `"Periods"` chip or the More tab.

#### 7.11.7 Bilingual copy reference (Weekly Cash & Cash book)

| Key / location | English | Telugu |
|---|---|---|
| Header title / subtitle | Treasury / Weekly cash settlement | నగదు / వారపు నగదు లెక్క |
| Mode toggle | Weekly \| `periodsCashBook` = Cash book | వారం \| నగదు పుస్తకం |
| `cashTitle` (empty title) | Weekly cash settlement | వారపు నగదు లెక్క |
| `quickCollectAddWeekFirst` | Add a week column first to start collecting. | వసూలు ప్రారంభించడానికి ముందుగా ఒక వారాన్ని చేర్చండి. |
| `cashNetClosing` | Net cash in hand | నికర చేతిలో నగదు |
| Vault status badge | In hand / Deficit | సమతుల్యం / లోటు |
| Vault 3-way labels | Opening · + Inflow · − Outflow | ప్రారంభం · + వసూళ్లు · − ఖర్చులు |
| Manual override toggle | Override previous cash manually | మునుపటి నగదును మాన్యువల్‌గా మార్చు |
| `cashPreviousInHand` | Previous cash in hand | మునుపటి చేతిలో నగదు |
| `cashResetManual` | Use auto carry-forward | ఆటో మునుపటి నగదు వాడు |
| `cashExpenses` / subtitle | Expenses & adjustments / Deduction | ఖర్చులు మరియు సవరణలు / తగ్గింపు |
| `cashAmountGiven` / subtitle | Loan amounts given / Disbursement | ఇచ్చిన లోన్ మొత్తాలు / కొత్త లోన్లు |
| `cashSalaries` / subtitle | Salaries / Payroll | జీతాలు / సిబ్బంది |
| `cashNotesLabel` / `cashNotesHint` | Cash notes (optional) / Field expenses or settlement remarks | నగదు గమనికలు (ఐచ్ఛికం) / వసూలు ఖర్చులు లేదా వివరాలు |
| Save CTA | Save cash settlement | నగదు లెక్క సేవ్ చేయండి |
| Save toast (`LedgerCubit`) | Saved cash settlement for `<weekLabel>`. | `<weekLabel>` నగదు లెక్క సేవ్ అయ్యింది. |
| Cash book breakdown | Expenses · Loans given · Salaries | ఖర్చులు · ఇచ్చిన లోన్లు · జీతాలు |
| Chart title / legend | Weekly cash flow · Inflow · Outflow | వారపు నగదు ప్రవాహం · వసూళ్లు · ఖర్చులు |
| Cash book row & pills | Closing · Open · + In · − Out | ముగింపు · ప్రారంభం · వసూళ్లు · ఖర్చులు |

---

## 8. Features: 4-Month Periods, Archive, Change History & Exports

This section covers the "books-closing" and record-keeping layer of FinRoute Collect:

| Area | Source files |
|---|---|
| Period maths, archive JSON, upload, RPC | `lib/features/periods/data/period_close_service.dart` |
| Periods screen (3 tabs + Add-correction sheet) | `lib/features/periods/presentation/screens/periods_screen.dart` |
| Close-period wizard | `lib/features/periods/presentation/screens/close_period_screen.dart` |
| Loan archive screen | `lib/features/archive/presentation/screens/archive_screen.dart` |
| Audit trail service + screen | `lib/features/history/data/change_log_service.dart`, `lib/features/history/presentation/screens/change_history_screen.dart` |
| PDF / CSV / JSON export | `lib/features/exports/services/ledger_export_service.dart`, `lib/core/utils/csv_escaper.dart` |
| Helpers it relies on | `LedgerCalculator.openPeriodWeeks / isWeekInClosedPeriod / computePeriodDue / computeReconciliation / attachAdjustmentTotals`, `LedgerState.openWeeks / fullReconciliation / openReconciliation / openPeriodExportCustomers / periodDue`, `LedgerCubit.addAdjustment / deleteAdjustment / restoreArchivedLoan / deleteArchivedLoan / snoozePeriodReminder` |

DI (`lib/core/di/injection.dart`): all three services are get_it singletons:

```dart
ChangeLogService(sl<TenantSupabaseManager>())
LedgerExportService(sl<TenantSupabaseManager>())
PeriodCloseService(tenantManager: sl<TenantSupabaseManager>(), exportService: sl<LedgerExportService>())
```

All three use `TenantSupabaseManager.client` (the **tenant** Supabase project, not the control plane). If `client == null` they throw `StateError('Not connected to tenant database.')` (`closePeriod` uses `'Not connected to your database.'`).

Routes (`lib/core/router/app_routes.dart`, all use `FinRoutePageTransitions.slideFade`):

| Constant | Path | Screen |
|---|---|---|
| `AppRoutes.history` | `/ledger/history` | `ChangeHistoryScreen` |
| `AppRoutes.periods` | `/ledger/periods` | `PeriodsScreen` |
| `AppRoutes.closePeriod` | `/ledger/periods/close` | `ClosePeriodScreen` |
| `AppRoutes.archive` | `/ledger/archive` | `ArchiveScreen` |

All are pushed with `context.push(...)` (wrapped in `unawaited`), so the AppBar shows the default back arrow.

---

### 8.1 The period concept

#### 8.1.1 What a "period" is

The ledger is a growing list of weekly columns (`LedgerWeek{id, colIndex, label, date}`; `colIndex` is 1-based and falls back to `index + 1` when it is `0`). A **period** is a closed, locked, contiguous run of week columns, normally about 4 months (about 17 weeks). When a period is closed:

* a permanent PDF report, an optional CSV spreadsheet and a JSON archive (`finroute-period-archive` v1) are uploaded to the private Storage bucket `period-reports`;
* the server RPC `finroute_close_period` creates a `periods` row and locks those weeks;
* the closed weeks drop out of every "open" view: Collect, ledger table, exports, cash tab. They are still listed in the Cash book tab with a lock icon.

The client model is `ClosedPeriod` (`ledger_models.dart`):

| Field | Source column (`periods` table) | Notes |
|---|---|---|
| `id` | `id` | |
| `periodNo` | `period_no` | 1, 2, 3… |
| `startWeekId` / `endWeekId` | `start_week_id` / `end_week_id` | |
| `startCol` / `endCol` | `start_col` / `end_col` | inclusive column range; **this is what locks weeks** |
| `startDate` / `endDate` | `start_date` / `end_date` | converted with `WeekDateUtils.toDisplayDate` → `DD/MM/YYYY` |
| `status` | `status` (default `'closed'`) | `'purged'` means only the reports are left ("Report only") |
| `totals` | `totals` (jsonb) | same map as `PeriodCloseReport.toTotalsJson()` |
| `pdfPath` / `sheetPath` / `jsonPath` | `pdf_path` / `sheet_path` / `json_path` | Storage object paths in `period-reports` |
| `pdfBytes` | `pdf_bytes` | |
| `closedAt`, `closedBy`, `purgedAt` | `closed_at`, `closed_by`, `purged_at` | |

Loading (`tenant_ledger_remote_datasource.dart`): `periods` is selected `order('period_no', ascending: true)` and `adjustments` is selected `order('created_at', ascending: true)`, both via `_safeOptionalTable`. `snapshot.periodsSupported = periodsResult.supported && adjResult.supported`. A tenant without migration "tenant update 006" has `periodsSupported == false`, and every period UI shows an "update needed" empty state.

#### 8.1.2 Open vs closed weeks

```dart
// LedgerCalculator
static List<LedgerWeek> openPeriodWeeks(List<LedgerWeek> weeks, List<ClosedPeriod> periods) {
  if (periods.isEmpty) return weeks;
  final maxEndCol = periods.fold<int>(0, (m, p) => p.endCol > m ? p.endCol : m);
  if (maxEndCol <= 0) return weeks;
  final startIdx = weeks.indexWhere(
    (w) => (w.colIndex > 0 ? w.colIndex : weeks.indexOf(w) + 1) > maxEndCol);
  if (startIdx == -1) return const [];
  return weeks.sublist(startIdx);          // every week after the last closed column
}

static bool isWeekInClosedPeriod(LedgerWeek week, int index, List<ClosedPeriod> periods) {
  final col = week.colIndex > 0 ? week.colIndex : index + 1;
  return periods.any((p) => col >= p.startCol && col <= p.endCol);
}
```

`LedgerState.openWeeks` is the lazily computed `openPeriodWeeks(snapshot.weeks, snapshot.periods)`. `LedgerState.openReconciliation` is the full rolling reconciliation filtered to open week ids. It re-sums the grand totals but keeps `rollingCash` from the full run. `deleteLatestWeek` refuses with the toast `"<label>" belongs to a closed period.` if the last week is locked.

#### 8.1.3 Numbering

The next period number is `max(periods.periodNo) + 1`, or `1` when there are none (`PeriodCloseService.buildCloseReport`). A period always starts at the **first open week** and ends at the week the user chooses (default: the latest open week).

#### 8.1.4 When a period is due (reminder banner)

`LedgerCalculator.computePeriodDue(weeks, periods, periodMonths)`. `periodMonths` comes from `tenant_settings.period_months` (default **4**).

```dart
final open = openPeriodWeeks(weeks, periods);
if (open.isEmpty) return const PeriodDueInfo();
final startDate = WeekDateUtils.parseFlexibleDate(open.first.date);
if (startDate == null) return PeriodDueInfo(openWeekCount: open.length);
final dueDate = WeekDateUtils.addMonthsClamped(startDate, periodMonths); // Jan 31 + 1 → Feb 28/29
due = !now.isBefore(dueDate) || open.length >= 17;
```

`LedgerState.shouldShowPeriodReminder = periodDue.due && snapshot.periodsSupported && now > periodSnoozedUntilMs`.

When this is true, the ledger shell shows `_PeriodReminderBanner` under the sync bar:

```
┌──────────────────────────────────────────────────────────────┐ bg accentSoft, bottom border accentBorder
│ 📅  The period from 01/11/2026 is complete (17 weeks). Close │ icon calendarDays 17 accent; text bodySmall w600 accentDark
│     it to save reports and start fresh.                      │
│ [ Review & close ]  [ Remind next Sunday ]                   │ compact primary + compact ghost
└──────────────────────────────────────────────────────────────┘ padding 16,12,16,12
```

* Text: `periodsReminderBanner(startDate, weekCount)`, English: "The period from {startDate} is complete ({weekCount} weeks). Close it to save reports and start fresh." `startDate` is `formatDmy(periodDue.startDate)`, or `—`.
* `periodsReviewAndClose` ("Review & close") → `context.push(AppRoutes.closePeriod)`.
* `periodsRemindNextSunday` ("Remind next Sunday") → `LedgerCubit.snoozePeriodReminder()`. This stores `WeekDateUtils.nextSundayMidnight(now)` per tenant email via `_preferences.setPeriodSnoozeUntilMs` and emits `periodSnoozedUntilMs`. `nextSundayMidnight` is midnight of the next Sunday strictly after today; on a Sunday it moves 7 days ahead.

#### 8.1.5 Adjustments ("corrections") after a close

Closed weeks are never reopened. A mistake in a closed period is fixed with a **signed adjustment** booked into an **open** week:

* Model `LedgerAdjustment{id, weekId, customerId?, kind, amount, reason, refPeriodNo?, refWeekId?, createdBy, createdAt?}`. `kind` ∈ `payment | expenses | amount_given | salaries`. `amount` may be negative.
* Effect on cash (`computeReconciliation`): adjustments are bucketed per `weekId` and kind. For the booking week: `collections += Σpayment` (unless that week's collections are frozen by `collectionsSnapshot`), `expenses += Σexpenses`, `amountGiven += Σamount_given`, `salaries += Σsalaries`.
* Effect on customers (`attachAdjustmentTotals` / `customerAdjustmentTotal`): for each borrower, `adjustmentPaid = Σ amount` of `payment` adjustments with matching `customerId`. If the customer has `renewedAtWeek`, adjustments booked in a column before the renewal column are ignored. `totalPaid = Σpayments + carriedPaid + adjustmentPaid`.
* `refWeekId` (optional) records which closed week is being corrected. `refPeriodNo` is derived on the client: the period whose `[startCol, endCol]` contains that week's column.
* An adjustment can be deleted only while its booking week is still open (`openWeekIds.contains(adj.weekId)`).

Cubit mutations (optimistic Drift write + outbox, see the sync section):

| Method | Outbox `actionType` | Payload | Executor (server write) | Toast |
|---|---|---|---|---|
| `addAdjustment(...)` | `addAdjustment` | `{'adjustment': {id, weekId, customerId, kind, amount, reason, refPeriodNo, refWeekId, createdBy}}`, label `Correction (₹ X)` | `adjustments.upsert([{id, week_id, customer_id, kind, amount, reason, ref_period_no, ref_week_id, created_by}], onConflict:'id', ignoreDuplicates:true)` | "Correction recorded." / "సవరణ నమోదైంది." |
| `deleteAdjustment(adj)` | `deleteAdjustment` | `{'id': adj.id}`, label `Remove correction` | `adjustments.delete().eq('id', id)` | "Correction removed." / "సవరణ తొలగించబడింది." |

Adjustment id format: `'ADJ-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(999)}'`. `createdAt` is set locally as UTC ISO. `customerId` is forced to `null` unless `kind == 'payment'`. Both methods re-run `attachAdjustmentTotals` over all customers before emitting.

---

### 8.2 Periods screen (`PeriodsScreen`)

**Purpose:** a single hub for closed periods. It holds three segments: saved reports of past periods, a cash book of every week, and corrections. It mirrors the web `PeriodsModal`.

**Entry points:**
* More tab → "Statements" grouped card → row `actionPeriods` ("Periods"), subtitle "4-month cycles, cash book & locks" / Telugu "4 నెలల సైకిల్స్, నగదు పుస్తకం & సవరణలు". Icon `calendarRange`, accent palette. A count pill shows when there are periods.
* The ledger tab's `onOpenPeriods` callback.
* Both use `context.push(AppRoutes.periods)`.

**State (`_PeriodsScreenState`):** `_tabIndex = 0`, `_selectedYear = 'all'`, `_fromMonth`, `_toMonth` (`'YYYY-MM'` strings or null), `_openingPath` (the Storage path currently being signed, which drives the button spinner). The whole body is a `BlocBuilder<LedgerCubit, LedgerState>`.

#### 8.2.1 Layout

```
┌ AppBar ───────────────────────────────────────────────────────┐
│ ←  Periods                                   [ Close period ] │ compact FinRouteButton, padding right 12
└───────────────────────────────────────────────────────────────┘  (only if periodsSupported && openWeeks.isNotEmpty)
  Saved reports of closed periods, the cash book, and corrections.   bodySmall (periodsSubtitle)
  ┌───────────────────────────────────────────────────────────┐
  │  Periods (3)   │   Cash book   │   Corrections (2)          │ FinRouteSegmentedControl<int>, expand:true
  └───────────────────────────────────────────────────────────┘
  ── Expanded: tab body (switch on _tabIndex) ──
```

* Wrapper: `FinRouteGlassBackdrop` → `Scaffold(backgroundColor: p.isGlass ? transparent : p.canvas)`. In glass mode the AppBar uses `flexibleSpace: FinRouteGlassAppBarBackground()`. Every screen in this section uses this pattern.
* Header padding `EdgeInsets.fromLTRB(16, 12, 16, 10)`, with a 12 px gap between the subtitle and the segment control.
* AppBar title: `periodsTitle` = "Periods". Action label is hard-coded: `'Close period'` / `'మూసివేయి'`. It pushes `AppRoutes.closePeriod`.
* Segment labels:
  * 0: hard-coded `'Periods (${periods.length})'` / `'కాలాలు (${n})'`. The l10n key `periodsPrevious` ("Previous periods ({count})") exists but is **not** used.
  * 1: `periodsCashBook` = "Cash book".
  * 2: `periodsCorrections(count)` = "Corrections ({count})", where count is `snapshot.adjustments.length`.

#### 8.2.2 Tab 0: Previous periods

Periods are sorted by `periodNo` **descending**.

States, in order:
1. `!snapshot.periodsSupported` → `AppEmptyState(icon: calendarRange)`. Title "Periods update needed" / "కాలాల ఫీచర్ అందుబాటులో లేదు". Description "Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006." / "ఈ డేటాబేస్‌కు 4 నెలల కాలాల అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు."
2. No periods → `AppEmptyState(icon: calendarRange)`. Title `periodsNoPeriods` = "No period has been closed yet.". Description "Once you close a 4-month period, its permanent PDF, spreadsheet, and JSON archive appear here." / "4 నెలల కాలం పూర్తయ్యాక మీరు దాన్ని మూసి PDF, CSV, JSON రిపోర్టులను భద్రపరచవచ్చు.". If open weeks exist, it adds action `periodsCloseCurrent` ("Close current period") → push close route.
3. Otherwise the month filter and list below.

**Month range filter:**

* Options: the set of `'YYYY-MM'` keys from every period's `startDate` and `endDate` (parsed with `WeekDateUtils.parseFlexibleDate`), sorted ascending. The row is hidden when the set is empty.
* The row (padding `16,0,16,10`, `crossAxisAlignment.end`) holds two `Expanded` `FinRoutePickerField<String?>(compact: true, prefixIcon: LucideIcons.calendar)` with an 8 px gap:
  * label/sheetTitle `periodsFromMonth` "From month" and `periodsToMonth` "To month";
  * first option `value: null`, label "Any" / "అన్నీ", icon `sparkles`; then one option per month, icon `calendar`, label from `_formatMonthChip`: `'Jan 2026'` style using fixed English 3-letter month names, even in Telugu.
* When either value is set, a 6 px gap and `TextButton(periodsClearFilter "Clear")` reset both.
* Overlap filter logic:

```dart
final startYm = _monthKey(p.startDate) ?? '';
final endYm   = _monthKey(p.endDate) ?? '';
if (_fromMonth != null && endYm.isNotEmpty && endYm.compareTo(_fromMonth!) < 0) return false;   // ended before From
if (_toMonth   != null && startYm.isNotEmpty && startYm.compareTo(_toMonth!) > 0) return false; // started after To
return true;
```

* No match → `AppEmptyState(icon: slidersHorizontal)`, title `periodsNoRange` "No period in that range.", description "Choose another month range or clear the filter." / "వేరే నెలలను ఎంచుకోండి లేదా ఫిల్టర్ క్లియర్ చేయండి.".

**Period card** (`ListView.separated`, padding `16,4,16,32`, 12 px separators, each a `FinRouteCard`):

```
┌──────────────────────────────────────────────────────────────┐
│ Period 3                                        ( Closed )   │ titleMedium | StatusPill(tone: archived)
│ 01/11/2026  ->  28/02/2027                                   │ bodySmall; literal "  ->  " (2 spaces each side)
│                                                              │ 12
│ Total collections            Net cash in hand                │ _MetricInline ×2 (Expanded)
│ ₹ 3,45,000 (paidDark)        ₹ 52,300                        │
│                                                              │ 12
│ [📄 View PDF] [▦ Spreadsheet] [{} Data file]                 │ Wrap spacing 8 runSpacing 8, secondary compact buttons
└──────────────────────────────────────────────────────────────┘
```

* Title: `'Period ${p.periodNo}'` / `'కాలం ${p.periodNo}'`.
* Pill `customLabel`: `p.status == 'purged'` → "Report only" / "రిపోర్ట్ మాత్రమే"; otherwise "Closed" / "మూసివేయబడింది".
* Metrics read from `p.totals`: `collections` → label `kpiTotalCollections` "Total collections", colour `AppColors.paidDark`; `closingCash` → label `cashNetClosing` "Net cash in hand", default ink. Both use `CurrencyFormatter.formatInr`, which rounds to whole rupees and prints `₹ 12,01,700`; negatives print as `- ₹ 500`.
* Buttons appear only when the matching path is non-null and non-empty:

| Button | l10n | Icon | Path | `download` |
|---|---|---|---|---|
| View PDF | `periodsViewPdf` "View PDF" | `fileText` | `pdfPath` | `false` (opens inline) |
| Spreadsheet | `periodsSpreadsheet` "Spreadsheet" | `fileSpreadsheet` | `sheetPath` | `true` |
| Data file | `periodsDataFile` "Data file" | `braces` | `jsonPath` | `true` |

  Each has `isLoading: _openingPath == path`.

`_MetricInline(label, value, color?, onDark=false)`: a Column with the label (`labelSmall`, colour `vaultMuted` on dark / `palette.slate`, 1 line, ellipsis), a 3 px gap, then `FittedBox(scaleDown, centerLeft)` with the value in `AppTypography.amount(fontSize: 14)`.

**Opening a report (`_openPeriodFile`)**

```dart
setState(() => _openingPath = path);
try {
  final url = await sl<PeriodCloseService>().createSignedReportUrl(path, download: download);
  final launched = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!launched) snack('Could not open report link.' / 'నివేదిక లింక్‌ను తెరవడం సాధ్యం కాలేదు.');
} on Object catch (e) {
  snack('Could not open file: $e' / 'ఫైల్ తెరవడం సాధ్యం కాలేదు: $e');
} finally { if (mounted) setState(() => _openingPath = null); }
```

`createSignedReportUrl(storagePath, {download = false, expiresInSeconds = 600})`:

```dart
client.storage.from('period-reports').createSignedUrl(
  storagePath, expiresInSeconds,
  download: download ? DownloadBehavior.withOriginalName : null);
```

The URL lives for 10 minutes and is never cached; every tap signs a fresh one. The file opens in the external browser or viewer.

#### 8.2.3 Tab 1: Cash book

Source: `state.fullReconciliation.computedWeeks`. These are **all** weeks, closed and open, with rolling cash.

* Empty → `AppEmptyState(icon: bookOpen, title: periodsCashBook, description: quickCollectAddWeekFirst "Add a week column first to start collecting.")`.
* **Year chips:** years parsed from each week's `date`, sorted descending. Shown only when there is **more than one** year. Layout: a horizontal `ListView`, height 36, padding h16, chips 8 px apart. First chip "All years" / "అన్ని సంవత్సరాలు" (value `'all'`), then each year.
* `_YearChip`: `InkWell` → `AnimatedContainer` (170 ms, `easeOutCubic`; `Duration.zero` when `MediaQuery.disableAnimationsOf`), padding h14, radius `AppRadii.badge`. Selected: `AppColors.primaryActionGradient`, transparent border, `AppColors.pillShadow`, white text. Unselected: `palette.surface`, `palette.rule` border, text `inkSecondary`. Text is `labelSmall w600`.
* **Summary vault card** (if any weeks are visible), padding `16,10,16,2`, `FinRouteVaultCard(padding: h16 v14)`:
  * Heading `labelMedium w600 vaultMuted`: "Total (N weeks)" / "మొత్తం (N వారాలు)" for all; "Total 2026 (N weeks)" / "2026 మొత్తం (N వారాలు)" for one year.
  * Three `_MetricInline(onDark: true)`:
    * "Collections" / "వసూళ్లు" = Σcollections, colour `vaultEmerald`;
    * "Outflows" / "ఖర్చులు + లోన్లు" = Σ(expenses + amountGiven + salaries), white;
    * "Closing" / "తుది నగదు" = netCash of the **last** visible week, colour `0xFFFCA5A5` if negative, else white.
* **Week list:** `SingleChildScrollView(padding 16,10,16,32)` → `FinRouteGroupedCard`, weeks in **reverse** chronological order. Each row (padding 15):

```
🔒 Week 12  (17/01/2027)                       ₹ 48,200      lock icon 13.5 slate only if isWeekInClosedPeriod
Opening        Collections       Outflows                    titleSmall | AppTypography.amount (danger if <0)
₹ 40,000       ₹ 12,000 (paid)   ₹ 3,800                     three _MetricInline
```

  The label reads `'${w.label}  (${w.date})'` with two spaces, or just the label when the date is empty. Metric labels: "Opening"/"ప్రారంభం", "Collections"/"వసూళ్లు" (colour `palette.paidDark`), "Outflows"/"ఖర్చులు + లోన్లు".

#### 8.2.4 Tab 2: Corrections

* Top: a full-width `FinRouteButton(label: 'Add a correction' / 'సవరణ జోడించండి', icon: plus, expand: true)`, padding `16,2,16,10`. It is disabled (`onPressed: null`) when there are no open weeks; otherwise it opens `_AddCorrectionSheet.show(context)`.
* The list is `snapshot.adjustments` **reversed**, so newest first because the server orders by `created_at` ascending.
* Empty → `AppEmptyState(icon: slidersHorizontal)`. Title "No corrections yet" / "సవరణలు ఇంకా లేవు". Description "Record signed adjustments for closed-period amounts without unlocking closed weeks." / "మూసిన కాలంలోని మొత్తాన్ని దాన్ని తెరవకుండానే సవరణ ద్వారా సరిచేయవచ్చు.".
* Card (`FinRouteCard(padding: 14)`, 10 px separators):

```
Payment correction                                   +₹ 500     titleSmall | amount, paidDark if ≥0 else dangerDark
Lakshmi — Booked in Week 14                                     bodySmall; parts joined with " — "
Week 2 payment of ₹500 was missed                               bodyMedium (only if reason non-empty)
                                                  [🗑 Delete]    ghost compact; only if booking week still open
```

  * Kind label: `payment` → `correctionPayment` "Payment correction"; `expenses` → `correctionExpenses` "Expenses correction"; `amount_given` → `correctionLoansGiven` "Loans given correction"; `salaries` → `correctionSalaries` "Salaries correction"; anything else shows the raw kind.
  * Amount: `'${amount >= 0 ? '+' : ''}${formatInr(amount)}'`. Negative values come out as `- ₹ 500`.
  * Sub-line: the customer name (looked up by `customer.id`, only for payment kind and when found) and `correctionBookedIn(weekLabel)` "Booked in {week}". The week label comes from the `weekId → label` map, falling back to the raw id.
  * Delete calls `LedgerCubit.deleteAdjustment(adj)` immediately, with **no confirmation**.

#### 8.2.5 Add-correction bottom sheet (`_AddCorrectionSheet`)

Opened with `showAppBottomSheet<void>`. Title "Add a correction" / "సవరణ జోడించండి". Subtitle "Use a minus sign (-) to reduce an amount." / "తగ్గించడానికి మైనస్ (-) గుర్తు వాడండి.".

State: `_kind = 'payment'`, `_customerId`, `_weekId` (initialised to `openWeeks.last.id`), `_refWeekId`, `_saving`. It is a `Form` with a `GlobalKey`. Controls are separated by `AppSpacing.md`:

| # | Control | Details |
|---|---|---|
| 1 | `FinRoutePickerField<String>` **Correction type** (`correctionTypeLabel`) | Options: payment (icon `indianRupee`, `paid`/`paidSoft`), expenses (`receipt`, `waiting`/`waitingSoft`), amount_given (`handCoins`, `accent`/`accentSoft`), salaries (`briefcase`, `violet`/`villageTint`). Labels are the 4 `correction*` keys. |
| 2 | (payment only) `FinRoutePickerField<String?>` label `tableCustomerName` "Customer name", `requiredField: true`, prefix `user` | Placeholder "Select borrower" / "కస్టమర్‌ను ఎంచుకోండి". Search hint "Search name or ID..." / "పేరు లేదా ID ద్వారా వెతకండి...". Options: every non-divider, non-archived customer, label `name` (or id when the name is empty), subtitle `id`. |
| 3 | `FinRouteAmountField` label `'${l10n.historyActionUpdated} (₹) *'`, which renders **"Updated (₹) *"** (a quirk: it reuses the "Updated" key), `allowNegative: true` | Validator: `double.tryParse(trim)` null or `0` → `correctionAmountRequired` "Enter a non-zero amount". |
| 4 | (if open weeks) `FinRoutePickerField<String>` `correctionBookInWeek` "Book in open week", prefix `calendar` | Value `_weekId ?? openWeeks.last.id`. Options: open weeks **newest first**, subtitle = date. Search hint "Search week..." / "వారం వెతకండి...". |
| 5 | (if any closed weeks) `FinRoutePickerField<String?>` `correctionCorrectsWeek` "Corrects closed week (optional)", prefix `lock` | First option `null` → `correctionNoneSelected` "Not linked to a specific week" (icon `minus`), then closed weeks newest first (icon `lock`). |
| 6 | `FinRouteTextField` label `archiveReasonNotes` "Reason / notes", `requiredField`, `maxLines: 2`, hint `correctionReasonHint` "e.g. Week 2 payment of ₹500 was missed" | Validator: empty → `correctionReasonRequired` "Reason is required". |
| 7 | `AppSpacing.xl` gap, then `FinRouteButton(actionSave "Save", expand, isLoading: _saving)` | → `_submit()` |

`_submit()`:
1. Run form validation and return if it fails.
2. If kind is payment and no customer is chosen → SnackBar `correctionChooseCustomer` "Please choose a customer." and return.
3. Return if `_weekId == null`.
4. Get `email` from `AuthBloc.state.session?.email ?? ''`; `amount = double.tryParse(...) ?? 0`.
5. Derive `refPeriodNo`: find `_refWeekId` in `snapshot.weeks`, take `col = colIndex > 0 ? colIndex : idx + 1`, and pick the first period with `startCol <= col <= endCol`.
6. Set `_saving = true`, then `await LedgerCubit.addAdjustment(weekId, kind, amount, reason.trim(), customerId: kind == 'payment' ? id : null, refPeriodNo, refWeekId, createdBy: email)`, then pop the sheet. `_saving` is never reset because the sheet closes.

---

### 8.3 Close-period wizard (`ClosePeriodScreen`)

**Purpose:** review the open-period figures safely, then generate, upload and lock a period in one action.

**Entry points**, all via `context.push(AppRoutes.closePeriod)`:
* the Periods AppBar "Close period" button;
* the Periods empty-state action "Close current period";
* the ledger reminder banner "Review & close".

**State:**

| Field | Initial | Meaning |
|---|---|---|
| `_endWeekId` | `null` | chosen last week |
| `_includeCsv` | `true` | |
| `_checkedFigures` | `false` | the confirmation checkbox |
| `_closing` | `false` | |
| `_progressLabel` | | |
| `_errorMessage` | | |
| `_completedOutcome` | | `PeriodCloseOutcome?` |

The body is `BlocBuilder<SyncCubit, SyncStatusSnapshot>` → `BlocBuilder<LedgerCubit, LedgerState>`, so the report is **recomputed on every rebuild** from live state.

AppBar title: `periodsCloseCurrent` = "Close current period".

#### 8.3.1 View states (checked in order)

1. `_completedOutcome != null` → success view (§8.3.6).
2. `!periodsSupported` → `AppEmptyState(calendarRange)`. Title "Periods update required" / "కాలాల అప్‌డేట్ అవసరం". Description "Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006." / Telugu equivalent ending "…మీ అడ్మినిస్ట్రేటర్‌ను అడగండి.".
3. `openWeeks.isEmpty` → `AppEmptyState(calendar)`. Title "No open weeks to close" / "మూసివేయడానికి వారాలు లేవు". Description `quickCollectAddWeekFirst`.
4. Otherwise the review form.

`effectiveEndId = (_endWeekId exists among openWeeks) ? _endWeekId : openWeeks.last.id`, then:

```dart
final report = PeriodCloseService.buildCloseReport(
  snapshot: state.snapshot, fullReconciliation: state.fullReconciliation, endWeekId: effectiveEndId);
final outflows = report.totalExpenses + report.totalGiven + report.totalSalaries;
final blockedByOutbox = sync.hasUnsent || sync.authBlocked;   // hasUnsent = pendingCount > 0 || failedCount > 0
```

#### 8.3.2 Review form layout (`ListView`, padding `16,14,16,36`, 14 px gaps)

```
Check the figures, then close. Permanent PDF, CSV, and JSON reports      bodySmall
are saved privately and these weeks become locked.

┌ (only if blockedByOutbox) ───────────────────────────────────┐ waitingSoft bg, waitingBorder, AppRadii.card, pad 14
│ 3 unsent change(s) must sync before closing this period.     │ bodySmall w600 waitingDark
│ [⟳ Sync now & continue]                                      │ compact, isLoading: sync.isSending → SyncCubit.retryNow()
└──────────────────────────────────────────────────────────────┘
┌ FinRouteCard ────────────────────────────────────────────────┐
│ 📅 Last week of Period 3                    Week 17 ▾         │ FinRoutePickerField<String>
└──────────────────────────────────────────────────────────────┘
┌ Summary (surface, AppRadii.hero, rule border, cardShadow, clip antiAlias) ┐
│▓ Net cash in hand                         Total collections  ▓│ header: AppColors.vaultGradient, pad 16
│▓ ₹ 52,300  (amount 22, white, FittedBox)  ₹ 3,45,000 (emerald)▓│
│ Opening cash             │ Expenses + loans + salaries        │ IntrinsicHeight Row + VerticalDivider(width 1)
│ ₹ 40,000                 │ ₹ 3,32,700                         │
│──────────────────────────┼────────────────────────────────────│ Divider(height 1)
│ Customers in report      │ Balance due                        │
│ 142                      │ ₹ 9,80,000 (dangerDark)            │
└──────────────────────────────────────────────────────────────┘
┌ FinRouteCard(padding 0) ExpansionTile(shape: Border()) ──────┐
│ Customer balances (142)                                   ▾  │ titleSmall
│ ─────                                                        │
│ Lakshmi                                         ₹ 9,000      │ dense ListTile ×≤25; trailing amount 13.5
│ Paid this period: ₹ 3,000                                    │ dangerDark if balance>0 else paidDark
│ …                                                            │
│ + 117 more customers included in PDF & CSV                   │ padding 12, bodySmall (only if >25)
└──────────────────────────────────────────────────────────────┘
┌ FinRouteCard(elevated:false) ────────────────────────────────┐
│ ☑ Save Excel spreadsheet (CSV) alongside PDF & JSON          │ FinRouteCheckboxRow (_includeCsv)
│ ☐ I have checked these figures and am ready to lock this     │ FinRouteCheckboxRow (_checkedFigures), 10 px gap
│   period.                                                    │
└──────────────────────────────────────────────────────────────┘
[ error box (dangerSoft, dangerBorder, AppRadii.input, pad 12, bodySmall dangerDark) ]   only if _errorMessage
(◌ 16×16 stroke 2)  Building the PDF report…                                              only if _closing
                                                                                          AppSpacing.xl
Confirm the checkbox above to unlock period closing.        centered bodySmall slate; only if !blocked && !checked && !closing
[ 🔒 Close Period 3 ]                                        primary, expand, isLoading: _closing
```

Texts and keys:
* Intro text, Telugu: "సంఖ్యలను సరిచూసి కాలాన్ని మూసివేయండి. నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యి ఈ వారాలు లాక్ అవుతాయి."
* Outbox gate: `'${sync.pendingCount} unsent change(s) must sync before closing this period.'` / `'${n} మార్పులు ఇంకా సింక్ కాలేదు. ముందుగా సింక్ చేయండి.'`. Button "Sync now & continue" / "ఇప్పుడే సింక్ చేయండి", icon `refreshCw`.
* End-week picker: label `'Last week of Period ${report.periodNo}'` / `'ఈ కాలం చివరి వారం'`, prefix `calendar`. Options: open weeks newest first (label, subtitle = date, icon calendar). Search hint "Search week..." / "వారం వెతకండి...". `enabled: !_closing`, `onChanged` is null while closing.
* Summary labels: `cashNetClosing` "Net cash in hand" (`report.closingCash`); `kpiTotalCollections` "Total collections"; "Opening cash" / "ప్రారంభ నగదు"; "Expenses + loans + salaries" / "ఖర్చులు + లోన్లు + జీతాలు"; "Customers in report" / "రిపోర్టులో కస్టమర్లు" (`report.rows.length`); `kpiBalanceDue` "Balance due" (`report.totalOutstanding`).
* `_CloseStatCell`: padding 14; label `labelSmall` (1 line, ellipsis); 4 px gap; value `AppTypography.amount` (colour default ink). Header labels use `labelSmall` in `vaultMuted`.
* Expansion title: "Customer balances (N)" / "కస్టమర్ల బ్యాలెన్స్ (N)". Row subtitle: `closePeriodPaidThisPeriod(amount)` "Paid this period: {amount}". Overflow line: `closePeriodMoreCustomers(count)` "+ {count} more customers included in PDF & CSV".
* Checkbox 1: "Save Excel spreadsheet (CSV) alongside PDF & JSON" / "PDF & JSON తో పాటు Excel (CSV) ఫైల్ సేవ్ చేయండి".
* Checkbox 2: "I have checked these figures and am ready to lock this period." / "నేను పై సంఖ్యలను సరిచూశాను. ఈ కాలాన్ని మూసివేయడానికి సిద్ధంగా ఉన్నాను.". Both checkboxes are disabled while closing.
* Hint: `closePeriodUnlockHint` "Confirm the checkbox above to unlock period closing."
* Main button: `'Close Period ${report.periodNo}'` / `'కాలం ${n} మూసివేయండి'`, icon `lock`. It is **enabled only if** `!blockedByOutbox && _checkedFigures && !_closing`.

#### 8.3.3 Report maths (`PeriodCloseService.buildCloseReport`, pure)

```dart
final openWeeks = LedgerCalculator.openPeriodWeeks(snapshot.weeks, snapshot.periods);
final endIdx = openWeeks.indexWhere((w) => w.id == endWeekId);
final rangeWeeks = endIdx >= 0 ? openWeeks.sublist(0, endIdx + 1) : openWeeks;
final weekIds = rangeWeeks.map((w) => w.id).toList();
final cashRows = fullReconciliation.computedWeeks.where((w) => weekIds.contains(w.weekId)).toList();

openingCash      = cashRows.first.prevCash  (or 0)
closingCash      = cashRows.last.netCash    (or 0)
totalCollections = Σ cashRows.collections;  totalExpenses = Σ expenses
totalGiven       = Σ amountGiven;           totalSalaries = Σ salaries
collectionsByWeek = { weekId: collections }   // sent to the RPC

for each non-divider customer c:
  paidInPeriod = Σ c.payments[wid] for wid in weekIds
  paidBefore   = max(0, LedgerCalculator.totalPaid(c) - paidInPeriod)
  balance      = LedgerCalculator.balanceDue(c)
  if (paidInPeriod > 0 || balance > 0) → row {customer, payable: c.disbursed, paidBefore, paidInPeriod, balance}
                                          totalOutstanding += balance
periodNo  = periods.isEmpty ? 1 : max(periodNo) + 1
startDate = rangeWeeks.first.date, endDate = rangeWeeks.last.date   ('' when empty)
```

Archived customers are **not** excluded from `rows` here. They are excluded later from the PDF/CSV table by `buildPeriodScopedCustomers`.

`PeriodCloseReport.toTotalsJson()`. The key order is fixed and this map is stored in `periods.totals`:

```json
{ "startDate": "01/11/2026", "endDate": "28/02/2027", "weekCount": 17, "customerCount": 142,
  "openingCash": 40000.0, "collections": 345000.0, "expenses": 3000.0, "amountGiven": 320000.0,
  "salaries": 9700.0, "closingCash": 52300.0, "outstandingBalance": 980000.0 }
```

Reference figures from the unit test: weeks w1, w2; one customer with payable 12000 and payments {w1: 2000, w2: 1000}; recon w1 {prevCash: 5000, expenses: 500}, w2 {salaries: 1000}. Result: periodNo 1, opening 5000, collections 3000, expenses 500, salaries 1000, **closing 6500**, outstanding 9000, one row with paidInPeriod 3000 and balance 9000.

**`buildPeriodScopedCustomers(allCustomers, rows)`.** This builds the PDF/CSV table list. It walks the full ordered list and keeps only non-archived customers whose `rowId` is in `rows`. A village divider is emitted lazily, just before its first kept customer, so villages with no included borrowers are dropped. Test: `[divEmpty, custOut, divActive, custInPeriod, custArchived]` → `['VIL-2', 'CUST-101']`.

#### 8.3.4 Close execution (`_executeClose` → `PeriodCloseService.closePeriod`)

```dart
businessName = lenderProfile.businessName.trim().isNotEmpty ? that
             : (session?.displayBusinessName ?? 'FinRoute Ledger');
email = session?.email ?? '';
setState(_closing = true, _errorMessage = null, _progressLabel = 'Checking sync status…' / 'సింక్ స్థితిని తనిఖీ చేస్తోంది…');
final remaining = await syncCubit.flushNow();      // drains the outbox, returns the count still pending
if (remaining > 0) {
  _closing = false;
  _errorMessage = '$remaining unsent change(s) still pending. Please sync before closing.'
             /* te: '$remaining మార్పులు ఇంకా పెండింగ్‌లో ఉన్నాయి. కాలాన్ని మూసే ముందు సింక్ చేయండి.' */;
  return;
}
final outcome = await sl<PeriodCloseService>().closePeriod(
  report, snapshot, businessName, email, includeCsv: _includeCsv, isTelugu,
  onStep: (label) => setState(() => _progressLabel = label));
await ledgerCubit.refreshFromCloud();              // pulls the new periods row → weeks become locked locally
setState(_closing = false, _completedOutcome = outcome);
// on any exception: _closing = false; _errorMessage = error.toString();
```

`closePeriod` steps. Each step label is pushed to the UI through `onStep`:

| # | Step label (EN / TE) | Work |
|---|---|---|
| 0 | n/a | Guards: client null → `StateError('Not connected to your database.')`; `weekIds.isEmpty` → `StateError('There are no open weeks to close.')`. |
| 0 | n/a | `title = 'Period N (start to end)'` / `'కాలం N (start నుండి end)'`. `startIso/endIso = WeekDateUtils.toIsoDate(date) ?? today ISO`. `folder = 'periods/P${n}_${startIso}_${endIso}_${millisSinceEpoch}'`. Build `periodRecon = ReconciliationSummary(computedWeeks: cashRows, grandTotals…, rollingCash: closingCash)`, `scopedTableCustomers = buildPeriodScopedCustomers(...)`, `periodKpis = LedgerCalculator.computeKpis(report.rows.map(customer), periodRecon)`. |
| 1 | "Building the PDF report…" / "PDF నివేదిక తయారవుతోంది…" | `_exportService.generateLedgerPdfBytes(businessName, customers: scopedTableCustomers, weeks: rangeWeeks, kpis: periodKpis, reconciliation: periodRecon, subtitle: title)`. Empty bytes → `StateError('The PDF report could not be created.' / 'PDF నివేదికను తయారు చేయడం సాధ్యం కాలేదు.')`. |
| 2 | (only if includeCsv) "Building the spreadsheet…" / "స్ప్రెడ్‌షీట్ తయారవుతోంది…" | `LedgerExportService.buildLedgerCsv(..., reportTitle: '$businessName — $title')` |
| 3 | "Building the data file…" / "డేటా ఫైల్ తయారవుతోంది…" | `jsonContent = buildPeriodArchiveJson(report, snapshot, tenantMeta: {email, businessName})`; `jsonDigest = sha256Hex(jsonContent)` |
| 4 | "Uploading reports to private storage…" / "ప్రైవేట్ స్టోరేజ్‌కు నివేదికలు అప్‌లోడ్ అవుతున్నాయి…" | `storage.from('period-reports').uploadBinary(...)`, in order: `$folder/report.pdf` (`application/pdf`), `$folder/data.json` (UTF-8 bytes, `application/json`), and if CSV `$folder/ledger.csv` (UTF-8 bytes including BOM, `text/csv`). Default `FileOptions` apart from the content type, so `upsert: false`. |
| 5 | "Locking the period…" / "కాలాన్ని లాక్ చేస్తోంది…" | `client.rpc('finroute_close_period', params: {...})` (below) |

RPC parameters:

```dart
{
  'p_end_week_id': report.weekIds.last,
  'p_collections': report.collectionsByWeek,          // {weekId: double}
  'p_totals': report.toTotalsJson(),
  'p_files': {
    'pdf': pdfPath, 'json': jsonPath, 'sheet': sheetPath ?? '',
    'pdf_bytes': pdfBytes.length,
    'json_sha256': jsonDigest,                          // lowercase hex SHA-256 of the UTF-8 JSON text
  },
}
```

The RPC is server-side SQL from tenant migration 006, not part of this repo. It is expected to atomically insert the `periods` row (`period_no`, `start/end_week_id`, `start/end_col`, dates, `totals`, file paths, `pdf_bytes`, `closed_by`), lock the weeks, and freeze each week's collections from `p_collections`. On the client, a frozen week shows up as `WeeklyReconEntry.collectionsSnapshot != null`, which `computeReconciliation` uses instead of recomputing.

`PeriodCloseOutcome{title, pdfPath, jsonPath, sheetPath?, pdfBytes, csvContent?, jsonContent}` is returned.

**SHA-256.** `static String sha256Hex(String content) => sha256.convert(utf8.encode(content)).toString();` comes from `package:crypto` and returns 64 lowercase hex characters. It is a tamper-evidence fingerprint sent to the server. The client does **not** re-download and re-verify the uploaded file.

**Failure handling:**
* Any exception (network, Storage, RPC, PDF) is caught in `_executeClose`. `_errorMessage = error.toString()` appears in the red error box, `_closing` resets, and the user can retry.
* There is **no rollback** of objects already uploaded. A retry uses a new millisecond timestamp in `folder`, so it never collides, and orphaned files may stay in the bucket.
* Because the RPC runs last, a failure before it leaves the ledger unlocked.
* The flush gate means the server always has every local edit before the period is frozen.

#### 8.3.5 Period archive JSON (`finroute-period-archive` v1)

`buildPeriodArchiveJson` uses `JsonEncoder.withIndent(' ')` (one-space indent). Key order:

```jsonc
{
 "format": "finroute-period-archive",
 "formatVersion": 1,
 "createdAt": "2027-03-01T05:12:33.123Z",            // DateTime.now().toUtc().toIso8601String()
 "tenant": { "email": "...", "businessName": "..." },
 "period": {
  "periodNo": 3, "startWeekId": "week_…", "endWeekId": "week_…",
  "startDate": "01/11/2026", "endDate": "28/02/2027",
  "weeks": [ { "id": "week_…", "label": "Week 1", "date": "01/11/2026", "colIndex": 35 } ]
 },
 "totals": { /* toTotalsJson() */ },
 "weeklyCash": [ { "weekId", "label", "date", "prevCash", "collections", "expenses",
                   "amountGiven", "salaries", "netCash" } ],
 "weeklyReconciliation": {                          // raw recon entries, only for weeks in range
   "week_…": { "prevCash": 40000.0 | null, "expenses", "amountGiven", "salaries", "notes" } },
 "customers": [ {
   "id", "name", "phone", "village" /* villageName */, "disbursedDate",
   "originalAmount" /* originalAmount > 0 ? originalAmount : disbursed */,
   "payable", "paidBeforePeriod", "paidInPeriod", "balanceAtClose",
   "renewedAtWeek",
   "payments":          { "<weekId in range>": amount },   // filtered to period weeks
   "pastCyclePayments": { "<weekId in range>": amount } } ],
 "adjustments": [ { "id", "weekId", "customerId", "kind", "amount", "reason", "createdBy", "createdAt" } ]
                                                    // only adjustments booked in a period week
}
```

#### 8.3.6 Success view

Shown in place of the form, `Padding(24)`, centred column:

```
            ✔  (circleCheck, 52, AppColors.paid)
   Period 3 (01/11/2026 to 28/02/2027)          titleLarge, centred (outcome.title)
 Reports are stored privately under Periods     bodyMedium centred
 and these weeks are now locked.
 [ 📄 Share PDF report ]                        primary, expand
 [ Close ]                                      secondary, expand → Navigator.pop()
```

* Body text Telugu: "నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యాయి మరియు ఈ కాలం లాక్ చేయబడింది."
* "Share PDF report" / "PDF రిపోర్ట్ షేర్ చేయండి" → `Printing.sharePdf(bytes: outcome.pdfBytes, filename: 'FinRoute_${outcome.title.replaceAll(' ', '_')}.pdf')`, giving e.g. `FinRoute_Period_3_(01/11/2026_to_28/02/2027).pdf`. The slashes from the dates are kept as-is.
* "Close" is `actionClose`.

---

### 8.4 Loan archive screen (`ArchiveScreen`)

**Purpose:** browse completed (paid-off), renewed and deleted loan records, inspect each one's weekly payment snapshot, and restore or permanently delete records.

**Entry points:**
* More tab grouped card → row `navArchive` "Loan Archive", subtitle "Completed, renewed & deleted loans" / "ముగిసిన, పునరుద్ధరించిన & తొలగించిన లోన్లు". Icon `archive`, violet accent, count pill.
* The ledger tab's `onOpenArchive`.

Model `ArchivedLoan{id, originalId, name, phone, villageName, villageId?, disbursed, originalAmount, totalRepaid, finalBalance, status = 'Paid Off', reason, dateArchived, payments}`. The source is `state.snapshot.archive`, which the server loads ordered by `date_archived` desc.

State: `_searchCtrl`, `_query`, `_filter` (`_ArchiveStatusFilter { all, paidOff, renewed, deleted }`), and `_expandedPayments: Set<String>` (loan ids whose payment snapshot is open).

#### 8.4.1 Layout

```
┌ AppBar: ←  Loan Archive ─────────────────────────────────────┐ navArchive
  ┌ 🔍 Search archive by name, ID, village…              ✕ ┐     TextField h44, filled surface, rule border, AppRadii.input
  └────────────────────────────────────────────────────────┘     prefix search 17 slate; suffix x 16 (only when query)
  (All (24)) (Paid off) (Renewed) (Deleted)                       horizontal chip list h34, 6 px gaps
  ── RefreshIndicator (heritageEmerald) → refreshFromCloud ──
  ┌ FinRouteCard(padding 15) ─────────────────────────────────┐
  │ (AV)  Lakshmi Devi                             ( Paid off )│ FinRouteAvatar(settled: tone==paidOff) | StatusPill
  │       CUST-403   Rampur   12/03/2026                       │ Wrap spacing 10: id bodySmall | village cycleIndigoDark | date slateMuted
  │ Original capital  Payable (₹)  Total repaid (₹)  Final bal… │ _ArchiveMetric ×3–4 (Expanded)
  │ ₹ 10,000          ₹ 12,000     ₹ 12,000 (paid)   ₹ 0       │
  │ Paid off – renewed into CUST-511                           │ reason, bodySmall inkSecondary (if non-empty)
  │ ˅ Weekly payments (12)                                     │ InkWell toggle, chevron 15 accent, labelSmall w600 heritageEmerald
  │ [Week 1 (01/11/2026): ₹ 1,000] [Week 2 …: ₹ 1,000] …       │ (expanded) Wrap 6/6 of paidSoft badges, amount 11 paidDark
  │ [ ⟲ Restore                         ] [ Delete ]           │ secondary compact (Expanded) | danger compact
  └────────────────────────────────────────────────────────────┘
```

* Search padding block `16,12,16,10`, with a 10 px gap before the chips. Search hint `archiveSearchPlaceholder` "Search archive by name, ID, village…". Content padding h12 v10.
* Chips (`_ArchiveFilterChip`) are the same design as `_YearChip` (AnimatedContainer 170 ms, gradient when selected), padding h13, glass-aware: unselected fill is `glassSurface`/`surface`, border `glassBorder`/`rule`. Labels:
  * `'${archiveFilterAll} (${allItems.length})'` = "All (24)";
  * `statusPaidOff` "Paid off";
  * `archiveFilterRenewed` "Renewed";
  * `statusDeleted` "Deleted".

#### 8.4.2 Filtering and search

```dart
final st = loan.status.toLowerCase(), reason = loan.reason.toLowerCase();
switch (_filter) {
  case all:     break;
  case paidOff: if (st == 'deleted' || reason.contains('renew')) return false;
  case renewed: if (!st.contains('renew') && !reason.contains('renew')) return false;
  case deleted: if (st != 'deleted') return false;
}
// search (trimmed, lower-case, substring) over: name, originalId, villageName, phone, reason
```

The "Paid off" chip checks only `reason` for "renew", so a record with status `Loan Renewed` but no "renew" in its reason still shows under Paid off. This is existing behaviour.

#### 8.4.3 Status pill mapping

```dart
final isRenewed = status.lower.contains('renew') || reason.lower.contains('renew');
switch (loan.status) {
  'Deleted'      => (LoanStatusTone.deleted, null),
  'Active'       => (LoanStatusTone.active,  null),
  'Loan Renewed' => (LoanStatusTone.archived, l10n.archiveFilterRenewed),
  _ when isRenewed => (LoanStatusTone.archived, l10n.archiveFilterRenewed),
  _              => (LoanStatusTone.paidOff, null),
}
```

#### 8.4.4 Metrics row

`_ArchiveMetric`: label `labelSmall` at font size 10.5 (1 line, ellipsis), a 2 px gap, value `AppTypography.amount(fontSize: 13.5)` in a `FittedBox`.

| Metric | l10n | Value | Colour |
|---|---|---|---|
| (only if `originalAmount > 0`) | `kpiOriginalCapital` "Original capital" | `originalAmount` | ink |
| always | `archivePayable` "Payable (₹)" | `disbursed` | ink |
| always | `archiveTotalRepaid` "Total repaid (₹)" | `totalRepaid` | `paidDark` |
| always | `archiveFinalBalance` "Final balance (₹)" | `finalBalance` | `dangerDark` if > 0 else `paidDark` |

**Payment snapshot** ("record details"): the `payments` entries with value > 0. Each badge shows `'${weekLabels[weekId] ?? weekId}: ${formatInr(amount)}'`, where `weekLabels[id] = date.isNotEmpty ? '$label ($date)' : label`. The toggle text is `'${archivePaymentsSnapshot} (${count})'` = "Weekly payments (12)". The section is hidden when there are no payments.

#### 8.4.5 States

* Archive completely empty → `RefreshIndicator(color: accent)` over an always-scrollable `ListView`: an 80 px spacer, then `AppEmptyState(icon: archive, title: archiveEmptyTitle "No loans archived yet", description: archiveEmptyDesc "Completed loan cycles and deleted customer records are preserved here.")`. Search and chips are hidden.
* Filters remove everything → a 60 px spacer, then `AppEmptyState(icon: search, title: tableNoCustomersFound "No customers match your search.", description: "Try clearing your search or choosing another status filter." / "వేరే పేరు లేదా స్థితి ఫిల్టర్ ప్రయత్నించండి.")`.
* List: `ListView.separated(AlwaysScrollable, padding 16,4,16,32, 10 px separators)`.

#### 8.4.6 Actions

**Restore** (`actionRestore` "Restore", icon `archiveRestore`) → `LedgerCubit.restoreArchivedLoan(loan)` with **no confirmation**:
1. Remove the loan from `archive`.
2. `restoredId = originalId.isNotEmpty ? originalId : id`. Drop any archived placeholder customer with that id.
3. Find the owning village divider by `villageId` or by case-insensitive `villageName`.
4. Build `LedgerCustomer(id: restoredId, rowId: 'row-$id-<ms>-<rand9999>', name, phone, disbursed, originalAmount: originalAmount > 0 ? it : disbursed, village from the divider (else the loan), startWeekId: first week, rowOrder: len + 1, payments: copy)`.
5. Insert it at the end of that village's block, or at the end of the list.
6. Outbox, in order:
   * `addCustomer`;
   * one `payment` per payment > 0 whose week still exists (coalesce `payment:<id>:<week>`);
   * `rowOrder` (only if inserted under a divider, coalesce `row-order`);
   * `deleteArchived {archiveId}`.
7. Toast "Restored {name} to active tracker." / "{name} యాక్టివ్ జాబితాలోకి పునరుద్ధరించబడ్డారు.".

**Delete** (`actionDelete`, `FinRouteButtonVariant.danger`) → `showAppConfirmDialog`:
* title "Delete archive record" / "ఆర్కైవ్ రికార్డ్ తొలగించు";
* message `Permanently delete the archive record for "{name}"? This cannot be undone.` / `"{name}" యొక్క ఆర్కైవ్ రికార్డును శాశ్వతంగా తొలగించాలా? దీన్ని తిరిగి పొందలేరు.`;
* `confirmLabel: actionDelete`, `isDestructive: true`.

On confirm it calls `LedgerCubit.deleteArchivedLoan(loan)`: remove locally, then outbox `deleteArchived {archiveId}`. The executor runs `loan_archive.delete().or('id.eq.$archiveId,original_customer_id.eq.$archiveId')`. Toast "Removed archive record for {name}." / "{name} ఆర్కైవ్ రికార్డ్ తొలగించబడింది.".

Pull-to-refresh calls `LedgerCubit.refreshFromCloud()`.

---

### 8.5 Change history (audit trail)

#### 8.5.1 `ChangeLogService`

Models (`Equatable`):

```dart
class ChangeFieldDiff { String field, label, fromValue, toValue; }
class ChangeLogItem {
  String id, tableName, action /* INSERT|UPDATE|DELETE */, title, subject; List<ChangeFieldDiff> changes;
  String who; DateTime? when;
  bool matchesQuery(String q) // trimmed, lower-case substring over title, subject, who, and every diff's label/from/to
}
class ChangeHistoryResult { List<ChangeLogItem> items; bool supported; }
```

**`fetchLatest({customers, weeks, isTelugu = false})`:**

```dart
final raw = await client.from('change_log').select()
    .order('changed_at', ascending: false).limit(300)
    .timeout(const Duration(seconds: 20));
customerNames = { c.id: c.name  for customers with non-empty id };
weekLabels    = { w.id: w.date.isNotEmpty ? '${w.label} (${w.date})' : w.label };
items = raw.whereType<Map>().map((r) => parseRow(r, customerNames, weekLabels, isTelugu));
return ChangeHistoryResult(items: items, supported: true);
```

`PostgrestException` with code `42P01` or `PGRST205`, or a message matching `/does not exist|could not find/i`, returns `ChangeHistoryResult(items: [], supported: false)`. Any other exception is rethrown.

`change_log` columns read: `id`, `table_name`, `action`, `record_id`, `old_values` (json), `new_values` (json), `changed_by_email`, `changed_at`. The table is filled by server triggers; the app only reads it.

**`parseRow(row, {customerNames, weekLabels, isTelugu})`** is pure and unit-tested.
* `action` is upper-cased.
* `primary = newValues.isNotEmpty ? newValues : oldValues`.

*Subject* rules:

| `table_name` | Subject |
|---|---|
| `payments` | `cid = primary.customer_id`, else `record_id.split(RegExp('[:|]'))[0]`; `wid = primary.week_id`, else part `[1]`. Joins the non-empty parts of `customerNames[cid] ?? cid` and `weekLabels[wid] ?? wid` with `' — '`. |
| `customers`, `loan_archive` | `primary.name` (trimmed, if non-empty) → `customerNames[record_id]` → `record_id` |
| `weeks`, `weekly_reconciliation` | `wid = primary.week_id ?? record_id`; then `weekLabels[wid]`, else `label (week_date)` / `label`, else `wid` |
| `adjustments` | `'$kind ($customerName)'`, or just `kind` when there is no customer |
| anything else | `primary.name ?? primary.business_name ?? record_id` |

*Title* = `'$noun $verb'`:

| table | EN noun | TE noun |
|---|---|---|
| payments | Payment | చెల్లింపు |
| customers | Customer | కస్టమర్ |
| weeks | Week column | వారం కాలమ్ |
| weekly_reconciliation | Cash settlement | నగదు లెక్క |
| loan_archive | Archive record | ఆర్కైవ్ రికార్డ్ |
| adjustments | Correction | సవరణ |
| periods | Period | కాలం |
| tenant_settings | Business profile | వ్యాపార ప్రొఫైల్ |
| other / empty | raw table name / `Record` | raw table name / `రికార్డ్` |

Verbs: INSERT → added / జోడించబడింది; UPDATE → updated / సవరించబడింది; DELETE → deleted / తొలగించబడింది; anything else → changed / మార్చబడింది.

*Diffs:*
* **UPDATE** (any table): for each key in `new_values`, skip `_ignoredFields` = {`updated_at`, `created_at`, `row_order`, `village_id`, `past_cycle_payments`, `payments_snapshot`}. Format before and after, skip if equal, otherwise add a diff whose label comes from the field map (falling back to the raw key).
* **payments INSERT/DELETE**: one `amount` diff. INSERT is `— → ₹ X`; DELETE is `₹ X → —`.
* **adjustments INSERT/DELETE**: the same `amount` diff, plus a `reason` diff `— → reason` if the reason is non-empty.
* **customers INSERT**: a `disbursed` ("Payable") diff `— → ₹ X` if it is > 0.
* Other INSERT/DELETE rows get no diffs.

*Value formatting* (`_formatValue`):
* null or blank → `—`;
* money fields {`amount`, `disbursed`, `original_amount`, `prev_cash`, `expenses`, `amount_given`, `salaries`, `total_repaid`, `final_balance`, `carried_paid`} → `CurrencyFormatter.formatInr` (`₹ 12,600`);
* `bool` → Yes/No (అవును/కాదు);
* otherwise `toString()`.

*Field label map* (EN / TE):

| field | EN | TE |
|---|---|---|
| amount | Amount | మొత్తం |
| name | Name | పేరు |
| phone | Phone | ఫోన్ |
| disbursed | Payable | చెల్లించాల్సినది |
| original_amount | Original capital | అసలు మొత్తం |
| disbursed_date | Given date | ఇచ్చిన తేదీ |
| village_name | Village | గ్రామం |
| prev_cash | Previous cash | మునుపటి నగదు |
| expenses | Expenses | ఖర్చులు |
| amount_given | Loans given | ఇచ్చిన లోన్లు |
| salaries | Salaries | జీతాలు |
| notes | Notes | గమనికలు |
| label | Week label | వారం పేరు |
| week_date | Week date | వారం తేదీ |
| reason | Reason | కారణం |
| status | Status | స్థితి |
| is_archived | Archived | ఆర్కైవ్ అయింది |
| business_name | Business name | వ్యాపార పేరు |
| lender_name | Lender name | లెండర్ పేరు |
| collection_day | Collection day | వసూలు రోజు |

`when = DateTime.tryParse(changed_at)?.toLocal()`; `who = changed_by_email ?? ''`.

Unit-test expectations:
* payment INSERT, record `CUST-403:week_…`, `{amount: 1000}` → title `Payment added`, subject `దేవర సత్యవేణి — Week 2 (23/11/2026)`, diff `— → ₹ 1,000`. `matchesQuery('1,000')` is true.
* customers UPDATE where only `disbursed` and `updated_at` change → one diff, `Payable: ₹ 10,000 → ₹ 12,600`.
* Telugu: title `కస్టమర్ సవరించబడింది`, boolean diff `కాదు → అవును`.

#### 8.5.2 `ChangeHistoryScreen`

**Entry:** More tab row `actionHistory` "Change history", subtitle "Live audit trail of edits & payments" / "మార్పులు & చెల్లింపుల లైవ్ ఆడిట్ ట్రైల్", icon `history`, paid accent. Also the ledger tab's `onOpenHistory`.

**State:** `_loading = true`, `_supported = true`, `_error`, `_items`, `_query`, and `_dateFmt = DateFormat('dd MMM yyyy, hh:mm a')` (default intl locale, e.g. `07 Dec 2026, 11:23 AM`). The first load is triggered once in `didChangeDependencies` (guarded by `_initialized`).

`_load()` sets loading and clears the error. It reads `LedgerCubit.state.snapshot.customers/weeks` and `context.isTelugu`, then calls `sl<ChangeLogService>().fetchLatest(...)` and stores the items and `supported` flag. Errors go to `_error = error.toString()`.

The language is baked in at fetch time, so the list is not re-translated after a language switch until the next refresh.

**Layout:**

```
┌ AppBar: ←  Change history                              [⟳] ┐ historyTitle; IconButton refreshCw 18, tooltip "Refresh",
                                                               disabled while loading
  Every change to payments, customers, weeks, and cash (latest 300).   bodySmall (historySubtitle)
  ┌ 🔍 Search by customer, week, amount, or person…        ✕ ┐        h44 TextField, glass-aware fill/border
  └──────────────────────────────────────────────────────────┘
  ── body ──
  ┌ FinRouteCard(padding 15) ──────────────────────────────────┐
  │ (Updated) Customer updated            07 Dec 2026, 11:23 AM│ Wrap spaceBetween: badge + title | time
  │ Ramesh                                                     │ bodyMedium w600 (subject)
  │ ┌──────────────────────────────────────────────────────┐   │ surfaceInput bg, rule border, AppRadii.input, pad 10
  │ │ Payable:  ₹ 10,000  →  ₹ 12,600                      │   │ _DiffRow per change, 5 px gaps
  │ └──────────────────────────────────────────────────────┘   │
  │ by operator@finroute.site                                  │ labelSmall slate (historyByUser)
  └────────────────────────────────────────────────────────────┘
```

* Header padding `16,12,16,10`, with a 10 px gap between the subtitle and the search field. Search hint `historySearchPlaceholder` "Search by customer, week, amount, or person…". Filtering runs on the client with `item.matchesQuery(_query)` on every keystroke.
* Action badge (padding h8 v3, `AppRadii.badge`, `labelSmall w700`):

| `item.action` | Foreground | Background | Label |
|---|---|---|---|
| INSERT | `paidDark` | `paidSoft` | `historyActionAdded` "Added" |
| DELETE | `dangerDark` | `dangerSoft` | `historyActionDeleted` "Deleted" |
| otherwise | `accent` | `accentSoft` | `historyActionUpdated` "Updated" |

  The badge sits next to the title (`titleSmall`, `Flexible`) with an 8 px gap. The time label is `labelSmall slateMuted` and is hidden when `when` is null.
* `_DiffRow`: a `Wrap(spacing 6, runSpacing 2, center)` holding:
  * `'${label}:'` in `bodySmall w600`;
  * `fromValue` in `bodySmall slate`;
  * an `arrowRight` icon (size 12, `slateMuted`);
  * `toValue` in `bodySmall w700 ink`.
* The subject is shown only when non-empty, after a 6 px gap. The diff box is shown only when there are changes, after an 8 px gap. "by {user}" comes after an `AppSpacing.sm` gap, only when `who` is non-empty.

**Body states, in order:**
1. `_loading` → `LedgerSkeletonView()`.
2. `_error` → `AppErrorState(message: _error, onRetry: _load)`.
3. `!_supported` → `AppEmptyState(icon: history)`. Title "Change history not enabled" / "మార్పుల చరిత్ర అందుబాటులో లేదు". Description "Ask your FinRoute administrator to enable the change log table on this database." / "ఈ డేటాబేస్‌కు చరిత్ర అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు.".
4. Filtered list empty:
   * With a query: title `historyNoMatch` "No changes match your search.", description "Try searching with a different customer name, week, or amount." / "వేరే కస్టమర్, వారం లేదా మొత్తంతో వెతకండి.".
   * Without a query: title `historyEmpty` "No changes recorded yet.", description "Payments, customer edits, and cash settlements appear here automatically." / "చెల్లింపులు లేదా కస్టమర్ వివరాలు మార్చినప్పుడు అవి ఇక్కడ కనిపిస్తాయి.".
5. Otherwise `RefreshIndicator(color: accent, onRefresh: _load)` → `ListView.separated(padding 16,4,16,32, 10 px separators)` of `_HistoryCard`.

There is no pagination: only the latest 300 rows are fetched, and search runs over those 300.

---

### 8.6 Export service (`LedgerExportService`)

Constants:

```dart
static const String backupFormat = 'finroute-tenant-backup';
static const int _backupPageSize = 1000;
static const List<String> backupTables = ['tenant_settings','villages','weeks','customers','payments',
  'weekly_reconciliation','loan_archive','audit_logs','adjustments','periods','change_log','finroute_schema_version'];
```

Number helpers:

```dart
static Object _csvAmount(double v) { final s = v.isFinite ? v : 0.0;
  return (s - s.roundToDouble()).abs() > 0.001 ? double.parse(s.toStringAsFixed(2)) : s.round(); }
// → int 17600, or double 125.5 (written as "125.5")
static String _pdfInr(double v) { final s = v.isFinite ? v : 0.0;
  return (s - s.roundToDouble()).abs() > 0.001 ? CurrencyFormatter.formatDecimalInr(s) /* ₹ 125.50 */
                                               : CurrencyFormatter.formatInr(s);       /* ₹ 17,600 */ }
```

`CurrencyFormatter` uses `NumberFormat('#,##,##0', 'en_IN')`, or `'#,##,##0.00'` for decimals. Output is `'₹ ' + n`; negatives print as `'- ₹ ' + abs`. `WeekDateUtils.formatDmy` gives `DD/MM/YYYY`; `formatIsoDate` gives `YYYY-MM-DD`.

#### 8.6.1 Where exports are triggered (ledger shell)

The More tab section "Reports & exports" / "నివేదికలు & బ్యాకప్" has:
* a featured "Share route summary" card (WhatsApp text, covered elsewhere);
* a featured **PDF** card: `actionExportPdf` "Download PDF", subtitle "Printable ledger & cash report", danger accent, tag `PDF`;
* a secondary **CSV** card: `actionExportCsv` "Export CSV", subtitle "Excel & Sheets", tag `CSV`;
* a secondary **JSON** card: `actionMyData` "My data (JSON backup)", subtitle "Full route backup", tag `JSON`.

The ledger tab exposes the same three callbacks. All go through `_runExport(key, task)`:

```dart
if (_busyExportKey != null) return;            // one export at a time
setState(() => _busyExportKey = key);           // 'pdf' | 'csv' | 'backup' → that card shows isBusy spinner
try { await task(); /* optional success snackbar: none passed */ }
on Object catch (e) { floating SnackBar('Export failed: $e' / 'ఎగుమతి విఫలమైంది: $e'); }
finally { setState(() => _busyExportKey = null); }
```

Inputs for the ad-hoc ledger export:
* `customers: state.openPeriodExportCustomers`: the full unfiltered open-period list including village dividers. It ignores any search or status filter on screen.
* `weeks: state.openWeeks`.
* `kpis: state.kpis`: all-customer KPIs over the **full** reconciliation.
* `reconciliation: state.openReconciliation`.
* `businessName`: the shell's resolved business name.

Period close calls the same builders with period-scoped inputs (§8.3.4).

#### 8.6.2 PDF: primary path (HTML → `Printing.convertHtml`)

**Why HTML.** Architecture spike 1 (`docs/ARCHITECTURE.md`, `test/core/spikes/telugu_pdf_spike_test.dart`) found that pure-Dart `pdf` 3.13.1 embeds `NotoSansTelugu` but **cannot shape complex Telugu conjuncts** (vattulu / gunintalu). The decision: render through `Printing.convertHtml(format: PdfPageFormat.a4.landscape, html: ...)`, which uses the OS WebView engine (Android Chromium with HarfBuzz, iOS WebKit with CoreText). This matches the web app's browser-rendered report, and the pure-Dart builder stays as a headless and test fallback.

**`generateLedgerPdfBytes({businessName, customers, weeks, kpis, reconciliation, subtitle})`:**
1. Try `rootBundle.load('assets/finroute_logo.png')` and base64 it (null on failure).
2. `html = buildLedgerReportHtml(...)`.
3. `try { bytes = await Printing.convertHtml(format: PdfPageFormat.a4.landscape, html: html); if (bytes.isNotEmpty) return bytes; } catch (_) {}`. The call carries `// ignore: deprecated_member_use`.
4. Fall back to `buildPureDartPdfBytes(...)`.

**`buildLedgerReportHtml`** (static, pure). `esc()` escapes `& < > "` as `&amp; &lt; &gt; &quot;`, and every dynamic string is escaped. The document:

```html
<!DOCTYPE html><html><head><meta charset="utf-8" />
<style>
  @page { size: A4 landscape; margin: 10mm; }
  body { font-family: "Noto Sans Telugu", "Inter", system-ui, -apple-system, sans-serif; color: #0F172A; font-size: 10px; margin: 0; }
  .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1.5px solid #E2E8F0; padding-bottom: 8px; margin-bottom: 10px; }
  .brand { display: flex; align-items: center; gap: 10px; }
  .brand img { height: 26px; }
  .title { font-size: 15px; font-weight: 700; margin: 0; }
  .sub { color: #64748B; font-size: 10px; margin-top: 2px; }
  .kpis { display: grid; grid-template-columns: repeat(5, 1fr); gap: 6px; margin-bottom: 12px; }
  .kpi { border: 1px solid #E2E8F0; border-radius: 6px; padding: 6px 8px; background: #F8FAFC; }
  .kpi-label { color: #64748B; font-size: 8.5px; }
  .kpi-val { font-size: 12px; font-weight: 700; font-variant-numeric: tabular-nums; margin-top: 2px; }
  .green { color: #059669; }
  .red { color: #DC2626; }
  table { width: 100%; border-collapse: collapse; margin-bottom: 12px; }
  th, td { border: 1px solid #E2E8F0; padding: 4px 5px; text-align: left; font-variant-numeric: tabular-nums; }
  th { background: #F1F5F9; font-weight: 700; font-size: 8.5px; }
  .num { text-align: right; white-space: nowrap; }
  .village td { background: #EEF2FF; color: #3730A3; font-weight: 700; }
  .totals td { background: #0F172A; color: #FFFFFF; font-weight: 700; }
  h3 { font-size: 11.5px; margin: 10px 0 6px; }
</style></head><body>
```

Fonts are **not** embedded in the HTML. The WebView resolves "Noto Sans Telugu" from the OS (Android ships it) and falls back to system UI fonts.

Body structure:

```
┌ .header ─────────────────────────────────────────────────────────────────────────────┐
│ [logo 26px] {businessName}  (.title 15px bold)                    142 Active | 18 Paid Off │ (.sub, right)
│             {subtitle ?? 'Weekly Collection Ledger'} — Generated DD/MM/YYYY  (.sub)        │
└──────────────────────────────────────────────────────── 1.5px #E2E8F0 bottom border ─┘
┌ .kpis (5-column grid) ──────────────────────────────────────────────────────────────┐
│ Original Capital │ Total Payable │ Total Collections (green) │ Balance Due (red) │ Net Cash in Hand │
│ ₹ 9,80,000       │ ₹ 12,60,000   │ ₹ 3,45,000                │ ₹ 9,15,000        │ ₹ 52,300         │
└──────────────────────────────────────────────────────────────────────────────────────┘
TABLE 1 header: # | ID | Customer Name | Payable | {week.label}<br><span grey 400>{week.date}</span> … | Paid | Balance | Status
  <tr.village><td colspan=7+weeks>{village name}</td>               ← each divider
  <tr><td>{rowNum}</td><td>{id}</td><td>{name}</td><td.num>{payable}</td>
      <td.num>{amt>0 ? ₹… : '—'}</td>… <td.num green>{paid}</td><td.num red|green>{due}</td><td>{status}</td>
  <tr.village><td colspan=3>Village Subtotal — {name|General} ({count})</td><td.num>{Σpayable}</td>
      <td.num>{Σweek}</td>… <td.num green>{Σpaid}</td><td.num>{Σdue}</td><td></td>   ← flushed before next divider and at end
  <tr.totals><td colspan=3>Totals ({rowNum})</td><td.num>…</td>… <td></td>   (dark #0F172A, white text)
<h3>Weekly Cash Settlement</h3>   (only if reconciliation.computedWeeks non-empty)
TABLE 2: Week | Date | Opening | Collections (green) | Expenses | Loans Given | Salaries | Net Cash (<strong>)
```

Notes:
* The header text, separators and spacing are exactly `'{subtitle} — Generated {dmy}'` and `'{active} Active  |  {paidOff} Paid Off'` (two spaces around the pipe).
* The KPI values use `formatInr` (whole rupees). Table cells use `_pdfInr`, which keeps 2 decimals when the value is fractional.
* Archived customers are skipped. Subtotal rows are emitted only when at least one divider was seen (`hasVillages`) and the section has customers (`secCount > 0`).
* `status` is `LedgerCalculator.statusOf(c)`: `'Archived'` | `'Paid Off'` | `'Active'`.
* There is no running page header, footer or page numbers. Page breaking is left to the WebView print engine.
* All table and KPI labels are English, even in Telugu mode. Only the period subtitle is localized.

#### 8.6.3 PDF: pure-Dart fallback (`buildPureDartPdfBytes`, static)

* Fonts from assets: `assets/fonts/Inter-Regular.ttf` (base), `assets/fonts/Inter-Bold.ttf` (bold), `assets/fonts/NotoSansTelugu-Regular.ttf` (`fontFallback`), via `pw.ThemeData.withFont`.
* `pw.MultiPage(pageFormat: PdfPageFormat.a4.landscape, margin: pw.EdgeInsets.all(20))` (20 pt), with content:
  1. `businessName`, 16 bold; 2 pt gap.
  2. `'${subtitle ?? 'Weekly Collection Ledger'} — DD/MM/YYYY'`, 9 pt, `PdfColors.grey700` (no "Generated" word); 10 pt gap.
  3. A `pw.Row(spaceBetween)` of 5 `_pdfStat` columns: label 8 pt grey700, value 11 bold with `formatInr`. Labels: `Original Capital`, `Total Payable`, `Total Collections`, `Balance Due`, `Net Cash`. 10 pt gap.
  4. `pw.TableHelper.fromTextArray`: header 8 bold, cells 8. Headers `ID, Customer, Payable, {week.label}…, Paid, Balance, Status`. Rows are only non-divider, non-archived customers, with `-` for zero weeks. There are **no** village rows, subtotals or totals row.
  5. If cash weeks exist: 12 pt gap, then `Weekly Cash Settlement` (11 bold), a 6 pt gap, and a table with headers `Week, Date, Opening Cash, Collections, Expenses, Loans Given, Salaries, Net Cash`.
* Returns `doc.save()`.
* The tests check that the output is more than 1000 bytes and starts with `%PDF-`. Telugu glyphs embed, but conjuncts may render unshaped. That is the known limitation, accepted for the fallback.

#### 8.6.4 PDF share flow (`sharePdfReport`)

```dart
final bytes = await generateLedgerPdfBytes(...);
final fileName = 'FinRoute_${_slugify(businessName)}_${WeekDateUtils.formatIsoDate(DateTime.now())}.pdf';
await Printing.sharePdf(bytes: bytes, filename: fileName);   // native share / save sheet
```

`_slugify(raw)`: lower-case, replace `[^a-z0-9]+` with `-`, trim leading and trailing `-`. Empty → `'ledger'`. Truncate to 40 characters. Telugu-only names therefore slug to `ledger`.

#### 8.6.5 CSV (`buildLedgerCsv`, static, pure) and `CsvEscaper`

**`CsvEscaper`** (`lib/core/utils/csv_escaper.dart`):

```dart
static const String utf8Bom = '\uFEFF';                 // so Excel opens Telugu as UTF-8
static final RegExp _formulaLead = RegExp(r'^[=+\-@\t\r]');
static String escapeCell(Object? value) {
  if (value == null) return '""';
  var text = value.toString();
  if (_formulaLead.hasMatch(text)) text = "'$text";     // formula-injection neutralisation
  return '"${text.replaceAll('"', '""')}"';             // ALWAYS quoted, quotes doubled
}
static String encodeDocument(List<List<Object?>> rows) // BOM + cells joined by ',' + rows joined by '\r\n' (no trailing CRLF)
```

Every cell is quoted, numbers included (`"17600"`). Cells that start with `=`, `+`, `-`, `@`, TAB or CR get an apostrophe prefix. For example, `=HYPERLINK("bad")` becomes `"'=HYPERLINK(""bad"")"`. **Negative amounts are prefixed too** (`"'-500"`). An empty row (`[]`) produces an empty line.

**Row layout.** `W` is the number of weeks passed in.

| Row | Cells |
|---|---|
| 1 | `reportTitle ?? '{businessName} — Weekly Collection Ledger'`, `'Generated DD/MM/YYYY'` |
| 2 | *(empty line)* |
| 3 (header) | `Customer ID`, `Customer Name`, `Village`, `Phone`, `Given Date`, `Original Capital (₹)`, `Total Payable (₹)`, one per week: `'{label} ({date})'` or `label`, `Total Paid (₹)`, `Remaining Due (₹)`, `Status` (11 + W columns) |
| per village divider | `VILLAGE`, `{villageName or divider name}` (2 cells only) |
| per active borrower | `id`, `name`, `village` (the customer's `villageName`, else the current divider's), `phone`, `disbursedDate`, capital (`originalAmount > 0 ? originalAmount : disbursed`), `disbursed`, `paymentForWeek(w)` ×W, `totalPaid`, `balanceDue`, `statusOf` |
| village subtotal (before the next divider and at the end; only if dividers exist and the section has ≥ 1 borrower) | `VILLAGE TOTAL`, `{village or 'General'}`, `''`, `''`, `''`, Σcapital, Σpayable, Σweek ×W, Σpaid, Σdue, `''` |
| totals | `TOTALS`, `''`×4, Σcapital, Σpayable, Σweek ×W, Σpaid, Σdue, `''` |
| | *(empty line)* |
| | `WEEKLY CASH SETTLEMENT` |
| cash header | `Week`, `Date`, `Opening Cash (₹)`, `Collections (₹)`, `Expenses (₹)`, `Loans Given (₹)`, `Salaries (₹)`, `Net Cash in Hand (₹)` |
| per `reconciliation.computedWeeks` | `label`, `date`, prevCash, collections, expenses, amountGiven, salaries, netCash |

* Archived customers (`isArchived`) are skipped.
* Every amount goes through `_csvAmount`: whole numbers become ints and fractions keep up to 2 decimals (e.g. `125.5`).
* Test fixtures expect: the output starts with the BOM, Telugu names appear verbatim, it contains `"TOTALS"`, `"WEEKLY CASH SETTLEMENT"`, `"VILLAGE TOTAL"`, `"17600"` and `"125.5"`, and it does not contain "Archived Row".

**`shareCsvExport`**:

```dart
final csv = buildLedgerCsv(...);                           // default title
final file = File('${(await getTemporaryDirectory()).path}/FinRoute_${slug}_${yyyy-MM-dd}.csv');
await file.writeAsString(csv);                             // UTF-8 (BOM is in the string)
await SharePlus.instance.share(ShareParams(
  files: [XFile(file.path, mimeType: 'text/csv')], subject: '$businessName Ledger CSV'));
```

Period-close CSVs are not saved locally. They are UTF-8 encoded and uploaded as `ledger.csv` (§8.3.4).

#### 8.6.6 Full JSON backup (`exportAndShareFullBackup`)

```dart
Future<Map<String,int>> exportAndShareFullBackup({required String email, required String businessName, required String clientName})
```

Algorithm. The tables are fetched one after another, in `backupTables` order:

```dart
for (final table in backupTables) {
  final rows = <Map<String,dynamic>>[];
  for (var from = 0; ; from += 1000) {
    try {
      final page = await client.from(table).select().range(from, from + 999)
                       .timeout(const Duration(seconds: 25));
      rows.addAll(page.whereType<Map>().map(Map<String,dynamic>.from));
      if (page.length < 1000) break;               // last page
    } on PostgrestException catch (e) {
      if (e.code == '42P01' || e.code == 'PGRST205' || /does not exist|could not find/i.hasMatch(e.message)) {
        missingTables.add(table); isMissing = true; break;   // tolerate tables absent on older tenants
      }
      rethrow;                                       // other errors abort → "Export failed: …" snackbar
    }
  }
  if (!isMissing) { tables[table] = rows; rowCounts[table] = rows.length; }
}
```

Envelope (`buildBackupEnvelopeJson`, static, pure). It uses `JsonEncoder.withIndent(' ')` and this key order:

```jsonc
{
 "format": "finroute-tenant-backup",
 "formatVersion": 1,
 "createdAt": "2026-12-08T00:00:00.000Z",     // createdAt (UTC) .toIso8601String()
 "source": "operator-download",
 "tenant": { "email": "...", "businessName": "...", "clientName": "..." },
 "rowCounts": { "tenant_settings": 1, "villages": 6, "...": 0 },
 "missingTables": [ "finroute_schema_version" ],
 "tables": { "<table>": [ { /* raw Supabase row, snake_case columns */ } ] }
}
```

Save and share:
* File: `${getTemporaryDirectory()}/finroute-backup-${slug}-${ts}.json`.
  * `slug = _slugify(businessName.isNotEmpty ? businessName : clientName)`.
  * `ts` is the same UTC instant as ISO, with `.mmmZ` stripped to `Z` and `:` replaced by `-`, e.g. `2026-12-08T10-46-56Z`.
* Written with `writeAsString`, then `SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'application/json')], subject: 'FinRoute Backup ($businessName)'))`.
* Returns `rowCounts`, which the shell ignores. No success snackbar is shown; the native share sheet is the feedback.

#### 8.6.7 Summary of generated artifacts

| Artifact | Producer | Name / path | MIME | Encoding |
|---|---|---|---|---|
| Ad-hoc ledger PDF | `sharePdfReport` | `FinRoute_{slug}_{yyyy-MM-dd}.pdf` (via `Printing.sharePdf`) | application/pdf | A4 landscape |
| Ad-hoc ledger CSV | `shareCsvExport` | temp `FinRoute_{slug}_{yyyy-MM-dd}.csv` | text/csv | UTF-8 + BOM, CRLF |
| Tenant backup | `exportAndShareFullBackup` | temp `finroute-backup-{slug}-{ts}.json` | application/json | UTF-8, 1-space indent |
| Period PDF | `closePeriod` | `period-reports/periods/P{n}_{startIso}_{endIso}_{ms}/report.pdf` | application/pdf | |
| Period JSON | `closePeriod` | `…/data.json` (SHA-256 sent as `p_files.json_sha256`) | application/json | UTF-8 |
| Period CSV (optional) | `closePeriod` | `…/ledger.csv` | text/csv | UTF-8 + BOM |
| Period share copy | success view | `FinRoute_{title with spaces→_}.pdf` | application/pdf | |
| Period file viewing | Periods screen | signed URL, 600 s; `download` → `DownloadBehavior.withOriginalName` for CSV/JSON | n/a | opened with `launchUrl(externalApplication)` |

---

## 9. Localization (English & Telugu) & String Catalog

FinRoute Collect is fully bilingual: **English (`en`)** and **Telugu (`te`)**. The operator can switch at any time (welcome, login, ledger top bar, guide) and the whole UI — including theme typography — rebuilds instantly. Localization is delivered through **two parallel mechanisms**, both of which must be reproduced for an identical app:

1. **ARB / `gen-l10n`** — 193 keys in `lib/core/l10n/app_en.arb` + `app_te.arb`, consumed via `context.l10n.<key>`.
2. **Inline bilingual literals** — several hundred `isTelugu ? '<te>' : '<en>'` ternaries (and a few `_tr(en, te)` helpers / `({en, te})` records / per-language maps) spread across screens, cubits and services. These are *not* in the ARB files (see §9.5). Roughly two thirds of all user-visible copy lives inline.

### 9.1 Localization setup (gen-l10n)

#### 9.1.1 `l10n.yaml` (repo root, exact)

```yaml
arb-dir: lib/core/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
output-class: AppLocalizations
nullable-getter: false
```

- No `output-dir` → generated files are written next to the ARBs (`lib/core/l10n/`), and they are **committed** to the repo:
  - `app_localizations.dart` (abstract class + delegate, ~1,297 lines)
  - `app_localizations_en.dart` (`class AppLocalizationsEn extends AppLocalizations`)
  - `app_localizations_te.dart` (`class AppLocalizationsTe extends AppLocalizations`)
- Imported as `package:finroute_collect/core/l10n/app_localizations.dart` (package name `finroute_collect`).
- `nullable-getter: false` → `AppLocalizations.of(context)` returns non-null (`Localizations.of<AppLocalizations>(context, AppLocalizations)!`).
- ARB files contain **no `@description` entries at all** — the only metadata is `placeholders` blocks (with `type`), and these exist only in the English template. Every generated doc comment therefore reads "No description provided for @key."

#### 9.1.2 `pubspec.yaml` requirements

```yaml
environment:
  sdk: ^3.12.2
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  intl: ^0.20.2
flutter:
  generate: true
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf    # weight 400
        - asset: assets/fonts/Inter-Medium.ttf     # weight 500
        - asset: assets/fonts/Inter-SemiBold.ttf   # weight 600
        - asset: assets/fonts/Inter-Bold.ttf       # weight 700
    - family: NotoSansTelugu
      fonts:
        - asset: assets/fonts/NotoSansTelugu-Regular.ttf   # 400
        - asset: assets/fonts/NotoSansTelugu-Medium.ttf    # 500
        - asset: assets/fonts/NotoSansTelugu-SemiBold.ttf  # 600
        - asset: assets/fonts/NotoSansTelugu-Bold.ttf      # 700
```

(each `asset` line carries its explicit `weight:` 400/500/600/700; `assets/fonts/NotoSansTelugu-OFL.txt` ships the font licence.)

#### 9.1.3 Generated class, supported locales & delegate

```dart
static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('te')];

static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
  delegate, GlobalMaterialLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate, GlobalWidgetsLocalizations.delegate,
];
```

- `_AppLocalizationsDelegate.isSupported(locale)` → `['en','te'].contains(locale.languageCode)`; `load()` returns a `SynchronousFuture` of `lookupAppLocalizations(locale)`; `shouldReload` → `false`.
- `lookupAppLocalizations` switches **only on `languageCode`** (`'en'` → `AppLocalizationsEn()`, `'te'` → `AppLocalizationsTe()`), otherwise throws `FlutterError('AppLocalizations.delegate failed to load unsupported locale …')`.
- `AppLocalizations(String locale)` stores `localeName = intl.Intl.canonicalizedLocale(locale.toString())`.
- Parameterised messages become methods, e.g. `String syncSaving(int count) => 'Saving $count…';`, `String quickCollectPaidCount(int paid, int total) => '$paid/$total paid';`. `int` placeholders have **no `format`** → plain `$count` interpolation (no `NumberFormat`), no ICU plural/select anywhere ("change(s)", "day(s)" are literal text).

#### 9.1.4 Wiring in `MaterialApp.router` (`lib/app.dart`)

```dart
BlocBuilder<LocaleCubit, Locale>(
  builder: (context, locale) => BlocBuilder<ThemeCubit, AppAppearance>(
    builder: (context, appearance) => MaterialApp.router(
      title: 'FinRoute Collect',               // hard-coded, not l10n
      debugShowCheckedModeBanner: false,
      locale: locale,                          // always explicit en/te
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(locale, glass: appearance.isGlass),
      darkTheme: AppTheme.dark(locale, glass: appearance.isGlass),
      themeMode: appearance.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 140),
      themeAnimationCurve: Curves.easeOutCubic,
      routerConfig: _appRouter.router,
      builder: (context, child) => FinRouteSplashOverlay(
        enabled: widget.showLaunchSplash ?? (widget.initialLocation == null),
        child: AppLockGate(child: child ?? const SizedBox.shrink()),
      ),
    ),
  ),
)
```

- Because `locale:` is always set from the cubit, the **device locale is never used** for resolution; there is no `localeResolutionCallback`. Material/Cupertino widgets (date pickers, "OK/CANCEL", tooltips) are rendered in Telugu by `GlobalMaterialLocalizations` when `te` is active.
- The theme is rebuilt per locale (`AppTheme` caches `ThemeData` in a `Map<(String languageCode, bool dark, bool glass), ThemeData>`), so switching language swaps the font family and text metrics (§9.3).

#### 9.1.5 Missing-key fallback & EN/TE parity

- `app_en.arb` = 330 lines, `app_te.arb` = 212 lines, **but both contain exactly the same 193 message keys** — verified by key diff: *no key is missing in TE and TE has no extra keys*. The line difference is entirely the `@key` placeholder metadata blocks, which exist only in the template (22 parameterised keys × ~4–6 lines). gen-l10n reads placeholder types from the template, so TE needs no metadata.
- Only two keys are identical in both languages by design: `languageEnglish` ("English") and `languageTelugu` ("తెలుగు").
- If a TE key were ever missing, gen-l10n would emit an "untranslated message" warning and generate `AppLocalizationsTe` using the English template value (English text shown in Telugu mode). No runtime key-path fallback exists (unlike the web `t()` helper which fell back to EN then to the raw key).
- When rebuilding: keep EN as the template with all `@key.placeholders` blocks; TE file holds only `"@@locale": "te"` + plain key/value pairs in the same order.

### 9.2 `LocaleCubit`, persistence & `context.l10n`

#### 9.2.1 `lib/core/l10n/locale_cubit.dart` (exact)

```dart
/// Holds and persists the operator's active UI language (`en` or `te`).
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._prefs) : super(_initialLocale(_prefs));
  final AppPreferences _prefs;

  static const Locale english = Locale('en');
  static const Locale telugu = Locale('te');

  static Locale _initialLocale(AppPreferences prefs) =>
      prefs.languageCode == 'te' ? telugu : english;

  Future<void> setLocale(Locale locale) async {
    final normalized = locale.languageCode == 'te' ? telugu : english;
    if (normalized == state) return;
    emit(normalized);                                   // UI updates first
    await _prefs.setLanguageCode(normalized.languageCode); // then persist
  }

  Future<void> toggleLanguage() =>
      setLocale(state.languageCode == 'te' ? english : telugu);
}
```

- **Default locale: English** (`en`) — any missing/unknown stored value resolves to `en`. The device locale is ignored even on first launch.
- **DI:** `sl.registerFactory<LocaleCubit>(() => LocaleCubit(sl<AppPreferences>()))` in `lib/core/di/injection.dart`; `FinRouteApp` state creates **one** instance in `initState` (`_localeCubit = sl<LocaleCubit>()`), provides it with `BlocProvider<LocaleCubit>.value`, and closes it in `dispose`.
- `toggleLanguage()` exists but is unused in `lib/`; all switching goes through `setLocale(LocaleCubit.english|telugu)` from `LanguageToggle`.

#### 9.2.2 Persistence (`lib/core/storage/app_preferences.dart`)

| Item | Value |
|---|---|
| Store | `SharedPreferences` (non-sensitive UI prefs only) |
| Key | `'finroute_preferred_language'` (same key name as the web app's `localStorage` key) |
| Read | `String get languageCode` → `saved == 'te' ? 'te' : 'en'` |
| Write | `setLanguageCode(code)` — ignores anything other than `'en'`/`'te'` |

The preference is **device-global** (not per account) and survives sign-out.

Non-widget code that needs the language reads `AppPreferences.languageCode` directly instead of a `BuildContext`:
- `LedgerCubit`: `bool get _isTelugu => _preferences.languageCode == 'te'; String _tr(String en, String te) => _isTelugu ? te : en;` (toast messages).
- `SessionMonitorCubit`: same `_tr` pattern with nullable `_preferences?`.
- `AuthBloc`: `final isTe = _preferences.languageCode == 'te';` for the network-error message.
- `VisitTracker`: sends `'lang': languageCode == 'te' ? 'te' : 'en'` in telemetry; `WelcomeScreen` passes `context.read<LocaleCubit>().state.languageCode`.

#### 9.2.3 `BuildContext` extension (`lib/core/l10n/l10n_extensions.dart`, exact)

```dart
extension L10nBuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  bool get isTelugu => Localizations.localeOf(this).languageCode == 'te';
}
```

Convention in widgets: `final l10n = context.l10n; final isTelugu = context.isTelugu;` at the top of `build`, then ARB strings via `l10n.x` and inline strings via `isTelugu ? '…' : '…'`. Services that build text (exports, period close, change log, route summary) receive `bool isTelugu` as a named parameter.

#### 9.2.4 `LanguageToggle` widget (`lib/core/widgets/language_toggle.dart`)

- Segmented pill with two segments. `compact` (default `true`): labels **`EN`** / **`తె`**; `compact: false`: **`English`** / **`తెలుగు`** (hard-coded, not ARB).
- Watches `LocaleCubit`; tapping the non-selected segment fires `HapticFeedback.selectionClick()` then `setLocale(...)`. Tapping the selected segment does nothing.
- Semantics label: TE `భాషను ఇంగ్లీష్ మరియు తెలుగు మధ్య మార్చండి` / EN `Switch language between English and Telugu`.
- Container: height 32, padding 2.5, radius `AppRadii.badge`; normal style → `p.surfaceSubtle` fill + `p.rule` 1px border; glass style → wrapped in `FinRouteGlassPill(elevated: false)`.
- Segment: `AnimatedContainer` 200 ms `easeOutCubic` (zero when `MediaQuery.disableAnimationsOf`), horizontal padding 9; selected fill = `p.surface` (normal) or white @ 0.88 light / 0.24 dark (glass) with white border @ 0.96/0.45 (glass only) and `AppColors.pillShadow`; text `labelSmall`, colour `p.accent` + w700 when selected, `p.slate` + w500 otherwise.
- Placed on: Welcome screen header, Login screen, Ledger shell top bar, Guided tour sheet (two places), Widget gallery.

### 9.3 Telugu typography considerations

Defined in `lib/core/theme/app_typography.dart` (fonts are bundled offline; no Google Fonts fetching):

| Aspect | English (`en`) | Telugu (`te`) |
|---|---|---|
| Primary family | `Inter` | `NotoSansTelugu` |
| `fontFamilyFallback` | `['NotoSansTelugu']` | `['Inter']` |
| Body line height (`titleMedium/Small`, `body*`) | 1.38 | **1.42** |
| Heading line height (`displaySmall`, `headline*`, `titleLarge`) | 1.20 | **1.28** |
| Letter spacing | per style (−0.5 … −0.15 on headings) | **always 0** (negative tracking breaks Telugu conjuncts) |
| `headlineMedium` size | 21 | 20 |
| `headlineSmall` size | 18 | 17 |
| `titleLarge` size | 17 | 16 |

Other sizes are shared: `displaySmall` 26/w700 (tabular figures), `titleMedium` 15/w600, `titleSmall` 13.5/w600, `bodyLarge` 15/w400, `bodyMedium` 13.5/w400, `bodySmall` 12/w400 (slate), `labelLarge` 14/w600/h1.2, `labelMedium` 12/w600/h1.3 (slate), `labelSmall` 11/w600/h1.25 (slate). `ThemeData.fontFamily`/`fontFamilyFallback` are also set from `primaryFamily(locale)`/`fallbackFamilies(locale)`.

- The fallback chain means mixed text (Telugu customer names in English mode, English brand words such as "WhatsApp", "PDF", "UPI" in Telugu mode) always renders with a proper glyph set.
- **Amounts** use `AppTypography.amount(context)`: always `Inter` (with the locale's fallback), height 1.15, letterSpacing −0.3, `FontFeature.tabularFigures()`, default 16/w700 — rupee figures look identical in both languages.
- Screen-level hero overrides (Telugu is set smaller and taller because its glyphs are wider and have tall vowel signs/conjuncts):
  - Welcome title (`l10n.welcomeTitle`, white, `displaySmall`): TE `fontSize 20` compact / `22` regular, `height 1.32`; EN `22` / `25`, `height 1.18`.
  - Login title (`l10n.loginTitle`): TE `19` / `22`, `height 1.28`; EN `21` / `25`, `height 1.16`.
  - Launch screen: brand text `fontSize` TE 23 / EN 26 with letterSpacing TE 0.0 / EN −0.45; two caption lines letterSpacing TE 0.0 / EN 0.25 and 0.2.
- Exports: the PDF is produced from HTML via `Printing.convertHtml` with CSS `font-family: "Noto Sans Telugu", "Inter", system-ui, …` so Telugu shapes natively; CSVs are UTF-8 **with BOM** so Excel shows Telugu names correctly. (Export column headers are English-only — `ledger_export_service.dart` takes no language input.)
- Telugu copy deliberately keeps English loanwords that field staff use (లెడ్జర్, లోన్, యాక్టివ్, సింక్, ఆర్కైవ్) and keeps brand/tech tokens in Latin script (FinRoute, WhatsApp, PDF, CSV, JSON, UPI, Excel).

### 9.4 Complete ARB string catalog (193 keys)

Conventions for the tables below:
- Grouped by key prefix, in ARB file order within each group (the ARB file order itself is shown in §9.4.23).
- **Placeholders** column lists `name: type`. No placeholder declares a `format`/`optionalParameters`; amounts and dates are passed in **already formatted as `String`** (e.g. `CurrencyFormatter.formatInr(x)` → `₹ 1,200`; dates `DD/MM/YYYY`).
- **No key has an `@description`** in either ARB, so there is no description column.
- † = key exists in both ARBs but is **not referenced anywhere in `lib/`** outside `core/l10n` (static search for `.keyName`); keep it for parity — the screens use inline strings instead (see §9.5).
- `…` is the single Unicode ellipsis U+2026, `—` is U+2014, `✓` is U+2713, `₹` is U+20B9. Telugu strings contain ZWNJ (U+200C) in words like `ఫిన్‌రూట్`, `కస్టమర్‌ని`, `డౌన్‌లోడ్`; copy them byte-exact.

#### 9.4.1 App & language

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `appTitle` | FinRoute Collect | ఫిన్‌రూట్ కలెక్ట్ | — |
| `appTagline` † | Microfinance & Weekly Collection Tracker | మైక్రోఫైనాన్స్ మరియు వారపు కలెక్షన్ ట్రాకర్ | — |
| `appSubtitle` † | Weekly Collections & Ledger | వారపు వసూళ్లు మరియు లెడ్జర్ | — |
| `languageEnglish` † | English | English | — |
| `languageTelugu` † | తెలుగు | తెలుగు | — |

#### 9.4.2 Navigation (`nav*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `navCollect` | Collect | వసూలు | — |
| `navLedger` | Ledger | లెడ్జర్ | — |
| `navCash` | Cash | నగదు | — |
| `navMore` | More | మరిన్ని | — |
| `navTracker` † | Weekly Tracker | వారపు ట్రాకర్ | — |
| `navArchive` | Loan Archive | ముగిసిన లోన్లు | — |
| `navSettings` † | Settings | సెట్టింగులు | — |
| `navLogout` | Sign out | లాగౌట్ | — |

#### 9.4.3 KPI cards (`kpi*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `kpiOriginalCapital` | Original capital | అసలు మొత్తం | — |
| `kpiCapitalBadge` † | Capital | అసలు | — |
| `kpiTotalPayable` | Total payable | మొత్తం చెల్లించవలసినది | — |
| `kpiCycleBadge` † | Cycle | చక్రం | — |
| `kpiTotalCollections` | Total collections | మొత్తం వసూలు అయినది | — |
| `kpiBalanceDue` | Balance due | మిగిలిన బకాయి | — |
| `kpiNetCash` | Net cash in hand | చేతిలో ఉన్న నగదు | — |
| `kpiActiveLoans` | Active loans | యాక్టివ్ లోన్లు | — |
| `kpiPaidOffLoans` † | Paid off loans | పూర్తయిన లోన్లు | — |

#### 9.4.4 Toolbar / filters (`toolbar*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `toolbarSearchPlaceholder` | Search customer (తెలుగు / Eng), phone, ID… | కస్టమర్ పేరు (తెలుగు / Eng), ఫోన్, ఐడీ తో వెతకండి… | — |
| `toolbarAllStatuses` | All statuses | అన్ని రకాలు | — |
| `toolbarActiveOnly` | Active loans only | యాక్టివ్ లోన్లు మాత్రమే | — |
| `toolbarPaidOffOnly` | Paid off only | పూర్తయినవి మాత్రమే | — |
| `toolbarFilterVillage` † | Filter by village | గ్రామం ప్రకారం ఫిల్టర్ | — |
| `toolbarAllVillages` | All villages | అన్ని గ్రామాలు | — |
| `toolbarFullTable` † | Full table | పూర్తి పట్టిక | — |
| `toolbarQuickCollect` † | Quick collect | త్వరిత వసూలు | — |

#### 9.4.5 Actions / buttons (`action*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `actionAddCustomer` | Add customer | కస్టమర్‌ని చేర్చండి | — |
| `actionAddVillage` | Add village | కొత్త గ్రామం | — |
| `actionAddWeek` | Add week | వారం చేర్చండి | — |
| `actionDeleteWeek` | Delete week | వారం తొలగించు | — |
| `actionArchiveRenew` | Archive & renew | ఆర్కైవ్ & పునరుద్ధరణ | — |
| `actionRenewLoan` | Renew loan | లోన్ పునరుద్ధరించు | — |
| `actionExportPdf` | Download PDF | PDF డౌన్‌లోడ్ | — |
| `actionExportCsv` | Export CSV | CSV డౌన్‌లోడ్ | — |
| `actionMyData` | My data (JSON backup) | నా డేటా (JSON బ్యాకప్) | — |
| `actionLenderDetails` | Lender details | లెండర్ వివరాలు | — |
| `actionHistory` | Change history | మార్పుల చరిత్ర | — |
| `actionPeriods` | Periods | కాలాలు | — |
| `actionPassword` | Change password | పాస్‌వర్డ్ మార్చండి | — |
| `actionGuide` | Guide | గైడ్ | — |
| `actionSyncNow` | Sync now | ఇప్పుడే సింక్ చేయండి | — |
| `actionSave` | Save | భద్రపరచు | — |
| `actionSaveAndNext` | Save & next | సేవ్ & తదుపరి | — |
| `actionCancel` | Cancel | రద్దు చేయండి | — |
| `actionDelete` | Delete | తొలగించు | — |
| `actionEdit` | Edit | సవరించు | — |
| `actionRefresh` | Refresh | తాజాకరించు | — |
| `actionClose` | Close | మూసివేయి | — |
| `actionConfirm` | Confirm | నిర్ధారించండి | — |
| `actionRetry` | Try again | మళ్ళీ ప్రయత్నించండి | — |
| `actionCall` | Call | కాల్ చేయండి | — |
| `actionWhatsApp` | WhatsApp | వాట్సాప్ | — |
| `actionMove` | Move | మార్చు | — |
| `actionRestore` | Restore | పునరుద్ధరించు | — |
| `actionSendReceipt` | Send receipt | రసీదు పంపండి | — |

#### 9.4.6 Status labels (`status*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `statusActive` | Active | యాక్టివ్ | — |
| `statusPaidOff` | Paid off | పూర్తయింది | — |
| `statusArchived` | Archived | ఆర్కైవ్ చేయబడింది | — |
| `statusDeleted` | Deleted | తొలగించబడింది | — |
| `statusPending` | Pending | పెండింగ్ | — |

#### 9.4.7 Sync status bar (`sync*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `syncAllSaved` | All changes saved ✓ | అన్ని మార్పులు సేవ్ అయ్యాయి ✓ | — |
| `syncSaving` | Saving {count}… | {count} సేవ్ అవుతున్నాయి… | `count: int` |
| `syncWaitingShort` | {count} waiting | {count} వేచి ఉన్నాయి | `count: int` |
| `syncWaiting` | {count} change(s) waiting for internet. They are kept on this device and will be sent automatically. | {count} మార్పులు ఇంటర్నెట్ కోసం వేచి ఉన్నాయి. అవి ఈ ఫోన్‌లో భద్రంగా ఉన్నాయి, కనెక్షన్ రాగానే పంపబడతాయి. | `count: int` |
| `syncFailed` | {count} change(s) could not be saved and need your attention. | {count} మార్పులు సేవ్ కాలేదు, మీ పరిశీలన అవసరం. | `count: int` |
| `syncAuthBlocked` | {count} change(s) cannot be sent: please sign out and sign in again. They are kept on this device. | {count} మార్పులు పంపడం సాధ్యం కాలేదు: దయచేసి లాగౌట్ అయి మళ్ళీ లాగిన్ అవ్వండి. అవి ఈ ఫోన్‌లో భద్రంగా ఉన్నాయి. | `count: int` |
| `syncNextTry` | Next try in {seconds}s | {seconds} సెకన్లలో మళ్ళీ ప్రయత్నం | `seconds: int` |
| `syncDetails` | Details | వివరాలు | — |
| `syncHide` † | Hide | దాచు | — |
| `syncTryNow` | Try now | ఇప్పుడే ప్రయత్నించు | — |
| `syncLocalDataNotice` † | Showing data saved on this device | ఈ ఫోన్‌లో సేవ్ చేసిన డేటా చూపిస్తోంది | — |

Usage in `sync_status_bar.dart`: message priority is `syncAuthBlocked(pendingCount)` → `syncFailed(failedCount)` → `syncSaving(pendingCount)` → `syncWaiting(pendingCount)`; countdown `syncNextTry(secondsLeft)`; `syncTryNow` button; `syncDetails` tooltip; `syncAllSaved` when queue empty; queue rows use `statusPending` plus inline "Failed/Sending".

#### 9.4.8 Welcome screen (`welcome*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `welcomeBadge` | Private database per business | ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్ | — |
| `welcomeTitle` | Weekly collection ledger for microfinance routes | మైక్రోఫైనాన్స్ రూట్ల కోసం వారపు వసూళ్ల లెడ్జర్ | — |
| `welcomeSubtitle` | Record village-by-village payments, check balances at a glance, settle weekly cash, and keep working even without signal. | గ్రామాల వారీగా వారపు చెల్లింపులు నమోదు చేయండి, ప్రతి బాకీని వెంటనే చూడండి, నగదు లెక్క తేల్చండి, సిగ్నల్ లేకున్నా పని కొనసాగించండి. | — |
| `welcomeSignIn` | Partner sign in | భాగస్వామి లాగిన్ | — |
| `welcomeContactWhatsApp` | Contact on WhatsApp | WhatsApp లో సంప్రదించండి | — |
| `welcomePointOffline` † | Works without signal — saves to phone first and syncs in order | సిగ్నల్ లేకున్నా పనిచేస్తుంది — ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది | — |
| `welcomePointBilingual` † | English & Telugu — Telugu names and Excel-safe exports | ఇంగ్లీష్ & తెలుగు — తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు | — |
| `welcomePointPeriods` † | 4-month periods — locked reports (PDF, CSV, JSON) kept for good | 4 నెలల కాలాలు — శాశ్వత నివేదికలు (PDF, CSV, JSON) భద్రంగా ఉంటాయి | — |
| `welcomePointSingleDevice` † | One phone per account — prevents conflicting edits | ఒకసారి ఒక ఫోన్ మాత్రమే — పొరపాటు మార్పులు జరగకుండా రక్షణ | — |

(The welcome screen renders its four feature points from inline title/subtitle pairs instead of the `welcomePoint*` keys — see §9.5.)

#### 9.4.9 Login (`login*`, password visibility)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `loginTitle` | Sign in to your ledger | మీ లెడ్జర్‌లోకి లాగిన్ అవ్వండి | — |
| `loginEmailLabel` | Authorized email | నమోదిత ఇమెయిల్ | — |
| `loginEmailHint` | Enter your registered email | మీ ఇమెయిల్ నమోదు చేయండి | — |
| `loginPasswordLabel` | Access password | పాస్‌వర్డ్ | — |
| `loginPasswordHint` | Enter password | పాస్‌వర్డ్ నమోదు చేయండి | — |
| `loginRememberMe` | Keep me signed in for 7 days | 7 రోజులు లాగిన్‌లో ఉంచండి | — |
| `loginForgotPassword` | Forgot password? | పాస్‌వర్డ్ మర్చిపోయారా? | — |
| `loginConsentPrefix` | I accept the Terms of Service and Privacy Policy and consent to record this session and process collection ledger data. | నేను సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరిస్తున్నాను మరియు ఈ సెషన్ నమోదుకు సమ్మతిస్తున్నాను. | — |
| `loginSubmit` | Sign in to tracker | ట్రాకర్‌లోకి లాగిన్ అవ్వండి | — |
| `loginVerifying` | Verifying credentials… | వివరాలు పరిశీలిస్తోంది… | — |
| `loginSecurityFooter` † | Encrypted session — private database per business | సురక్షిత సెషన్ — ప్రతి వ్యాపారానికి ప్రైవేట్ డేటాబేస్ | — |
| `showPasswordLabel` | Show password | పాస్‌వర్డ్ చూపించు | — |
| `hidePasswordLabel` | Hide password | పాస్‌వర్డ్ దాచు | — |

#### 9.4.10 Quick collect (`quickCollect*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `quickCollectTitle` | Weekly quick collect | వారపు త్వరిత వసూలు | — |
| `quickCollectPaidCount` | {paid}/{total} paid | {paid}/{total} చెల్లించారు | `paid: int`, `total: int` |
| `quickCollectQuickFill` † | Quick fill | త్వరిత నమోదు | — |
| `quickCollectLastWeek` | Last wk {amount} | గత వారం {amount} | `amount: String` (formatted ₹) |
| `quickCollectClear` | Clear {amount} | పూర్తి బకాయి {amount} | `amount: String` (formatted ₹) |
| `quickCollectGeneral` | General | సాధారణ జాబితా | — |
| `quickCollectAddWeekFirst` | Add a week column first to start collecting. | వసూలు ప్రారంభించడానికి ముందుగా ఒక వారాన్ని చేర్చండి. | — |
| `quickCollectUnpaid` | Unpaid this week | ఈ వారం చెల్లించనివి | — |

`quickCollectGeneral` is also the label of the implicit "no village" section (passed as `generalLabel` to `LedgerCalculator.groupByVillage` / `RouteSummaryFormatter`).

#### 9.4.11 Ledger table (`table*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `tableCustomerId` | Customer ID | కస్టమర్ ఐడీ | — |
| `tableCustomerName` | Customer name | కస్టమర్ పేరు | — |
| `tableMobileNumber` | Mobile number | ఫోన్ నంబర్ | — |
| `tableVillageName` | Village name | గ్రామం పేరు | — |
| `tableGivenDate` | Given date | ఇచ్చిన తేదీ | — |
| `tableTotalPaid` | Total paid | చెల్లించినది | — |
| `tableRemainingDue` | Remaining due | మిగిలిన బకాయి | — |
| `tableWeek` † | Week | వారం | — |
| `tableTotals` | Totals | మొత్తాలు | — |
| `tableNoCustomersFound` | No customers match your search. | మీరు వెతికిన వివరాలు కనుగొనబడలేదు. | — |

#### 9.4.12 Weekly cash (`cash*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `cashTitle` | Weekly cash settlement | వారపు నగదు లెక్క | — |
| `cashPreviousInHand` | Previous cash in hand | మునుపటి చేతిలో నగదు | — |
| `cashCollectionsReceived` | Collections received | వచ్చిన వసూళ్లు | — |
| `cashExpenses` | Expenses & adjustments | ఖర్చులు మరియు సవరణలు | — |
| `cashAmountGiven` | Loan amounts given | ఇచ్చిన లోన్ మొత్తాలు | — |
| `cashSalaries` | Salaries | జీతాలు | — |
| `cashNetClosing` | Net cash in hand | నికర చేతిలో నగదు | — |
| `cashNotesLabel` | Cash notes (optional) | నగదు గమనికలు (ఐచ్ఛికం) | — |
| `cashNotesHint` | Field expenses or settlement remarks | వసూలు ఖర్చులు లేదా వివరాలు | — |
| `cashResetManual` | Use auto carry-forward | ఆటో మునుపటి నగదు వాడు | — |

#### 9.4.13 Loan archive (`archive*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `archiveEmptyTitle` | No loans archived yet | ఇంకా ఆర్కైవ్ చేసిన లోన్లు లేవు | — |
| `archiveEmptyDesc` | Completed loan cycles and deleted customer records are preserved here. | లోన్ చక్రం పూర్తయినప్పుడు లేదా కస్టమర్‌ను తొలగించినప్పుడు, ఆ వివరాలు ఇక్కడ భద్రంగా ఉంటాయి. | — |
| `archiveDateArchived` † | Date archived | ఆర్కైవ్ తేదీ | — |
| `archivePayable` | Payable (₹) | చెల్లించవలసినది (₹) | — |
| `archiveTotalRepaid` | Total repaid (₹) | మొత్తం చెల్లించినది (₹) | — |
| `archiveFinalBalance` | Final balance (₹) | తుది బకాయి (₹) | — |
| `archiveReasonNotes` | Reason / notes | కారణం / వివరాలు | — |
| `archiveSearchPlaceholder` | Search archive by name, ID, village… | పేరు, ఐడీ, గ్రామంతో వెతకండి… | — |
| `archiveFilterAll` | All | అన్నీ | — |
| `archiveFilterRenewed` | Renewed | పునరుద్ధరించినవి | — |
| `archivePaymentsSnapshot` | Weekly payments | వారపు చెల్లింపులు | — |

#### 9.4.14 Change history (`history*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `historyTitle` | Change history | మార్పుల చరిత్ర | — |
| `historySubtitle` | Every change to payments, customers, weeks, and cash (latest 300). | చెల్లింపులు, కస్టమర్లు, వారాలు, నగదులో ప్రతి మార్పు (చివరి 300). | — |
| `historySearchPlaceholder` | Search by customer, week, amount, or person… | కస్టమర్, వారం, మొత్తం లేదా వ్యక్తి పేరుతో వెతకండి… | — |
| `historyEmpty` | No changes recorded yet. | ఇంకా మార్పులు నమోదు కాలేదు. | — |
| `historyNoMatch` | No changes match your search. | మీ శోధనకు సరిపోయే మార్పులు లేవు. | — |
| `historyActionAdded` | Added | జోడించబడింది | — |
| `historyActionUpdated` | Updated | సవరించబడింది | — |
| `historyActionDeleted` | Deleted | తొలగించబడింది | — |
| `historyByUser` | by {user} | {user} ద్వారా | `user: String` |

#### 9.4.15 Periods (`periods*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `periodsTitle` | Periods | కాలాలు | — |
| `periodsSubtitle` | Saved reports of closed periods, the cash book, and corrections. | ముగిసిన కాలాల నివేదికలు, పూర్తి నగదు పుస్తకం మరియు సవరణలు. | — |
| `periodsPrevious` † | Previous periods ({count}) | మునుపటి కాలాలు ({count}) | `count: int` |
| `periodsCashBook` | Cash book | నగదు పుస్తకం | — |
| `periodsCorrections` | Corrections ({count}) | సవరణలు ({count}) | `count: int` |
| `periodsCloseCurrent` | Close current period | ప్రస్తుత కాలాన్ని ముగించు | — |
| `periodsNoPeriods` | No period has been closed yet. | ఇంకా ఏ కాలం ముగించబడలేదు. | — |
| `periodsViewPdf` | View PDF | PDF చూడండి | — |
| `periodsSpreadsheet` | Spreadsheet | స్ప్రెడ్‌షీట్ | — |
| `periodsDataFile` | Data file | డేటా ఫైల్ | — |
| `periodsReminderBanner` | The period from {startDate} is complete ({weekCount} weeks). Close it to save reports and start fresh. | {startDate} నుండి ఉన్న కాలం పూర్తయింది ({weekCount} వారాలు). నివేదిక సేవ్ చేసి కొత్తగా ప్రారంభించండి. | `startDate: String` (DD/MM/YYYY), `weekCount: int` |
| `periodsReviewAndClose` | Review & close | సమీక్షించి మూసివేయండి | — |
| `periodsRemindNextSunday` | Remind next Sunday | వచ్చే ఆదివారం గుర్తుచేయి | — |
| `periodsFromMonth` | From month | నెల నుండి | — |
| `periodsToMonth` | To month | నెల వరకు | — |
| `periodsClearFilter` | Clear | క్లియర్ | — |
| `periodsNoRange` | No period in that range. | ఆ తేదీలలో కాలాలు లేవు. | — |

(The Periods tab header uses the inline `Periods (${periods.length})` / `కాలాలు (…)` instead of `periodsPrevious`.)

#### 9.4.16 Close period (`closePeriod*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `closePeriodUnlockHint` | Confirm the checkbox above to unlock period closing. | కాలాన్ని మూసివేయడానికి పై నిర్ధారణ బాక్స్‌ను టిక్ చేయండి. | — |
| `closePeriodPaidThisPeriod` | Paid this period: {amount} | ఈ కాలంలో చెల్లించింది: {amount} | `amount: String` (formatted ₹) |
| `closePeriodMoreCustomers` | + {count} more customers included in PDF & CSV | + మరో {count} మంది PDF & CSV లో ఉంటారు | `count: int` |

#### 9.4.17 Corrections (`correction*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `correctionTypeLabel` | Correction type | సవరణ రకం | — |
| `correctionPayment` | Payment correction | చెల్లింపు సవరణ | — |
| `correctionExpenses` | Expenses correction | ఖర్చుల సవరణ | — |
| `correctionLoansGiven` | Loans given correction | ఇచ్చిన లోన్ల సవరణ | — |
| `correctionSalaries` | Salaries correction | జీతాల సవరణ | — |
| `correctionChooseCustomer` | Please choose a customer. | దయచేసి కస్టమర్‌ను ఎంచుకోండి. | — |
| `correctionBookInWeek` | Book in open week | నమోదు చేసే వారం | — |
| `correctionCorrectsWeek` | Corrects closed week (optional) | సవరించే ముగిసిన వారం (ఐచ్ఛికం) | — |
| `correctionNoneSelected` | Not linked to a specific week | ప్రత్యేక వారానికి లింక్ కాలేదు | — |
| `correctionAmountRequired` | Enter a non-zero amount | సున్నా కాకుండా మొత్తం నమోదు చేయండి | — |
| `correctionReasonRequired` | Reason is required | కారణం తప్పనిసరి | — |
| `correctionReasonHint` | e.g. Week 2 payment of ₹500 was missed | ఉదా: వారం 2 చెల్లింపు ₹500 నమోదు కాలేదు | — |
| `correctionBookedIn` | Booked in {week} | {week} లో నమోదైంది | `week: String` (week label) |

#### 9.4.18 WhatsApp message templates (`whatsapp*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `whatsappPaymentReminder` | Namaste {name} garu, reminder from FinRoute: Your weekly installment of {amount} is due. Remaining loan balance: {balance}. Thank you! | నమస్కారం {name} గారు, FinRoute నుండి రిమైండర్: మీ వారం లోన్ వాయిదా మొత్తం {amount} చెల్లించవలసి ఉంది. మిగిలిన మొత్తం బకాయి: {balance}. ధన్యవాదాలు! | `name: String`, `amount: String`, `balance: String` |
| `whatsappPaymentReceipt` | Namaste {name} garu, thank you! Received payment of {amount} towards your loan on {date}. Remaining loan balance: {balance}. - FinRoute | నమస్కారం {name} గారు, ధన్యవాదాలు! మీ లోన్ ఖాతాకు {amount} మొత్తం {date} న జమ అయింది. మిగిలిన మొత్తం బకాయి: {balance}. - FinRoute | `name: String`, `amount: String`, `date: String`, `balance: String` |
| `whatsappLeadInquiry` | Hello! I am interested in FinRoute Collect for our collection routes. | నమస్కారం, నేను FinRoute కలెక్టర్ మైక్రోఫైనాన్స్ యాప్ గురించి తెలుసుకోవాలనుకుంటున్నాను. | — |

`amount`/`balance` are passed pre-formatted with `CurrencyFormatter.formatInr` (so the rupee sign comes from the formatter, `₹ 500`), `date` as `DD/MM/YYYY` (week date or today via `WeekDateUtils.formatDmy`). The message language follows the **operator's UI language**, not the borrower's.

#### 9.4.19 Subscription plan & lender profile (`plan*`, `lender*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `planExpiringBanner` | Your FinRoute Collect plan ends in {days} day(s) ({date}). Contact support to renew. | మీ FinRoute Collect ప్లాన్ {days} రోజులలో ({date}) ముగుస్తుంది. పునరుద్ధరించడానికి సపోర్ట్‌ను సంప్రదించండి. | `days: int`, `date: String` (DD/MM/YYYY) |
| `planExpiredBanner` | Your FinRoute Collect plan ended on {date}. Please renew to continue uninterrupted service. | మీ FinRoute Collect ప్లాన్ {date} న ముగిసింది. సేవలు కొనసాగించడానికి దయచేసి పునరుద్ధరించండి. | `date: String` (DD/MM/YYYY) |
| `planRenewNow` | Renew now | ఇప్పుడే పునరుద్ధరించండి | — |
| `planDismissToday` | Dismiss today | ఈరోజు దాచు | — |
| `lenderAccountEmail` | Account email | ఖాతా ఇమెయిల్ | — |
| `lenderSubscriptionPlan` | Subscription plan | సబ్‌స్క్రిప్షన్ ప్లాన్ | — |
| `lenderPlanEnds` | Ends {date} | ముగింపు తేదీ: {date} | `date: String` (DD/MM/YYYY) |

#### 9.4.20 Sign-out guard (`signOut*`)

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `signOutUnsentTitle` | Unsent changes on this device | పంపని మార్పులు ఈ ఫోన్‌లో ఉన్నాయి | — |
| `signOutUnsentMessage` | {count} change(s) have not reached the server yet. They stay on this device and will be sent next time you sign in online. Sign out anyway? | {count} మార్పులు ఇంకా సర్వర్‌కు చేరలేదు. అవి ఈ ఫోన్‌లో ఉంటాయి, మళ్ళీ ఆన్‌లైన్‌లో లాగిన్ అయినప్పుడు పంపబడతాయి. అయినా లాగౌట్ అవ్వాలా? | `count: int` |

#### 9.4.21 Errors & debug

| Key | English | Telugu | Placeholders |
|---|---|---|---|
| `errorGeneric` | Something went wrong. Your saved data is safe. | ఏదో పొరపాటు జరిగింది. మీ సేవ్ చేసిన డేటా భద్రంగా ఉంది. | — |
| `errorOffline` † | No internet connection. Working in offline mode. | ఇంటర్నెట్ కనెక్షన్ లేదు. ఆఫ్‌లైన్ మోడ్‌లో పనిచేస్తోంది. | — |
| `debugWidgetGallery` | Design system gallery | డిజైన్ సిస్టమ్ గ్యాలరీ | — |

#### 9.4.22 Totals & unused keys

- Group counts: app/language 5, nav 8, kpi 9, toolbar 8, action 29, status 5, sync 11, welcome 9, login 13 (incl. show/hide password), quickCollect 8, table 10, cash 10, archive 11, history 9, periods 17, closePeriod 3, correction 13, whatsapp 3, plan/lender 7, signOut 2, error/debug 3 → **193**.
- Parameterised keys (22): `syncSaving`, `syncWaitingShort`, `syncWaiting`, `syncFailed`, `syncAuthBlocked`, `syncNextTry`, `quickCollectPaidCount`, `quickCollectLastWeek`, `quickCollectClear`, `periodsPrevious`, `periodsCorrections`, `periodsReminderBanner`, `whatsappPaymentReminder`, `whatsappPaymentReceipt`, `planExpiringBanner`, `planExpiredBanner`, `lenderPlanEnds`, `correctionBookedIn`, `closePeriodPaidThisPeriod`, `closePeriodMoreCustomers`, `historyByUser`, `signOutUnsentMessage`.
- Unreferenced keys (24, marked †): `appTagline`, `appSubtitle`, `languageEnglish`, `languageTelugu`, `navTracker`, `navSettings`, `kpiCapitalBadge`, `kpiCycleBadge`, `kpiPaidOffLoans`, `toolbarFilterVillage`, `toolbarFullTable`, `toolbarQuickCollect`, `syncHide`, `syncLocalDataNotice`, `welcomePointOffline`, `welcomePointBilingual`, `welcomePointPeriods`, `welcomePointSingleDevice`, `loginSecurityFooter`, `quickCollectQuickFill`, `tableWeek`, `archiveDateArchived`, `periodsPrevious`, `errorOffline`. (Static text search; a key could still be reached dynamically, but none is.)

#### 9.4.23 ARB file order (for byte-identical reproduction)

Both files list keys in the same order. Blank lines separate these blocks in both files: (1) `appTitle … languageTelugu`; (2) `nav*`; (3) `kpi*`; (4) `toolbar*`; (5) `actionAddCustomer … actionRestore`; (6) `status*`; (7) `sync*`; (8) `welcome*`; (9) `login*`; (10) `quickCollectTitle … quickCollectAddWeekFirst`; (11) `table*`; (12) `cashTitle … cashNetClosing`; (13) `archiveEmptyTitle … archiveReasonNotes`; (14) `historyTitle … historyNoMatch`; (15) `periodsTitle … periodsRemindNextSunday`; (16) one unbroken block appended later, in this order: `whatsappPaymentReminder`, `whatsappPaymentReceipt`, `whatsappLeadInquiry`, `actionSendReceipt`, `quickCollectUnpaid`, `planExpiringBanner`, `planExpiredBanner`, `planRenewNow`, `planDismissToday`, `lenderAccountEmail`, `lenderSubscriptionPlan`, `lenderPlanEnds`, `archiveSearchPlaceholder`, `archiveFilterAll`, `archiveFilterRenewed`, `archivePaymentsSnapshot`, `periodsFromMonth`, `periodsToMonth`, `periodsClearFilter`, `periodsNoRange`, `correctionTypeLabel` … `correctionBookedIn`, `closePeriodUnlockHint`, `closePeriodPaidThisPeriod`, `closePeriodMoreCustomers`, `cashNotesLabel`, `cashNotesHint`, `cashResetManual`, `historyActionAdded`, `historyActionUpdated`, `historyActionDeleted`, `historyByUser`, `showPasswordLabel`, `hidePasswordLabel`; (17) `signOutUnsentTitle`, `signOutUnsentMessage`, `errorGeneric`, `errorOffline`, `debugWidgetGallery`. In the EN file each parameterised key is immediately followed by its `"@key": { "placeholders": { "name": { "type": "…" } } }` block (2-space JSON indentation; `&` is stored literally, not escaped).

### 9.5 Inline / hard-coded bilingual strings (not in ARB)

Most screen copy is written inline. Patterns used (reproduce them as-is or migrate to ARB — but the **text must be identical**):

| Pattern | Where | Shape |
|---|---|---|
| Widget ternary | all presentation widgets | `final isTelugu = context.isTelugu;` … `isTelugu ? '<te>' : '<en>'` (TE first, EN second) |
| Cubit/BLoC helper | `LedgerCubit`, `SessionMonitorCubit` | `String _tr(String en, String te) => _isTelugu ? te : en;` (EN first) with `_isTelugu` from `AppPreferences.languageCode` |
| Service parameter | `PasswordValidator.validate(..., isTelugu:)`, `PeriodCloseService.closePeriod(..., isTelugu:)` (title + `onStep` progress strings), `ChangeLogService` (`isTelugu:` on fetch/parse), `RouteSummaryFormatter.buildSummary/shareSummary(isTelugu:)` | `bool isTelugu = false` named arg |
| Data model | `tour_data.dart` | `titleEn/titleTe`, `bodyEn/bodyTe`, `tabHintEn/tabHintTe` fields + `title({required bool isTelugu})` accessors |
| Records / lists / maps | delete-reason presets, inquiry tiers, weekday names, change-log field labels | `({String en, String te})`, `_tiersEn/_tiersTe`, `switch` maps |

Static count of `isTelugu`-style references per file (all files outside `core/l10n`): ledger_shell_screen 80, route_management_sheets 41, ledger_directory_tab 37, periods_screen 36, quick_collect_tab 29, customer_form_sheets 26, weekly_cash_tab 25, close_period_screen 23, guided_tour_sheet 23, change_password_sheet 19, change_log_service 18, whatsapp_inquiry_sheet 18, customer_quick_sheet 18, login_screen 16, welcome_screen 15, upi_qr_sheet 13, unpaid_reminder_queue_sheet 12, borrower_actions 10, sync_status_bar 10, change_history_screen 9, app_typography 9, period_close_service 8, app_lock_gate 7, launch_screen 7, password_validator 7, language_toggle 6, route_summary_formatter 5, archive_screen 4, tour_data 4, finroute_picker 3, auth_bloc 2, ledger_cubit 2, session_monitor_cubit 2, visit_tracker 1.

The tables below list every literal pair extracted from the ternaries (line numbers are approximate anchors in the current source; `$x`/`${…}` are Dart interpolations that must be preserved). Where the same pair appears more than once in a file it is listed once with all lines.

#### 9.5.1 Core

**`lib/core/security/app_lock_gate.dart`** (biometric lock screen)

| Line | English | Telugu |
|---|---|---|
| 29 | Unlock FinRoute Collect with your fingerprint or phone PIN *(local_auth reason)* | FinRoute Collect తెరవడానికి వేలిముద్ర లేదా ఫోన్ పిన్ ఉపయోగించండి |
| 96 | FinRoute Collect is locked | FinRoute Collect లాక్‌లో ఉంది |
| 108 | Verify with your fingerprint or phone PIN to open your ledger. | మీ లెడ్జర్ చూడటానికి వేలిముద్ర లేదా ఫోన్ పిన్‌తో అన్‌లాక్ చేయండి. |
| 133 | Verification cancelled. Tap below to try again. | ధృవీకరణ పూర్తి కాలేదు. మళ్ళీ ప్రయత్నించండి. |
| 149 | Unlock now | వేలిముద్ర / పిన్‌తో తెరవండి |

**`lib/core/utils/borrower_actions.dart`** (borrower long-press / action menu)

| Line | English | Telugu |
|---|---|---|
| 89 | Phone number copied: $digits | ఫోన్ నంబర్ కాపీ అయింది: $digits |
| 125 | Due | బాకీ |
| 130 | Send WhatsApp receipt | WhatsApp రసీదు పంపండి |
| 132 | payment confirmation | చెల్లింపు ధృవీకరణ |
| 140 | Send WhatsApp reminder | WhatsApp రిమైండర్ పంపండి |
| 143 | Reminder for ${CurrencyFormatter.formatInr(due)} due | బాకీ ${CurrencyFormatter.formatInr(due)} సందేశం |
| 162 | Copy phone number | ఫోన్ నంబర్ కాపీ చేయండి |
| 169 | Open full details | పూర్తి వివరాలు చూడండి |

**`lib/core/utils/password_validator.dart`** (`validate(password, {email, isTelugu})`, rules mirror web `password.js`)

| Line | English | Telugu |
|---|---|---|
| 37 | Password must not start or end with a space. | పాస్‌వర్డ్ ముందు లేదా చివర ఖాళీలు ఉండకూడదు. |
| 42 | Use at least 10 characters. | కనీసం 10 అక్షరాలు ఉండాలి. |
| 47 | Use at most 72 characters. | గరిష్టంగా 72 అక్షరాలు మాత్రమే ఉండాలి. |
| 52 | Do not repeat one character. | ఒకే అక్షరాన్ని పదేపదే వాడకండి. |
| 57 | That password is too common. Choose something less guessable. | ఈ పాస్‌వర్డ్ చాలా సులభంగా ఉంది. దయచేసి వేరేది ఎంచుకోండి. |
| 64 | Do not include your email name in the password. | పాస్‌వర్డ్‌లో మీ ఇమెయిల్ పేరును చేర్చకండి. |

**`lib/core/utils/route_summary_formatter.dart`** — the shareable end-of-day summary is two complete templates (share subject: EN `$businessName Collection Summary` / TE `$businessName వసూలు సారాంశం`):

```text
EN                                                  TE
📊 $businessName — Collection Summary               📊 $businessName — వసూలు సారాంశం
📅 $weekLabel                                       📅 $weekLabel
────────────────────                                ────────────────────
✅ Collected this week: ₹ x                         ✅ ఈ వారం వసూలు: ₹ x
👥 Paid: $paid / $total ($pending pending)          👥 చెల్లించినవారు: $paid / $total ($pending మిగిలాయి)
(blank) 📍 By village:          [if >1 section]     (blank) 📍 గ్రామాల వారీగా:
• $village: ₹ x ($vPaid/$n paid)                    • $village: ₹ x ($vPaid/$n)
(blank) 💼 Portfolio totals:                        (blank) 💼 మొత్తం ఖాతా స్థితి:
• Balance due: ₹ x                                  • మిగిలిన బాకీ: ₹ x
• Net cash in hand: ₹ x                             • చేతిలో నగదు: ₹ x
• Active loans: $a | Paid off: $p                   • యాక్టివ్ లోన్లు: $a | పూర్తయినవి: $p
```

`$weekLabel` = `"<label> (<date>)"` (or label only when date empty, or today's `DD/MM/YYYY` when no active week). The last line is written with `write` (no trailing newline).

**`lib/core/widgets/finroute_picker.dart`** (searchable bottom-sheet picker defaults)

| Line | English | Telugu |
|---|---|---|
| 371 | Search options... | వెతకండి... |
| 409 | No matching options | ఫలితాలు కనబడలేదు |

**`lib/core/widgets/language_toggle.dart`** — Semantics label (see §9.2.4) plus fixed segment labels `EN`/`తె` and `English`/`తెలుగు`.

**`lib/core/theme/app_typography.dart`** — locale switches for font family, sizes, line heights (see §9.3); no text.

**`lib/core/telemetry/visit_tracker.dart`** — sends `'lang': 'te' | 'en'`; no text.

#### 9.5.2 Auth, session & welcome

**`lib/features/auth/presentation/bloc/auth_bloc.dart`**

| Line | English | Telugu |
|---|---|---|
| 107 | Unable to connect to sign-in service. Check internet access. | లాగిన్ సేవకు కనెక్ట్ కాలేదు. ఇంటర్నెట్ కనెక్షన్ తనిఖీ చేయండి. |

**`lib/features/session/presentation/bloc/session_monitor_cubit.dart`** (`_tr(en, te)`; revocation notices)

| Line | English | Telugu |
|---|---|---|
| 84 | Your secure session ended. Please sign in again. | మీ సురక్షిత సెషన్ ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి. |
| 112 | Your account has been suspended. Please contact your administrator. | మీ ఖాతా తాత్కాలికంగా నిలిపివేయబడింది. దయచేసి మీ అడ్మినిస్ట్రేటర్‌ను సంప్రదించండి. |
| 116 | You were signed out because this account was opened on another device or ended by your administrator. | ఈ ఖాతా మరొక ఫోన్‌లో తెరవబడినందున లేదా అడ్మిన్ సెషన్ ముగించినందున మీరు లాగౌట్ అయ్యారు. |
| 134 | Your session has expired for security. Please sign in again. | భద్రత కోసం మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి. |

**`lib/features/auth/presentation/screens/launch_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 228 | Weekly collection ledger | వారపు వసూలు లెడ్జర్ |
| 293 | Private route ledger | సురక్షిత రూట్ ఖాతా |

**`lib/features/auth/presentation/screens/login_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 80 | Accept the Terms of Service and Privacy Policy to continue. | కొనసాగడానికి సేవా నిబంధనలు మరియు గోప్యతా విధానాన్ని అంగీకరించండి. |
| 111 | Password reset help | పాస్‌వర్డ్ రీసెట్ సహాయం |
| 121 | Each business runs on a private database. Contact your FinRoute administrator or WhatsApp support to reset your password or release a lost device. | ప్రతి వ్యాపారానికి ప్రత్యేక ప్రైవేట్ డేటాబేస్ ఉంటుంది. పాస్‌వర్డ్ రీసెట్ కోసం మీ FinRoute అడ్మినిస్ట్రేటర్ లేదా WhatsApp సపోర్ట్ (+91 89783 88567) ను సంప్రదించండి. |
| 130 | Contact support on WhatsApp | WhatsApp సపోర్ట్‌ను సంప్రదించండి |
| 239 | Use your partner email and password to open your route ledger. | మీ వ్యాపార ఖాతా ఇమెయిల్ మరియు పాస్‌వర్డ్ నమోదు చేయండి. |
| 311 | Enter your registered email address. | ఇమెయిల్ చిరునామా తప్పనిసరి. |
| 316 | Enter a valid email address. | సరైన ఇమెయిల్ నమోదు చేయండి. |
| 378 | Enter your password. | పాస్‌వర్డ్ తప్పనిసరి. |
| 383 | Password must be at least 4 characters. | కనీసం 4 అక్షరాలు ఉండాలి. |
| 465 | Terms of Service *(link)* | సేవా నిబంధనలు |
| 483 | ` & ` *(separator between links)* | ` & ` |
| 488 | Privacy Policy *(link)* | గోప్యతా విధానం |

**`lib/features/auth/presentation/widgets/change_password_sheet.dart`**

| Line | English | Telugu |
|---|---|---|
| 42 | Choose a new password *(forced-change title)* | కొత్త పాస్‌వర్డ్ ఎంచుకోండి |
| 45 | Your current password is too weak. Choose at least 10 characters to continue. | కొనసాగడానికి కనీసం 10 అక్షరాల కొత్త పాస్‌వర్డ్ సెట్ చేయండి. |
| 48 | At least 10 characters. A short phrase is easy to remember. | కనీసం 10 అక్షరాలు. చిన్న వాక్యం గుర్తుంచుకోవడానికి సులభం. |
| 117 | Password changed. Use your new password next time you sign in. | పాస్‌వర్డ్ మార్చబడింది. తదుపరి లాగిన్‌కు కొత్త పాస్‌వర్డ్ వాడండి. |
| 133 | Could not change the password. Check your internet. | పాస్‌వర్డ్ మార్చడం సాధ్యం కాలేదు. మీ ఇంటర్నెట్ తనిఖీ చేయండి. |
| 151 | Too short *(strength)* | చాలా చిన్నది |
| 156 | OK *(strength)* | సరిపోతుంది |
| 161 | Strong *(strength)* | బలంగా ఉంది |
| 171 | Current password | ప్రస్తుత పాస్‌వర్డ్ |
| 181 | New password | కొత్త పాస్‌వర్డ్ |
| 220 | Type the new password again | కొత్త పాస్‌వర్డ్ మళ్ళీ నమోదు చేయండి |
| 229 | The two new passwords do not match. | రెండు పాస్‌వర్డ్లు సరిపోలడం లేదు. |
| 242 | Show passwords | పాస్‌వర్డ్లు చూపించు |
| 271 | Save new password | కొత్త పాస్‌వర్డ్ సేవ్ చేయండి |

**`lib/features/welcome/presentation/screens/welcome_screen.dart`** (feature points + stat chips)

| Line | English | Telugu |
|---|---|---|
| 56 / 59 | Works without signal / Saves on your phone first and syncs in order | సిగ్నల్ లేకున్నా పనిచేస్తుంది / ముందుగా ఫోన్‌లో సేవ్ అయి క్రమంలో సింక్ అవుతుంది |
| 65 / 66 | English & Telugu / Telugu names and Excel-ready PDF & CSV exports | ఇంగ్లీష్ & తెలుగు / తెలుగు పేర్లు మరియు Excel లో స్పష్టమైన రిపోర్టులు |
| 72 / 73 | 4-month periods / Locked reports (PDF, CSV, JSON) kept permanently | 4 నెలల కాలాలు / నివేదికలు (PDF, CSV, JSON) శాశ్వతంగా భద్రంగా ఉంటాయి |
| 79 / 80 | One phone per account / Prevents conflicting edits across devices | ఒకసారి ఒక ఫోన్ మాత్రమే / పొరపాటు మార్పులు జరగకుండా సురక్షిత లాక్ |
| 197 / 200 | Offline / Field ready | ఆఫ్‌లైన్ / ఫోన్ ఫస్ట్ |
| 214 | Bilingual | ద్విభాషా |
| 228 | Exports | రిపోర్టులు |

(Lines 196–230 build three chips whose `value`/`label` pairs are the strings above.)

**`lib/features/welcome/presentation/widgets/whatsapp_inquiry_sheet.dart`** (sales lead form → WhatsApp +91 89783 88567)

| Line | English | Telugu |
|---|---|---|
| 21 | Tell us about your business | మీ వ్యాపారం గురించి చెప్పండి |
| 24 | Opens WhatsApp to +91 89783 88567 with your message ready. | వివరాలు నింపి WhatsApp లో పంపండి. |
| 95 | Could not open WhatsApp. Contact +91 89783 88567. | WhatsApp తెరవడం సాధ్యం కాలేదు (+91 89783 88567). |
| 115 / 116 | Your name / Enter your name | మీ పేరు / పేరు నమోదు చేయండి |
| 122 | Please enter your name. | దయచేసి మీ పేరు నమోదు చేయండి. |
| 134 | Phone number | ఫోన్ నంబర్ |
| 144 / 145 | Town / area / e.g. Rajahmundry | పట్టణం / ప్రాంతం / ఉదా. రాజమండ్రి |
| 154 / 155 | Business name / Your business name | వ్యాపారం పేరు / మీ వ్యాపారం పేరు |
| 161 | Number of customers | కస్టమర్ల సంఖ్య |
| 203 / 204 | Message / Anything you would like to ask | సందేశం / మీరు అడగాలనుకునేది… |
| 212 | Send on WhatsApp | WhatsApp లో పంపండి |

Customer-count tiers: `_tiersEn = ['Up to 50', '50 to 200', '200 to 500', 'More than 500']`, `_tiersTe = ['50 వరకు', '50 నుండి 200', '200 నుండి 500', '500 కంటే ఎక్కువ']`. The composed message (sent to `https://wa.me/918978388567?text=<encoded>`) is lines joined by `\n`: first `l10n.whatsappLeadInquiry` (localized), then English-only field labels `Name: …`, `Phone: …`, `Business: …`, `Town / Area: …`, `Customers: <tier in UI language>`, `Note: …` (optional lines omitted when empty).


#### 9.5.3 Ledger shell & tabs

**`lib/features/ledger/presentation/screens/ledger_shell_screen.dart`** (top bar, "More" tab, settings rows, dialogs)

| Line | English | Telugu |
|---|---|---|
| 124 | Press back again to exit | నిష్క్రమించడానికి మరోసారి బ్యాక్ నొక్కండి |
| 191 | Cannot delete the last remaining week. | చివరి వారాన్ని తొలగించలేము. |
| 204 | Delete "${latest.label}" (${latest.date}) from your tracker? | "${latest.label}" (${latest.date}) ను తొలగించాలా? |
| 241 | Export failed: $error | ఎగుమతి విఫలమైంది: $error |
| 277 | Sign out of this device? You can sign back in anytime. | మీరు ఖాతా నుండి లాగౌట్ అవ్వాలనుకుంటున్నారా? |
| 318 | Your session expired. Please sign in again. | మీ సెషన్ గడువు ముగిసింది. దయచేసి మళ్ళీ లాగిన్ అవ్వండి. |
| 841 | $n failed *(top-bar sync pill)* | $n దోషం |
| 850 | Saved *(top-bar sync pill)* | సేవ్ ✓ |
| 1173 | Portfolio recovery | రికవరీ పురోగతి |
| 1263 | Villages | గ్రామాలు |
| 1278 | Weeks | వారాలు |
| 1303 | Customer | కస్టమర్ |
| 1312 | Village | గ్రామం |
| 1342 | Records & audit *(More section)* | రికార్డులు & ఆడిట్ |
| 1357 | Completed, renewed & deleted loans | ముగిసిన, పునరుద్ధరించిన & తొలగించిన లోన్లు |
| 1368 | 4-month cycles, cash book & locks | 4 నెలల సైకిల్స్, నగదు పుస్తకం & సవరణలు |
| 1379 | Live audit trail of edits & payments | మార్పులు & చెల్లింపుల లైవ్ ఆడిట్ ట్రైల్ |
| 1388 | Sync & offline queue | సింక్ & ఆఫ్‌లైన్ క్యూ |
| 1392 | Action required to finish syncing | సమస్యను పరిశీలించి మళ్ళీ ప్రయత్నించండి |
| 1396 | ${sync.pendingCount} pending cloud updates | ${sync.pendingCount} మార్పులు అప్‌లోడ్ కావాల్సి ఉంది |
| 1399 | All changes saved to cloud | అన్ని మార్పులు సేవ్ అయ్యాయి |
| 1409 | Issue *(badge)* | దోషం |
| 1412 | Synced *(badge)* | సేవ్ |
| 1428 | Reports & exports *(More section)* | నివేదికలు & బ్యాకప్ |
| 1434 | WA *(badge)* | షేర్ |
| 1437 | Share route summary | రోజువారీ వసూలు సారాంశం |
| 1440 | End-of-day collection & village totals | ఈ వారం వసూలు & గ్రామాల వివరాలు |
| 1462 | Printable ledger & cash report | ప్రింట్ చేయదగిన లెడ్జర్ & నగదు నివేదిక |
| 1478 | Excel & Sheets | స్ప్రెడ్‌షీట్ ఫైల్ |
| 1493 | Full route backup | పూర్తి బ్యాకప్ |
| 1507 | Route tools *(More section)* | రూట్ నిర్వహణ |
| 1517 | Edit Week 1 date | వారం 1 తేదీని మార్చండి |
| 1520 | Recalculate all weekly dates by +7 days | అన్ని వారపు తేదీలను +7 రోజులతో అప్‌డేట్ చేస్తుంది |
| 1530 | Batch archive or renew paid-off borrowers | చెల్లించిన లోన్లను ఒకేసారి ఆర్కైవ్ లేదా పునరుద్ధరించండి |
| 1540 | Remove the most recent week column | చివరి వారపు కాలమ్‌ను తొలగించండి |
| 1553 | Preferences & account *(More section)* | ప్రాధాన్యతలు & ఖాతా |
| 1570 | Business name, operator & collection day | వ్యాపారం పేరు, ఆపరేటర్ & వసూలు రోజు |
| 1580 | Quick walkthrough & gesture shortcuts | త్వరిత గైడ్ & స్వైప్ షార్ట్‌కట్‌లు |
| 1591 | Update operator sign-in password | మీ లాగిన్ పాస్‌వర్డ్‌ను మార్చండి |
| 2147 | Theme | యాప్ థీమ్ |
| 2160 / 2161 | Midnight Glass / Obsidian Dark *(dark: glass / normal)* | మిడ్‌నైట్ గ్లాస్ / అబ్సిడియన్ డార్క్ |
| 2165 / 2166 | Daylight Glass / Platinum Light *(light: glass / normal)* | డేలైట్ గ్లాస్ / ప్లాటినం లైట్ |
| 2185 / 2190 | Light / Dark | లైట్ / డార్క్ |
| 2236 | UI style | UI శైలి |
| 2248 / 2249 | Liquid Glass / Classic | లిక్విడ్ గ్లాస్ / సాధారణ |
| 2268 / 2273 | Normal / Glass | సాధారణ / గ్లాస్ |
| 2319 | Privacy mode | ప్రైవసీ మోడ్ |
| 2331 / 2332 | Totals masked / Totals visible | మొత్తాలు దాచబడ్డాయి / మొత్తాలు కనిపిస్తాయి |
| 2351 / 2356 | Show / Hide | చూపు / దాచు |
| 2378 | Verify fingerprint or phone PIN to enable App Lock | యాప్ లాక్ ఆన్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి |
| 2381 | Verify fingerprint or phone PIN to turn off App Lock | యాప్ లాక్ ఆఫ్ చేయడానికి వేలిముద్ర లేదా పిన్ ధృవీకరించండి |
| 2395 | Set up a fingerprint or screen lock in phone settings first. | ముందుగా ఫోన్ సెట్టింగ్స్‌లో వేలిముద్ర లేదా స్క్రీన్ లాక్ సెట్ చేయండి. |
| 2435 | App lock | యాప్ లాక్ |
| 2447 / 2450 | Fingerprint & PIN active / Fingerprint & PIN | వేలిముద్ర / ఫోన్ పిన్ ఆన్ / వేలిముద్ర / పిన్ రక్షణ |
| 2471 / 2475 | Off / On | ఆఫ్ / ఆన్ |

(The remaining ~16 `isTelugu` references in this file pass the flag to child widgets/services, e.g. `RouteSummaryFormatter.shareSummary(isTelugu:)`.)

**`lib/features/ledger/presentation/widgets/ledger_directory_tab.dart`** (Ledger tab: cards / full table)

| Line | English | Telugu |
|---|---|---|
| 134 | Delete village heading | గ్రామం శీర్షిక తొలగించు |
| 137 | Delete the "$name" village divider? Customers below it will stay in the ledger. | "$name" శీర్షికను తొలగించాలా? దాని కింద ఉన్న కస్టమర్లు అలాగే ఉంటారు. |
| 189 | Payment amount (₹) | చెల్లింపు మొత్తం (₹) |
| 309, 466 | Add your first borrower or adjust your search filters. | కొత్త కస్టమర్‌ను చేర్చండి లేదా ఫిల్టర్ మార్చండి. |
| 440 | Weekly collections *(chart title)* | వారపు వసూళ్ల ధోరణి |
| 443 | Tap any week to inspect | వివరాలు చూడటానికి నొక్కండి |
| 615 | Add customer *(quick action)* | కస్టమర్ |
| 634 | Archive | ఆర్కైవ్ |
| 672 | My data | బ్యాకప్ |
| 721 / 726 | Cards / Full table *(view switch)* | కార్డులు / పూర్తి పట్టిక |
| 760 | Reorder route | క్రమం మార్చు |
| 1002 | Filter by status | స్థితి ద్వారా ఫిల్టర్ చేయండి |
| 1008 | Show active and paid-off borrowers | అన్ని యాక్టివ్ & పూర్తయిన లోన్లు |
| 1016 | Borrowers with remaining balance | ఇంకా బాకీ ఉన్న కస్టమర్లు మాత్రమే |
| 1024 | Loans settled in full | పూర్తిగా చెల్లించిన లోన్లు మాత్రమే |
| 1185 / 1193 | Paid / Due | చెల్లింపు / బాకీ |
| 1262 | Village actions | గ్రామ నిర్వహణ చర్యలు |
| 1267 | Rename village | గ్రామం పేరు మార్చండి |
| 1275 / 1283 | Move up / Move down | పైకి జరపండి / కిందకు జరపండి |
| 1291 | Delete village | గ్రామం తొలగించండి |
| 1487 | Cap *(capital chip)* | అసలు |
| 1668 | Renew | పునరు. |
| 2035 / 2039 | Status / Actions *(table headers)* | స్థితి / చర్యలు |
| 2127 | Summary | మొత్తం |
| 2323 | + Add | + చేర్చు |

**`lib/features/ledger/presentation/widgets/quick_collect_tab.dart`** (Collect tab)

| Line | English | Telugu |
|---|---|---|
| 173, 224 | Saved $amtLabel for $name *(snackbar)* | $name కోసం $amtLabel సేవ్ అయింది |
| 178 | Undo | వెనక్కి |
| 230 | Receipt | రసీదు |
| 280 | Latest | తాజాది |
| 287 | Select collection week | వారం ఎంచుకోండి |
| 288 | ${weeks.length} collection weeks available | ${weeks.length} వసూలు వారాలు అందుబాటులో ఉన్నాయి |
| 294 | Search week or date... | వారం లేదా తేదీ వెతకండి... |
| 639 | ${totalBorrowers - paidCount} pending | ${totalBorrowers - paidCount} మిగిలాయి |
| 689 | Share route summary | రోజు సారాంశం షేర్ చేయండి |
| 885 | Next unpaid | తదుపరి బాకీ |
| 901 | Remind (${unpaidWithWhatsApp.length}) | రిమైండ్ (${unpaidWithWhatsApp.length}) |
| 958 | Try clearing your search or add a new borrower to this route. | వేరే పేరు లేదా గ్రామాన్ని ఎంచుకోండి, లేదా కొత్త కస్టమర్‌ను చేర్చండి. |
| 1170 | Wk | వారం |
| 1178, 1509 | Due | బాకీ |
| 1738 | Info | వివరాలు |
| 2002–2024 | Filter by status / Show active and paid-off borrowers / Borrowers with remaining balance / Loans settled in full | (same four Telugu strings as ledger_directory_tab 1002–1024) |

**`lib/features/ledger/presentation/widgets/route_management_sheets.dart`** (add/rename village, add week, edit Week 1 date, batch archive, lender details)

| Line | English | Telugu |
|---|---|---|
| 28 | Add a village divider section to organize borrowers on your route. | మీ రూట్‌లో కొత్త గ్రామం విభాగాన్ని జోడించండి. |
| 77 | e.g. Rampuram | ఉదా: రామపురం |
| 80, 202 | Village name is required | గ్రామం పేరు తప్పనిసరి |
| 89 | Placement on route | స్థానం |
| 97 / 98 | Add at end of route / Appears after existing villages | రూట్ చివరలో జోడించు / చివరి గ్రామం తర్వాత చూపబడుతుంది |
| 106 / 109 | Add at beginning of route / Appears at the top of the ledger | రూట్ ప్రారంభంలో జోడించు / జాబితా పైభాగంలో చూపబడుతుంది |
| 147 | Rename village | గ్రామం పేరు మార్చండి |
| 228 | Append the next weekly collection column. | వచ్చే వారం వసూలు తేదీని జోడించండి. |
| 311 / 316 | Week label / Week label is required | వారం పేరు / వారం పేరు తప్పనిసరి |
| 321 | Collection date | వసూలు తేదీ |
| 352 | Edit Week 1 date | వారం 1 తేదీని మార్చండి |
| 353 | All following weeks automatically shift by +7 days. | మిగిలిన అన్ని వారాల తేదీలు +7 రోజుల చొప్పున స్వయంచాలకంగా మారతాయి. |
| 407 | Week dates are locked once a 4-month period has been closed. | కాలం ముగించిన తర్వాత వారం తేదీలను మార్చలేము. |
| 452 | Week 1 start date | వారం 1 తేదీ |
| 481 | Preview (${previewDates.length} weeks): ${previewDates.first} → ${previewDates.last} | వారాలు 1–${previewDates.length}: ${previewDates.first} → ${previewDates.last} |
| 518 | Move completed or all active loans into Loan Archive. | పూర్తయిన లోన్‌లను ఆర్కైవ్‌లోకి తరలించండి. |
| 553 / 556 | Archive Paid Off only ($paidOffCount) / Archives borrowers with ₹ 0 balance remaining | చెల్లింపు పూర్తయినవి మాత్రమే ($paidOffCount) / బ్యాలెన్స్ ₹ 0 ఉన్న కస్టమర్లు మాత్రమే ఆర్కైవ్ అవుతారు |
| 564 / 567 | Archive all active customers ($totalCount) / Saves every active customer snapshot into Loan Archive | అందరు యాక్టివ్ కస్టమర్లు ($totalCount) / మొత్తం ప్రస్తుత జాబితాను ఆర్కైవ్‌లో సేవ్ చేస్తుంది |
| 833 / 838 | Business name / Business name is required | వ్యాపార పేరు / వ్యాపార పేరు తప్పనిసరి |
| 845 | Lender / owner name | యజమాని / లెండర్ పేరు |
| 858 | UPI ID (for QR collect) | UPI ID (QR వసూలు కోసం) |
| 869 | Enter a valid UPI ID (e.g. name@upi) | సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi) |
| 878 | Collection day | వసూలు రోజు |
| 933 / 936 | Route / office notes / Optional route schedule or office details | రూట్ / ఆఫీస్ నోట్స్ / ఐచ్ఛిక గమనికలు |

Collection-day dropdown values are stored in English (`'Weekly'`, `'Sunday'` … `'Saturday'`, `'Daily'`) and displayed via `_dayLabel(day, isTelugu)`: Weekly → వారానికి ఒకసారి, Sunday → ఆదివారం, Monday → సోమవారం, Tuesday → మంగళవారం, Wednesday → బుధవారం, Thursday → గురువారం, Friday → శుక్రవారం, Saturday → శనివారం, Daily → ప్రతి రోజు (unknown values shown as-is).

**`lib/features/ledger/presentation/widgets/sync_status_bar.dart`** (sync details sheet; ARB keys in §9.4.7)

| Line | English | Telugu |
|---|---|---|
| 187 | Sync & offline queue | సింక్ స్థితి |
| 188 | Changes stay safely on this phone and sync in FIFO order. | ఇంటర్నెట్ రాగానే మీ మార్పులు క్రమంలో సర్వర్‌కు చేరుతాయి. |
| 254 | ${sync.entries.length} queued change(s) | ${sync.entries.length} మార్పులు క్యూలో ఉన్నాయి |
| 296 | Discard this change? | ఈ మార్పును తొలగించాలా? |
| 299 | This unsent change will be removed from the queue and will not sync to the server. | ఇది సర్వర్‌కు సేవ్ అవ్వదు. తర్వాత మళ్ళీ నమోదు చేయవచ్చు. |
| 332 / 333 | Failed / Sending *(row state)* | విఫలమైంది / పంపుతోంది |

**`lib/features/ledger/presentation/widgets/unpaid_reminder_queue_sheet.dart`**

| Line | English | Telugu |
|---|---|---|
| 39 | Unpaid reminder queue | బాకీ రిమైండర్ క్యూ |
| 40 | ${activeWeek.label} — Step through unpaid borrowers on WhatsApp | ${activeWeek.label} — WhatsApp లో ఒక్కొక్కరికి త్వరగా పంపండి |
| 84 | All caught up | అన్ని రిమైండర్లు పూర్తయ్యాయి |
| 92 | Opened $_sentCount WhatsApp reminder(s) in this session. | $_sentCount WhatsApp రిమైండర్లు తెరవబడ్డాయి. |
| 126 | ${_index + 1} of $total unpaid | ${_index + 1} / $total మిగిలినవారు |
| 144 | $_sentCount sent | $_sentCount పంపారు |
| 216 | Balance due | మిగిలిన బాకీ |
| 239 | Last week | గత వారం |
| 266 | Skip | దాటవేయి |
| 278 | WhatsApp & next | WhatsApp & తదుపరి |

**`lib/features/ledger/presentation/bloc/ledger_cubit.dart`** (`_tr(en, te)` toast messages)

| Line | English | Telugu |
|---|---|---|
| 84 | Showing device data. ${result.pendingUnsent} change(s) will sync when online. | ఫోన్‌లో సేవ్ చేసిన డేటా చూపిస్తోంది. ${result.pendingUnsent} మార్పులు ఆన్‌లైన్ అయినప్పుడు సింక్ అవుతాయి. |
| 274 | Saved details for ${updatedCustomer.name}. | ${updatedCustomer.name} వివరాలు సేవ్ అయ్యాయి. |
| 392 | Added ${newCustomer.name}. | ${newCustomer.name} జోడించబడ్డారు. |
| 459 | Added village "$trimmed". | "$trimmed" గ్రామం జోడించబడింది. |
| 511 | Renamed village to "$trimmed". | గ్రామం పేరు "$trimmed" గా మారింది. |
| 593 | Moved ${customer.name} to General. | ${customer.name} సాధారణ జాబితాలోకి మార్చబడ్డారు. |
| 597 | Moved ${customer.name} to $targetName. | ${customer.name} — $targetName లోకి మార్చబడ్డారు. |
| 826 | Renewed ${customer.name} with ${CurrencyFormatter.formatInr(newAmount)}. | ${customer.name} లోన్ ${CurrencyFormatter.formatInr(newAmount)} కు పునరుద్ధరించబడింది. |
| 865 | Deleted village "${customer.name}". | "${customer.name}" గ్రామం తొలగించబడింది. |
| 934 | Deleted ${customer.name} and saved to archive. | ${customer.name} ఆర్కైవ్‌లో భద్రపరచబడ్డారు. |
| 975 | No eligible customers to archive. | ఆర్కైవ్ చేయడానికి అర్హులైన కస్టమర్లు లేరు. |
| 1034 | Archived ${archived.length} loan(s). | ${archived.length} లోన్లు ఆర్కైవ్ చేయబడ్డాయి. |
| 1163 | Restored ${loan.name} to active tracker. | ${loan.name} యాక్టివ్ జాబితాలోకి పునరుద్ధరించబడ్డారు. |
| 1190 | Removed archive record for ${loan.name}. | ${loan.name} ఆర్కైవ్ రికార్డ్ తొలగించబడింది. |
| 1240 | Added ${week.label}. | ${week.label} జోడించబడింది. |
| 1251 | Cannot delete the last remaining week. | చివరి వారాన్ని తొలగించలేము. |
| 1265 | "${latest.label}" belongs to a closed period. | "${latest.label}" ముగిసిన కాలానికి చెందినది. |
| 1296 | Removed ${latest.label}. | ${latest.label} తొలగించబడింది. |
| 1306 | Week dates are fixed once a period has been closed. | కాలం ముగిసిన తర్వాత వారం తేదీలను మార్చలేము. |
| 1352 | Updated Week 1 to ${shiftedDates.first}. | వారం 1 తేదీ ${shiftedDates.first} కు మారింది. |
| 1415 | Saved cash settlement for $weekLabel. | $weekLabel నగదు లెక్క సేవ్ అయ్యింది. |
| 1443 | Lender details saved. | లెండర్ వివరాలు సేవ్ అయ్యాయి. |
| 1510 | Correction recorded. | సవరణ నమోదైంది. |
| 1545 | Correction removed. | సవరణ తొలగించబడింది. |

Note: the cubit decides the language at the moment the toast is created (from `AppPreferences`), so a toast already on screen does not re-translate when the language is switched.

#### 9.5.4 Customers

**`lib/features/customers/presentation/widgets/customer_form_sheets.dart`** (add/edit, renew, delete)

| Line | English | Telugu |
|---|---|---|
| 55 | Edit customer details | కస్టమర్ వివరాలను సవరించండి |
| 218 | Enter full name | కస్టమర్ పేరు నమోదు చేయండి |
| 224 | Customer name is required | పేరు తప్పనిసరి |
| 239 | Search village... | గ్రామం వెతకండి... |
| 269 | Enter amount | చెల్లుబాటు మొత్తం |
| 280 | Optional | ఐచ్ఛికం |
| 293 | 10-digit mobile number | 10 అంకెల మొబైల్ నంబర్ |
| 318 | Starting week | ప్రారంభ వారం |
| 321, 548 | Search week... | వారం వెతకండి... |
| 477 | The current loan cycle will be saved to Archive and a fresh cycle will begin. | ప్రస్తుత లోన్ ఆర్కైవ్‌లో సేవ్ చేయబడి కొత్త లోన్ ప్రారంభమవుతుంది. |
| 514 | New payable amount (₹) * | కొత్త చెల్లించవలసిన మొత్తం (₹) * |
| 521 | Enter a valid amount | కొత్త మొత్తం నమోదు చేయండి |
| 531 | New issue date | కొత్త లోన్ తేదీ |
| 545 | Renewal start week | పునరుద్ధరణ వారం |
| 609 | Delete & save to archive *(sheet title)* | కస్టమర్ తొలగించండి |
| 642 | Please pick or type a reason before deleting. | దయచేసి కారణం ఎంచుకోండి లేదా నమోదు చేయండి. |
| 680 | "${widget.customer.name}" will be removed from the active route and preserved in Loan Archive with their full payment history. | "${widget.customer.name}" యాక్టివ్ ట్రాకర్ నుండి తొలగించబడి లోన్ ఆర్కైవ్‌లో భద్రపరచబడతారు. |
| 690 | Quick reasons | కారణం ఎంచుకోండి |
| 749 | Enter reason or note | కారణం లేదా నోట్ నమోదు చేయండి |

Delete quick-reason chips (`_quickReasons`, `({String en, String te})`; the chosen text in the **current UI language** is inserted into the reason field and stored as-is):

| English | Telugu |
|---|---|
| Loan fully paid off | లోన్ పూర్తిగా చెల్లించబడింది |
| Duplicate entry | డూప్లికేట్ నమోదు |
| Customer relocated | కస్టమర్ వేరే ఊరికి వెళ్లారు |
| Settled & closed early | ముందే సెటిల్ చేసి ముగించారు |
| Entered by mistake | పొరపాటున నమోదైంది |

**`lib/features/customers/presentation/widgets/customer_quick_sheet.dart`** (borrower detail sheet)

| Line | English | Telugu |
|---|---|---|
| 78 | Could not open phone dialer. | డయలర్ తెరవడం సాధ్యం కాలేదు. |
| 119, 164 | Could not open WhatsApp. | WhatsApp తెరవడం సాధ్యం కాలేదు. |
| 192 | Payment amount (₹) | చెల్లింపు మొత్తం (₹) |
| 248 / 249 | Customer no longer active / This record was archived or removed from the active route. | కస్టమర్ కనబడలేదు / ఈ రికార్డ్ తొలగించబడింది లేదా ఆర్కైవ్ చేయబడింది. |
| 316 | Renewed: ${renewLabel ?? customer.renewedAtWeek!} | పునరుద్ధరణ: ${renewLabel ?? customer.renewedAtWeek!} |
| 351 | Repayment progress | చెల్లింపు పురోగతి |
| 490 | Collect via UPI QR | UPI QR వసూలు |
| 556 / 561 | Weekly payments / Tap any week to edit | వారపు చెల్లింపుల చరిత్ర / సవరించడానికి నొక్కండి |
| 573 | Prior cycles | గత కాలాల చెల్లింపు |
| 585 | Corrections | సవరణలు |
| 596, 605 | Move to village | గ్రామానికి మార్చండి |
| 610 | Search village... | గ్రామం వెతకండి... |
| 683 | Delete & save to archive | తొలగించి ఆర్కైవ్‌లో సేవ్ చేయండి |

**`lib/features/customers/presentation/widgets/upi_qr_sheet.dart`**

| Line | English | Telugu |
|---|---|---|
| 96 | Collect via UPI QR | UPI QR ద్వారా వసూలు |
| 188 | No UPI app found on this phone. Ask the borrower to scan the QR. | ఈ ఫోన్‌లో UPI యాప్ కనబడలేదు. QR స్కాన్ చేయండి. |
| 206 | Copied UPI ID: $_savedUpiId | UPI ID కాపీ అయింది: $_savedUpiId |
| 238 | Add your UPI ID once (e.g. name@okaxis) so borrowers can scan and pay into your account. | మీ వ్యాపార UPI ID (ఉదా: name@okaxis) నమోదు చేయండి. కస్టమర్లు నేరుగా స్కాన్ చేసి చెల్లించవచ్చు. |
| 252 | Your UPI ID | మీ UPI ID |
| 260 | Enter a valid UPI ID (e.g. name@upi) | సరైన UPI ID నమోదు చేయండి (ఉదా: name@upi) |
| 283 | Save & show QR | QR చూపించు |
| 303 | Amount to collect (₹) | వసూలు మొత్తం (₹) |
| 392 | Change UPI ID | UPI ID మార్చండి |
| 407 | Copy UPI ID | UPI ID కాపీ |
| 418 | Open UPI app | UPI యాప్ తెరువు |

(The UPI `transactionNote` — `'$name (${customer.id})$weekPart'` — is language-neutral.)

#### 9.5.5 Cash, archive, history

**`lib/features/cash/presentation/widgets/weekly_cash_tab.dart`**

| Line | English | Telugu |
|---|---|---|
| 213 | Treasury *(eyebrow)* | నగదు |
| 223 | Weekly cash settlement | వారపు నగదు లెక్క |
| 245 | Weekly | వారం |
| 402 / 403 | Deficit / In hand | లోటు / సమతుల్యం |
| 446 | Opening | ప్రారంభం |
| 463 | + Inflow | + వసూళ్లు |
| 480 | − Outflow *(U+2212 minus)* | − ఖర్చులు |
| 526 | Override previous cash manually | మునుపటి నగదును మాన్యువల్‌గా మార్చు |
| 592 | Deduction | తగ్గింపు |
| 604 | Disbursement | కొత్త లోన్లు |
| 616 | Payroll | సిబ్బంది |
| 638 | Save cash settlement | నగదు లెక్క సేవ్ చేయండి |
| 843 | Expenses | ఖర్చులు |
| 858 | Loans given | ఇచ్చిన లోన్లు |
| 873 | Salaries | జీతాలు |
| 891 | Weekly cash flow *(chart)* | వారపు నగదు ప్రవాహం |
| 892 / 893 | Inflow / Outflow *(legend)* | వసూళ్లు / ఖర్చులు |
| 945 | Closing | ముగింపు |
| 962 | Open | ప్రారంభం |
| 968 / 975 | + In / − Out | వసూళ్లు / ఖర్చులు |

**`lib/features/archive/presentation/screens/archive_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 44 | Delete archive record | ఆర్కైవ్ రికార్డ్ తొలగించు |
| 47 | Permanently delete the archive record for "${loan.name}"? This cannot be undone. | "${loan.name}" యొక్క ఆర్కైవ్ రికార్డును శాశ్వతంగా తొలగించాలా? దీన్ని తిరిగి పొందలేరు. |
| 237 | Try clearing your search or choosing another status filter. | వేరే పేరు లేదా స్థితి ఫిల్టర్ ప్రయత్నించండి. |

**`lib/features/history/presentation/screens/change_history_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 188 | Change history not enabled | మార్పుల చరిత్ర అందుబాటులో లేదు |
| 191 | Ask your FinRoute administrator to enable the change log table on this database. | ఈ డేటాబేస్‌కు చరిత్ర అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు. |
| 201 | Try searching with a different customer name, week, or amount. | వేరే కస్టమర్, వారం లేదా మొత్తంతో వెతకండి. |
| 204 | Payments, customer edits, and cash settlements appear here automatically. | చెల్లింపులు లేదా కస్టమర్ వివరాలు మార్చినప్పుడు అవి ఇక్కడ కనిపిస్తాయి. |

**`lib/features/history/data/change_log_service.dart`** — builds human-readable audit entries in the UI language:

- Title = `'$noun $verb'`.

| Table | EN noun | TE noun |
|---|---|---|
| `payments` | Payment | చెల్లింపు |
| `customers` | Customer | కస్టమర్ |
| `weeks` | Week column | వారం కాలమ్ |
| `weekly_reconciliation` | Cash settlement | నగదు లెక్క |
| `loan_archive` | Archive record | ఆర్కైవ్ రికార్డ్ |
| `adjustments` | Correction | సవరణ |
| `periods` | Period | కాలం |
| `tenant_settings` | Business profile | వ్యాపార ప్రొఫైల్ |
| *(other)* | table name, or `Record` if empty | table name, or `రికార్డ్` if empty |

| Action | EN verb | TE verb |
|---|---|---|
| `INSERT` | added | జోడించబడింది |
| `UPDATE` | updated | సవరించబడింది |
| `DELETE` | deleted | తొలగించబడింది |
| *(other)* | changed | మార్చబడింది |

- Field labels (`_fieldLabels` / `_fieldLabelsTe`):

| Column | English | Telugu |
|---|---|---|
| `amount` | Amount | మొత్తం |
| `name` | Name | పేరు |
| `phone` | Phone | ఫోన్ |
| `disbursed` | Payable | చెల్లించాల్సినది |
| `original_amount` | Original capital | అసలు మొత్తం |
| `disbursed_date` | Given date | ఇచ్చిన తేదీ |
| `village_name` | Village | గ్రామం |
| `prev_cash` | Previous cash | మునుపటి నగదు |
| `expenses` | Expenses | ఖర్చులు |
| `amount_given` | Loans given | ఇచ్చిన లోన్లు |
| `salaries` | Salaries | జీతాలు |
| `notes` | Notes | గమనికలు |
| `label` | Week label | వారం పేరు |
| `week_date` | Week date | వారం తేదీ |
| `reason` | Reason | కారణం |
| `status` | Status | స్థితి |
| `is_archived` | Archived | ఆర్కైవ్ అయింది |
| `business_name` | Business name | వ్యాపార పేరు |
| `lender_name` | Lender name | లెండర్ పేరు |
| `collection_day` | Collection day | వసూలు రోజు |

- Values: null/blank → `—`; money fields → `CurrencyFormatter.formatInr`; booleans → `Yes`/`No` or `అవును`/`కాదు`; others `toString()`.

#### 9.5.6 Periods

**`lib/features/periods/data/period_close_service.dart`** (title stored with the period + `onStep` progress callback)

| Line | English | Telugu |
|---|---|---|
| 384 | Period ${report.periodNo} (${report.startDate} to ${report.endDate}) | కాలం ${report.periodNo} (${report.startDate} నుండి ${report.endDate}) |
| 416 | Building the PDF report… | PDF నివేదిక తయారవుతోంది… |
| 427 | The PDF report could not be created. | PDF నివేదికను తయారు చేయడం సాధ్యం కాలేదు. |
| 436 | Building the spreadsheet… | స్ప్రెడ్‌షీట్ తయారవుతోంది… |
| 448 | Building the data file… | డేటా ఫైల్ తయారవుతోంది… |
| 465 | Uploading reports to private storage… | ప్రైవేట్ స్టోరేజ్‌కు నివేదికలు అప్‌లోడ్ అవుతున్నాయి… |
| 495 | Locking the period… | కాలాన్ని లాక్ చేస్తోంది… |

Note: the period **title is persisted** in the language active at close time.

**`lib/features/periods/presentation/screens/close_period_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 61 | Checking sync status… | సింక్ స్థితిని తనిఖీ చేస్తోంది… |
| 71 | $remaining unsent change(s) still pending. Please sync before closing. | $remaining మార్పులు ఇంకా పెండింగ్‌లో ఉన్నాయి. కాలాన్ని మూసే ముందు సింక్ చేయండి. |
| 132 | Periods update required | కాలాల అప్‌డేట్ అవసరం |
| 135 | Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006. | ఈ డేటాబేస్‌కు 4 నెలల కాలాల అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు. మీ అడ్మినిస్ట్రేటర్‌ను అడగండి. |
| 145 | No open weeks to close | మూసివేయడానికి వారాలు లేవు |
| 174 | Check the figures, then close. Permanent PDF, CSV, and JSON reports are saved privately and these weeks become locked. | సంఖ్యలను సరిచూసి కాలాన్ని మూసివేయండి. నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యి ఈ వారాలు లాక్ అవుతాయి. |
| 194 | ${sync.pendingCount} unsent change(s) must sync before closing this period. | ${sync.pendingCount} మార్పులు ఇంకా సింక్ కాలేదు. ముందుగా సింక్ చేయండి. |
| 205 | Sync now & continue | ఇప్పుడే సింక్ చేయండి |
| 224 | Last week of Period ${report.periodNo} | ఈ కాలం చివరి వారం |
| 230 | Search week... | వారం వెతకండి... |
| 335 | Opening cash | ప్రారంభ నగదు |
| 346 | Expenses + loans + salaries | ఖర్చులు + లోన్లు + జీతాలు |
| 363 | Customers in report | రిపోర్టులో కస్టమర్లు |
| 393 | Customer balances (${report.rows.length}) | కస్టమర్ల బ్యాలెన్స్ (${report.rows.length}) |
| 450 | Save Excel spreadsheet (CSV) alongside PDF & JSON | PDF & JSON తో పాటు Excel (CSV) ఫైల్ సేవ్ చేయండి |
| 463 | I have checked these figures and am ready to lock this period. | నేను పై సంఖ్యలను సరిచూశాను. ఈ కాలాన్ని మూసివేయడానికి సిద్ధంగా ఉన్నాను. |
| 524 | Close Period ${report.periodNo} | కాలం ${report.periodNo} మూసివేయండి |
| 568 | Reports are stored privately under Periods and these weeks are now locked. | నివేదికలు ప్రైవేట్ స్టోరేజ్‌లో సేవ్ అయ్యాయి మరియు ఈ కాలం లాక్ చేయబడింది. |
| 576 | Share PDF report | PDF రిపోర్ట్ షేర్ చేయండి |

**`lib/features/periods/presentation/screens/periods_screen.dart`**

| Line | English | Telugu |
|---|---|---|
| 91 | Could not open report link. | నివేదిక లింక్‌ను తెరవడం సాధ్యం కాలేదు. |
| 103 | Could not open file: $error | ఫైల్ తెరవడం సాధ్యం కాలేదు: $error |
| 141 | Close period | మూసివేయి |
| 168 | Periods (${periods.length}) | కాలాలు (${periods.length}) |
| 209 | Periods update needed | కాలాల ఫీచర్ అందుబాటులో లేదు |
| 212 | Your database does not have the periods update yet. Ask your FinRoute administrator to apply tenant update 006. | ఈ డేటాబేస్‌కు 4 నెలల కాలాల అప్‌డేట్ ఇంకా వర్తింపజేయబడలేదు. |
| 222 | Once you close a 4-month period, its permanent PDF, spreadsheet, and JSON archive appear here. | 4 నెలల కాలం పూర్తయ్యాక మీరు దాన్ని మూసి PDF, CSV, JSON రిపోర్టులను భద్రపరచవచ్చు. |
| 279, 303 | Any *(month filter)* | అన్నీ |
| 334 | Choose another month range or clear the filter. | వేరే నెలలను ఎంచుకోండి లేదా ఫిల్టర్ క్లియర్ చేయండి. |
| 360 | Period ${p.periodNo} | కాలం ${p.periodNo} |
| 380 / 383 | Report only / Closed *(badges)* | రిపోర్ట్ మాత్రమే / మూసివేయబడింది |
| 513 | All years | అన్ని సంవత్సరాలు |
| 538 | Total (${visible.length} weeks) | మొత్తం (${visible.length} వారాలు) |
| 541 | Total $_selectedYear (${visible.length} weeks) | $_selectedYear మొత్తం (${visible.length} వారాలు) |
| 554, 657 | Collections | వసూళ్లు |
| 562, 668 | Outflows | ఖర్చులు + లోన్లు |
| 570 | Closing | తుది నగదు |
| 647 | Opening | ప్రారంభం |
| 710, 821 | Add a correction | సవరణ జోడించండి |
| 722 / 723 | No corrections yet / Record signed adjustments for closed-period amounts without unlocking closed weeks. | సవరణలు ఇంకా లేవు / మూసిన కాలంలోని మొత్తాన్ని దాన్ని తెరవకుండానే సవరణ ద్వారా సరిచేయవచ్చు. |
| 822 | Use a minus sign (-) to reduce an amount. | తగ్గించడానికి మైనస్ (-) గుర్తు వాడండి. |
| 971 / 974 | Select borrower / Search name or ID... | కస్టమర్‌ను ఎంచుకోండి / పేరు లేదా ID ద్వారా వెతకండి... |
| 1009, 1030 | Search week... | వారం వెతకండి... |

#### 9.5.7 Guided tour

**`lib/features/tour/presentation/screens/guided_tour_sheet.dart`**

| Line | English | Telugu |
|---|---|---|
| 29, 33 | FinRoute Guide | యాప్ గైడ్ |
| 30, 34 | 8 short look-only chapters — nothing is saved or changed. | 8 చిన్న అధ్యాయాలు — ఏదీ మార్చకుండా ప్రతి భాగాన్ని నేర్చుకోండి. |
| 121 | $completed of $total chapters completed | $completed / $total అధ్యాయాలు పూర్తయ్యాయి |
| 134 | Start full guide | పూర్తి గైడ్ ప్రారంభించండి |
| 179 | Chapters | అధ్యాయాలు |
| 265 | Back | వెనక్కి |
| 276 | Finish guide *(last step)* | పూర్తయింది |
| 277 | Next | తదుపరి |
| 322 | ${chapter.steps.length} steps (${chapter.minutes} min) | ${chapter.steps.length} అంశాలు (${chapter.minutes} నిమి) |

**`lib/features/tour/domain/tour_data.dart`** (326 lines) holds the full 8-chapter bilingual walkthrough as data: `TourChapter(titleEn, titleTe, …, steps)` and `TourStep(titleEn, titleTe, bodyEn, bodyTe, tabHintEn?, tabHintTe?)` with accessors `title/body/tabHint({required bool isTelugu})`. Examples: chapter "Welcome & top bar" / `స్వాగతం మరియు పై బార్`; step "Welcome to FinRoute Collect" / `FinRoute Collect కు స్వాగతం`; tab hints e.g. "More → Route setup", `పై బార్`, `వసూలు ట్యాబ్`, `లెడ్జర్ ట్యాబ్`. The complete chapter/step text is in the guided-tour section of this document (copy `tour_data.dart` verbatim).


#### 9.5.8 Remaining Telugu-aware files & intentionally English-only surfaces

A full-repo audit of `lib/` confirms that **all 34 files** containing runtime `isTelugu` / `languageCode == 'te'` branches are accounted for in §9.5.1–§9.5.7. Five additional files handle Telugu text or locale state without inline translation ternaries, and four surfaces are intentionally English-only:

**Telugu-aware non-copy helpers & debug showcase**

| File | Line(s) | Behavior |
|---|---|---|
| `lib/core/widgets/widget_gallery_screen.dart` | 76–93, 126, 176–190, 230 | Debug-only design system gallery. Uses `context.l10n` for action/status labels, embeds two fixed Telugu sample strings — `'దేవర సత్యవేణి'` (sample borrower name) and `'రాము / Ramu'` (text-field hint) — to verify Telugu typography, and leaves debug-only labels (`UI style`, `Normal`, `Glass`, `'24 borrowers'` / `'18 borrowers'` / `'12 borrowers'`) in English. |
| `lib/core/widgets/app_bottom_sheet.dart` | 43 | Calls `innerCtx.watch<LocaleCubit>()` inside `showAppBottomSheet` (guarded by `try/catch` for isolated tests) so an open modal sheet rebuilds immediately on language switch. |
| `lib/core/widgets/finroute_surface_kit.dart` | 788 | `FinRouteAvatar` computes borrower initials via `trimmed.characters.first.toUpperCase()` (extended grapheme clusters) so Telugu consonant + vowel / conjunct sequences (e.g. `దే`) are never sliced mid-code-point. |
| `lib/core/telemetry/error_reporter.dart` | 48–50, 75 | Privacy scrubber replaces Telugu script runs (`RegExp('[\u0C00-\u0C7F]+(?:\\s+[\u0C00-\u0C7F]+)*')`) with `'[text]'` before telemetry leaves the device so borrower/village names never leak in crash reports. |
| `lib/features/auth/presentation/bloc/auth_event.dart` | 21 | Carries `languageCode` on `AuthLoginRequested` purely to forward `'lang'` to `VisitTracker` on `signin_ok`. |

**Intentionally English-only surfaces (no `isTelugu` branch)**

- **Exports (`lib/features/exports/services/ledger_export_service.dart`):** `buildLedgerCsv`, `buildLedgerReportHtml`, `buildPureDartPdfBytes`, and `buildBackupEnvelopeJson` accept no locale parameter. All column headers, KPI labels, section titles (`Weekly Cash Settlement`, `Village Subtotal`, `Totals`), status values (`LedgerCalculator.statusOf` → `'Active'` / `'Paid Off'` / `'Archived'`), and share subjects are English-only. Telugu support here is strictly data-fidelity: UTF-8 BOM (`CsvEscaper.utf8Bom = '\uFEFF'`) for Excel, WebView `Printing.convertHtml` with CSS `font-family: "Noto Sans Telugu", "Inter", system-ui, -apple-system, sans-serif` (native Android HarfBuzz / iOS CoreText shaping), and `pw.ThemeData.withFont(base: interRegular, bold: interBold, fontFallback: [teluguRegular])` in the pure-Dart fallback. The sole localized field in an exported period report is `reportTitle` / `subtitle`, which inherits the period title persisted at close time (§9.5.6).
- **Offline outbox item labels (`ledger_repository.dart` L91, `ledger_cubit.dart` L230–1540):** Human-readable queue labels rendered in `UnsentChangesSheet` (e.g. `'Payment ₹500 (Week 4) for "…"'`, `'Add "…"'`, `'Add village "…"'`, `'Cash settlement for …'`, `'Correction (₹ 500)'`, `'Route order'`) are generated in English when enqueued.
- **Auth repository & edge-function messages (`supabase_auth_repository.dart` L113, L136):** Backend `message`/`error` payloads and fallback failures (`'Invalid email or password.'`, `'Tenant database configuration is missing. Contact your FinRoute administrator.'`) are English-only; only `AuthBloc`'s catch-all connectivity error (§9.5.2) is bilingual.
- **Icon-button tooltips:** `VaultPrivacyToggleButton` (`lib/core/theme/privacy_cubit.dart` L76: `'Show amounts'` / `'Hide amounts'`) and `ThemeModeButton` (`lib/core/widgets/aurora_widgets.dart` L153, L191: `'Switch to light theme'` / `'Switch to dark theme'`) are English-only.

---

### 9.6 Number, date & currency localization

#### 9.6.1 `intl` package configuration & usage surface

- Dependency: `intl: ^0.20.2`. Neither `initializeDateFormatting(...)` nor `Intl.defaultLocale` is called anywhere in `main.dart` or `bootstrap.dart`.
- `AppLocalizations` (`lib/core/l10n/app_localizations.dart` L66) stores `localeName = intl.Intl.canonicalizedLocale(locale.toString())` from `gen-l10n` boilerplate, but **neither `AppLocalizationsEn` nor `AppLocalizationsTe` calls any `intl` API at runtime**.
- Direct `package:intl/intl.dart` usage across the entire app is limited to **three files**:

| File | Line | Formatter | Locale passed | Behavior in Telugu (`te`) mode |
|---|---|---|---|---|
| `lib/core/utils/formatters.dart` | 5–9 | `NumberFormat('#,##,##0', 'en_IN')` and `NumberFormat('#,##,##0.00', 'en_IN')` | `'en_IN'` (hard-coded) | Identical Indian grouping with ASCII digits (`₹ 1,23,456`) |
| `lib/features/history/presentation/screens/change_history_screen.dart` | 27 | `DateFormat('dd MMM yyyy, hh:mm a')` | none (defaults to `en_US`) | English 3-letter month & `AM`/`PM` (e.g. `14 Apr 2026, 09:30 AM`) |
| `lib/features/ledger/presentation/widgets/sync_status_bar.dart` | 199 | `DateFormat('dd MMM, hh:mm a')` | none (defaults to `en_US`) | English 3-letter month & `AM`/`PM` (e.g. `14 Apr, 09:30 AM`) |

#### 9.6.2 Indian currency & numeric formatting

1. **Standard rupee formatting (`CurrencyFormatter` in `lib/core/utils/formatters.dart`):**
   - Uses Indian 2-2-3 lakh/crore grouping (`'#,##,##0'` / `'#,##,##0.00'`, locale `'en_IN'`), prefixed with `'₹ '` (note the single space after `₹`).
   - `formatInr(num)`: rounds to nearest whole rupee (`₹ 12,01,700`, `₹ 0`); negatives place ASCII hyphen-minus before the symbol (`- ₹ 500`). Non-finite (`NaN` / `Infinity`) inputs coerce to `0`.
   - `formatDecimalInr(num)`: 2 decimal places (`₹ 12,600.00`, `- ₹ 500.50`).
   - Paise integer conversions: `rupeesToPaise(num)` = `(rupees * 100).round()`, `paiseToRupees(int)` = `paise / 100.0`, plus `formatPaiseWhole(int)` / `formatPaiseDecimal(int)`.
   - `formatEditable(num, {blankWhenZero = true})`: ungrouped plain ASCII number for `TextField` prefill (`'500'`, `'500.50'`, or `''`/`'0'`).
2. **Compact Indian chart axes (`_formatCompactAxisInr` in `lib/core/widgets/aurora_widgets.dart` L17–32):**
   - Used on collection trend and cash-flow bar charts in both languages (no space after `₹`, English Indian suffixes):
     - `≤ 0` → `₹0`; `< 1,000` → `₹<round>`
     - `≥ 1,000` → `₹<n>k` (1 decimal if `< 10`, else integer)
     - `≥ 1,00,000` (1 lakh) → `₹<n>L` (1 decimal if `< 10`, else integer)
     - `≥ 1,00,00,000` (1 crore) → `₹<n>Cr` (1 decimal if `< 10`, else integer)
3. **Privacy / discreet masking (`AnimatedRupeeText`, `RuledSummaryPanel`):**
   - When `PrivacyCubit` is enabled, masked KPI/vault totals render literally as `'₹ ••,•••'` (preserving the Indian comma cue) in both languages.
4. **Export & UPI amounts:**
   - **CSV (`_csvAmount`):** raw ungrouped JSON/Excel numbers (integer when within `0.001` of whole, else 2-decimal double); `(₹)` sits in the column header so spreadsheet formulas work directly.
   - **PDF (`_pdfInr`):** `CurrencyFormatter.formatDecimalInr` if fractional (`abs > 0.001`), else `CurrencyFormatter.formatInr`.
   - **UPI deep links (`UpiPaymentUri` in `upi_qr_sheet.dart` L48–52):** ungrouped ASCII `am` query param — integer string if whole (`500`), else `toStringAsFixed(2)` (`500.50`).
5. **ASCII Western numerals in Telugu mode:**
   - **All digits stay Western ASCII (`0`–`9`) in Telugu mode**; Telugu script numerals (`౦`–`౯`) are never generated or accepted.
   - Enforced across four layers: (a) `CurrencyFormatter` pins `'en_IN'`; (b) `AppTypography.amount(context)` locks `fontFamily: 'Inter'` with `FontFeature.tabularFigures()`, `letterSpacing: -0.3`, `height: 1.15` regardless of locale so rupee figures and `$pct%` badges align identically in EN and TE; (c) Dart `int.toString()` interpolations emit ASCII digits; (d) `FinRouteAmountField` (`finroute_text_field.dart` L238–254) and inline quick-collect inputs (`quick_collect_tab.dart` L1557) filter keystrokes with `FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))` (or `r'^-?\d*\.?\d{0,2}'` when `allowNegative: true`), and `PhoneFormatter` strips `\D`.

#### 9.6.3 Date & time formatting

| Context | Implementation | Format | Localized in Telugu? |
|---|---|---|---|
| Week columns, loan dates, WhatsApp receipts, period ranges, PDF/CSV generated date | `WeekDateUtils.formatDmy` (`lib/core/utils/week_date_utils.dart`) | `DD/MM/YYYY` (zero-padded ASCII, no `intl`) | No — uniform `DD/MM/YYYY` in both EN & TE |
| Supabase `date` columns & export filenames | `WeekDateUtils.formatIsoDate` | `YYYY-MM-DD` | No (storage/slug format) |
| Flexible input parsing (`parseFlexibleDate`) | Regex + `DateTime.tryParse` | Accepts `DD/MM/YYYY`, `DD-MM-YYYY`, `YYYY-MM-DD`, `YYYY/MM/DD`, ISO-8601; rejects calendar overflow (e.g. `31/02/2026`) | Language-neutral |
| Weekly shift & period boundaries | `recalculateWeeklyDates` (+7d), `addMonthsClamped` (4-month clamp), `nextSundayMidnight` (snooze) | Returns `DD/MM/YYYY` strings / `DateTime` | Language-neutral |
| Period month filter dropdowns | `_formatMonthChip` (`periods_screen.dart` L49–70) | Hard-coded English array `Jan`…`Dec` + year (e.g. `Apr 2026`) | No — English month abbreviations in both EN & TE |
| Audit log & outbox timestamps | `DateFormat('dd MMM yyyy, hh:mm a')` / `DateFormat('dd MMM, hh:mm a')` | e.g. `14 Apr 2026, 09:30 AM` | No — default `en_US` locale |
| Calendar picker dialogs (`showDatePicker`, 4 call sites) | `customer_form_sheets.dart` L136 & L424; `route_management_sheets.dart` L278 & L380 | Inherits `MaterialApp.locale` via `GlobalMaterialLocalizations.delegate` | **Yes** — month/weekday headers & OK/Cancel render in Telugu; picked value stored as `DD/MM/YYYY` |
| Collection day setting | `_dayLabel` (`route_management_sheets.dart`) | Stored in DB as English (`'Weekly'`, `'Sunday'`…`'Saturday'`, `'Daily'`) | **Yes** — mapped to Telugu weekday labels on display (§9.5.3) |

#### 9.6.4 ARB placeholders & pluralization

- **No ICU `plural` or `select` syntax** exists in `app_en.arb` or `app_te.arb`, and **no placeholder specifies `format` or `optionalParameters`** — all 22 parameterised keys declare only `"type": "int"` or `"type": "String"`.
- **English plural handling:** uses invariant parenthetical forms (`{count} change(s)`, `{days} day(s)`) in both ARB (`syncWaiting`, `syncFailed`, `syncAuthBlocked`, `planExpiringBanner`, `signOutUnsentMessage`) and inline strings (`ledger_cubit.dart`, `close_period_screen.dart`, `sync_status_bar.dart`, `unpaid_reminder_queue_sheet.dart`), or fixed plural nouns (`{weekCount} weeks`, `+ {count} more customers`).
- **Telugu plural handling:** uses direct plural phrasing (`{count} మార్పులు`, `{days} రోజులలో`, `{weekCount} వారాలు`, `మరో {count} మంది`, `$_sentCount WhatsApp రిమైండర్లు`) with no singular branch.
- **Pre-formatted string placeholders:** every money (`{amount}`, `{balance}`) and date (`{date}`, `{startDate}`) placeholder is typed `String` and formatted by `CurrencyFormatter` / `WeekDateUtils` before calling `context.l10n.<key>(...)`, keeping currency and date formatting decoupled from `gen-l10n`.

---

### 9.7 Web-to-mobile translation parity (`docs/flutter-handoff/reference/translations.js`)

`docs/flutter-handoff/reference/translations.js` (391 lines) is the FinRoute web app's i18n dictionary: **123 keys** mirrored identically across `en` and `te` in **14 nested namespaces**, paired with `STORAGE_KEY = 'finroute_preferred_language'` (preserved verbatim in Flutter's `AppPreferences`), `AVAILABLE_LANGUAGES` (with `🇬🇧`/`🇮🇳` flags — dropped on mobile in favor of `EN`/`తె` pills), and a dot-path `t(path, lang, params)` lookup with EN → key-path fallback (replaced in Flutter by compile-time `AppLocalizations` + inline `isTelugu` ternaries).

#### 9.7.1 Namespace-by-namespace parity (`translations.js` vs Flutter)

| Web namespace (keys) | Ported to Flutter ARB | Ported inline / altered | Intentionally omitted (web-only / superseded) |
|---|---|---|---|
| `app` (3) | `appTitle` (EN `FinRoute` → `FinRoute Collect`, TE `ఫిన్‌రూట్` → `ఫిన్‌రూట్ కలెక్ట్`), `appTagline` † | — | `collector` (`finroute-collector` — superseded by `appSubtitle`) |
| `nav` (6) | `navTracker` †, `navArchive`, `navSettings` †, `navLogout` (`Logout` → `Sign out`) | — | `superAdmin`, `tenant` (Super Admin portal stays web-only; mobile added `navCollect`, `navLedger`, `navCash`, `navMore`) |
| `kpis` (11) | 7 keys (`kpiOriginalCapital`, `kpiTotalPayable`, `kpiTotalCollections`, `kpiBalanceDue`, `kpiNetCash`, `kpiActiveLoans`, `kpiPaidOffLoans` †) | Recovery rate shown as `$pct%` + inline `'Portfolio recovery'` / `'రికవరీ పురోగతి'` | `totalDisbursed` (duplicate of payable), `totalOutstanding` (duplicate of `balanceDue`), `weeklyTarget`, `collectionRate` |
| `toolbar` (6) | All 6 (`toolbarSearchPlaceholder` … `toolbarAllVillages`; `toolbarFilterVillage` †) | — | None (mobile added `toolbarFullTable` †, `toolbarQuickCollect` †) |
| `actions` (17) | 15 keys (`actionAddCustomer` … `actionConfirm`; `addVillage` shortened from `"Add Village Row"` → `"Add village"`, `syncNow` from `"Sync to Cloud"` → `"Sync now"`) | WhatsApp actions split across `actionWhatsApp`, `actionSendReceipt`, and inline borrower/route-summary labels | `shareWhatsApp` (replaced by specific WhatsApp actions), `downloadReceipt` (mobile sends WhatsApp text receipts instead of file downloads) |
| `table` (19) | 10 keys (`tableCustomerId`, `tableCustomerName`, `tableMobileNumber`, `tableVillageName`, `tableGivenDate`, `tableTotalPaid`, `tableRemainingDue`, `tableWeek` †, `tableTotals`, `tableNoCustomersFound`) | `status`, `actions`, `weeks`, and input hints (`enterVillageName`, `enterCustomerName`, `enterPhone`) rewritten inline in ledger/customer sheets | `row` (`#` literal), `disbursed` (`Given Amount` replaced by `Total payable`), `villageTotal` (English-only in CSV/HTML exports) |
| `status` (5) | 4 keys (`statusActive`, `statusPaidOff`, `statusArchived`, `statusPending`) | — | `overdue` (`Overdue` / `బకాయి పడింది` — not a computed status in `LedgerCalculator.statusOf`; mobile added `statusDeleted`) |
| `modals` (8) | None as `modal*` keys (reuses `actionAddCustomer`, `tableVillageName`, `tableGivenDate`, `archivePayable`) | Edit/delete sheet titles, delete warning (expanded into reason-required archive flow), amount label rewritten inline in `customer_form_sheets.dart` | `importTitle` (`Import Data from Google Sheets` — Google Sheets importer is web-only) |
| `whatsapp` (3) | All 3 (`whatsappPaymentReminder`, `whatsappPaymentReceipt`, `whatsappLeadInquiry`) | **Currency prefix change:** web template embeds `₹{amount}` / `₹{balance}`; Flutter omits `₹` because callers pass `CurrencyFormatter.formatInr(...)` (avoids double `₹₹`) | None (see EN/TE drift note below for `whatsappLeadInquiry`) |
| `messages` (9) | 1 key (`networkOffline` → `errorOffline` †) | 7 keys (`savedOffline`, `syncSuccess`, `syncFailed`, `syncing`, `customerAdded`, `customerDeleted`, `networkOnline`) replaced by `sync*` ARB keys + richer `LedgerCubit._tr` toasts | `invalidPhone` (phone field is optional on mobile; 10-digit check only gates WhatsApp actions via `PhoneFormatter.hasWhatsAppPhone`) |
| `sync` (8) | All 8 (`syncAuthBlocked`, `syncFailed`, `syncSaving`, `syncWaiting`, `syncNextTry`, `syncTryNow`, `syncHide` †, `syncDetails`) | `syncSaving` shortened (`Saving {count}…` / `{count} సేవ్ అవుతున్నాయి…`) | None (mobile added `syncAllSaved`, `syncWaitingShort`, `syncLocalDataNotice` †) |
| `archiveView` (8) | All 8 (`archiveEmptyTitle` … `archiveReasonNotes` + `actionRestore`; `archiveDateArchived` †) | — | None (mobile added search, filter chips & weekly-payments snapshot) |
| `historyView` (6) | 5 keys (`historyTitle`, `historySubtitle`, `historySearchPlaceholder`, `historyNoMatch`, `historyEmpty`) | — | `loading` (`Loading history…` — mobile shows a progress indicator without loading copy; mobile added 4 action/author keys) |
| `periodsView` (14) | All 14 (`periodsTitle` … `periodsDataFile`; `periodsPrevious` †) | TE `periodsTitle` cleaned from `'కాలాలు (Periods)'` → `'కాలాలు'` | None (mobile added 3 period-completion reminder keys) |

*(† = present in Flutter ARB but currently unreferenced in `lib/`, see §9.4.22.)*

#### 9.7.2 Sibling web reference files & mobile-only additions

- **`docs/flutter-handoff/reference/landingContent.js` (328 lines, `LANDING_TEXT.en/te`):** Web marketing landing page copy (nav links, hero showcase, 4-pillar feature grid, data-retention/privacy table, cookie-free analytics disclosure, 4-step "How it works", 7 FAQs, footer/copyright) was **intentionally omitted** on mobile (Decision D6: compact onboarding). Only the hero value proposition, CTA labels, and WhatsApp lead form (`contact.*`, including the 4 customer-count tiers and `+91 89783 88567`) were condensed into `welcome*` ARB keys, `welcome_screen.dart`, and `whatsapp_inquiry_sheet.dart`.
- **`docs/flutter-handoff/reference/tourSteps.js` (551 lines, 8 chapters / 57 `data-tour` steps):** Rewritten into mobile-native `lib/features/tour/domain/tour_data.dart` (**8 chapters / 19 look-only steps**) replacing desktop DOM spotlight targets and keyboard-arrow hints with mobile tab hints (`tabHintEn`/`tabHintTe`).
- **Mobile-only localization additions (absent from `translations.js`):** 106 mobile-only ARB keys (193 total − 87 ported from `translations.js`) covering `welcome*` (9), `login*` + password visibility (13), `quickCollect*` (8), `cash*` (10), `closePeriod*` (3), `correction*` (13), `plan*` / `lender*` (7), `signOut*` (2), `errorGeneric` / `debugWidgetGallery` (2), and 39 additions across existing prefixes (`appSubtitle`/`language*` 3, `nav*` 4, `kpi*` 2, `toolbar*` 2, `action*` 13, `statusDeleted` 1, `sync*` 3, `archive*` 4, `history*` 4, `periods*` 3) — plus all mobile-native inline copy (App Lock biometric gate, UPI QR collection, Unpaid Reminder Queue, WhatsApp route summary formatter, theme/glass/privacy toggles, and Change Password sheet).

#### 9.7.3 Known localization gaps & drift

1. **EN/TE drift in `whatsappLeadInquiry`:** `app_en.arb` updated the lead text to match `landingContent.js` (`"Hello! I am interested in FinRoute Collect for our collection routes."`), whereas `app_te.arb` kept the older `translations.js` wording referencing `"FinRoute కలెక్టర్ మైక్రోఫైనాన్స్ యాప్"` instead of `landingContent.js`'s `"FinRoute Collect"` phrasing.
2. **ARB vs inline duplication:** 24 ARB keys (§9.4.22) are unused in code while screens render slightly reworded inline equivalents (e.g. `welcomePoint*` vs inline points in `welcome_screen.dart`; `periodsPrevious` vs inline `Periods (${periods.length})`; `toolbarFullTable` vs inline `'Full table'`).
3. **English-only pockets in Telugu mode:** `DateFormat` timestamps in Change History and Sync Queue (`dd MMM`), period month-filter chips (`Jan`–`Dec`), outbox queue labels inside `UnsentChangesSheet`, CSV/PDF export headers & `LedgerCalculator.statusOf` status strings, `VaultPrivacyToggleButton` / `ThemeModeButton` tooltips, and auth repository error strings.
4. **Static snapshot strings:** Cubit toasts (`LedgerCubit`), revocation notices (`SessionMonitorCubit`), already-loaded `ChangeLogItem` rows (until refreshed), persisted period titles (`PeriodCloseService`), and delete quick-reasons saved to `loan_archive.reason` keep the language active when they were created rather than re-translating dynamically on locale switch.

---

## 10. Rebuild Blueprint & Known Implementation Caveats

This section gives a greenfield step-by-step build sequence to recreate **FinRoute Collect** (`com.finroute.collect`) from scratch using Sections 1–9, followed by a consolidated list of deliberate code quirks and known platform gaps observed in the current repository.

### 10.1 Greenfield Recreation Sequence

Follow this dependency-ordered sequence so every layer compiles and passes tests as you build it:

1. **Scaffold project & toolchain (§1.1–1.3, §1.10)**
   - Create Flutter mobile project (`com.finroute.collect`, Dart package `finroute_collect`, Android `minSdk 24`, iOS only; remove desktop/web directories).
   - Add exact dependencies and `very_good_analysis` dev dependency in `pubspec.yaml`; copy `analysis_options.yaml` and `l10n.yaml`.
   - Place brand images (`assets/finroute_logo.png`, `assets/finroute_emblem.png`) and bundled font families (`Inter` weights 400–700, `NotoSansTelugu` weights 400–700) in `assets/`.
   - Configure Android (`MainActivity : FlutterFragmentActivity`, `allowBackup="false"`, `fullBackupContent="false"`, `<queries>` for `tel`/`https`/`whatsapp`, light/dark/v31 launch themes, adaptive icon, optional `key.properties` + `proguard-rules.pro`) and iOS (`Info.plist`, `AppDelegate.swift`, `SceneDelegate.swift`, `LSApplicationQueriesSchemes`, and add `NSFaceIDUsageDescription` if targeting Face ID on App Store).
   - Create `.env.example` (and git-ignored `.env`) with `MASTER_SUPABASE_URL` and `MASTER_SUPABASE_ANON_KEY`.

2. **Localization & typography foundation (§2.4, §9)**
   - Author `lib/core/l10n/app_en.arb` and `lib/core/l10n/app_te.arb` (all 193 keys from §9.4), plus `l10n_extensions.dart` and `LocaleCubit`.
   - Run `flutter gen-l10n` to generate `app_localizations*.dart`.
   - Implement `CurrencyFormatter`, `PhoneFormatter` (§7.10), `WeekDateUtils` (§6.7), `CsvEscaper` (§8.6), `PasswordValidator` (§5.5), and `RouteSummaryFormatter` (§6.7).

3. **Design system & theme axes (§2)**
   - Implement `app_colors.dart` (`AppColors` static tokens + `FinRoutePalette` `ThemeExtension` across all 4 `(Brightness × FinRouteUiStyle)` palettes: Normal Light, Normal Dark, Glass Light, Glass Dark), `app_spacing.dart`, `app_radii.dart`, `app_typography.dart`, `app_theme.dart`, `theme_cubit.dart`, `privacy_cubit.dart`, and `finroute_motion.dart`.
   - Remember the Impeller performance rule (§2.9): **zero** `BackdropFilter` layers in Normal mode; keep `BackdropFilter` strictly gated inside `FinRouteUiStyle.glass` on the persistent dock, frosted surfaces, sheets, and pickers.

4. **Shared UI component library (§3)**
   - Build `lib/core/widgets/`: `finroute_glass.dart`, `finroute_surface_kit.dart`, `finroute_button.dart`, `finroute_card.dart`, `finroute_checkbox.dart`, `finroute_text_field.dart`, `finroute_picker.dart`, `finroute_logo.dart`, `language_toggle.dart`, `status_pill.dart`, `ruled_summary_panel.dart`, `aurora_widgets.dart` (dock, vault hero card, `CashFlowOverviewChart`), `app_bottom_sheet.dart`, `app_confirm_dialog.dart`, `app_state_views.dart`, `widget_gallery_screen.dart`, and barrel `widgets.dart`.

5. **Core infrastructure, storage & networking (§1.8–1.9, §4.1–4.4)**
   - Implement `AppEnv`, `AppFailure`/`FailureMapper`, `AppPreferences` (11 keys), `SecureStorageService` (3 keys), `DeviceInfoService`, `ReachabilityService`, `ErrorReporter` (with all 6 PII-scrubbing regexes), `VisitTracker`, `MasterSupabaseService`, and `TenantSupabaseManager`.
   - Implement `AppLockCubit` and `AppLockGate` (`local_auth` with 5 s background grace and anti-lockout auto-disable).

6. **Local Drift database & domain engine (§4.5–4.7)**
   - Define all 10 Drift tables in `app_database.dart` (`finroute_collect_v1`, schema v1), run `dart run build_runner build --delete-conflicting-outputs` to generate `app_database.g.dart`, and implement `LedgerLocalDao` (atomic snapshot replacement, payment upsert + coalesced outbox enqueue, outbox lifecycle queries).
   - Implement immutable domain entities in `ledger_models.dart` and pure business math in `LedgerCalculator` (customer totals, prior-cycle tracking, village sections/subtotals, rolling weekly cash carry-forward, 4-month period readiness & reports).

7. **Remote datasource, outbox sync & repository (§4.8–4.11)**
   - Implement `TenantLedgerRemoteDataSource` (9 parallel reads, pre-006 schema tolerance), `OutboxModels`, `OutboxExecutors` (all 15 action types + RPCs `finroute_renew_customer`, `finroute_set_row_order`, `finroute_close_period` with legacy fallbacks), `OutboxSyncEngine` (FIFO drain, coalescing, 500 ms debounce, `[5s, 15s, 60s, 120s]` backoff, error classification), `SyncCubit`, and `LedgerRepository`.
   - Implement `ChangeLogService`, `PeriodCloseService`, and `LedgerExportService` (HTML-to-PDF via `Printing.convertHtml` + pure-Dart fallback, UTF-8 BOM CSV with formula neutralization, 12-table paginated JSON backup).

8. **Auth, session monitor, onboarding & routing (§1.6–1.7, §5)**
   - Implement `OperatorSession`, `AuthRepository`, `SupabaseAuthRepository`, `AuthBloc`, `SessionMonitorCubit` (60 s heartbeat + 30 s expiry check + offline grace), `LaunchScreen` (+ `FinRouteSplashOverlay`), `WelcomeScreen` + `WhatsAppInquirySheet`, `LoginScreen`, `ChangePasswordSheet`, `GuidedTourCatalog` (8 chapters) + `GuidedTourSheet`.
   - Wire `injection.dart` (`get_it`), `app_router.dart` (`go_router` + `_GoRouterRefreshStream` redirects), `bootstrap.dart`, `app.dart`, and `main.dart`.

9. **Core ledger, customer, cash & audit features (§6–8)**
   - Implement `LedgerCubit`/`LedgerState`, `LedgerShellScreen` (3-tab dock, More/Settings drawers, theme/language/privacy/lock/export controls), `SyncStatusBar`, `QuickCollectTab`, `UnpaidReminderQueueSheet`, `RouteManagementSheets` (6 sheets).
   - Implement `LedgerDirectoryTab` (KPI `RuledSummaryPanel`, collapsible Village Cards, 2D sticky-header `_FullMatrixGrid` via `two_dimensional_scrollables`, reorder mode, batch selection), `CustomerFormSheets`, `CustomerQuickSheet`, `UpiQrSheet`, `BorrowerActions`, and `WeeklyCashTab` (Weekly reconciliation + Cash book + `CashFlowOverviewChart`).
   - Implement `PeriodsScreen`, `ClosePeriodScreen`, `ArchiveScreen`, and `ChangeHistoryScreen`.

10. **Testing & verification (§1.11)**
    - Build `TestAppHarness` using `NativeDatabase.memory()` and fake repositories/services.
    - Verify with:
      ```powershell
      flutter gen-l10n
      dart format --output=none --set-exit-if-changed lib test integration_test
      flutter analyze
      flutter test
      ```

---

### 10.2 Consolidated Known Implementation Caveats & Platform Gaps

These behaviors were verified directly in the current codebase; preserve intentional UX details or resolve known gaps deliberately when recreating the app:

| Area | Verified Behavior / Gap in Current Codebase | Reference |
|---|---|---|
| **Read reactivity** | Despite `docs/ARCHITECTURE.md` mentioning Drift streams, `LedgerLocalDao` and `LedgerRepository` expose **no `.watch()` queries**. Reactivity comes from `LedgerCubit` optimistic emits plus `OutboxSyncEngine.stream` → `SyncCubit`. | §1.5.4, §4.9 |
| **Live pull vs backup pagination** | `TenantLedgerRemoteDataSource.fetchFullLedger()` runs 9 unpaginated parallel `.select()` queries (25 s timeout, bounded by PostgREST `db-max-rows`). The 1,000-row pagination loop lives only in `LedgerExportService.exportAndShareFullBackup()` across 12 tables. | §4.8, §8.6 |
| **Outbox error classification** | `OutboxSyncEngine.classifyError` classifies JWT expiry (`PGRST301`/`PGRST303`/401) as `retry` (transient backoff) rather than `authBlocked`; only RLS `42501`/`permission denied` sets `authBlocked = true`. | §4.10 |
| **Unused DNS probe** | `ReachabilityService.isReachable()` (4 s DNS lookup) is implemented and registered in DI, but `OutboxSyncEngine` only checks `hasActiveInterface()` (`connectivity_plus`). | §1.9.4, §4.10 |
| **Period close atomicity** | `PeriodCloseService.closePeriod()` does not map custom PostgreSQL error codes from `finroute_close_period`, nor does it delete already-uploaded objects from `period-reports` on mid-flight failure (timestamped folder names prevent retry collisions). | §4.11, §8.3 |
| **Device-local UPI ID** | The operator's UPI VPA (`finroute_upi_id_<email>`) is stored solely in `AppPreferences` on-device and is **not** synced to Supabase `tenant_settings` (`LenderProfile`). | §6.6, §7.8 |
| **Weekly Cash tab nuances** | Closed-period weeks are filtered out via `openWeeks`/`openReconciliation` rather than rendered read-only inline; the tab's Cash book sub-view has no year filter (all-time year-filtered Cash book lives in `PeriodsScreen`) and does not mask amounts under Privacy Mode. | §7.11 |
| **Glass UI radius & color details** | `FinRouteGlassSurface` coerces default `AppRadii.card` (`18`) to `24`; `FinRouteButton` primary in glass mode uses outer radius `16` with inner `FilledButton` shape `12`; danger buttons always use `#E11D48` even in dark themes where `palette.danger` is `#FB7185`. | §3.15 |
| **Telemetry wiring** | `configureDependencies()` does not pass `currentEmailProvider` to `ErrorReporter` (so `email` payload is always `null` and all emails in stack/messages are scrubbed); `DeviceInfoService.appVersion` is cached but `ErrorReporter` reports `AppEnv.appBuild`. | §1.9.4 |
| **Localization pockets** | 24 ARB keys are currently unused while equivalent strings live inline (`isTelugu ? ... : ...`); `DateFormat` in history/sync bars, period month filter chips (`Jan`–`Dec`), outbox queue labels, CSV/PDF export headers, and privacy/theme tooltips remain English-only; Cubit toast strings and persisted period titles do not re-translate when switching languages live. | §9.5.8, §9.6–9.7 |
| **iOS readiness gaps** | `ios/Runner/Info.plist` lacks `NSFaceIDUsageDescription` (required by `local_auth` / App Store for Face ID) and `upi` in `LSApplicationQueriesSchemes`; SQLite file iCloud backup exclusion is not yet implemented in `AppDelegate.swift` or `app_database.dart` (though Keychain secrets are excluded via `first_unlock_this_device`); iOS `LaunchImage` assets are still template placeholders and `DEVELOPMENT_TEAM` is unset. | §1.10 |
| **Server-side SQL outside repo** | The SQL bodies of Master Edge Functions (`tenant-login`, `tenant-session`, `report-error`, `track`), legacy `verify_tenant_login`, and Tenant RPCs (`finroute_renew_customer`, `finroute_set_row_order`, `finroute_close_period`) live in the Supabase backend repository; only their exact client contracts, payloads, and fallbacks are captured here. | §4.2, §4.8, §4.11 |
