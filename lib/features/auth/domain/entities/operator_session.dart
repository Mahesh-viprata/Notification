import 'package:equatable/equatable.dart';

/// Authenticated operator session persisted securely in `SecureStorageService`.
class OperatorSession extends Equatable {
  const OperatorSession({
    required this.email,
    required this.clientName,
    required this.businessName,
    required this.tenantDbUrl,
    required this.tenantAnonKey,
    required this.tenantAuthRequired,
    required this.deviceSessionManaged,
    required this.mustChangePassword,
    required this.rememberMe,
    required this.loginTimestampMs,
    required this.expiresAtMs,
    this.subscriptionExpiresAtMs,
  });

  factory OperatorSession.fromJson(Map<String, dynamic> json) {
    return OperatorSession(
      email: (json['email'] ?? '').toString(),
      clientName: (json['clientName'] ?? 'Valued Partner').toString(),
      businessName: (json['businessName'] ?? 'FinRoute Collect').toString(),
      tenantDbUrl: (json['tenantDbUrl'] ?? '').toString(),
      tenantAnonKey: (json['tenantAnonKey'] ?? '').toString(),
      tenantAuthRequired: json['tenantAuthRequired'] == true,
      deviceSessionManaged: json['deviceSessionManaged'] == true,
      mustChangePassword: json['mustChangePassword'] == true,
      rememberMe: json['rememberMe'] == true,
      loginTimestampMs: (json['loginTimestampMs'] as num?)?.toInt() ?? 0,
      expiresAtMs: (json['expiresAtMs'] as num?)?.toInt() ?? 0,
      subscriptionExpiresAtMs: (json['subscriptionExpiresAtMs'] as num?)
          ?.toInt(),
    );
  }

  final String email;
  final String clientName;
  final String businessName;
  final String tenantDbUrl;
  final String tenantAnonKey;
  final bool tenantAuthRequired;
  final bool deviceSessionManaged;
  final bool mustChangePassword;
  final bool rememberMe;
  final int loginTimestampMs;
  final int expiresAtMs;
  final int? subscriptionExpiresAtMs;

  String get displayBusinessName {
    final trimmedBusiness = businessName.trim();
    if (trimmedBusiness.isNotEmpty) return trimmedBusiness;
    final trimmedClient = clientName.trim();
    if (trimmedClient.isNotEmpty) return trimmedClient;
    return 'FinRoute Collect';
  }

  bool isLocallyExpired(DateTime now) {
    if (expiresAtMs <= 0) return false;
    return now.millisecondsSinceEpoch > expiresAtMs;
  }

  bool get hasValidTenantConfig =>
      email.isNotEmpty && tenantDbUrl.isNotEmpty && tenantAnonKey.isNotEmpty;

  OperatorSession copyWith({
    String? email,
    String? clientName,
    String? businessName,
    String? tenantDbUrl,
    String? tenantAnonKey,
    bool? tenantAuthRequired,
    bool? deviceSessionManaged,
    bool? mustChangePassword,
    bool? rememberMe,
    int? loginTimestampMs,
    int? expiresAtMs,
    int? subscriptionExpiresAtMs,
  }) {
    return OperatorSession(
      email: email ?? this.email,
      clientName: clientName ?? this.clientName,
      businessName: businessName ?? this.businessName,
      tenantDbUrl: tenantDbUrl ?? this.tenantDbUrl,
      tenantAnonKey: tenantAnonKey ?? this.tenantAnonKey,
      tenantAuthRequired: tenantAuthRequired ?? this.tenantAuthRequired,
      deviceSessionManaged: deviceSessionManaged ?? this.deviceSessionManaged,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      rememberMe: rememberMe ?? this.rememberMe,
      loginTimestampMs: loginTimestampMs ?? this.loginTimestampMs,
      expiresAtMs: expiresAtMs ?? this.expiresAtMs,
      subscriptionExpiresAtMs:
          subscriptionExpiresAtMs ?? this.subscriptionExpiresAtMs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'clientName': clientName,
      'businessName': businessName,
      'tenantDbUrl': tenantDbUrl,
      'tenantAnonKey': tenantAnonKey,
      'tenantAuthRequired': tenantAuthRequired,
      'deviceSessionManaged': deviceSessionManaged,
      'mustChangePassword': mustChangePassword,
      'rememberMe': rememberMe,
      'loginTimestampMs': loginTimestampMs,
      'expiresAtMs': expiresAtMs,
      'subscriptionExpiresAtMs': subscriptionExpiresAtMs,
    };
  }

  @override
  List<Object?> get props => [
    email,
    clientName,
    businessName,
    tenantDbUrl,
    tenantAnonKey,
    tenantAuthRequired,
    deviceSessionManaged,
    mustChangePassword,
    rememberMe,
    loginTimestampMs,
    expiresAtMs,
    subscriptionExpiresAtMs,
  ];
}
