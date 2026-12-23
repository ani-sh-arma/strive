import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/entities/cloud_sync_entities.dart';
import '../../core/domain/entities/mobility_entities.dart';
import '../../core/repositories/cloud_sync_adapter.dart';
import '../../core/repositories/mobility_repository.dart';

// -----------------------------------------------------------------------------
// Phase 4 Repository & Service Providers (overridden at root in main.dart)
// -----------------------------------------------------------------------------
final mobilityRepositoryProvider = Provider<MobilityRepository>((ref) {
  throw UnimplementedError(
    'mobilityRepositoryProvider must be overridden inside ProviderScope.',
  );
});

final cloudSyncAdapterProvider = Provider<CloudSyncAdapter>((ref) {
  throw UnimplementedError(
    'cloudSyncAdapterProvider must be overridden inside ProviderScope.',
  );
});

// -----------------------------------------------------------------------------
// Reactive Phase 4 Stream Providers
// -----------------------------------------------------------------------------
final jointPainCheckInsProvider = StreamProvider<List<JointPainCheckIn>>((ref) {
  return ref.watch(mobilityRepositoryProvider).watchJointCheckIns();
});

final mobilityDrillCompletionsProvider =
    StreamProvider<List<MobilityDrillCompletion>>((ref) {
  return ref.watch(mobilityRepositoryProvider).watchDrillCompletions();
});

final cloudSyncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(cloudSyncAdapterProvider).watchStatus();
});

final cloudSyncConflictsProvider = StreamProvider<List<SyncConflict>>((ref) {
  return ref.watch(cloudSyncAdapterProvider).watchConflicts();
});
