class GameStatistics {
  final int gamesStarted;
  final int gamesWon;
  final int flawlessWins;
  final int? bestTimeInSeconds;
  final double averageTimeInSeconds;

  GameStatistics({required this.gamesStarted, required this.gamesWon, required this.flawlessWins, this.bestTimeInSeconds, required this.averageTimeInSeconds});

  double get winRate => gamesStarted == 0 ? 0.0 : (gamesWon / gamesStarted) * 100;
}
