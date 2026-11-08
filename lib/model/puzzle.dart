class Puzzle {
  final String gameType;
  final String difficulty;
  final List<int> userInput;
  final List<int> solution;
  final int mistakeCount;
  final int maxMistakeAllowed;
  final DateTime startTime;
  final DateTime finishedTime;

  new(this.gameType, this.difficulty, this.userInput, this.solution, this.mistakeCount, this.maxMistakeAllowed, this.startTime, this.finishedTime);
}
