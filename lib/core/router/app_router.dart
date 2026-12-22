import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_navigation_shell.dart';
import 'package:istiqamati/features/adhkar/presentation/adhkar_screen.dart';
import 'package:istiqamati/features/backup/presentation/backup_screen.dart';
import 'package:istiqamati/features/calendar/presentation/calendar_screen.dart';
import 'package:istiqamati/features/hadith/presentation/library_screen.dart';
import 'package:istiqamati/features/home/presentation/home_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/islamic_history_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/names_of_allah_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/nearby_map_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/tools_screen.dart';
import 'package:istiqamati/features/quran/presentation/quran_screen.dart';
import 'package:istiqamati/features/routines/presentation/routines_screen.dart';
import 'package:istiqamati/features/settings/presentation/pack_manager_screen.dart';
import 'package:istiqamati/features/settings/presentation/settings_screen.dart';
import 'package:istiqamati/features/settings/presentation/support_screen.dart';

/// Canonical route paths across Istiqamati.
abstract final class AppRoutes {
  static const String home = '/home';
  static const String settings = '/home/settings';
  static const String backup = '/home/settings/backup';
  static const String packManager = '/home/settings/packs';
  static const String support = '/home/settings/support';

  static const String quran = '/quran';
  static const String routines = '/routines';

  static const String library = '/library';
  static const String adhkar = '/library/adhkar';
  static const String namesOfAllah = '/library/names';
  static const String history = '/library/history';

  static const String tools = '/tools';
  static const String qibla = '/tools/qibla';
  static const String map = '/tools/map';
  static const String calendar = '/tools/calendar';
}

/// Riverpod provider exposing the app's [GoRouter] instance.
///
/// Navigator keys are created per provider lifecycle so isolated widget tests
/// mounting fresh [ProviderScope] trees never collide on duplicate GlobalKeys.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'homeBranch');
  final quranNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'quranBranch');
  final routinesNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'routinesBranch');
  final libraryNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'libraryBranch');
  final toolsNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'toolsBranch');

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      if (state.uri.path == '/') {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          // Tab 0: Home + full-screen Settings flow
          StatefulShellBranch(
            navigatorKey: homeNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'settings',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const SettingsScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'backup',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const BackupScreen(),
                      ),
                      GoRoute(
                        path: 'packs',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const PackManagerScreen(),
                      ),
                      GoRoute(
                        path: 'support',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => const SupportScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Tab 1: Quran
          StatefulShellBranch(
            navigatorKey: quranNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const QuranScreen(),
              ),
            ],
          ),

          // Tab 2: Routines
          StatefulShellBranch(
            navigatorKey: routinesNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.routines,
                builder: (context, state) => const RoutinesScreen(),
              ),
            ],
          ),

          // Tab 3: Library + nested Knowledge & Adhkar routes
          StatefulShellBranch(
            navigatorKey: libraryNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) => const LibraryScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'adhkar',
                    builder: (context, state) => const AdhkarScreen(),
                  ),
                  GoRoute(
                    path: 'names',
                    builder: (context, state) => const NamesOfAllahScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const IslamicHistoryScreen(),
                  ),
                ],
              ),
            ],
          ),

          // Tab 4: Tools + nested Qibla, Map & Calendar routes
          StatefulShellBranch(
            navigatorKey: toolsNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.tools,
                builder: (context, state) => const ToolsScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'qibla',
                    builder: (context, state) => const QiblaScreen(),
                  ),
                  GoRoute(
                    path: 'map',
                    builder: (context, state) => const NearbyMapScreen(),
                  ),
                  GoRoute(
                    path: 'calendar',
                    builder: (context, state) => const CalendarScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
