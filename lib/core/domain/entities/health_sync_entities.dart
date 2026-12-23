/// Source platform for health and readiness metrics.
enum HealthPlatform {
  appleHealth('Apple Health'),
  healthConnect('Health Connect'),
  manualOnly('Manual Only');

  const HealthPlatform(this.displayName);
  final String displayName;
}

/// Current authorization status for health platform integration.
enum HealthPermissionState {
  unavailable,
  notRequested,
  granted,
  denied,
}

/// Nightly sleep duration and stage breakdown stored in hours and percentage.
class SleepSummary {
  const SleepSummary({
    required this.totalHours,
    this.deepHours,
    this.remHours,
    this.efficiencyPercent,
  });

  final double totalHours;
  final double? deepHours;
  final double? remHours;
  final double? efficiencyPercent;

  SleepSummary copyWith({
    double? totalHours,
    double? deepHours,
    bool clearDeepHours = false,
    double? remHours,
    bool clearRemHours = false,
    double? efficiencyPercent,
    bool clearEfficiencyPercent = false,
  }) {
    return SleepSummary(
      totalHours: totalHours ?? this.totalHours,
      deepHours: clearDeepHours ? null : (deepHours ?? this.deepHours),
      remHours: clearRemHours ? null : (remHours ?? this.remHours),
      efficiencyPercent: clearEfficiencyPercent
          ? null
          : (efficiencyPercent ?? this.efficiencyPercent),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SleepSummary &&
          runtimeType == other.runtimeType &&
          totalHours == other.totalHours &&
          deepHours == other.deepHours &&
          remHours == other.remHours &&
          efficiencyPercent == other.efficiencyPercent;

  @override
  int get hashCode =>
      Object.hash(totalHours, deepHours, remHours, efficiencyPercent);
}

/// Heart rate variability (RMSSD) reading stored canonically in milliseconds.
class HrvReading {
  const HrvReading({
    required this.rmssdMs,
    required this.recordedAt,
  });

  final double rmssdMs;
  final DateTime recordedAt;

  HrvReading copyWith({
    double? rmssdMs,
    DateTime? recordedAt,
  }) {
    return HrvReading(
      rmssdMs: rmssdMs ?? this.rmssdMs,
      recordedAt: recordedAt ?? this.recordedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HrvReading &&
          runtimeType == other.runtimeType &&
          rmssdMs == other.rmssdMs &&
          recordedAt == other.recordedAt;

  @override
  int get hashCode => Object.hash(rmssdMs, recordedAt);
}

/// Daily recovery and readiness snapshot aggregating sleep, HRV, RHR, and activity.
///
/// **Canonical storage rule:** sleep is `hours`, HRV is `ms`, resting HR is
/// `bpm`, and active energy is `kcal`.
class HealthReadinessSnapshot {
  const HealthReadinessSnapshot({
    required this.id,
    required this.date,
    this.sleep,
    this.hrv,
    this.restingHeartRateBpm,
    this.steps,
    this.activeEnergyKcal,
    required this.source,
    required this.syncedAt,
  });

  final String id;

  /// Canonical UTC midnight representing the snapshot day.
  final DateTime date;
  final SleepSummary? sleep;
  final HrvReading? hrv;
  final int? restingHeartRateBpm;
  final int? steps;
  final double? activeEnergyKcal;
  final HealthPlatform source;
  final DateTime syncedAt;

  HealthReadinessSnapshot copyWith({
    String? id,
    DateTime? date,
    SleepSummary? sleep,
    bool clearSleep = false,
    HrvReading? hrv,
    bool clearHrv = false,
    int? restingHeartRateBpm,
    bool clearRestingHeartRateBpm = false,
    int? steps,
    bool clearSteps = false,
    double? activeEnergyKcal,
    bool clearActiveEnergyKcal = false,
    HealthPlatform? source,
    DateTime? syncedAt,
  }) {
    return HealthReadinessSnapshot(
      id: id ?? this.id,
      date: date ?? this.date,
      sleep: clearSleep ? null : (sleep ?? this.sleep),
      hrv: clearHrv ? null : (hrv ?? this.hrv),
      restingHeartRateBpm: clearRestingHeartRateBpm
          ? null
          : (restingHeartRateBpm ?? this.restingHeartRateBpm),
      steps: clearSteps ? null : (steps ?? this.steps),
      activeEnergyKcal: clearActiveEnergyKcal
          ? null
          : (activeEnergyKcal ?? this.activeEnergyKcal),
      source: source ?? this.source,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HealthReadinessSnapshot &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          date == other.date &&
          sleep == other.sleep &&
          hrv == other.hrv &&
          restingHeartRateBpm == other.restingHeartRateBpm &&
          steps == other.steps &&
          activeEnergyKcal == other.activeEnergyKcal &&
          source == other.source &&
          syncedAt == other.syncedAt;

  @override
  int get hashCode => Object.hash(
        id,
        date,
        sleep,
        hrv,
        restingHeartRateBpm,
        steps,
        activeEnergyKcal,
        source,
        syncedAt,
      );
}

/// Live connection and permission state reported by `HealthSyncService`.
class HealthSyncStatus {
  const HealthSyncStatus({
    required this.platform,
    required this.permissionState,
    this.lastSyncedAt,
    this.lastError,
  });

  final HealthPlatform platform;
  final HealthPermissionState permissionState;
  final DateTime? lastSyncedAt;
  final String? lastError;

  HealthSyncStatus copyWith({
    HealthPlatform? platform,
    HealthPermissionState? permissionState,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    String? lastError,
    bool clearLastError = false,
  }) {
    return HealthSyncStatus(
      platform: platform ?? this.platform,
      permissionState: permissionState ?? this.permissionState,
      lastSyncedAt:
          clearLastSyncedAt ? null : (lastSyncedAt ?? this.lastSyncedAt),
      lastError: clearLastError ? null : (lastError ?? this.lastError),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HealthSyncStatus &&
          runtimeType == other.runtimeType &&
          platform == other.platform &&
          permissionState == other.permissionState &&
          lastSyncedAt == other.lastSyncedAt &&
          lastError == other.lastError;

  @override
  int get hashCode =>
      Object.hash(platform, permissionState, lastSyncedAt, lastError);
}
