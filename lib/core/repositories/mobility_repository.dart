import '../domain/entities/mobility_entities.dart';

/// Persistence-agnostic contract for joint pain check-ins and completed
/// mobility/prehab drills.
abstract interface class MobilityRepository {
  /// Emits all joint check-ins ordered newest first.
  Stream<List<JointPainCheckIn>> watchJointCheckIns();

  /// Inserts or updates a [JointPainCheckIn].
  Future<void> upsertJointCheckIn(JointPainCheckIn checkIn);

  /// Deletes the joint check-in identified by [id].
  Future<void> deleteJointCheckIn(String id);

  /// Emits all completed mobility drills ordered newest first.
  Stream<List<MobilityDrillCompletion>> watchDrillCompletions();

  /// Records a completed mobility drill entry.
  Future<void> recordDrillCompletion(MobilityDrillCompletion completion);

  /// Deletes the drill completion identified by [id].
  Future<void> deleteDrillCompletion(String id);
}
