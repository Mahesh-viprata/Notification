# FinRoute Collect — Production Deployment & Release Runbook

This runbook is the single source of truth for building, signing, verifying, releasing, monitoring, and rolling back **FinRoute Collect** (`com.finroute.collect`).

---

## 1. Release Lifecycle Flow

```mermaid
flowchart LR
    A["1. Code Freeze\n(version_X.Y.Z)"] --> B["2. Version Bump\npubspec.yaml + CHANGELOG.md"]
    B --> C["3. Automated Quality Gate\ndart run tool/verify_release.dart"]
    C --> D["4. Signed Release Build\nAAB (Play) / IPA (iOS)"]
    D --> E["5. Hardware Smoke Test\nReal Android / iOS Device"]
    E --> F["6. Internal Testing Track\nSandbox Operator Verification"]
    F --> G["7. Staged Production Rollout\n10% -> 25% -> 50% -> 100%"]
    G --> H["8. Post-Deploy Monitoring\nPlay Vitals + report-error"]
```

---

## 2. Release Metadata & Environment Prerequisites

| Setting | Production Value | Location |
| :--- | :--- | :--- |
| **App Name** | `FinRoute Collect` | `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` |
| **Application / Bundle ID** | `com.finroute.collect` | `android/app/build.gradle.kts`, Xcode project |
| **Current Version** | `1.0.1+2` | `pubspec.yaml` (`versionName=1.0.1`, `versionCode=2`) |
| **Android SDK Floor** | `minSdk >= 24` (Android 7.0+) | `android/app/build.gradle.kts` |
| **R8 / ProGuard** | `isMinifyEnabled = true`, `isShrinkResources = true` | `android/app/proguard-rules.pro` |
| **OS Cloud Backup** | Disabled (`allowBackup="false"`, Android 12+ `data_extraction_rules.xml`) | `android/app/src/main/AndroidManifest.xml` |
| **Release Network Policy** | HTTPS-only (`usesCleartextTraffic="false"`) | `android/app/src/release/AndroidManifest.xml` |
| **CI Pipeline** | Format + Analyze + Hygiene + Tests on push/PR | `.github/workflows/ci.yml` |
| **Backend Env File** | `.env` *(git-ignored)* | Template in `.env.example` |

### Required `.env` Keys (Build-Time Only)
Copy `.env.example` to `.env` in the repository root before building:

```env
MASTER_SUPABASE_URL=https://YOUR_MASTER_PROJECT.supabase.co
MASTER_SUPABASE_ANON_KEY=sb_publishable_YOUR_KEY
APP_ENV=production
APP_BUILD=1.0.1
```

> **Security Rule:** Never place Supabase `service_role` keys, database passwords, or operator login credentials inside `.env` or any tracked file. `.env`, `android/key.properties`, `*.jks`, and `*.keystore` are enforced in `.gitignore`.

---

## 3. Android Release Keystore Setup (One-Time)

Google Play requires every upload to be signed with a persistent upload keystore (and recommends enrolling in **Google Play App Signing**).

1. **Generate the upload keystore once** (store an encrypted backup in a password manager / secure vault — if lost, Google Play requires a key reset request):
   ```powershell
   keytool -genkey -v `
     -keystore android/app/upload-keystore.jks `
     -storetype JKS `
     -keyalg RSA `
     -keysize 2048 `
     -validity 10000 `
     -alias upload
   ```
2. **Create `android/key.properties`** from `android/key.properties.example`:
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=app/upload-keystore.jks
   ```
3. **Verify git ignores both files** before running any `git add`:
   ```powershell
   git status --ignored -s android/
   ```
   > When `android/key.properties` is absent, `android/app/build.gradle.kts` intentionally falls back to debug signing so local & CI verification builds still run. **Never upload a debug-signed AAB to Google Play Console** — `dart run tool/verify_release.dart --build-aab --require-release-signing` enforces this check automatically.

---

## 4. Automated Pre-Release Quality Gate & Build Commands

### One-Command Cross-Platform Release Gate (Windows, macOS, Linux & CI)

```bash
# 1. Full quality gate only (version sync, compliance files, secret hygiene, format, analyze, 103 tests)
dart run tool/verify_release.dart

