import '../domain/entities/preferences_entities.dart';

/// Persistence-agnostic contract for user measurement and display preferences.
abstract interface class PreferencesRepository {
  Stream<UserPreferences> watchPreferences();

  Future<UserPreferences> getPreferences();

  Future<void> updatePreferences(UserPreferences preferences);
}
