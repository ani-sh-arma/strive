import '../domain/entities/cloud_sync_entities.dart';

/// Persistence-agnostic contract for optional multi-device cloud sync.
///
/// The default offline adapter stores sync metadata locally and supports
/// deterministic conflict detection and resolution against remote JSON
/// snapshots; a live backend (e.g., Supabase) implements the exact same
/// interface without touching domain or UI code.
abstract interface class CloudSyncAdapter {
  /// Reactive stream emitting the current [SyncStatus] immediately and on any
  /// state transition.
  Stream<SyncStatus> watchStatus();

  /// Returns the latest [SyncStatus].
  Future<SyncStatus> getStatus();

  /// Reactive stream emitting all tracked [SyncConflict] records.
  Stream<List<SyncConflict>> watchConflicts();

  /// Updates the cloud sync configuration (e.g., enabling a valid HTTPS URL).
  Future<void> configure(CloudSyncConfig config);

  /// Runs a sync cycle, advancing the [SyncCursor] when healthy or surfacing
  /// conflicts/errors cleanly.
  Future<SyncStatus> syncNow();

  /// Records a remote backup JSON payload to detect divergences against local
  /// state for offline conflict inspection and merge resolution.
  Future<void> recordRemoteSnapshotForMerge(String backupJsonPayload);

  /// Resolves the conflict identified by [conflictId] using [strategy].
  Future<void> resolveConflict(
    String conflictId,
    SyncResolutionStrategy strategy,
  );

  /// Disables cloud sync and resets configuration back to offline-only mode.
  Future<void> disconnect();
}