# 2. Full quality gate + Signed & Obfuscated Play Store AAB + Universal APK + SHA-256 checksums
dart run tool/verify_release.dart --build-aab --build-apk --require-release-signing

# 3. Shareable per-ABI APKs (~25 MB for arm64-v8a phones) for direct QA distribution
dart run tool/verify_release.dart --build-apk --split-per-abi
```

> A PowerShell equivalent (`scripts/verify_release.ps1`) is also included for Windows environments with script execution enabled; `dart run tool/verify_release.dart` is preferred because it works out of the box on default Windows machines and CI runners.

### Equivalent Manual Commands

```powershell
# Regenerate EN/TE localizations if ARB files changed
flutter gen-l10n

# Strict formatting, static analysis, and full automated test suite
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test

# Production Play Store App Bundle (AAB) with Dart symbol obfuscation
flutter build appbundle --release `
  --dart-define-from-file=.env `
  --obfuscate `
  --split-debug-info=build/symbols/v1.0.1

# Production Universal APK (sideload / QA install)
flutter build apk --release --dart-define-from-file=.env

# Smaller per-ABI APKs (arm64-v8a ~25 MB, ideal for WhatsApp QA sharing)
flutter build apk --release --split-per-abi --dart-define-from-file=.env
```

> **Important:** Archive `build/symbols/v1.0.1/` per release (and upload native/mapping files `build/app/outputs/mapping/release/mapping.txt` to Google Play Console → *App bundle explorer → Downloads*) so crash stack traces de-obfuscate cleanly.

---

## 5. Pre-Publish Real-Device Smoke Test Checklist

Install the exact release artifact onto a physical Android device (`adb install -r build/app/outputs/flutter-apk/app-release.apk`) and verify using a **dedicated sandbox operator account** (never write-test against a live lender account):

- [ ] **Cold Launch & Auth:** Obsidian medallion splash hands off smoothly; Welcome & Login status bar icons are legible in Light & Dark modes; sign in succeeds and restores session after force-close.
- [ ] **Collect Tab (Bill Receipt Roll):**
  - [ ] Perforated seams (`◐ - - - - - ◑`) and serrated bottom tear edges render cleanly in Normal Light, Normal Dark, Liquid Glass Light, and Liquid Glass Dark.
  - [ ] Enter payment on unpaid stub → tap `Save & next` → updates hero total immediately, collapses into compact emerald Paid Receipt Stub, skips paid rows, and focuses next unpaid stub.
  - [ ] Tap Paid Receipt `₹ ... ✎` pill → edit & save updates cleanly; abandon edit without saving restores original amount.
  - [ ] Scroll far down → floating **`↑` Back to top** orb appears above dock → tap returns smoothly to top and hides orb.
- [ ] **Offline Outbox & Sync:** Turn on Airplane Mode → record 2 payments → verify `Waiting (2)` pill → disable Airplane Mode → confirm FIFO flush empties outbox and returns to `Saved`.
- [ ] **Ledger, Cash, Exports & Security:**
  - [ ] Ledger Cards Receipt Roll & 2D Sticky `Full table` (verify `↑` orb hides on Full table).
  - [ ] Cash settlement & Cash Book carry-forward tally.
  - [ ] Telugu PDF preview/share, UTF-8 BOM CSV share, and Live UPI QR dialog.
  - [ ] Language toggle (`EN ⇄ తెలుగు`), Privacy Mode (`₹ ••,•••`), and Biometric App Lock toggle.
- [ ] **Logcat Clean:** `adb logcat -d -s flutter:V AndroidRuntime:E` shows zero uncaught exceptions.

---

## 6. Google Play Console Submission Flow

1. **Choose Store Graphic Kit** (both verified at exact Play Console pixel/format/size specs):
   - **Option A — Classic Light Panoramic + 3D Characters:** `store_assets/play_store/` (preview: `store_assets/carousel_preview.png`)
   - **Option B — 2026 Radiant Prism Liquid-Glass:** `store_assets/play_store_alt/` (preview: `store_assets/carousel_preview_alt.png`)
