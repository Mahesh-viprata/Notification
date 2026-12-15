# FinRoute Collect — Privacy Policy

**Effective Date:** December 15, 2026  
**Application:** FinRoute Collect (`com.finroute.collect`)  
**Publisher:** FinRoute  
**Public Hosting Target:** `https://fin-route.site/privacy`

This Privacy Policy explains what information **FinRoute Collect** collects, how it is stored and protected, and what choices operators have. FinRoute Collect is a private business bookkeeping and weekly route collection ledger designed for microfinance field operators.

---

## 1. Information We Process

### 1.1 Operator Account & Session Information
- **Operator Email Address & Authentication Credentials:** Used exclusively to sign in to your organization's FinRoute operator account via HTTPS/TLS. Passwords are never stored in plain text on the device.
- **Single-Device Session Identifier & Device Label:** A random per-installation identifier and basic device model string (e.g., Android/iOS OS version and model name) are stored to enforce single-device active session protection and prevent unauthorized concurrent logins.

### 1.2 Operator-Entered Business & Ledger Data
- **Route, Village, Borrower & Cash Records:** Names, phone numbers, loan amounts, weekly instalments, cash settlement entries, period summaries, and audit notes entered directly by the operator.
- **Data Isolation:** Business ledger data is stored locally on the operator's device (for offline-first operation) and synchronized strictly to the operator's **isolated tenant Supabase database**. FinRoute Collect does not sell, rent, or pool tenant ledger records across organizations.

### 1.3 Diagnostic & Crash Logs (PII-Scrubbed)
- If an unexpected runtime error occurs, the app may transmit a technical stack trace, app build version, and device OS version to FinRoute's error endpoint (`report-error`).
- **Automatic PII Scrubbing:** Before transmission, the app automatically strips authentication tokens (JWTs), API keys, phone numbers, unrelated email addresses, and Telugu-script names from error payloads.

---

## 2. Information We Do **Not** Collect

- **No Advertising or Behavioral Tracking:** FinRoute Collect contains **no ads**, no ad networks, and no third-party marketing/analytics SDKs.
- **No Contacts, Call Log, SMS, Location, Camera, or Microphone Access:** The app does not read your phone's contact book, call history, SMS inbox, GPS location, camera, or microphone.
- **No Biometric Templates Leave the Device:** Optional Biometric / PIN App Lock uses the operating system's native `BiometricPrompt` (Android) or Face ID / Touch ID (iOS). FinRoute Collect only receives a yes/no unlock result from the OS and never accesses or stores biometric data.

---

## 3. External Apps Launched by the Operator

When you explicitly tap a borrower action inside FinRoute Collect, the app hands off an intent to an external app installed on your device:
- **Phone Dialer (`tel:`):** Pre-fills a borrower's number for you to place a call.
- **WhatsApp (`whatsapp:` / `https://wa.me/`):** Opens a pre-filled Telugu or English reminder/receipt message for you to review and send.
- **UPI Apps / QR Display (`upi:`):** Displays a UPI payment QR code or launches your chosen UPI app. FinRoute Collect does **not** process, settle, or hold payments inside the app.

Actions taken inside external apps are governed by those providers' respective privacy policies.

---

## 4. Security & Storage Practices

- **Encryption in Transit:** All network communication uses HTTPS/TLS. Production Android release builds explicitly disallow cleartext HTTP traffic (`usesCleartextTraffic="false"`).
- **Secure Credential Storage:** Authentication tokens and session metadata are stored in hardware-backed Android Keystore / iOS Keychain via `flutter_secure_storage`.
- **OS Cloud Backup Disabled:** Android cloud backup and device-to-device data transfer are disabled (`allowBackup="false"`, `fullBackupContent="false"`, and Android 12+ `data_extraction_rules.xml`) so local ledger databases are not automatically uploaded to third-party cloud backups.
- **On-Device Privacy Protections:** Includes optional Biometric/PIN App Lock and Privacy Mode (`₹ ••,•••` masking for shoulder-surfing protection in public).

---

## 5. Data Retention & Deletion

- **Local Device Data:** Signing out wipes stored authentication tokens and active session data immediately. Uninstalling the app permanently removes the local SQLite database from the device.
- **Cloud Account & Tenant Ledger Deletion:** Operators may export their records at any time (12-table JSON backup, CSV, or PDF) and request complete deletion of their operator account and tenant database. See our dedicated **[Account & Data Deletion Policy](ACCOUNT_DELETION.md)** (`https://fin-route.site/account-deletion`).

---

## 6. Children's Privacy

FinRoute Collect is a business bookkeeping tool intended strictly for adult business operators (`18+`). It is not directed at children under 13 (or the applicable age of digital consent).

---

## 7. Changes to This Policy

We may update this Privacy Policy as features evolve. Material changes will be reflected by updating the Effective Date above and publishing the revised policy at `https://fin-route.site/privacy`.

---

## 8. Contact

For privacy questions, data export assistance, or deletion requests, contact FinRoute Support via your FinRoute organization administrator or at **support@fin-route.site** (replace with your active production support address before publishing).
