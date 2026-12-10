import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sudoku/migration/base_migration.dart';

class DatabaseProvider {
  static const _dbName = 'sudoku.db';
  static const currentVersion = 2;

  static Database? database;
  Future<Database> getDBConnect() async {
    if (database != null) {
      return database!;
    }
    return await initDatabase();
  }

  Future<Database> initDatabase() async {
    var databasesPath = await getDatabasesPath();

    String path = join(databasesPath, _dbName);

    return await openDatabase(
      path,
      version: currentVersion,
      onCreate: (Database db, int version) async {
        await onDatabaseMigration(db, 0, version);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        await onDatabaseMigration(db, oldVersion, newVersion);
      },
    );
  }
}
