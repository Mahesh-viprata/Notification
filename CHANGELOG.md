# Changelog

All notable changes to **FinRoute Collect** (`com.finroute.collect`) are documented in this file.
Versioning follows [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH+BUILD_NUMBER`).

---

## [1.0.1+2] — 2026-12-15

### Added
- **Continuous Village Bill Receipt Roll UI** (`lib/core/widgets/finroute_receipt_roll.dart`):
  - Seamless village receipt rolls across **Collect** and **Ledger → Cards** with true transparent carved semicircular punch-out notches (`FinRouteReceiptPerforation`) and refined serrated bottom tear edges (`FinRouteReceiptSerratedEdge`) at locked 60fps on Impeller Vulkan.
  - **Auto-compacting Paid Receipt Stubs (`~66dp`):** Collected borrowers fold cleanly into emerald receipt stamps (`₹ 1,250 ✎`), fitting **5–8 borrowers on one screen** with 1-tap inline editing, auto-selected amount replacement, and unsaved-edit rollback on blur.
  - Compact Unpaid Entry Stubs (`~108dp`) with left-aligned `₹` payment input, Sapphire focus framing, and smart `Save & next` focus handoff that skips already-paid stubs.
- **Floating Back-to-Top (`↑`) Orb** (`FinRouteScrollToTopButton`):
  - 4-theme adaptive orb floating above `FloatingGlassDock` after scrolling past `260px` on **Collect**, **Ledger**, **Cash**, and **More**; hides automatically at top, while the soft keyboard is open, or on Ledger's 2D Full Table (`LedgerViewMode.matrix`).
- **Apple iOS 26 Liquid Glass Theme Axis** (`Normal Light`, `Normal Dark`, `Liquid Glass Light`, `Liquid Glass Dark`) with GPU-cached titanium ribbon backdrop (`Picture.toImageSync`) and 60fps Impeller guardrails.
- **Security & Field Productivity Suite:**
  - Optional **Biometric / PIN App Lock** (`AppLockCubit`, `AppLockGate`, `FlutterFragmentActivity`, `USE_BIOMETRIC`, iOS `NSFaceIDUsageDescription`).
  - **Vault Privacy Mode** (`PrivacyCubit`, tap-to-mask `₹ ••,•••`).
  - **Live Amount-Locked UPI QR Sheet** (`UpiQrSheet`), **Unpaid WhatsApp Reminder Queue** (`UnpaidReminderQueueSheet`), and 1-tap end-of-day **Route Summary Share**.
  - **Android Release Hardening:** R8/ProGuard keep rules (`android/app/proguard-rules.pro`), adaptive launcher icons (`mipmap-anydpi-v26`), Android 12+ dark obsidian splash handoff, and `android/key.properties.example`.
- **Release Engineering & Store Kits:**
  - Full rebuild-grade overview (`docs/PROJECT_OVERVIEW.md`), end-to-end deployment runbook (`docs/DEPLOYMENT_GUIDE.md`), automated release gate script (`scripts/verify_release.ps1`), and Google Play Store graphic kits (**Option A** & **Option B**).

### Fixed
- **Android 16 Light-Mode Status Bar:** Added `AnnotatedRegion<SystemUiOverlayStyle>` on `WelcomeScreen` and `LoginScreen` so system status bar icons stay dark on light surfaces.
- **Compact Telugu Header Overflow:** Upgraded `_CollapsibleVillageHeader` to an overflow-proof 2-line receipt header verified at `360×820` in both English and తెలుగు.
- **Hero Whole-Rupee Formatting:** Whole-rupee weekly collections display cleanly (`₹ 22,250`), showing decimals only when paise are non-zero.
- **iOS Store Compliance:** Added `NSFaceIDUsageDescription` and `upi` URL query scheme to `ios/Runner/Info.plist`.
- **Docs Hygiene:** Removed legacy live account references from `docs/INTEGRATION_STATUS.md` and ignored `.trail/cache/` in `.gitignore`.

### Play Store "What's New" Copy (`<= 500` chars)
- **English (`en-IN` / `en-US`):**
  > Faster Sunday collections with our new Perforated Bill Receipt Roll view — see 5+ borrowers at a glance, auto-compact paid receipts with 1-tap edit, and jump back to the top with a single tap. Also adds Biometric App Lock, Privacy Mode (₹ ••,•••), live UPI QR codes, WhatsApp reminder queues, and Liquid Glass themes.
- **Telugu (`te-IN`):**
  > కొత్త బిల్ రసీదు రోల్ డిజైన్‌తో ఆదివారం వసూళ్లు మరింత వేగంగా — ఒక్క స్క్రీన్‌లో 5+ ఖాతాలు చూడండి, చెల్లించిన రసీదులను 1 ట్యాప్‌తో సవరించండి, ఒక్క ట్యాప్‌తో పైకి వెళ్ళండి. బయోమెట్రిక్ లాక్, ప్రైవసీ మోడ్, లైవ్ UPI QR & లిక్విడ్ గ్లాస్ థీమ్స్ జోడించబడ్డాయి.

---

## [1.0.0+1] — 2026-12-12

### Added
- Initial offline-first bilingual (**English & తెలుగు**) Flutter mobile application (`com.finroute.collect`).
- 4-tab navigation shell (`Collect`, `Ledger`, `Cash`, `More`) backed by Drift SQLite local mirror (`AppDatabase`, 10 tables) and FIFO coalescing `OutboxSyncEngine`.
- Two-tier Supabase authentication (`tenant-login`), 60-second single-device heartbeat (`SessionMonitorCubit`), and forced/voluntary password change flows.
- Full 14-column sticky 2D Ledger Matrix (`Full table`), Weekly Cash Settlement with carry-forward reconciliation & Cash Book, Loan Archive, 4-Month Period Close with SHA-256 verification, Change History (300 rows), bilingual Telugu-safe A4 Landscape PDF / UTF-8 BOM CSV / 12-table JSON backup exports, and 8-chapter interactive Guide.
