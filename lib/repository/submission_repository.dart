import 'package:sudoku/model/game_statistic.dart';
import 'package:sudoku/model/submission.dart';
import 'package:sudoku/provider/db_provider.dart';

class SubmissionRepository {
  final DatabaseProvider _dbProvider;

  SubmissionRepository({DatabaseProvider? dbProvider}) : _dbProvider = dbProvider ?? DatabaseProvider();

  /// Inserts a new game submission into the sqflite database.
  Future<int> insertSubmission(Submission submission) async {
    final db = await _dbProvider.getDBConnect();
    return await db.insert('submissions', submission.toMap());
  }

  /// Retrieves aggregated game statistics from sqflite.
  /// If [difficulty] is null, empty, or 'ALL', calculates statistics for all difficulties.
  Future<GameStatistics> getStatistics({String? difficulty}) async {
    final db = await _dbProvider.getDBConnect();

    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (difficulty != null && difficulty.isNotEmpty && difficulty.toUpperCase() != 'ALL') {
      whereClause = 'WHERE difficulty = ?';
      whereArgs.add(difficulty.toUpperCase());
    }

    final query =
        '''
      SELECT 
        COUNT(*) as games_started,
        SUM(CASE WHEN is_won = 1 THEN 1 ELSE 0 END) as games_won,
        SUM(CASE WHEN is_won = 1 AND mistake_count = 0 THEN 1 ELSE 0 END) as flawless_wins,
        SUM(CASE WHEN is_completed = 0 THEN 1 ELSE 0 END) as uncompleted_games,
        MIN(CASE WHEN is_won = 1 THEN duration_seconds ELSE NULL END) as best_time,
        AVG(CASE WHEN is_won = 1 THEN duration_seconds ELSE NULL END) as avg_time
      FROM submissions
      $whereClause
    ''';

    final result = await db.rawQuery(query, whereArgs);

    if (result.isEmpty) {
      return GameStatistics(gamesStarted: 0, gamesWon: 0, flawlessWins: 0, uncompletedGames: 0, bestTimeInSeconds: null, averageTimeInSeconds: 0.0);
    }

    final row = result.first;
    final gamesStarted = (row['games_started'] as num?)?.toInt() ?? 0;
    final gamesWon = (row['games_won'] as num?)?.toInt() ?? 0;
    final flawlessWins = (row['flawless_wins'] as num?)?.toInt() ?? 0;
    final uncompletedGames = (row['uncompleted_games'] as num?)?.toInt() ?? 0;
    final bestTime = (row['best_time'] as num?)?.toInt();
    final avgTime = (row['avg_time'] as num?)?.toDouble() ?? 0.0;

    return GameStatistics(
      gamesStarted: gamesStarted,
      gamesWon: gamesWon,
      flawlessWins: flawlessWins,
      uncompletedGames: uncompletedGames,
      bestTimeInSeconds: bestTime,
      averageTimeInSeconds: avgTime,
    );
  }

  /// Retrieves a list of past submissions, ordered by finished_time descending.
  Future<List<Submission>> getSubmissions({String? difficulty, int limit = 50}) async {
    final db = await _dbProvider.getDBConnect();

    String? whereClause;
    List<dynamic>? whereArgs;

    if (difficulty != null && difficulty.isNotEmpty && difficulty.toUpperCase() != 'ALL') {
      whereClause = 'difficulty = ?';
      whereArgs = [difficulty.toUpperCase()];
    }

    final maps = await db.query('submissions', where: whereClause, whereArgs: whereArgs, orderBy: 'finished_time DESC', limit: limit);

    return maps.map((map) => Submission.fromMap(map)).toList();
  }

  /// Clears statistics (deletes submissions from sqflite).
  /// If [difficulty] is specified and not 'ALL', deletes submissions for that difficulty.
  Future<int> clearStatistics({String? difficulty}) async {
    final db = await _dbProvider.getDBConnect();

    if (difficulty != null && difficulty.isNotEmpty && difficulty.toUpperCase() != 'ALL') {
      return await db.delete('submissions', where: 'difficulty = ?', whereArgs: [difficulty.toUpperCase()]);
    } else {
      return await db.delete('submissions');
    }
  }
}
