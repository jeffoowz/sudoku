class Submission {
  final int? id;
  final String difficulty;
  final int mistakeCount;
  final int maxMistakeAllowed;
  final DateTime startTime;
  final DateTime finishedTime;
  final bool isWon; // Added to explicitly track wins vs. quits/losses
  final bool isCompleted; // Added to explicitly track completed vs uncompleted/abandoned games

  Submission({
    this.id,
    required this.difficulty,
    required this.mistakeCount,
    required this.maxMistakeAllowed,
    required this.startTime,
    required this.finishedTime,
    required this.isWon,
    this.isCompleted = true,
  });

  int get durationInSeconds => finishedTime.difference(startTime).inSeconds;
  bool get isFlawlessWin => isWon && isCompleted && mistakeCount == 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'difficulty': difficulty,
      'mistake_count': mistakeCount,
      'max_mistake_allowed': maxMistakeAllowed,
      'start_time': startTime.millisecondsSinceEpoch,
      'finished_time': finishedTime.millisecondsSinceEpoch,
      'duration_seconds': durationInSeconds, // Stored for fast SQL MIN/AVG queries
      'is_won': isWon ? 1 : 0,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory Submission.fromMap(Map<String, dynamic> map) {
    return Submission(
      id: map['id'] as int?,
      difficulty: map['difficulty'] as String,
      mistakeCount: map['mistake_count'] as int,
      maxMistakeAllowed: map['max_mistake_allowed'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      finishedTime: DateTime.fromMillisecondsSinceEpoch(map['finished_time'] as int),
      isWon: (map['is_won'] as int) == 1,
      isCompleted: map['is_completed'] == null ? true : (map['is_completed'] as int) == 1,
    );
  }
}
