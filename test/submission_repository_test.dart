import 'package:flutter_test/flutter_test.dart';
import 'package:sudoku/model/game_statistic.dart';
import 'package:sudoku/model/submission.dart';

void main() {
  group('Submission & GameStatistics Unit Tests', () {
    test('Submission toMap and fromMap serialization', () {
      final now = DateTime.now();
      final startTime = now.subtract(const Duration(seconds: 120));
      final sub = Submission(
        id: 1,
        difficulty: 'EASY',
        mistakeCount: 1,
        maxMistakeAllowed: 3,
        startTime: startTime,
        finishedTime: now,
        isWon: true,
        isCompleted: true,
      );

      final map = sub.toMap();
      expect(map['difficulty'], 'EASY');
      expect(map['mistake_count'], 1);
      expect(map['duration_seconds'], 120);
      expect(map['is_won'], 1);
      expect(map['is_completed'], 1);

      final restored = Submission.fromMap(map);
      expect(restored.difficulty, 'EASY');
      expect(restored.mistakeCount, 1);
      expect(restored.durationInSeconds, 120);
      expect(restored.isWon, true);
      expect(restored.isCompleted, true);
      expect(restored.isFlawlessWin, false);
    });

    test('Submission uncompleted serialization', () {
      final now = DateTime.now();
      final sub = Submission(
        id: 2,
        difficulty: 'HARD',
        mistakeCount: 1,
        maxMistakeAllowed: 3,
        startTime: now.subtract(const Duration(seconds: 50)),
        finishedTime: now,
        isWon: false,
        isCompleted: false,
      );

      final map = sub.toMap();
      expect(map['is_won'], 0);
      expect(map['is_completed'], 0);

      final restored = Submission.fromMap(map);
      expect(restored.isWon, false);
      expect(restored.isCompleted, false);
    });

    test('Submission isFlawlessWin property', () {
      final now = DateTime.now();
      final flawlessWin = Submission(
        difficulty: 'HARD',
        mistakeCount: 0,
        maxMistakeAllowed: 3,
        startTime: now.subtract(const Duration(seconds: 300)),
        finishedTime: now,
        isWon: true,
        isCompleted: true,
      );

      final flawedWin = Submission(
        difficulty: 'HARD',
        mistakeCount: 2,
        maxMistakeAllowed: 3,
        startTime: now.subtract(const Duration(seconds: 300)),
        finishedTime: now,
        isWon: true,
        isCompleted: true,
      );

      final loss = Submission(
        difficulty: 'HARD',
        mistakeCount: 0,
        maxMistakeAllowed: 3,
        startTime: now.subtract(const Duration(seconds: 300)),
        finishedTime: now,
        isWon: false,
        isCompleted: true,
      );

      final uncompleted = Submission(
        difficulty: 'HARD',
        mistakeCount: 0,
        maxMistakeAllowed: 3,
        startTime: now.subtract(const Duration(seconds: 300)),
        finishedTime: now,
        isWon: false,
        isCompleted: false,
      );

      expect(flawlessWin.isFlawlessWin, isTrue);
      expect(flawedWin.isFlawlessWin, isFalse);
      expect(loss.isFlawlessWin, isFalse);
      expect(uncompleted.isFlawlessWin, isFalse);
    });

    test('GameStatistics calculation and formatting', () {
      final stats = GameStatistics(gamesStarted: 10, gamesWon: 6, flawlessWins: 4, uncompletedGames: 2, bestTimeInSeconds: 125, averageTimeInSeconds: 210.5);

      expect(stats.winRate, 60.0);
      expect(stats.uncompletedGames, 2);
      expect(stats.formattedBestTime, '02:05');
      expect(stats.formattedAverageTime, '03:31');

      final emptyStats = GameStatistics(gamesStarted: 0, gamesWon: 0, flawlessWins: 0, uncompletedGames: 0, bestTimeInSeconds: null, averageTimeInSeconds: 0.0);

      expect(emptyStats.winRate, 0.0);
      expect(emptyStats.uncompletedGames, 0);
      expect(emptyStats.formattedBestTime, '--:--');
      expect(emptyStats.formattedAverageTime, '--:--');
    });

    test('GameStatistics formatSeconds with various inputs', () {
      expect(GameStatistics.formatSeconds(null), '--:--');
      expect(GameStatistics.formatSeconds(0), '--:--');
      expect(GameStatistics.formatSeconds(-5), '--:--');
      expect(GameStatistics.formatSeconds(45), '00:45');
      expect(GameStatistics.formatSeconds(60), '01:00');
      expect(GameStatistics.formatSeconds(3665), '01:01:05');
    });
  });
}
