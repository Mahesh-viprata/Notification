import 'package:equatable/equatable.dart';

enum OutboxItemState { pending, sending, failed }

class OutboxItem extends Equatable {
  const OutboxItem({
    required this.id,
    required this.tenantEmail,
    required this.actionType,
    required this.payloadJson,
    required this.createdAtMs,
    this.coalesceKey,
    this.label = '',
    this.state = OutboxItemState.pending,
    this.attempts = 0,
    this.lastError,
  });

  final String id;
  final String tenantEmail;
  final String actionType;
  final String? coalesceKey;
  final String label;
  final String payloadJson;
  final OutboxItemState state;
  final int attempts;
  final String? lastError;
  final int createdAtMs;

  @override
  List<Object?> get props => [
    id,
    tenantEmail,
    actionType,
    coalesceKey,
    label,
    payloadJson,
    state,
    attempts,
    lastError,
    createdAtMs,
  ];
}

class SyncStatusSnapshot extends Equatable {
  const SyncStatusSnapshot({
    this.entries = const [],
    this.isSending = false,
    this.authBlocked = false,
    this.nextRetryAtMs,
    this.cloudConnected = true,
    this.cloudError,
    this.statusBannerText,
  });

  final List<OutboxItem> entries;
  final bool isSending;
  final bool authBlocked;
  final int? nextRetryAtMs;
  final bool cloudConnected;
  final String? cloudError;
  final String? statusBannerText;

  int get pendingCount =>
      entries.where((e) => e.state != OutboxItemState.failed).length;

  int get failedCount =>
      entries.where((e) => e.state == OutboxItemState.failed).length;

  bool get hasUnsent => pendingCount > 0 || failedCount > 0;

  SyncStatusSnapshot copyWith({
    List<OutboxItem>? entries,
    bool? isSending,
    bool? authBlocked,
    int? nextRetryAtMs,
    bool clearNextRetry = false,
    bool? cloudConnected,
    String? cloudError,
    bool clearCloudError = false,
    String? statusBannerText,
    bool clearStatusBannerText = false,
  }) {
    return SyncStatusSnapshot(
      entries: entries ?? this.entries,
      isSending: isSending ?? this.isSending,
      authBlocked: authBlocked ?? this.authBlocked,
      nextRetryAtMs: clearNextRetry
          ? null
          : (nextRetryAtMs ?? this.nextRetryAtMs),
      cloudConnected: cloudConnected ?? this.cloudConnected,
      cloudError: clearCloudError ? null : (cloudError ?? this.cloudError),
      statusBannerText: clearStatusBannerText
          ? null
          : (statusBannerText ?? this.statusBannerText),
    );
  }

  @override
  List<Object?> get props => [
    entries,
    isSending,
    authBlocked,
    nextRetryAtMs,
    cloudConnected,
    cloudError,
    statusBannerText,
  ];
}
