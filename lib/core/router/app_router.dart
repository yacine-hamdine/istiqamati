import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:istiqamati/core/router/app_navigation_shell.dart';
import 'package:istiqamati/features/adhkar/presentation/adhkar_screen.dart';
import 'package:istiqamati/features/backup/presentation/backup_screen.dart';
import 'package:istiqamati/features/calendar/presentation/calendar_screen.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_book_screen.dart';
import 'package:istiqamati/features/hadith/presentation/hadith_chapter_screen.dart';
import 'package:istiqamati/features/home/presentation/home_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/islamic_history_screen.dart';
import 'package:istiqamati/features/knowledge/presentation/names_of_allah_screen.dart';
import 'package:istiqamati/features/library/presentation/library_screen.dart';
import 'package:istiqamati/features/packs/presentation/pack_manager_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/nearby_map_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/qibla_screen.dart';
import 'package:istiqamati/features/qibla_map/presentation/tools_screen.dart';
import 'package:istiqamati/features/quran/presentation/quran_reader_screen.dart';
import 'package:istiqamati/features/quran/presentation/quran_screen.dart';
import 'package:istiqamati/features/routines/presentation/routines_screen.dart';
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
  static const String quranReader = '/quran/read/:surah';

  static String quranReaderPath(
    int surah, {
    int? ayah,
    String? script,
  }) {
    final params = <String, String>{};
    if (ayah != null) params['ayah'] = '$ayah';
    if (script != null) params['script'] = script;
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}').join('&')}';
    return '/quran/read/$surah$query';
  }
  static const String routines = '/routines';

  static const String library = '/library';
  static const String adhkar = '/library/adhkar';
  static const String namesOfAllah = '/library/names';
  static const String history = '/library/history';

  static String hadithBook(String bookKey) => '/library/hadith/$bookKey';

  static String hadithChapter(
    String bookKey,
    String chapterNumber, {
    String? title,
  }) {
    final safeChapter = chapterNumber.trim().isEmpty ? '1' : chapterNumber;
    final encodedChapter = Uri.encodeComponent(safeChapter);
    if (title != null && title.trim().isNotEmpty) {
      return '/library/hadith/$bookKey/chapter/$encodedChapter?title=${Uri.encodeQueryComponent(title)}';
    }
    return '/library/hadith/$bookKey/chapter/$encodedChapter';
  }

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

          // Tab 1: Quran + full-screen Reader route
          StatefulShellBranch(
            navigatorKey: quranNavigatorKey,
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.quran,
                builder: (context, state) => const QuranScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'read/:surah',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) {
                      final surah =
                          int.tryParse(state.pathParameters['surah'] ?? '1') ??
                          1;
                      final ayah = int.tryParse(
                        state.uri.queryParameters['ayah'] ?? '',
                      );
                      final script = state.uri.queryParameters['script'];
                      return QuranReaderScreen(
                        surahNumber: surah.clamp(1, 114),
                        initialAyah: ayah,
                        initialScript: script,
                      );
                    },
                  ),
                ],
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
                    builder: (context, state) => AdhkarScreen(
                      initialCategoryId: state.uri.queryParameters['category'],
                    ),
                  ),
                  GoRoute(
                    path: 'names',
                    builder: (context, state) => const NamesOfAllahScreen(),
                  ),
                  GoRoute(
                    path: 'history',
                    builder: (context, state) => const IslamicHistoryScreen(),
                  ),
                  GoRoute(
                    path: 'hadith/:bookKey',
                    builder: (context, state) => HadithBookScreen(
                      bookKey: state.pathParameters['bookKey'] ?? '',
                    ),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'chapter/:chapterNumber',
                        builder: (context, state) => HadithChapterScreen(
                          bookKey: state.pathParameters['bookKey'] ?? '',
                          // GoRouter already percent-decodes pathParameters.
                          chapterNumber:
                              state.pathParameters['chapterNumber'] ?? '1',
                          chapterTitle: state.uri.queryParameters['title'],
                        ),
                      ),
                    ],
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
