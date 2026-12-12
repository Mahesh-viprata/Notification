import 'package:finroute_collect/core/database/app_database.dart';
import 'package:finroute_collect/core/database/ledger_local_dao.dart';
import 'package:finroute_collect/core/l10n/locale_cubit.dart';
import 'package:finroute_collect/core/network/master_supabase_service.dart';
import 'package:finroute_collect/core/network/reachability_service.dart';
import 'package:finroute_collect/core/network/tenant_supabase_manager.dart';
import 'package:finroute_collect/core/security/app_lock_cubit.dart';
import 'package:finroute_collect/core/storage/app_preferences.dart';
import 'package:finroute_collect/core/storage/secure_storage_service.dart';
import 'package:finroute_collect/core/sync/outbox_sync_engine.dart';
import 'package:finroute_collect/core/sync/sync_cubit.dart';
import 'package:finroute_collect/core/telemetry/device_info_service.dart';
import 'package:finroute_collect/core/telemetry/error_reporter.dart';
import 'package:finroute_collect/core/telemetry/visit_tracker.dart';
import 'package:finroute_collect/core/theme/privacy_cubit.dart';
import 'package:finroute_collect/core/theme/theme_cubit.dart';
import 'package:finroute_collect/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:finroute_collect/features/auth/domain/repositories/auth_repository.dart';
import 'package:finroute_collect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:finroute_collect/features/exports/services/ledger_export_service.dart';
import 'package:finroute_collect/features/history/data/change_log_service.dart';
import 'package:finroute_collect/features/ledger/data/datasources/tenant_ledger_remote_datasource.dart';
import 'package:finroute_collect/features/ledger/data/repositories/ledger_repository.dart';
import 'package:finroute_collect/features/ledger/presentation/bloc/ledger_cubit.dart';
import 'package:finroute_collect/features/periods/data/period_close_service.dart';
import 'package:finroute_collect/features/session/presentation/bloc/session_monitor_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application-wide dependency injection container (`get_it`).
final GetIt sl = GetIt.instance;

/// Registers core, authentication, Drift local database, offline sync engine,
/// and ledger feature dependencies.
Future<void> configureDependencies({
  SharedPreferences? sharedPreferences,
  AuthRepository? authRepositoryOverride,
  AppDatabase? databaseOverride,
  LedgerRepository? ledgerRepositoryOverride,
  ReachabilityService? reachabilityOverride,
  VisitTracker? visitTrackerOverride,
  OutboxSyncEngine? syncEngineOverride,
  ChangeLogService? changeLogServiceOverride,
  PeriodCloseService? periodCloseServiceOverride,
  LedgerExportService? ledgerExportServiceOverride,
  DeviceInfoService? deviceInfoOverride,
  LocalAuthAdapter? localAuthAdapterOverride,
}) async {
  if (sl.isRegistered<AppPreferences>()) {
    return;
  }

  final prefs = sharedPreferences ?? await SharedPreferences.getInstance();
  final deviceInfo = deviceInfoOverride ?? DeviceInfoService();
  if (deviceInfoOverride == null) {
    await deviceInfo.initialize();
  }

  sl
    ..registerSingleton<AppPreferences>(AppPreferences(prefs))
    ..registerSingleton<SecureStorageService>(SecureStorageService())
    ..registerSingleton<DeviceInfoService>(deviceInfo)
    ..registerSingleton<ReachabilityService>(
      reachabilityOverride ?? ReachabilityService(),
    )
    ..registerSingleton<MasterSupabaseService>(MasterSupabaseService())
    ..registerSingleton<TenantSupabaseManager>(
      TenantSupabaseManager(sl<SecureStorageService>()),
    )
    ..registerSingleton<VisitTracker>(visitTrackerOverride ?? VisitTracker())
    ..registerSingleton<ErrorReporter>(
      ErrorReporter(
        deviceLabelProvider: () => sl<DeviceInfoService>().deviceLabel,
      ),
    )
    ..registerSingleton<AppDatabase>(databaseOverride ?? AppDatabase())
    ..registerSingleton<LedgerLocalDao>(LedgerLocalDao(sl<AppDatabase>()))
    ..registerSingleton<OutboxSyncEngine>(
      syncEngineOverride ??
          OutboxSyncEngine(
            localDao: sl<LedgerLocalDao>(),
            tenantManager: sl<TenantSupabaseManager>(),
            reachability: sl<ReachabilityService>(),
            errorReporter: sl<ErrorReporter>(),
          ),
    )
    ..registerSingleton<TenantLedgerRemoteDataSource>(
      TenantLedgerRemoteDataSource(sl<TenantSupabaseManager>()),
    )
    ..registerSingleton<ChangeLogService>(
      changeLogServiceOverride ?? ChangeLogService(sl<TenantSupabaseManager>()),
    )
    ..registerSingleton<LedgerExportService>(
      ledgerExportServiceOverride ??
          LedgerExportService(sl<TenantSupabaseManager>()),
    )
    ..registerSingleton<PeriodCloseService>(
      periodCloseServiceOverride ??
          PeriodCloseService(
            tenantManager: sl<TenantSupabaseManager>(),
            exportService: sl<LedgerExportService>(),
          ),
    )
    ..registerSingleton<LedgerRepository>(
      ledgerRepositoryOverride ??
          LedgerRepository(
            localDao: sl<LedgerLocalDao>(),
            remoteDataSource: sl<TenantLedgerRemoteDataSource>(),
            syncEngine: sl<OutboxSyncEngine>(),
          ),
    )
    ..registerSingleton<AuthRepository>(
      authRepositoryOverride ??
          SupabaseAuthRepository(
            masterService: sl<MasterSupabaseService>(),
            tenantManager: sl<TenantSupabaseManager>(),
            secureStorage: sl<SecureStorageService>(),
            deviceInfo: sl<DeviceInfoService>(),
          ),
    )
    ..registerFactory<LocaleCubit>(() => LocaleCubit(sl<AppPreferences>()))
    ..registerFactory<ThemeCubit>(() => ThemeCubit(sl<AppPreferences>()))
    ..registerFactory<PrivacyCubit>(() => PrivacyCubit(sl<AppPreferences>()))
    ..registerFactory<AppLockCubit>(
      () => AppLockCubit(
        sl<AppPreferences>(),
        authAdapter: localAuthAdapterOverride,
      ),
    )
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        authRepository: sl<AuthRepository>(),
        preferences: sl<AppPreferences>(),
        visitTracker: sl<VisitTracker>(),
      ),
    )
    ..registerFactory<SessionMonitorCubit>(
      () => SessionMonitorCubit(
        authRepository: sl<AuthRepository>(),
        preferences: sl<AppPreferences>(),
      ),
    )
    ..registerFactory<SyncCubit>(() => SyncCubit(sl<OutboxSyncEngine>()))
    ..registerFactory<LedgerCubit>(
      () => LedgerCubit(
        repository: sl<LedgerRepository>(),
        syncEngine: sl<OutboxSyncEngine>(),
        preferences: sl<AppPreferences>(),
      ),
    );
}
