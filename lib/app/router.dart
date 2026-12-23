import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/domain/entities/anatomy_entities.dart';
import '../core/domain/entities/preferences_entities.dart';
import '../features/body_map/body_map_view.dart';
import '../features/body_metrics/body_metrics_screen.dart';
import '../features/cardio/cardio_screen.dart';
import '../features/exercises/exercise_detail_screen.dart';
import '../features/exercises/exercise_library_screen.dart';
import '../features/gamification/audit_screen.dart';
import '../features/gamification/profile_screen.dart';
import '../features/health/health_hub_screen.dart';
import '../features/mobility/mobility_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/sharing/share_and_export_screen.dart';
import '../features/today/today_screen.dart';
import '../features/workout/active_workout_screen.dart';
import '../features/workout/routine_builder_screen.dart';
import '../features/workout/train_screen.dart';
import 'providers/app_providers.dart';
import 'theme/app_colors.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/today',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _StriveShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/today',
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/body-map',
                builder: (context, state) => const BodyMapRoutePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/train',
                builder: (context, state) => const TrainScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/audit',
                builder: (context, state) => const AuditScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/workout/active',
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ActiveWorkoutScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(curved),
              child: FadeTransition(opacity: curved, child: child),
            );
          },
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/routines/builder',
        builder: (context, state) {
          final routineId = state.uri.queryParameters['id'];
          return RoutineBuilderScreen(routineId: routineId);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/exercises',
        builder: (context, state) {
          final muscleGroupId = state.uri.queryParameters['group'];
          final subMuscleId = state.uri.queryParameters['sub'];
          return ExerciseLibraryScreen(
            initialMuscleGroupId: muscleGroupId,
            initialSubMuscleId: subMuscleId,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/exercises/:id',
        builder: (context, state) => ExerciseDetailScreen(
          exerciseId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/health',
        builder: (context, state) => const HealthHubScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/health/nutrition',
        builder: (context, state) => const NutritionScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/health/body-metrics',
        builder: (context, state) => const BodyMetricsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/health/cardio',
        builder: (context, state) => const CardioScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/mobility',
        builder: (context, state) => const MobilityScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/share',
        builder: (context, state) => const ShareAndExportScreen(),
      ),
    ],
  );
});

class _StriveShellScaffold extends ConsumerWidget {
  const _StriveShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zeroSubMuscleCount = ref.watch(
      subMuscleStatsProvider.select(
        (map) => map.values
            .where((s) => s.effectiveWeeklySets <= 0.001)
            .length,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceBase,
          border: Border(
            top: BorderSide(color: AppColors.borderSubtle, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Today',
            ),
            const NavigationDestination(
              icon: Icon(Icons.accessibility_new_outlined),
              selectedIcon: Icon(Icons.accessibility_new_rounded),
              label: 'Body Map',
            ),
            const NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center_rounded),
              label: 'Train',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: zeroSubMuscleCount > 0,
                backgroundColor: AppColors.accentAmber,
                textColor: AppColors.oledBackground,
                label: Text(
                  zeroSubMuscleCount.toString(),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Icon(Icons.checklist_rounded),
              ),
              selectedIcon: Badge(
                isLabelVisible: zeroSubMuscleCount > 0,
                backgroundColor: AppColors.accentAmber,
                textColor: AppColors.oledBackground,
                label: Text(
                  zeroSubMuscleCount.toString(),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Icon(Icons.fact_check_rounded),
              ),
              label: 'Audit',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin wrapper connecting Riverpod state to the standalone [BodyMapView].
class BodyMapRoutePage extends ConsumerWidget {
  const BodyMapRoutePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muscleGroups = ref.watch(muscleGroupsProvider).valueOrNull ?? const [];
    final subMuscles = ref.watch(subMusclesProvider).valueOrNull ?? const [];
    final subStats = ref.watch(subMuscleStatsProvider);
    final groupStats = ref.watch(muscleGroupStatsProvider);
    final alerts = ref.watch(imbalanceAlertsProvider);
    final preferences = ref.watch(userPreferencesProvider).valueOrNull ??
        UserPreferences.defaults;
    final timeWindow = ref.watch(selectedTimeWindowProvider);
    final displayMode = ref.watch(selectedHeatmapModeProvider);
    final exercisesForSubMuscle = ref.watch(exercisesForSubMuscleProvider);

    return Scaffold(
      backgroundColor: AppColors.oledBackground,
      body: SafeArea(
        child: BodyMapView(
          muscleGroups: muscleGroups,
          subMuscles: subMuscles,
          subMuscleStats: subStats,
          muscleGroupStats: groupStats,
          imbalanceAlerts: alerts,
          preferences: preferences,
          timeWindow: timeWindow,
          displayMode: displayMode,
          exercisesForSubMuscle: exercisesForSubMuscle,
          onTimeWindowChanged: (window) {
            ref.read(selectedTimeWindowProvider.notifier).state = window;
          },
          onDisplayModeChanged: (mode) {
            ref.read(selectedHeatmapModeProvider.notifier).state = mode;
          },
          onQuickLogExercise: (Exercise exercise) async {
            await ref
                .read(activeWorkoutControllerProvider.notifier)
                .startWithExercise(exercise);
            if (context.mounted) {
              await context.push('/workout/active');
            }
          },
          onSharePhysique: () => context.push('/share'),
        ),
      ),
    );
  }
}
