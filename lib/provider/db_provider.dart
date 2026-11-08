import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseProvider {
  static const _dbName = 'sudoku.db';
  static const currentVersion = 4;

  static Database? database;
  static Future<Database> getDBConnect() async {
    if (database != null) {
      return database;
    }
    return await initDatabase();
  }

  static Future<Database> initDatabase() async {
    var databasesPath = await getDatabasesPath();

    String path = join(databasesPath, 'sudoku.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {},
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        for (int i = oldVersion; i < newVersion; i++) {
          switch (i) {
            case 1:
              break;
          }
        }
      },
    );
  }
}
