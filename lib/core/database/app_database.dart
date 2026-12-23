import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// User preferences & prayer calculation settings (singleton row `id = 1`).
@DataClassName('UserSettingsRow')
class UserSettingsTable extends Table {
  @override
  String get tableName => 'user_settings';

  IntColumn get id => integer().withDefault(const Constant(1))();

  /// e.g. `algeria`, `mwl`, `umm_al_qura`, `egypt`, `karachi`, `custom`
  TextColumn get calculationMethod =>
      text().withDefault(const Constant('algeria'))();

  /// `shafi` | `hanafi`
  TextColumn get madhab => text().withDefault(const Constant('shafi'))();

  RealColumn get customFajrAngle => real().nullable()();
  RealColumn get customIshaAngle => real().nullable()();

  /// Moon-sighting offset constrained between -2 and +2 days.
  IntColumn get hijriOffset => integer()
      .withDefault(const Constant(0))
      // ignore: recursive_getters
      .check(hijriOffset.isBetweenValues(-2, 2))();

  /// `warsh` | `hafs`
  TextColumn get preferredQuranScript =>
      text().withDefault(const Constant('warsh'))();

  /// `fr` | `en` | `none`
  TextColumn get translationLang => text().withDefault(const Constant('en'))();

  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get cityName => text().nullable()();

  /// `system` | `light` | `dark`
  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  /// `ar` | `fr` | `en`
  TextColumn get locale => text().withDefault(const Constant('en'))();

  // Reminder toggles
  BoolColumn get fajrReminder => boolean().withDefault(const Constant(true))();
  BoolColumn get dhuhrReminder => boolean().withDefault(const Constant(true))();
  BoolColumn get asrReminder => boolean().withDefault(const Constant(true))();
  BoolColumn get maghribReminder =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get ishaReminder => boolean().withDefault(const Constant(true))();
  BoolColumn get adhkarMorningReminder =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get adhkarEveningReminder =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get fastingReminder =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Worship & habit definitions for the Istiqama routine tracker.
@DataClassName('RoutineDefinitionRow')
class RoutineDefinitionsTable extends Table {
  @override
  String get tableName => 'routine_definitions';

  IntColumn get id => integer().autoIncrement()();

  /// Optional stable key for built-in routines (null for user-created items).
  TextColumn get key => text().nullable().unique()();

  TextColumn get title => text()();

  /// `prayer` | `fasting` | `dhikr` | `charity` | `custom`
  TextColumn get category => text()();

  /// `daily` | `weekly` | `hijri_white_days` | `mon_thu`
  TextColumn get scheduleType => text().withDefault(const Constant('daily'))();

  IntColumn get targetCount => integer().withDefault(const Constant(1))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Daily completion logs for each routine definition.
@DataClassName('RoutineLogRow')
class RoutineLogsTable extends Table {
  @override
  String get tableName => 'routine_logs';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get routineId => integer().references(
    RoutineDefinitionsTable,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// ISO calendar date formatted as `YYYY-MM-DD`.
  TextColumn get dateKey => text()();

  IntColumn get completedCount => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{routineId, dateKey},
  ];
}

/// Saved bookmarks across Quran ayahs, Hadiths, and Adhkar entries.
@DataClassName('BookmarkRow')
class BookmarksTable extends Table {
  @override
  String get tableName => 'bookmarks';

  IntColumn get id => integer().autoIncrement()();

  /// `quran` | `hadith` | `adhkar`
  TextColumn get type => text()();

  /// Stable reference key (e.g. `18:10`, `bukhari:1`, `morning:4`).
  TextColumn get refKey => text()();

  TextColumn get label => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{type, refKey},
  ];
}

/// Registry of downloaded external SQLite data packs stored on device.
@DataClassName('InstalledPackRow')
class InstalledPacksTable extends Table {
  @override
  String get tableName => 'installed_packs';

  TextColumn get packId => text()();

  /// `quran_text` | `quran_translation` | `hadith`
  TextColumn get category => text()();

  TextColumn get title => text()();
  TextColumn get language => text()();
  TextColumn get version => text()();
  TextColumn get localFilePath => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();
  DateTimeColumn get installedAt =>
      dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{packId};
}

/// Cached nearby mosques and halal locations fetched from OpenStreetMap.
@DataClassName('CachedPlaceRow')
class CachedPlacesTable extends Table {
  @override
  String get tableName => 'cached_places';

  TextColumn get osmId => text()();

  /// `mosque` | `halal_food` | `halal_shop`
  TextColumn get type => text()();

  TextColumn get name => text()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  TextColumn get address => text().nullable()();
  TextColumn get openingHours => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{osmId};
}

/// Main local-first user database. Keeps personal state, preferences,
/// bookmarks, cached places, and installed pack metadata separate from
/// large read-only Quran/Hadith `.sqlite` packs.
@DriftDatabase(
  tables: <Type>[
    UserSettingsTable,
    RoutineDefinitionsTable,
    RoutineLogsTable,
    BookmarksTable,
    InstalledPacksTable,
    CachedPlacesTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await into(userSettingsTable).insert(
        const UserSettingsTableCompanion(id: Value<int>(1)),
        mode: InsertMode.insertOrIgnore,
      );
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'istiqamati_user_db',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    );
  }
}
