import 'package:finroute_collect/core/config/app_env.dart';
import 'package:finroute_collect/core/error/app_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Gateway to the Master Supabase project's public Edge Functions
/// (`tenant-login`, `tenant-session`, and legacy `verify_tenant_login` fallback).
class MasterSupabaseService {
  MasterSupabaseService({SupabaseClient? client})
    : _client =
          client ??
          (AppEnv.isMasterConfigured
              ? SupabaseClient(
                  AppEnv.normalizedMasterUrl,
                  AppEnv.masterSupabaseAnonKey,
                )
              : null);

  final SupabaseClient? _client;

  static const Duration defaultTimeout = Duration(seconds: 20);

  bool get isConfigured => _client != null;

  SupabaseClient get _requireClient {
    final client = _client;
    if (client == null) {
      throw const ServerFailure(
        'Sign-in service is not configured. Provide MASTER_SUPABASE_URL and '
        'MASTER_SUPABASE_ANON_KEY via --dart-define-from-file=.env.',
      );
    }
    return client;
  }

  /// Invokes a Master Supabase Edge Function with a bounded timeout.
  Future<Map<String, dynamic>> invokeFunction(
    String functionName, {
    required Map<String, dynamic> body,
    Duration timeout = defaultTimeout,
  }) async {
    try {
      final response = await _requireClient.functions
          .invoke(functionName, body: body)
          .timeout(timeout);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return <String, dynamic>{};
    } catch (error) {
      throw FailureMapper.fromError(error);
    }
  }

  /// Calls an RPC on the Master Supabase project (used only for legacy fallback).
  Future<dynamic> rpc(
    String fnName, {
    Map<String, dynamic>? params,
    Duration timeout = defaultTimeout,
  }) async {
    try {
      return await _requireClient
          .rpc<dynamic>(fnName, params: params)
          .timeout(timeout);
    } catch (error) {
      throw FailureMapper.fromError(error);
    }
  }

  Future<void> dispose() async {
    await _client?.dispose();
  }
}
