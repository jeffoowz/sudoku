import 'dart:math';

import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/util/sudoku_generator.dart';

class GameService {
  final SudokuGenerator sudokuGenerator = SudokuGenerator();

  List<List<List<int>>> generateGameBoard(Difficulty? difficulty) {
    int targetClues = 17;
    switch (difficulty) {
      case Difficulty.EASY:
        targetClues = 42 + Random().nextInt(5); // 42 to 46 clues (35-39 empty)
      case Difficulty.MEDIUM:
        targetClues = 37 + Random().nextInt(5); // 37 to 41 clues (40-44 empty)
      case Difficulty.HARD:
        targetClues = 32 + Random().nextInt(5); // 32 to 36 clues (45-49 empty)
      case Difficulty.EXPERT:
        targetClues = 27 + Random().nextInt(5); // 27 to 31 clues (50-54 empty)
      case Difficulty.MASTER:
        targetClues = 22 + Random().nextInt(5); // 22 to 26 clues (55-59 empty)
      case Difficulty.EXTREMELY_HARD:
      case null:
        targetClues = 18 + Random().nextInt(4); // 18 to 21 clues (60-63 empty)
    }

    List<List<List<int>>> puzzle = sudokuGenerator.generatePuzzle(targetClues);

    return puzzle;
  }
}
