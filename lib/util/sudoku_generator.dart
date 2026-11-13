import 'dart:math';

class SudokuGenerator {
  final Random _random = Random();
  late List<List<int>> grid;

  List<List<List<int>>> generatePuzzle(int targetClues) {
    if (targetClues < 17) targetClues = 17;

    grid = List.generate(9, (_) => List.filled(9, 0));

    _fillDiagonalBlocks();
    _fillRemaining(0);

    List<List<int>> solvedGrid = List.generate(9, (r) => List.from(grid[r]));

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

      grid[row][col] = 0;
      cluesRemaining--;

      if (_countSolutions(0) != 1) {
        grid[row][col] = backupValue;
        cluesRemaining++;
      }
    }

    List<List<int>> puzzleGrid = List.generate(9, (r) => List.from(grid[r]));

    return [solvedGrid, puzzleGrid];
  }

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

  bool _fillRemaining(int cellIndex) {
    if (cellIndex == 81) return true;

    int row = cellIndex ~/ 9;
    int col = cellIndex % 9;

    if (grid[row][col] != 0) {
      return _fillRemaining(cellIndex + 1);
    }

    List<int> candidateNums = List.generate(9, (i) => i + 1)..shuffle(_random);

    for (int num in candidateNums) {
      if (_isSafe(grid, row, col, num)) {
        grid[row][col] = num;
        if (_fillRemaining(cellIndex + 1)) return true;
        grid[row][col] = 0;
      }
    }
    return false;
  }

  int _countSolutions(int cellIndex) {
    if (cellIndex == 81) return 1;

    int row = cellIndex ~/ 9;
    int col = cellIndex % 9;

    if (grid[row][col] != 0) {
      return _countSolutions(cellIndex + 1);
    }

    int totalSolutions = 0;

    for (int num = 1; num <= 9; num++) {
      if (_isSafe(grid, row, col, num)) {
        grid[row][col] = num;
        totalSolutions += _countSolutions(cellIndex + 1);
        grid[row][col] = 0;

        if (totalSolutions > 1) return totalSolutions;
      }
    }

    return totalSolutions;
  }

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
