class GameStatistics {
  final int gamesStarted;
  final int gamesWon;
  final int flawlessWins;
  final int uncompletedGames;
  final int? bestTimeInSeconds;
  final double averageTimeInSeconds;

  GameStatistics({
    required this.gamesStarted,
    required this.gamesWon,
    required this.flawlessWins,
    required this.uncompletedGames,
    this.bestTimeInSeconds,
    required this.averageTimeInSeconds,
  });

  double get winRate => gamesStarted == 0 ? 0.0 : (gamesWon / gamesStarted) * 100;

  static String formatSeconds(num? seconds) {
    if (seconds == null || seconds <= 0) return '--:--';
    final totalSecs = seconds.round();
    final duration = Duration(seconds: totalSecs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String get formattedBestTime => formatSeconds(bestTimeInSeconds);
  String get formattedAverageTime => formatSeconds(averageTimeInSeconds);
}
