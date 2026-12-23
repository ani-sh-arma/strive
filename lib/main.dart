import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app_brand.dart';
import 'app/providers/app_providers.dart';
import 'app/providers/phase3_providers.dart';
import 'app/providers/phase4_providers.dart';
import 'app/router.dart';
import 'app/theme/app_colors.dart';
import 'app/theme/app_theme.dart';
import 'core/data/data_layer_bundle.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.surfaceBase,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final bundle = await DataLayerBundle.openLocal();

  runApp(
    ProviderScope(
      overrides: [
        anatomyRepositoryProvider.overrideWithValue(bundle.anatomyRepository),
        workoutRepositoryProvider.overrideWithValue(bundle.workoutRepository),
        preferencesRepositoryProvider
            .overrideWithValue(bundle.preferencesRepository),
        gamificationRepositoryProvider
            .overrideWithValue(bundle.gamificationRepository),
        backupRepositoryProvider.overrideWithValue(bundle.backupRepository),
        nutritionRepositoryProvider
            .overrideWithValue(bundle.nutritionRepository),
        bodyMetricsRepositoryProvider
            .overrideWithValue(bundle.bodyMetricsRepository),
        cardioRepositoryProvider.overrideWithValue(bundle.cardioRepository),
        healthSyncServiceProvider.overrideWithValue(bundle.healthSyncService),
        mobilityRepositoryProvider.overrideWithValue(bundle.mobilityRepository),
        cloudSyncAdapterProvider.overrideWithValue(bundle.cloudSyncAdapter),
      ],
      child: const StriveApp(),
    ),
  );
}

class StriveApp extends ConsumerWidget {
  const StriveApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppBrand.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
