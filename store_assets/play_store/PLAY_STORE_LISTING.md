# FinRoute Collect — Google Play Store Asset Kit & Listing Copy

All graphics in this folder are sized, formatted, and visually verified for direct upload to **Google Play Console → Store presence → Main store listing**.

## 1. Ready-to-Upload Graphics

| Play Console Field | File | Exact Size | Format | File Size | Play Store Limit |
|---|---|---|---|---|---|
| **App icon** | `app_icon_512x512.png` | `512 × 512 px` | 32-bit PNG | ~261 KB | 512×512, 32-bit PNG, max 1 MB |
| **Feature graphic** | `feature_graphic_1024x500.png` | `1024 × 500 px` | PNG (opaque) | ~429 KB | 1024×500, PNG/JPEG, max 15 MB |
| **Phone screenshot 1** | `01_quick_collect_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.08 MB | 320–3840 px, max 8 MB |
| **Phone screenshot 2** | `02_ledger_matrix_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.05 MB | 320–3840 px, max 8 MB |
| **Phone screenshot 3** | `03_weekly_cash_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.02 MB | 320–3840 px, max 8 MB |
| **Phone screenshot 4** | `04_whatsapp_upi_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.13 MB | 320–3840 px, max 8 MB |
| **Phone screenshot 5** | `05_periods_exports_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.08 MB | 320–3840 px, max 8 MB |
| **Phone screenshot 6** | `06_bilingual_offline_1080x1920.png` | `1080 × 1920 px` (9:16) | PNG | ~1.20 MB | 320–3840 px, max 8 MB |

> All screenshots use fictional mock names (`Arjun Route`, `Karthik Varma`, `Kavitha Sharma`, `Naresh Naidu`, `Swapna Reddy`, `Divya Prasad`, `Prakash Goud`, `Nagaraju Das`, `Harish Kumar`, `Srinivas Rao`, `Bhavani Devi`, plus Telugu equivalents) with bundled `Inter` & `NotoSansTelugu` typography and official `FinRoute` brand marks. Upload screenshots 1–6 in numerical order so the continuous panoramic cascade connects seamlessly on Google Play.

---

## 2. Main Store Listing Text — English (`en-US` / `en-IN`)

### App Name (16 / 30 chars)
```text
FinRoute Collect
```

### Short Description (78 / 80 chars)
```text
Offline-first Telugu & English weekly microfinance collection & cash ledger.
```

### Full Description (~1,950 / 4,000 chars)
```text
FinRoute Collect is an offline-first weekly route collection ledger built for small microfinance lenders and field collection operators. Track Sunday routes, record borrower instalments without mobile signal, balance weekly cash, and close 4-month periods with permanent reports — in both English and తెలుగు (Telugu).

COLLECT FASTER ON EVERY ROUTE
• Pick your active week and filter by village or "Unpaid this week".
• Tap "Last wk" or "Clear" presets to fill amounts in one tap, then Save & Next to jump straight to the next borrower.
• Track live paid progress and remaining balance as you walk your route.

VILLAGE CARDS & STICKY FULL LEDGER
• View live KPI totals: Original capital, Total payable, Collected so far, Balance due, and Net cash in hand.
• Switch between collapsible village cards and a 2D sticky-header Full table with pinned borrower names and village subtotals.
• Tap any borrower to edit weekly cells, move villages, renew loans, or archive completed cycles.

WHATSAPP REMINDERS, CALLS & UPI QR
• Call borrowers directly or send payment reminders and receipts via WhatsApp in Telugu or English.
• Work through an unpaid reminder queue in minutes.
• Show your live scannable UPI QR code for instant digital instalments.

WEEKLY CASH SETTLEMENT & CASH BOOK
• Collections flow automatically into your weekly settlement.
• Enter expenses, new loans given, and salaries — closing cash carries forward automatically into the next week.
• Review trends with a 6-week cash flow chart and a complete Cash Book.

4-MONTH PERIODS, AUDIT & EXPORTS
• Close 4-month periods with SHA-256 verification and lock finished weeks safely.
• Share Telugu-safe A4 Landscape PDF reports, Excel-ready CSV spreadsheets, and complete 12-table JSON backups anytime.
• Review the latest 300 changes in Change History and restore archived loans whenever needed.

BUILT FOR REAL FIELD CONDITIONS
• Works offline: saves every change locally first and syncs in strict FIFO order when signal returns.
• Switch instantly between English & తెలుగు, Light & Dark modes, Normal & Liquid Glass styles, and Privacy Mode (₹ ••,•••).
• Protected with single-device session checks and optional biometric / PIN app lock.
```

---

## 3. Optional Telugu Store Listing (`te-IN`)

### App Name
```text
FinRoute Collect
```

### Short Description (71 / 80 chars)
```text
తెలుగు & ఇంగ్లీష్ ఆఫ్‌లైన్ వారపు వసూలు లెడ్జర్ మరియు నగదు లెక్కల యాప్.
```

---

## 4. Play Console Release Checklist

1. **Category:** `Finance` (or `Business`).
2. **Release Signing & AAB Build:**
   - Create `android/key.properties` from `android/key.properties.example` pointing to your release `.jks` upload keystore (never commit the keystore or `key.properties`).
   - Build the signed Android App Bundle:
     ```powershell
     flutter build appbundle --release --dart-define-from-file=.env
     ```
   - Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.
3. **App Access (for Google Play Reviewers):**
   - Since FinRoute Collect requires an operator account login, provide a dedicated **sandbox/demo operator account** under *App content → App access* (never your live production account).
4. **Data Safety & Privacy Policy:**
   - **Data collected:** Operator account email (authentication), ledger & business records entered by the operator, and PII-scrubbed crash/error diagnostics.
   - **Security practices:** Data encrypted in transit (HTTPS/TLS), Android cloud backup disabled (`allowBackup="false"`), single-device active session checks, optional local biometric/PIN app lock.
   - **Ads:** No ads.
   - Link your published Privacy Policy URL in Play Console.
