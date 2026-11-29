import 'package:sqflite/sqflite.dart';
import 'package:sudoku/migration/v1_schema.dart';
import 'package:sudoku/migration/v2_schema.dart';

Future<void> onDatabaseMigration(Database db, int oldVersion, int newVersion) async {
  final batch = db.batch();

  for (int version = oldVersion + 1; version <= newVersion; version++) {
    final List<String> queries = switch (version) {
      1 => v1SchemaScript,
      2 => v2SchemaScript,
      _ => [],
    };

    for (final query in queries) {
      batch.execute(query);
    }
  }
  await batch.commit(noResult: true);
}
