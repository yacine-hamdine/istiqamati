import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:istiqamati/core/database/app_database.dart';
import 'package:istiqamati/core/database/pack_sqlite_reader.dart';

part 'database_provider.g.dart';

/// Singleton Drift database instance for user-owned local-first state.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}

/// Singleton read-only SQLite/FTS5 reader for downloaded external data packs.
@Riverpod(keepAlive: true)
PackSqliteReader packSqliteReader(Ref ref) {
  final reader = PackSqliteReader();
  ref.onDispose(reader.closeAll);
  return reader;
}
