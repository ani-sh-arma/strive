import '../data/data_layer_bundle.dart';
import '../domain/entities/cloud_sync_entities.dart';

/// Connection configuration for the pluggable Supabase cloud-sync backend seam.
class SupabaseConnectionConfig {
  const SupabaseConnectionConfig({
    required this.projectUrl,
    required this.anonKey,
    this.userEmail,
    this.autoSyncOnFinish = false,
  });

  final String projectUrl;
  final String anonKey;
  final String? userEmail;
  final bool autoSyncOnFinish;

  /// Converts this connection config into the persistence-agnostic
  /// [CloudSyncConfig] contract consumed by [CloudSyncAdapter].
  CloudSyncConfig toCloudSyncConfig({bool enabled = true}) {
    return CloudSyncConfig(
      enabled: enabled,
      backendName: 'Supabase',
      projectUrl: projectUrl,
      userEmail: userEmail,
      autoSyncOnFinish: autoSyncOnFinish,
    );
  }
}

/// Pluggable Supabase-ready [DataLayerBundle] factory following the 1-line swap
/// blueprint in `phase2_handoff.md` Section 5.
///
/// Swap `DataLayerBundle.openLocal()` in `lib/main.dart` with
/// `SupabaseDataLayerBundle.open(config: ...)` to attach a Supabase backend
/// configuration with zero changes to domain, repository, provider, or UI code.
///
/// Today this wraps the offline-first Drift/SQLite bundle and pre-configures
/// its [CloudSyncAdapter] so local persistence remains authoritative until a
/// live Supabase transport client is linked.
class SupabaseDataLayerBundle {
  const SupabaseDataLayerBundle._();

  /// Opens the persistent local offline-first bundle pre-configured for
  /// Supabase cloud sync.
  static Future<DataLayerBundle> open({
    required SupabaseConnectionConfig config,
  }) async {
    final bundle = await DataLayerBundle.openLocal();
    try {
      await bundle.cloudSyncAdapter.configure(config.toCloudSyncConfig());
      return bundle;
    } catch (_) {
      await bundle.dispose();
      rethrow;
    }
  }

  /// Creates an isolated in-memory bundle pre-configured for Supabase cloud
  /// sync (used in unit/integration tests for the 1-line swap contract).
  static Future<DataLayerBundle> openInMemory({
    required SupabaseConnectionConfig config,
  }) async {
    final bundle = await DataLayerBundle.openInMemory();
    try {
      await bundle.cloudSyncAdapter.configure(config.toCloudSyncConfig());
      return bundle;
    } catch (_) {
      await bundle.dispose();
      rethrow;
    }
  }
}
