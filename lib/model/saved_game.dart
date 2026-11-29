import 'dart:convert';

class SavedGame {
  final int? id;
  final String difficulty;
  final List<List<int>> gameBoard;
  final List<List<int>> solverBoard;
  final List<List<bool>> userInputMap;
  final List<List<bool>> initialPrefilledMap;
  final List<List<Set<int>>> notesBoard;
  final int mistakes;
  final int hintsRemaining;
  final int elapsedSeconds;
  final DateTime startTime;
  final DateTime updatedAt;

  SavedGame({
    this.id,
    required this.difficulty,
    required this.gameBoard,
    required this.solverBoard,
    required this.userInputMap,
    required this.initialPrefilledMap,
    required this.notesBoard,
    required this.mistakes,
    required this.hintsRemaining,
    required this.elapsedSeconds,
    required this.startTime,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'difficulty': difficulty,
      'game_board': jsonEncode(gameBoard),
      'solver_board': jsonEncode(solverBoard),
      'user_input_map': jsonEncode(userInputMap),
      'initial_prefilled_map': jsonEncode(initialPrefilledMap),
      'notes_board': jsonEncode(notesBoard.map((row) => row.map((set) => set.toList()).toList()).toList()),
      'mistakes': mistakes,
      'hints_remaining': hintsRemaining,
      'elapsed_seconds': elapsedSeconds,
      'start_time': startTime.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SavedGame.fromMap(Map<String, dynamic> map) {
    List<dynamic> rawGameBoard = jsonDecode(map['game_board'] as String);
    List<List<int>> parsedGameBoard = rawGameBoard.map((row) => (row as List).map((e) => e as int).toList()).toList();

    List<dynamic> rawSolverBoard = jsonDecode(map['solver_board'] as String);
    List<List<int>> parsedSolverBoard = rawSolverBoard.map((row) => (row as List).map((e) => e as int).toList()).toList();

    List<dynamic> rawUserInputMap = jsonDecode(map['user_input_map'] as String);
    List<List<bool>> parsedUserInputMap = rawUserInputMap.map((row) => (row as List).map((e) => e as bool).toList()).toList();

    List<dynamic> rawPrefilledMap = jsonDecode(map['initial_prefilled_map'] as String);
    List<List<bool>> parsedPrefilledMap = rawPrefilledMap.map((row) => (row as List).map((e) => e as bool).toList()).toList();

    List<dynamic> rawNotesBoard = jsonDecode(map['notes_board'] as String);
    List<List<Set<int>>> parsedNotesBoard = rawNotesBoard
        .map((row) => (row as List).map((set) => (set as List).map((e) => e as int).toSet()).toList())
        .toList();

    return SavedGame(
      id: map['id'] as int?,
      difficulty: map['difficulty'] as String,
      gameBoard: parsedGameBoard,
      solverBoard: parsedSolverBoard,
      userInputMap: parsedUserInputMap,
      initialPrefilledMap: parsedPrefilledMap,
      notesBoard: parsedNotesBoard,
      mistakes: map['mistakes'] as int,
      hintsRemaining: map['hints_remaining'] as int,
      elapsedSeconds: map['elapsed_seconds'] as int,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }
}