2. **Main Store Listing Copy:** Copy exact EN (`en-IN`/`en-US`) & Telugu (`te-IN`) App Name, Short Description (`<= 80` chars), Full Description, and `v1.0.1` "What's New" notes from `store_assets/play_store/PLAY_STORE_LISTING.md` and `CHANGELOG.md`.
3. **App Content Declarations (Play Console → Policy → App content):**
   - **Privacy Policy & Account Deletion URLs:** Publish `docs/PRIVACY_POLICY.md` → `https://fin-route.site/privacy` and `docs/ACCOUNT_DELETION.md` → `https://fin-route.site/account-deletion`, and link both in Play Console.
   - **App Access:** Provide a dedicated **sandbox/demo operator email & password** for Google Play reviewers (never a live customer account).
   - **Ads:** Select *"No, my app does not contain ads"*.
   - **Data Safety:**
     - Collected: Operator email (App functionality / Account management), operator-entered business ledger data, PII-scrubbed crash diagnostics.
     - Security: Encrypted in transit (TLS/HTTPS), Android cloud backup disabled, single-device session checks, optional biometric/PIN lock.
     - Shared with third parties: None (data stays inside operator's isolated Supabase tenant).
   - **Financial Features:** Declare accurately as a private business bookkeeping / collection tracking ledger (does not originate consumer credit directly or process in-app payments; UPI QR opens external UPI apps).
4. **Release Track Strategy:**
   - **Step 1 — Internal Testing:** Upload `app-release.aab` + `mapping.txt`, verify Play App Signing install on 2–3 real Android devices (Android 10–16).
   - **Step 2 — Staged Production Rollout:** Start at **10%** for 24–48h → inspect Play Vitals → expand to **25% → 50% → 100%**.

---

## 7. iOS / App Store Connect Release Checklist (macOS Build Host)

1. Open `ios/Runner.xcworkspace` in Xcode, set Team & Provisioning Profile for `com.finroute.collect`.
2. Confirm `ios/Runner/Info.plist` includes `NSFaceIDUsageDescription`, `ITSAppUsesNonExemptEncryption=false`, and `LSApplicationQueriesSchemes` (`tel`, `https`, `whatsapp`, `upi`).
3. Build signed IPA:
   ```bash
   flutter build ipa --release \
     --dart-define-from-file=.env \
     --obfuscate \
     --split-debug-info=build/symbols/v1.0.1-ios
   ```
4. Upload `build/ios/ipa/*.ipa` via **Transporter** or Xcode Organizer → test via **TestFlight** → submit to App Store Connect with sandbox reviewer credentials.

---

## 8. Post-Deploy Operations, Monitoring & Rollback

### Telemetry & Health Targets
- **Google Play Vitals:** Crash-free sessions `>= 99.5%`, ANR rate `< 0.25%`.
- **Supabase Error Feed:** Monitor `POST /functions/v1/report-error` (all payloads are PII-scrubbed of JWTs, keys, phone numbers, unrelated emails, and Telugu names before transmission).
- **Single-Device Session Health:** Watch for unexpected `session_revoked` spikes after rollout (usually caused by stale edge-function mismatch or clock skew).

### Incident / Rollback Playbook
1. **Halt Staged Rollout Immediately** in Google Play Console if crash rate exceeds `0.5%` or any sync/auth regression is reported.
2. **Never Downgrade Local SQLite Schema:** Drift `AppDatabase` (`schemaVersion`) must only move forward with additive migrations so existing field devices never lose unsent `outbox_queue` rows on update.
3. **Emergency Hotfix Flow:**
   - Branch `hotfix/1.0.2` from the released tag (`v1.0.1`).
   - Increment `pubspec.yaml` (`1.0.2+3`) — Google Play strictly requires a higher `versionCode`.
   - Add a regression test reproducing the bug, run `dart run tool/verify_release.dart --build-aab --require-release-signing`, verify on device, and publish to Production.
4. **Tag Every Production Release in Git:**
   ```powershell
   git tag -a v1.0.1 -m "Release v1.0.1+2 — Bill Receipt Roll, Back-to-top, Liquid Glass & Play Store kit"
   git push origin version_1.0.1 --tags
   ```
