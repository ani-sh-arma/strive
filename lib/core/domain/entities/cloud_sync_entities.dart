/// Lifecycle state of the optional cloud sync layer.
enum SyncState {
  offlineOnly('Offline only'),
  idle('Idle'),
  syncing('Syncing'),
  synced('Synced'),
  conflict('Conflict'),
  error('Error');

  const SyncState(this.displayName);
  final String displayName;
}

/// Strategy used to resolve a divergence between local and remote snapshots.
enum SyncResolutionStrategy {
  keepLocal('Keep local'),
  keepRemote('Keep remote'),
  mergeNewest('Merge newest');

  const SyncResolutionStrategy(this.displayName);
  final String displayName;
}

/// Deterministic checkpoint describing the last completed sync operation.
class SyncCursor {
  const SyncCursor({
    required this.cursorToken,
    required this.lastSyncedAt,
    required this.schemaVersion,
    required this.deviceId,
  });

  final String cursorToken;
  final DateTime lastSyncedAt;
  final int schemaVersion;
  final String deviceId;

  SyncCursor copyWith({
    String? cursorToken,
    DateTime? lastSyncedAt,
    int? schemaVersion,
    String? deviceId,
  }) {
    return SyncCursor(
      cursorToken: cursorToken ?? this.cursorToken,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      deviceId: deviceId ?? this.deviceId,
    );
  }

  Map<String, dynamic> toJson() => {
        'cursorToken': cursorToken,
        'lastSyncedAt': lastSyncedAt.toUtc().toIso8601String(),
        'schemaVersion': schemaVersion,
        'deviceId': deviceId,
      };

