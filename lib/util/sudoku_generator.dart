import 'dart:math';

class SudokuGenerator {
  final Random _random = Random();

  // Represents the 9x9 grid. 0 indicates an empty cell.
  List<List<int>> grid = List.generate(9, (_) => List.filled(9, 0));

  /// Generates a new Sudoku puzzle.
  /// [targetClues] dictates the difficulty. Standard ranges:
  /// Easy: 36-45, Medium: 28-35, Hard: 20-27, Expert: 17-19
  List<List<List<int>>> generatePuzzle(int targetClues) {
    if (targetClues < 17) targetClues = 17; // Mathematical minimum for unique solution

    // 1. Generate a fully solved grid
    _fillDiagonalBlocks();
    _fillRemaining(0, 0);

    // Copy the solved grid to serve as the answer key if needed
    List<List<int>> solvedGrid = List.generate(9, (r) => List.from(grid[r]));

    // 2. The "Digging Holes" phase
    // Create a flat list of all 81 cell coordinates and shuffle them
    List<Point<int>> cells = [];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        cells.add(Point(r, c));
      }
    }
    cells.shuffle(_random);

    int cluesRemaining = 81;

    for (var cell in cells) {
      if (cluesRemaining <= targetClues) break;

      int row = cell.x;
      int col = cell.y;
      int backupValue = grid[row][col];

      // Temporarily remove the number
      grid[row][col] = 0;
      cluesRemaining--;

      // Check if the puzzle still has exactly ONE unique solution
      int solutionCount = _countSolutions(0);

      // If removing it breaks uniqueness (>1) or makes it unsolvable (0)
      if (solutionCount != 1) {
        // Revert the change
        grid[row][col] = backupValue;
        cluesRemaining++;
      }
    }

    return [solvedGrid, grid];
  }

  // ==========================================
  // PHASE 1: FILLING THE FULL GRID
  // ==========================================

  void _fillDiagonalBlocks() {
    for (int i = 0; i < 9; i += 3) {
      _fill3x3Block(i, i);
    }
  }

  void _fill3x3Block(int row, int col) {
    List<int> nums = List.generate(9, (i) => i + 1)..shuffle(_random);
    int index = 0;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        grid[row + r][col + c] = nums[index++];
      }
    }
  }

  bool _fillRemaining(int row, int col) {
    if (col >= 9 && row < 8) {
      row++;
      col = 0;
    }
    if (row >= 9 && col >= 9) return true;

    // Skip the diagonally pre-filled 3x3 blocks
    if (row < 3) {
      if (col < 3) col = 3;
    } else if (row < 6) {
      if (col == (row ~/ 3) * 3) col += 3;
    } else {
      if (col == 6) {
        row++;
        col = 0;
        if (row >= 9) return true;
      }
    }

    List<int> candidateNums = List.generate(9, (i) => i + 1)..shuffle(_random);

    for (int num in candidateNums) {
      if (_isSafe(grid, row, col, num)) {
        grid[row][col] = num;
        if (_fillRemaining(row, col + 1)) return true;
        grid[row][col] = 0;
      }
    }
    return false;
  }

  // ==========================================
  // PHASE 2: SOLVER & UNIQUENESS CHECK
  // ==========================================

  /// Modified backtracking solver that returns the exact number of solutions found.
  /// It cuts off early if it finds more than 1 solution to maximize speed.
  int _countSolutions(int cellIndex) {
    if (cellIndex == 81) return 1;

    int row = cellIndex ~/ 9;
    int col = cellIndex % 9;

    // If the cell is already given, proceed to the next cell
    if (grid[row][col] != 0) {
      return _countSolutions(cellIndex + 1);
    }

    int totalSolutions = 0;

    for (int num = 1; num <= 9; num++) {
      if (_isSafe(grid, row, col, num)) {
        grid[row][col] = num;

        totalSolutions += _countSolutions(cellIndex + 1);

        grid[row][col] = 0; // Backtrack

        // Optimization: If we already found multiple solutions, stop searching
        if (totalSolutions > 1) return totalSolutions;
      }
    }

    return totalSolutions;
  }

  // ==========================================
  // UTILITY VALIDATION METHODS
  // ==========================================

  bool _isSafe(List<List<int>> board, int row, int col, int num) {
    return !_usedInRow(board, row, num) && !_usedInCol(board, col, num) && !_usedInBox(board, row - row % 3, col - col % 3, num);
  }

  bool _usedInRow(List<List<int>> board, int row, int num) {
    for (int col = 0; col < 9; col++) {
      if (board[row][col] == num) return true;
    }
    return false;
  }

  bool _usedInCol(List<List<int>> board, int col, int num) {
    for (int row = 0; row < 9; row++) {
      if (board[row][col] == num) return true;
    }
    return false;
  }

  bool _usedInBox(List<List<int>> board, int boxStartRow, int boxStartCol, int num) {
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (board[boxStartRow + r][boxStartCol + c] == num) return true;
      }
    }
    return false;
  }
}
