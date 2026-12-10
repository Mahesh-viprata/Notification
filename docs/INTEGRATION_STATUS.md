# FinRoute Collect — Backend Integration Status

All operator-side backend contracts were verified directly against the live production web app (`https://sub-project.fin-route.site/`). **No invented endpoints or payload structures.**

| Component | Target | Contract Status | Flutter Implementation Status |
|---|---|---|---|
| Master Auth Login | `POST /functions/v1/tenant-login` (+ legacy `verify_tenant_login` RPC fallback) | Verified | **Implemented & tested** (`SupabaseAuthRepository`, `AuthBloc`) |
| Single-Device Heartbeat | `POST /functions/v1/tenant-session` (`action: heartbeat`) | Verified | **Implemented & tested** (`SessionMonitorCubit`, 60s + resume) |
| Session Release | `POST /functions/v1/tenant-session` (`action: logout`) | Verified | **Implemented & tested** (`SupabaseAuthRepository.signOut`) |
| Change Password | `POST /functions/v1/tenant-session` (`action: change_password`) | Verified | **Implemented** (`ChangePasswordSheet`, voluntary & forced) |
| Error Reporting | `POST /functions/v1/report-error` (PII-scrubbed) | Verified | **Implemented & unit-tested** (`ErrorReporter`) |
| Anonymous Analytics | `POST /functions/v1/track` | Verified | **Implemented** (`VisitTracker`) |
| Dynamic Tenant Client | `SupabaseClient(tenantDbUrl, tenantAnonKey)` + `auth.setSession` | Verified | **Implemented** (`TenantSupabaseManager`) |
| Tenant Ledger Mirror (10 tables) | `villages`, `customers`, `weeks`, `payments`, `weekly_reconciliation`, `loan_archive`, `tenant_settings`, `periods`, `adjustments`, `outbox_queue` | Verified | **Implemented & tested** (`AppDatabase`, `LedgerLocalDao`, `TenantLedgerRemoteDataSource`, `LedgerRepository`) |
| Outbox Sync (14 actions + profile) | `payment`, `customerField`, `recon`, `addCustomer`, `deleteCustomer`, `renewCustomer`, `archiveLoans`, `addWeek`, `deleteWeek`, `rowOrder`, `weekDates`, `deleteArchived`, `addAdjustment`, `deleteAdjustment`, `lenderProfile` | Verified | **Implemented & tested** (`OutboxExecutors`, `OutboxSyncEngine`, `SyncCubit`) |
| Tenant RPCs (3) | `finroute_renew_customer`, `finroute_set_row_order`, `finroute_close_period` | Verified (with older-schema fallbacks) | **Implemented & tested** (`OutboxExecutors`, `PeriodCloseService`) |
| Change History | Tenant `change_log` (latest 300 rows) | Verified | **Implemented & tested** (`ChangeLogService`, `ChangeHistoryScreen`) |
| Period Report Storage | Bucket `period-reports` (upload + 600s signed URLs) | Verified | **Implemented & tested** (`PeriodCloseService`, `PeriodsScreen`, `ClosePeriodScreen`) |
| Login Audit | Tenant `audit_logs` (`USER_LOGIN`) | Verified | **Implemented** (best-effort in `SupabaseAuthRepository`) |
| Full JSON Backup & Exports | 12 tables paginated by 1,000 rows (`finroute-tenant-backup` v1), A4 Landscape PDF, UTF-8 BOM CSV | Verified | **Implemented & tested** (`LedgerExportService`) |
| Bilingual Guided Tour | 8 chapters EN/తెలుగు (`tourSteps.js`) | Verified | **Implemented & tested** (`GuidedTourCatalog`, `GuidedTourSheet`) |

> **Production Safety Rule:** Do not run write/mutation tests against the live Mani Sunday production account (`rxy659905@gmail.com`). Use read-only verification or a dedicated sandbox tenant account when testing writes.
