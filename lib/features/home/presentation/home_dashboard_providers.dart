import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/features/home/data/daily_reflection_catalog.dart';

part 'home_dashboard_providers.g.dart';

/// Compact summary item shown on the Home Daily Istiqama card.
class HomeRoutineChipItem {
  const HomeRoutineChipItem({
    required this.routineId,
    required this.key,
    required this.title,
    required this.targetCount,
    required this.completedCount,
  });

  final int routineId;
  final String? key;
  final String title;
  final int targetCount;
  final int completedCount;

  bool get isCompleted => completedCount >= targetCount;
}

/// Summary model for the Home Daily Istiqama progress ring & chip grid.
class HomeIstiqamaSummary {
  const HomeIstiqamaSummary({
    required this.items,
    required this.completedCount,
    required this.totalCount,
  });

  final List<HomeRoutineChipItem> items;
  final int completedCount;
  final int totalCount;

  double get fraction => totalCount > 0 ? completedCount / totalCount : 0.0;
}

String _todayDateKey() {
  final now = DateTime.now();
  final y = now.year.toString().padLeft(4, '0');
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Seeds starter daily routines if empty, and streams today's completion state.
@riverpod
class HomeIstiqamaController extends _$HomeIstiqamaController {
  static const List<({String key, String title, String category, int order})>
  _starterRoutines = <({String key, String title, String category, int order})>[
    (key: 'adhkar_sabah', title: 'Adhkar Sabah', category: 'dhikr', order: 0),
    (key: 'duha', title: 'Duha', category: 'prayer', order: 1),
    (key: 'quran_wird', title: 'Quran Wird', category: 'dhikr', order: 2),
    (key: 'adhkar_masaa', title: 'Adhkar Masaa', category: 'dhikr', order: 3),
  ];

  @override
  Stream<HomeIstiqamaSummary> build() async* {
    final db = ref.watch(appDatabaseProvider);
    await _ensureSeeded(db);

    final dateKey = _todayDateKey();
    yield* (db.select(db.routineDefinitionsTable)
          ..where((t) => t.isArchived.equals(false))
          ..orderBy(<OrderingTerm Function($RoutineDefinitionsTableTable)>[
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .watch()
        .asyncMap((definitions) async {
          final logs = await (db.select(
            db.routineLogsTable,
          )..where((t) => t.dateKey.equals(dateKey))).get();
          final logByRoutine = <int, RoutineLogRow>{
            for (final log in logs) log.routineId: log,
          };

          final items = definitions
              .take(6)
              .map(
                (def) => HomeRoutineChipItem(
                  routineId: def.id,
                  key: def.key,
                  title: def.title,
                  targetCount: def.targetCount,
                  completedCount: logByRoutine[def.id]?.completedCount ?? 0,
                ),
              )
              .toList(growable: false);
          final done = items.where((item) => item.isCompleted).length;
          return HomeIstiqamaSummary(
            items: items,
            completedCount: done,
            totalCount: items.length,
          );
        });
  }

  Future<void> toggleRoutine(HomeRoutineChipItem item) async {
    final db = ref.read(appDatabaseProvider);
    final dateKey = _todayDateKey();
    final nextCount = item.isCompleted ? 0 : item.targetCount;

    final existing = await (db.select(db.routineLogsTable)..where(
          (t) => t.routineId.equals(item.routineId) & t.dateKey.equals(dateKey),
        ))
        .getSingleOrNull();

    if (existing != null) {
      await (db.update(
        db.routineLogsTable,
      )..where((t) => t.id.equals(existing.id))).write(
        RoutineLogsTableCompanion(
          completedCount: Value<int>(nextCount),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    } else {
      await db.into(db.routineLogsTable).insert(
        RoutineLogsTableCompanion(
          routineId: Value<int>(item.routineId),
          dateKey: Value<String>(dateKey),
          completedCount: Value<int>(nextCount),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
    }

    ref.invalidateSelf();
  }

  Future<void> _ensureSeeded(AppDatabase db) async {
    final existing = await db.select(db.routineDefinitionsTable).get();
    if (existing.isNotEmpty) return;

    await db.batch((batch) {
      for (final starter in _starterRoutines) {
        batch.insert(
          db.routineDefinitionsTable,
          RoutineDefinitionsTableCompanion(
            key: Value<String?>(starter.key),
            title: Value<String>(starter.title),
            category: Value<String>(starter.category),
            scheduleType: const Value<String>('daily'),
            targetCount: const Value<int>(1),
            sortOrder: Value<int>(starter.order),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }
}

/// Returns today's curated verse/Hadith reflection.
@riverpod
DailyReflection dailyReflection(Ref ref) {
  return reflectionForDate(DateTime.now());
}

/// Watches whether a given reflection reference key is bookmarked.
@riverpod
Stream<bool> isReflectionBookmarked(Ref ref, String refKey) {
  final db = ref.watch(appDatabaseProvider);
  final type = refKey.startsWith('hadith:') ? 'hadith' : 'quran';
  return (db.select(db.bookmarksTable)..where(
        (t) => t.type.equals(type) & t.refKey.equals(refKey),
      ))
      .watchSingleOrNull()
      .map((row) => row != null);
}

/// Toggles a bookmark in Drift `BookmarksTable`. Returns `true` if now saved.
Future<bool> toggleReflectionBookmark({
  required AppDatabase db,
  required DailyReflection reflection,
  required String label,
}) async {
  final type = reflection.isQuran ? 'quran' : 'hadith';
  final existing = await (db.select(db.bookmarksTable)..where(
        (t) => t.type.equals(type) & t.refKey.equals(reflection.refKey),
      ))
      .getSingleOrNull();

  if (existing != null) {
    await (db.delete(
      db.bookmarksTable,
    )..where((t) => t.id.equals(existing.id))).go();
    return false;
  }

  await db.into(db.bookmarksTable).insert(
    BookmarksTableCompanion(
      type: Value<String>(type),
      refKey: Value<String>(reflection.refKey),
      label: Value<String>(label),
      note: Value<String?>(reflection.arabicText),
    ),
    mode: InsertMode.insertOrIgnore,
  );
  return true;
}
