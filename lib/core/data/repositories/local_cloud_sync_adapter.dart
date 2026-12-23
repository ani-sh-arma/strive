import 'dart:async';
import 'dart:convert';

import '../../domain/entities/cloud_sync_entities.dart';
import '../../repositories/backup_repository.dart';
import '../../repositories/cloud_sync_adapter.dart';
import '../database/app_database.dart';
import 'json_backup_repository.dart';

/// Offline-first [CloudSyncAdapter] persisted in [SyncMetadataTable] and
/// backed by [BackupRepository] for deterministic snapshot diffing and merges.
class LocalCloudSyncAdapter implements CloudSyncAdapter {
  LocalCloudSyncAdapter({
    required this._db,
    required this._backupRepository,
    this._deviceId = 'local-device',
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  static const String _configKey = 'sync_config';
  static const String _cursorKey = 'sync_cursor';
  static const String _conflictsKey = 'sync_conflicts';
  static const String _remoteSnapshotKey = 'pending_remote_snapshot';
  static const String _sequenceKey = 'sync_sequence';

  static const List<String> _mergeableListKeys = [
    'customExercises',
    'routines',
    'sessions',
    'xpEvents',
    'nutritionEntries',
    'waterLogs',
    'bodyWeightLogs',
    'bodyMeasurements',
    'progressPhotos',
    'cardioSessions',
    'dailyActivities',
    'healthSnapshots',
    'jointPainCheckIns',
    'mobilityDrillCompletions',
  ];

  final AppDatabase _db;
  final BackupRepository _backupRepository;
  final String _deviceId;
  final DateTime Function() _clock;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  final StreamController<List<SyncConflict>> _conflictsController =
      StreamController<List<SyncConflict>>.broadcast();

  bool _loaded = false;
  bool _disposed = false;
  Future<void>? _loadFuture;
  int _sequence = 0;

  CloudSyncConfig _config = CloudSyncConfig.offlineDefault;
  SyncCursor? _cursor;
  List<SyncConflict> _conflicts = const [];
  SyncStatus _status = const SyncStatus(
    state: SyncState.offlineOnly,
    config: CloudSyncConfig.offlineDefault,
  );

  @override
  Stream<SyncStatus> watchStatus() {
    return Stream<SyncStatus>.multi((controller) {
      controller.add(_status);
      if (!_loaded && !_disposed) {
        unawaited(_ensureLoaded());
      }
      final sub = _statusController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = sub.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<SyncStatus> getStatus() async {
    await _ensureLoaded();
    return _status;
  }

  @override
  Stream<List<SyncConflict>> watchConflicts() {
    return Stream<List<SyncConflict>>.multi((controller) {
      controller.add(_conflicts);
      if (!_loaded && !_disposed) {
        unawaited(_ensureLoaded());
      }
      final sub = _conflictsController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = sub.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<void> configure(CloudSyncConfig config) async {
    await _ensureLoaded();

    if (config.enabled) {
      _validateProjectUrl(config.projectUrl);
    }

    _config = config.copyWith(
      projectUrl: config.projectUrl?.trim(),
      userEmail: config.userEmail?.trim(),
    );
    await _writeJson(_configKey, _config.toJson());

    final unresolvedCount = _unresolvedCount;
    final SyncState nextState;
    final String message;

    if (!_config.enabled) {
      nextState = SyncState.offlineOnly;
      message = 'Offline-only mode enabled.';
    } else if (unresolvedCount > 0) {
      nextState = SyncState.conflict;
      message = '$unresolvedCount unresolved conflict(s) require resolution.';
    } else {
      nextState = SyncState.idle;
      message = 'Configured for ${_config.backendName}.';
    }

    _emitStatus(
      SyncStatus(
        state: nextState,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: unresolvedCount,
        unresolvedConflictsCount: unresolvedCount,
        lastMessage: message,
      ),
    );
  }

  @override
  Future<SyncStatus> syncNow() async {
    await _ensureLoaded();

    if (!_config.enabled) {
      final status = SyncStatus(
        state: SyncState.offlineOnly,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: _unresolvedCount,
        unresolvedConflictsCount: _unresolvedCount,
        lastMessage: 'Cloud sync is disabled (offline-only mode).',
      );
      _emitStatus(status);
      return status;
    }

    final unresolvedCount = _unresolvedCount;
    if (unresolvedCount > 0) {
      final status = SyncStatus(
        state: SyncState.conflict,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: unresolvedCount,
        unresolvedConflictsCount: unresolvedCount,
        lastMessage:
            'Resolve $unresolvedCount conflict(s) before completing sync.',
      );
      _emitStatus(status);
      return status;
    }

    _emitStatus(
      _status.copyWith(
        state: SyncState.syncing,
        lastMessage: 'Synchronizing snapshot...',
      ),
    );

    try {
      // Export current local snapshot to validate integrity before advancing cursor.
      await _backupRepository.exportAllToJson();

      _sequence += 1;
      final now = _clock().toUtc();
      final nextCursor = SyncCursor(
        cursorToken:
            'v${JsonBackupRepository.currentBackupVersion}_seq$_sequence',
        lastSyncedAt: now,
        schemaVersion: JsonBackupRepository.currentBackupVersion,
        deviceId: _deviceId,
      );

      _cursor = nextCursor;
      await _writeJson(_cursorKey, nextCursor.toJson());
      await _writeJson(_sequenceKey, {'sequence': _sequence});

      final status = SyncStatus(
        state: SyncState.synced,
        config: _config,
        cursor: nextCursor,
        pendingChangesCount: 0,
        unresolvedConflictsCount: 0,
        lastMessage: 'Synced checkpoint ${nextCursor.cursorToken}.',
      );
      _emitStatus(status);
      return status;
    } catch (error) {
      final status = SyncStatus(
        state: SyncState.error,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: 1,
        unresolvedConflictsCount: _unresolvedCount,
        lastMessage: 'Sync failed: $error',
      );
      _emitStatus(status);
      return status;
    }
  }

  @override
  Future<void> recordRemoteSnapshotForMerge(String backupJsonPayload) async {
    await _ensureLoaded();

    final remoteMap = _decodeBackupPayload(backupJsonPayload);
    final localJson = await _backupRepository.exportAllToJson();
    final localMap = _decodeBackupPayload(localJson);

    final now = _clock().toUtc();
    final remoteUpdatedAt =
        DateTime.tryParse(remoteMap['exportedAt'] as String? ?? '')?.toUtc() ??
            now;
    final localUpdatedAt =
        DateTime.tryParse(localMap['exportedAt'] as String? ?? '')?.toUtc() ??
            now;

    final detected = <SyncConflict>[];
    for (final key in _mergeableListKeys) {
      final localList = _asListOfMaps(localMap[key]);
      final remoteList = _asListOfMaps(remoteMap[key]);
      final localCanonical = jsonEncode(localList);
      final remoteCanonical = jsonEncode(remoteList);
      if (localCanonical == remoteCanonical) continue;

      detected.add(
        SyncConflict(
          id: 'conflict_$key',
          entityType: key,
          entityId: 'collection:$key',
          localSummary: '${localList.length} local record(s)',
          remoteSummary: '${remoteList.length} remote record(s)',
          localUpdatedAt: localUpdatedAt,
          remoteUpdatedAt: remoteUpdatedAt,
          resolved: false,
        ),
      );
    }

    if (detected.isEmpty) {
      final unresolved = _unresolvedCount;
      final nextState = unresolved > 0
          ? SyncState.conflict
          : (_config.enabled ? SyncState.synced : SyncState.offlineOnly);
      final status = _status.copyWith(
        state: nextState,
        pendingChangesCount: unresolved,
        unresolvedConflictsCount: unresolved,
        lastMessage: unresolved > 0
            ? '$unresolved unresolved conflict(s) still pending.'
            : 'Remote snapshot matches local data.',
      );
      _emitStatus(status);
      return;
    }

    await _writeRaw(_remoteSnapshotKey, backupJsonPayload);

    final byId = <String, SyncConflict>{
      for (final existing in _conflicts) existing.id: existing,
    };
    for (final conflict in detected) {
      byId[conflict.id] = conflict;
    }
    _conflicts = List<SyncConflict>.unmodifiable(byId.values);
    await _persistConflicts();

    final unresolvedCount = _unresolvedCount;
    _emitStatus(
      SyncStatus(
        state: SyncState.conflict,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: unresolvedCount,
        unresolvedConflictsCount: unresolvedCount,
        lastMessage: 'Detected $unresolvedCount snapshot conflict(s).',
      ),
    );
  }

  @override
  Future<void> resolveConflict(
    String conflictId,
    SyncResolutionStrategy strategy,
  ) async {
    await _ensureLoaded();

    final index = _conflicts.indexWhere((c) => c.id == conflictId);
    if (index < 0) {
      throw StateError('Unknown sync conflict id: $conflictId');
    }

    final target = _conflicts[index];
    final remotePayload = await _readRaw(_remoteSnapshotKey);

    if (remotePayload != null && strategy != SyncResolutionStrategy.keepLocal) {
      if (strategy == SyncResolutionStrategy.keepRemote) {
        final localMap =
            _decodeBackupPayload(await _backupRepository.exportAllToJson());
        final remoteMap = _decodeBackupPayload(remotePayload);
        final updated = Map<String, dynamic>.from(localMap);
        updated[target.entityType] = _asListOfMaps(remoteMap[target.entityType]);
        await _backupRepository.importFromJson(jsonEncode(updated));
      } else if (strategy == SyncResolutionStrategy.mergeNewest) {
        final localMap =
            _decodeBackupPayload(await _backupRepository.exportAllToJson());
        final remoteMap = _decodeBackupPayload(remotePayload);
        final merged = Map<String, dynamic>.from(localMap);
        merged[target.entityType] = _mergeCollectionNewest(
          _asListOfMaps(localMap[target.entityType]),
          _asListOfMaps(remoteMap[target.entityType]),
        );
        await _backupRepository.importFromJson(jsonEncode(merged));
      }
    }

    final updatedConflicts = List<SyncConflict>.from(_conflicts);
    updatedConflicts[index] = target.copyWith(resolved: true);
    _conflicts = List<SyncConflict>.unmodifiable(updatedConflicts);
    await _persistConflicts();

    final unresolvedCount = _unresolvedCount;
    if (unresolvedCount == 0) {
      await _deleteKey(_remoteSnapshotKey);
    }

    final SyncState nextState;
    if (unresolvedCount > 0) {
      nextState = SyncState.conflict;
    } else if (_config.enabled) {
      nextState = SyncState.idle;
    } else {
      nextState = SyncState.offlineOnly;
    }

    _emitStatus(
      SyncStatus(
        state: nextState,
        config: _config,
        cursor: _cursor,
        pendingChangesCount: unresolvedCount,
        unresolvedConflictsCount: unresolvedCount,
        lastMessage:
            'Resolved ${target.entityType} using ${strategy.displayName}.',
      ),
    );
  }

  @override
  Future<void> disconnect() async {
    await _ensureLoaded();

    _config = CloudSyncConfig.offlineDefault;
    _cursor = null;
    _conflicts = const [];

    await _deleteKey(_configKey);
    await _deleteKey(_cursorKey);
    await _deleteKey(_conflictsKey);
    await _deleteKey(_remoteSnapshotKey);

    _emitConflicts();
    _emitStatus(
      const SyncStatus(
        state: SyncState.offlineOnly,
        config: CloudSyncConfig.offlineDefault,
        pendingChangesCount: 0,
        unresolvedConflictsCount: 0,
        lastMessage: 'Disconnected from cloud sync.',
      ),
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    final inFlight = _loadFuture;
    if (inFlight != null) {
      try {
        await inFlight;
      } catch (_) {
        // Ignore errors from in-flight hydration during teardown.
      }
    }
    if (!_statusController.isClosed) {
      await _statusController.close();
    }
    if (!_conflictsController.isClosed) {
      await _conflictsController.close();
    }
  }

  int get _unresolvedCount => _conflicts.where((c) => !c.resolved).length;

  Future<void> _ensureLoaded() {
    if (_loaded || _disposed) return Future<void>.value();
    final existing = _loadFuture;
    if (existing != null) return existing;

    final future = _hydrateFromDb();
    _loadFuture = future;
    return future;
  }

  Future<void> _hydrateFromDb() async {
    try {
      final configJson = await _readJson(_configKey);
      if (_disposed) return;
      if (configJson is Map<String, dynamic>) {
        _config = CloudSyncConfig.fromJson(configJson);
      }

      final cursorJson = await _readJson(_cursorKey);
      if (_disposed) return;
      if (cursorJson is Map<String, dynamic>) {
        _cursor = SyncCursor.fromJson(cursorJson);
      }

      final seqJson = await _readJson(_sequenceKey);
      if (_disposed) return;
      if (seqJson is Map<String, dynamic>) {
        _sequence = (seqJson['sequence'] as num?)?.toInt() ?? 0;
      }

      final conflictsJson = await _readJson(_conflictsKey);
      if (_disposed) return;
      if (conflictsJson is List) {
        _conflicts = List<SyncConflict>.unmodifiable(
          conflictsJson
              .whereType<Map<String, dynamic>>()
              .map(SyncConflict.fromJson),
        );
      }

      final unresolvedCount = _unresolvedCount;
      final SyncState initialState;
      if (unresolvedCount > 0) {
        initialState = SyncState.conflict;
      } else if (!_config.enabled) {
        initialState = SyncState.offlineOnly;
      } else if (_cursor != null) {
        initialState = SyncState.synced;
      } else {
        initialState = SyncState.idle;
      }

      _loaded = true;
      _emitConflicts();
      _emitStatus(
        SyncStatus(
          state: initialState,
          config: _config,
          cursor: _cursor,
          pendingChangesCount: unresolvedCount,
          unresolvedConflictsCount: unresolvedCount,
        ),
      );
    } catch (_) {
      if (_disposed) return;
      rethrow;
    } finally {
      _loadFuture = null;
    }
  }

  void _emitStatus(SyncStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  void _emitConflicts() {
    if (!_conflictsController.isClosed) {
      _conflictsController.add(_conflicts);
    }
  }

  Future<void> _persistConflicts() async {
    await _writeJson(
      _conflictsKey,
      [for (final c in _conflicts) c.toJson()],
    );
    _emitConflicts();
  }

  Future<String?> _readRaw(String key) async {
    final row = await (_db.select(_db.syncMetadataTable)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.valueJson;
  }

  Future<Object?> _readJson(String key) async {
    final raw = await _readRaw(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeRaw(String key, String rawJson) async {
    await _db.into(_db.syncMetadataTable).insertOnConflictUpdate(
          SyncMetadataTableCompanion.insert(
            key: key,
            valueJson: rawJson,
            updatedAtMs: _clock().toUtc().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> _writeJson(String key, Object value) async {
    await _writeRaw(key, jsonEncode(value));
  }

  Future<void> _deleteKey(String key) async {
    await (_db.delete(_db.syncMetadataTable)..where((t) => t.key.equals(key)))
        .go();
  }

  static void _validateProjectUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException(
        'Cloud sync project URL must be a valid HTTPS URL.',
      );
    }
  }

  static Map<String, dynamic> _decodeBackupPayload(String jsonPayload) {
    final decoded = jsonDecode(jsonPayload);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Snapshot payload must be a JSON object.');
    }
    final version = (decoded['backupVersion'] as num?)?.toInt();
    if (version == null ||
        version < 1 ||
        version > JsonBackupRepository.currentBackupVersion) {
      throw FormatException('Unsupported snapshot backup version: $version');
    }
    return decoded;
  }

  static List<Map<String, dynamic>> _asListOfMaps(Object? raw) {
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  static List<Map<String, dynamic>> _mergeCollectionNewest(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
  ) {
    final merged = <String, Map<String, dynamic>>{};

    for (final item in local) {
      final key = _itemKey(item);
      if (key == null) continue;
      merged[key] = item;
    }

    for (final item in remote) {
      final key = _itemKey(item);
      if (key == null) continue;
      final existing = merged[key];
      if (existing == null || _itemTimestamp(item) >= _itemTimestamp(existing)) {
        merged[key] = item;
      }
    }

    return merged.values.toList(growable: false);
  }

  static String? _itemKey(Map<String, dynamic> item) {
    final id = item['id'];
    if (id is String && id.isNotEmpty) return id;
    final dayKey = item['dayKey'];
    if (dayKey is String && dayKey.isNotEmpty) return dayKey;
    return null;
  }

  static int _itemTimestamp(Map<String, dynamic> item) {
    const candidateKeys = [
      'updatedAtMs',
      'endedAtMs',
      'completedAtMs',
      'syncedAtMs',
      'loggedAtMs',
      'capturedAtMs',
      'startedAtMs',
      'createdAtMs',
      'dateMs',
    ];
    for (final key in candidateKeys) {
      final value = item[key];
      if (value is num) return value.toInt();
    }
    return 0;
  }
}
