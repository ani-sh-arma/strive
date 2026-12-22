import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/preferences_entities.dart';
import '../../repositories/preferences_repository.dart';

/// [PreferencesRepository] backed by `SharedPreferences` JSON storage with a
/// reactive broadcast stream, plus an in-memory mode for isolated unit tests.
class SharedPrefsPreferencesRepository implements PreferencesRepository {
  SharedPrefsPreferencesRepository(
    SharedPreferences prefs, {
    String storageKey = defaultStorageKey,
  })  : _prefs = prefs,
        _storageKey = storageKey,
        _current = _readFromPrefs(prefs, storageKey);

  /// Creates an in-memory repository without requiring platform channels.
  SharedPrefsPreferencesRepository.inMemory([
    UserPreferences initial = UserPreferences.defaults,
  ])  : _prefs = null,
        _storageKey = defaultStorageKey,
        _current = initial;

  static const String defaultStorageKey = 'myoforge.user_preferences.v1';

  final SharedPreferences? _prefs;
  final String _storageKey;
  final StreamController<UserPreferences> _controller =
      StreamController<UserPreferences>.broadcast();

  UserPreferences _current;
  bool _disposed = false;

  @override
  Stream<UserPreferences> watchPreferences() {
    return Stream<UserPreferences>.multi((controller) {
      controller.add(_current);
      final sub = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
      controller.onCancel = sub.cancel;
    }, isBroadcast: true);
  }

  @override
  Future<UserPreferences> getPreferences() async {
    final prefs = _prefs;
    if (prefs != null) {
      _current = _readFromPrefs(prefs, _storageKey);
    }
    return _current;
  }

  @override
  Future<void> updatePreferences(UserPreferences preferences) async {
    _current = preferences;
    final prefs = _prefs;
    if (prefs != null) {
      await prefs.setString(_storageKey, jsonEncode(preferences.toJson()));
    }
    if (!_disposed && !_controller.isClosed) {
      _controller.add(_current);
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _controller.close();
  }

  static UserPreferences _readFromPrefs(
    SharedPreferences prefs,
    String storageKey,
  ) {
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return UserPreferences.defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserPreferences.fromJson(decoded);
      }
      return UserPreferences.defaults;
    } catch (_) {
      return UserPreferences.defaults;
    }
  }
}