  factory SyncCursor.fromJson(Map<String, dynamic> json) {
    return SyncCursor(
      cursorToken: json['cursorToken'] as String? ?? 'v0',
      lastSyncedAt: DateTime.tryParse(json['lastSyncedAt'] as String? ?? '')
              ?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
      deviceId: json['deviceId'] as String? ?? 'local-device',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncCursor &&
          runtimeType == other.runtimeType &&
          cursorToken == other.cursorToken &&
          lastSyncedAt == other.lastSyncedAt &&
          schemaVersion == other.schemaVersion &&
          deviceId == other.deviceId;

  @override
  int get hashCode =>
      Object.hash(cursorToken, lastSyncedAt, schemaVersion, deviceId);
}

/// Detected divergence between local and remote copies of a synced record.
class SyncConflict {
  const SyncConflict({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.localSummary,
    required this.remoteSummary,
    required this.localUpdatedAt,
    required this.remoteUpdatedAt,
    this.resolved = false,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String localSummary;
  final String remoteSummary;
  final DateTime localUpdatedAt;
  final DateTime remoteUpdatedAt;
  final bool resolved;

  SyncConflict copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? localSummary,
    String? remoteSummary,
    DateTime? localUpdatedAt,
    DateTime? remoteUpdatedAt,
    bool? resolved,
  }) {
    return SyncConflict(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      localSummary: localSummary ?? this.localSummary,
      remoteSummary: remoteSummary ?? this.remoteSummary,
      localUpdatedAt: localUpdatedAt ?? this.localUpdatedAt,
      remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'entityType': entityType,
        'entityId': entityId,
        'localSummary': localSummary,
        'remoteSummary': remoteSummary,
        'localUpdatedAt': localUpdatedAt.toUtc().toIso8601String(),
        'remoteUpdatedAt': remoteUpdatedAt.toUtc().toIso8601String(),
        'resolved': resolved,
      };

  factory SyncConflict.fromJson(Map<String, dynamic> json) {
    return SyncConflict(
      id: json['id'] as String? ?? '',
      entityType: json['entityType'] as String? ?? 'snapshot',
      entityId: json['entityId'] as String? ?? '',
      localSummary: json['localSummary'] as String? ?? '',
      remoteSummary: json['remoteSummary'] as String? ?? '',
      localUpdatedAt:
          DateTime.tryParse(json['localUpdatedAt'] as String? ?? '')?.toUtc() ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      remoteUpdatedAt:
          DateTime.tryParse(json['remoteUpdatedAt'] as String? ?? '')
                  ?.toUtc() ??
              DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      resolved: json['resolved'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncConflict &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          entityType == other.entityType &&
          entityId == other.entityId &&
          localSummary == other.localSummary &&
          remoteSummary == other.remoteSummary &&
          localUpdatedAt == other.localUpdatedAt &&
          remoteUpdatedAt == other.remoteUpdatedAt &&
          resolved == other.resolved;

  @override
  int get hashCode => Object.hash(
        id,
        entityType,
        entityId,
        localSummary,
        remoteSummary,
        localUpdatedAt,
        remoteUpdatedAt,
        resolved,
      );
}

/// Configuration for the pluggable cloud sync adapter.
class CloudSyncConfig {
  const CloudSyncConfig({
    this.enabled = false,
    this.backendName = 'Offline only',
    this.projectUrl,
    this.userEmail,
    this.autoSyncOnFinish = false,
  });

  static const CloudSyncConfig offlineDefault = CloudSyncConfig();

  final bool enabled;
  final String backendName;
  final String? projectUrl;
  final String? userEmail;
  final bool autoSyncOnFinish;

  CloudSyncConfig copyWith({
    bool? enabled,
    String? backendName,
    String? projectUrl,
    bool clearProjectUrl = false,
    String? userEmail,
    bool clearUserEmail = false,
    bool? autoSyncOnFinish,
  }) {
    return CloudSyncConfig(
      enabled: enabled ?? this.enabled,
      backendName: backendName ?? this.backendName,
      projectUrl: clearProjectUrl ? null : (projectUrl ?? this.projectUrl),
      userEmail: clearUserEmail ? null : (userEmail ?? this.userEmail),
      autoSyncOnFinish: autoSyncOnFinish ?? this.autoSyncOnFinish,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'backendName': backendName,
        'projectUrl': projectUrl,
        'userEmail': userEmail,
        'autoSyncOnFinish': autoSyncOnFinish,
      };

  factory CloudSyncConfig.fromJson(Map<String, dynamic> json) {
    return CloudSyncConfig(
      enabled: json['enabled'] as bool? ?? false,
      backendName: json['backendName'] as String? ?? 'Offline only',
      projectUrl: json['projectUrl'] as String?,
      userEmail: json['userEmail'] as String?,
      autoSyncOnFinish: json['autoSyncOnFinish'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CloudSyncConfig &&
          runtimeType == other.runtimeType &&
          enabled == other.enabled &&
          backendName == other.backendName &&
          projectUrl == other.projectUrl &&
          userEmail == other.userEmail &&
          autoSyncOnFinish == other.autoSyncOnFinish;

  @override
  int get hashCode =>
      Object.hash(enabled, backendName, projectUrl, userEmail, autoSyncOnFinish);
}

/// Snapshot of current cloud synchronization status.
class SyncStatus {
  const SyncStatus({
    required this.state,
    required this.config,
    this.cursor,
    this.pendingChangesCount = 0,
    this.unresolvedConflictsCount = 0,
    this.lastMessage,
  });

  final SyncState state;
  final CloudSyncConfig config;
  final SyncCursor? cursor;
  final int pendingChangesCount;
  final int unresolvedConflictsCount;
  final String? lastMessage;

  SyncStatus copyWith({
    SyncState? state,
    CloudSyncConfig? config,
    SyncCursor? cursor,
    bool clearCursor = false,
    int? pendingChangesCount,
    int? unresolvedConflictsCount,
    String? lastMessage,
    bool clearLastMessage = false,
  }) {
    return SyncStatus(
      state: state ?? this.state,
      config: config ?? this.config,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      pendingChangesCount: pendingChangesCount ?? this.pendingChangesCount,
      unresolvedConflictsCount:
          unresolvedConflictsCount ?? this.unresolvedConflictsCount,
      lastMessage: clearLastMessage ? null : (lastMessage ?? this.lastMessage),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncStatus &&
          runtimeType == other.runtimeType &&
          state == other.state &&
          config == other.config &&
          cursor == other.cursor &&
          pendingChangesCount == other.pendingChangesCount &&
          unresolvedConflictsCount == other.unresolvedConflictsCount &&
          lastMessage == other.lastMessage;

  @override
  int get hashCode => Object.hash(
        state,
        config,
        cursor,
        pendingChangesCount,
        unresolvedConflictsCount,
        lastMessage,
      );
}
