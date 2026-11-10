import 'dart:math';

import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/util/sudoku_generator.dart';

class GameService {
  final SudokuGenerator sudokuGenerator = SudokuGenerator();

  List<List<List<int>>> generateGameBoard(Difficulty? difficulty) {
    int targetClues = 17;
    switch (difficulty) {
      case Difficulty.EXTREMELY_HARD:
        targetClues = 36 + Random().nextInt(8);
      case Difficulty.MASTER:
        targetClues = 44 + Random().nextInt(6);

      case Difficulty.EXPERT:
        targetClues = 50 + Random().nextInt(5);

      case Difficulty.HARD:
        targetClues = 55 + Random().nextInt(5);

      case Difficulty.MEDIUM:
        targetClues = 60 + Random().nextInt(3);

      case Difficulty.EASY:
        targetClues = 63 + Random().nextInt(2);
      case null:
        targetClues = 17;
    }

    List<List<List<int>>> puzzle = sudokuGenerator.generatePuzzle(targetClues);

    return puzzle;
  }
}
