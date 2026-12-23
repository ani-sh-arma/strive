import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../domain/entities/health_sync_entities.dart';
import '../../domain/entities/workout_entities.dart';
import '../../repositories/health_sync_service.dart';
import '../database/app_database.dart';

/// Offline-first [HealthSyncService] backed by [HealthSnapshotsTable] and
/// [DailyActivitiesTable].
///
/// Detects the host platform (`appleHealth` on iOS, `healthConnect` on Android,
/// `manualOnly` on desktop/headless/test targets) and gracefully supports manual
/// readiness snapshots even when native platform SDK bridges are unavailable.
class LocalHealthSyncService implements HealthSyncService {
  LocalHealthSyncService(
    this._db, {
    HealthPlatform? platformOverride,
    this.onWorkoutPushed,
  }) : _platform = platformOverride ?? _detectPlatform() {
    _status = HealthSyncStatus(
      platform: _platform,
      permissionState: _platform == HealthPlatform.manualOnly
          ? HealthPermissionState.unavailable
          : HealthPermissionState.notRequested,
    );
  }

  final AppDatabase _db;
  final HealthPlatform _platform;

  /// Optional audit hook invoked when [pushWorkoutSession] succeeds locally.
  final void Function(WorkoutSession session)? onWorkoutPushed;

  final StreamController<HealthSyncStatus> _statusController =
      StreamController<HealthSyncStatus>.broadcast();
  late HealthSyncStatus _status;

  static HealthPlatform _detectPlatform() {
    try {
      if (Platform.isIOS) return HealthPlatform.appleHealth;
      if (Platform.isAndroid) return HealthPlatform.healthConnect;
    } catch (_) {
      // Headless or web environments fall back cleanly to manual-only mode.
    }
    return HealthPlatform.manualOnly;
  }

  static DateTime _utcMidnight(DateTime day) {
    final u = day.toUtc();
    return DateTime.utc(u.year, u.month, u.day);
  }

