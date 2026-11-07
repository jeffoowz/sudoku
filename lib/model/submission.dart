class Submission {
  final int id;
  final String difficulty;
  final int mistakeCount;
  final int maxMistakeAllowed;
  final DateTime startTime;
  final DateTime finishedTime;

  new(this.id, this.difficulty, this.mistakeCount, this.maxMistakeAllowed, this.startTime, this.finishedTime);
}