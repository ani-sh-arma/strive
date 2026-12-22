/// Persistence-agnostic contract for portable offline backup and migration.
abstract interface class BackupRepository {
  /// Serializes all user-owned data (custom exercises, routines, sessions,
  /// sets, XP events, and preferences) to a versioned JSON document.
  Future<String> exportAllToJson();

  /// Restores user-owned data from a JSON document produced by [exportAllToJson].
  Future<void> importFromJson(String jsonPayload);
}
