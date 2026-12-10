import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_schema.dart';

/// Opens the local SQLite database, creates the schema on first run and runs
/// numbered migrations on upgrade. Foreign keys are switched on at every open
/// (SQLite leaves them off by default).
class DatabaseService {
  DatabaseService({DatabaseFactory? factory, String? path})
      : _factory = factory ?? databaseFactory,
        _path = path;

  static const String fileName = 'sergiporte.db';

  final DatabaseFactory _factory;
  final String? _path;

  Future<Database> open() async {
    final String path = _path ?? p.join(await _factory.getDatabasesPath(), fileName);
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          final Batch batch = db.batch();
          for (final String statement in DatabaseSchema.create) {
            batch.execute(statement);
          }
          await batch.commit(noResult: true);
        },
        onUpgrade: (Database db, int oldVersion, int newVersion) async {
          for (int target = oldVersion + 1; target <= newVersion; target++) {
            for (final String statement in DatabaseSchema.migrations[target] ?? const <String>[]) {
              await db.execute(statement);
            }
          }
        },
      ),
    );
  }
}