  static String _utcDayKey(DateTime day) {
    final u = day.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  HealthPlatform get platform => _platform;

  @override
  Future<bool> isAvailable() async {
    return _platform != HealthPlatform.manualOnly;
  }

  @override
  Future<HealthSyncStatus> getStatus() async => _status;

  @override
  Stream<HealthSyncStatus> watchSyncStatus() {
    return Stream<HealthSyncStatus>.multi((controller) {
      controller.add(_status);
      final sub = _statusController.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = sub.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<bool> requestPermissions() async {
    if (_platform == HealthPlatform.manualOnly) {
      _updateStatus(
        _status.copyWith(
          permissionState: HealthPermissionState.unavailable,
          lastError: 'Native health sync is unavailable on this platform.',
        ),
      );
      return false;
    }

    // Native HealthKit / Health Connect bridges are not linked yet; surface
    // graceful unavailable status instead of crashing.
    _updateStatus(
      _status.copyWith(
        permissionState: HealthPermissionState.unavailable,
        lastError:
            '${_platform.displayName} native bridge not configured; manual logging is active.',
      ),
    );
    return false;
  }

  @override
  Future<HealthReadinessSnapshot?> pullLatestMetrics({DateTime? date}) async {
    final HealthSnapshotRow? row;
    if (date != null) {
      final dateMs = _utcMidnight(date).millisecondsSinceEpoch;
      row = await (_db.select(_db.healthSnapshotsTable)
            ..where((t) => t.dateMs.equals(dateMs))
            ..orderBy([(t) => OrderingTerm.desc(t.syncedAtMs)])
            ..limit(1))
          .getSingleOrNull();
    } else {
      row = await (_db.select(_db.healthSnapshotsTable)
            ..orderBy([
              (t) => OrderingTerm.desc(t.dateMs),
              (t) => OrderingTerm.desc(t.syncedAtMs),
            ])
            ..limit(1))
          .getSingleOrNull();
    }

    if (row == null) return null;
    final snapshot = _mapRow(row);
    _updateStatus(
      _status.copyWith(
        lastSyncedAt: snapshot.syncedAt,
        clearLastError: true,
      ),
    );
    return snapshot;
  }

  @override
  Future<void> saveManualSnapshot(HealthReadinessSnapshot snapshot) async {
    final normalizedDate = _utcMidnight(snapshot.date);
    final syncedAtUtc = snapshot.syncedAt.toUtc();

    await _db.transaction(() async {
      await _db.into(_db.healthSnapshotsTable).insertOnConflictUpdate(
            HealthSnapshotsTableCompanion.insert(
              id: snapshot.id,
              dateMs: normalizedDate.millisecondsSinceEpoch,
              sleepTotalHours: Value(snapshot.sleep?.totalHours),
              sleepDeepHours: Value(snapshot.sleep?.deepHours),
              sleepRemHours: Value(snapshot.sleep?.remHours),
              sleepEfficiencyPercent: Value(snapshot.sleep?.efficiencyPercent),
              hrvRmssdMs: Value(snapshot.hrv?.rmssdMs),
              hrvRecordedAtMs: Value(
                snapshot.hrv?.recordedAt.toUtc().millisecondsSinceEpoch,
              ),
              restingHeartRateBpm: Value(snapshot.restingHeartRateBpm),
              steps: Value(snapshot.steps),
              activeEnergyKcal: Value(snapshot.activeEnergyKcal),
              source: snapshot.source.name,
              syncedAtMs: syncedAtUtc.millisecondsSinceEpoch,
            ),
          );

      // Keep DailyActivitiesTable aligned when snapshot carries step or energy data.
      if (snapshot.steps != null || snapshot.activeEnergyKcal != null) {
        final dayKey = _utcDayKey(normalizedDate);
        final existing = await (_db.select(_db.dailyActivitiesTable)
              ..where((t) => t.dayKey.equals(dayKey)))
            .getSingleOrNull();
        await _db.into(_db.dailyActivitiesTable).insertOnConflictUpdate(
              DailyActivitiesTableCompanion.insert(
                dayKey: dayKey,
                dateMs: normalizedDate.millisecondsSinceEpoch,
                steps: Value(snapshot.steps ?? existing?.steps ?? 0),
                activeCaloriesKcal: Value(
                  snapshot.activeEnergyKcal ??
                      existing?.activeCaloriesKcal ??
                      0.0,
                ),
                stepGoal: Value(existing?.stepGoal ?? 10000),
                source: Value(snapshot.source.name),
              ),
            );
      }
    });

    _updateStatus(
      _status.copyWith(
        lastSyncedAt: syncedAtUtc,
        clearLastError: true,
      ),
    );
  }

  @override
  Stream<List<HealthReadinessSnapshot>> watchSnapshots() {
    return (_db.select(_db.healthSnapshotsTable)
          ..orderBy([
            (t) => OrderingTerm.desc(t.dateMs),
            (t) => OrderingTerm.desc(t.syncedAtMs),
          ]))
        .watch()
        .map((rows) => rows.map(_mapRow).toList(growable: false));
  }

  @override
  Future<bool> pushWorkoutSession(WorkoutSession session) async {
    onWorkoutPushed?.call(session);
    // Offline-first implementation has no remote health store yet.
    return _status.permissionState == HealthPermissionState.granted;
  }

  void _updateStatus(HealthSyncStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  Future<void> dispose() async {
    if (!_statusController.isClosed) {
      await _statusController.close();
    }
  }

  static HealthReadinessSnapshot _mapRow(HealthSnapshotRow row) {
    final sleep = row.sleepTotalHours == null
        ? null
        : SleepSummary(
            totalHours: row.sleepTotalHours!,
            deepHours: row.sleepDeepHours,
            remHours: row.sleepRemHours,
            efficiencyPercent: row.sleepEfficiencyPercent,
          );
    final hrv = (row.hrvRmssdMs == null || row.hrvRecordedAtMs == null)
        ? null
        : HrvReading(
            rmssdMs: row.hrvRmssdMs!,
            recordedAt: DateTime.fromMillisecondsSinceEpoch(
              row.hrvRecordedAtMs!,
              isUtc: true,
            ),
          );

    return HealthReadinessSnapshot(
      id: row.id,
      date: DateTime.fromMillisecondsSinceEpoch(row.dateMs, isUtc: true),
      sleep: sleep,
      hrv: hrv,
      restingHeartRateBpm: row.restingHeartRateBpm,
      steps: row.steps,
      activeEnergyKcal: row.activeEnergyKcal,
      source: _parsePlatform(row.source),
      syncedAt:
          DateTime.fromMillisecondsSinceEpoch(row.syncedAtMs, isUtc: true),
    );
  }

  static HealthPlatform _parsePlatform(String raw) {
    for (final value in HealthPlatform.values) {
      if (value.name == raw) return value;
    }
    return HealthPlatform.manualOnly;
  }
}
