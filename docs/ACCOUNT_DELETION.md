# FinRoute Collect — Account & Data Deletion Policy

**Effective Date:** December 15, 2026  
**Application:** FinRoute Collect (`com.finroute.collect`)  
**Public Hosting Target:** `https://fin-route.site/account-deletion`

This document satisfies Google Play's **Account & Data Deletion** requirements for apps that support user accounts. Publish this page publicly and link it in **Google Play Console → Policy → App content → Data safety → Delete account URL**.

---

## 1. Before You Delete: Export Your Ledger Backup

Account and tenant data deletion is **permanent and irreversible**. Before submitting a deletion request, we strongly recommend exporting a copy of your business records from inside FinRoute Collect:

1. Open **FinRoute Collect** → navigate to **Periods & Settings** (`Settings` tab).
2. Export a **Complete 12-Table JSON Backup** (plus any **A4 Landscape PDF** or **CSV** reports you need for financial/tax recordkeeping).
3. Save the exported files to your secure storage.

---

## 2. How to Delete Local Device Data Immediately

You can clear data stored on your phone immediately at any time:
- **Sign Out inside the app:** Clears stored authentication tokens, tenant session credentials, and active device lock state from Android Keystore / iOS Keychain.
- **Uninstall the app (or Android Settings → Apps → FinRoute Collect → Storage → Clear storage):** Permanently deletes the local Drift SQLite database, unsent offline outbox queue, and local preferences from your device.

---

## 3. How to Request Complete Cloud Account & Tenant Data Deletion

FinRoute Collect operator accounts are provisioned for private business tenants. To permanently delete your operator login and associated cloud ledger data:

1. Send a deletion request from your registered operator email address (or via your FinRoute organization administrator) to **support@fin-route.site** *(replace with your active production support email before publishing)*.
2. Use the subject line: **`FinRoute Collect — Account & Data Deletion Request`**.
3. Include your **registered operator email address** and **business/route name** so we can verify ownership before purging records.

---

## 4. What Data Is Deleted vs. Retained

| Data Category | Action Upon Verified Request | Timeline |
| :--- | :--- | :--- |
| **Operator login credentials & Master directory profile** | Permanently deleted | Within **7 business days** (max 30 days) |
| **Active device sessions & refresh tokens** | Revoked immediately upon verification | Immediate |
| **Isolated Tenant Ledger Database** (villages, borrowers, weekly collections, cash settlements, periods, archived loans, change history) | Permanently purged from the tenant database & storage bucket (`period-reports`) | Within **7 business days** (max 30 days) |
| **Encrypted infrastructure backups** | Automatically purged as automated database snapshots roll off | Within **30 days** |
| **PII-scrubbed technical crash logs** (anonymous stack traces with tokens, phones, emails, and names already stripped) | Retained only in non-identifiable aggregate form for app stability diagnostics | Up to **90 days** |

---

## 5. Partial Data Deletion (Without Deleting Your Account)

Operators can also delete or archive individual records directly inside the app without closing their account:
- Remove or archive individual borrowers, villages, or custom entries inside the Ledger and Cash screens.
- Delete locally generated PDF/CSV export files from your device's file manager.
