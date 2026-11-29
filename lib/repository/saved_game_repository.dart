import 'package:sudoku/model/saved_game.dart';
import 'package:sudoku/provider/db_provider.dart';

class SavedGameRepository {
  final DatabaseProvider _dbProvider;

  SavedGameRepository({DatabaseProvider? dbProvider}) : _dbProvider = dbProvider ?? DatabaseProvider();

  /// Gets the currently saved in-progress game, if any.
  Future<SavedGame?> getSavedGame() async {
    final db = await _dbProvider.getDBConnect();
    final maps = await db.query('saved_games', limit: 1, orderBy: 'updated_at DESC');
    if (maps.isEmpty) return null;
    return SavedGame.fromMap(maps.first);
  }

  /// Saves or updates the in-progress game.
  Future<void> saveGame(SavedGame savedGame) async {
    final db = await _dbProvider.getDBConnect();
    await db.delete('saved_games'); // Keep only single active saved game
    await db.insert('saved_games', savedGame.toMap());
  }

  /// Clears the saved in-progress game.
  Future<void> clearSavedGame() async {
    final db = await _dbProvider.getDBConnect();
    await db.delete('saved_games');
  }
}
