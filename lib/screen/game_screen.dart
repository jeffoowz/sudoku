import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/model/game_history.dart';
import 'package:sudoku/service/game_service.dart';
import 'package:sudoku/widget/dialog/go_back_dialog.dart';
import 'package:sudoku/widget/dialog/game_failed_dialog.dart';
import 'package:sudoku/widget/dialog/game_pause_dialog.dart';
import 'package:sudoku/widget/dialog/game_reset_dialog.dart';
import 'package:sudoku/widget/dialog/game_success_dialog.dart';
import 'package:sudoku/widget/game_action_button_widget.dart';
import 'package:sudoku/widget/note_grid_widget.dart';
import 'package:sudoku/widget/number_pad_widget.dart';

class GameScreen extends StatefulWidget {
  final Difficulty? difficulty;
  final String? gameId;
  const GameScreen({super.key, this.difficulty, this.gameId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int hintsRemaining = 3;
  static const int maxHints = 3;
  final GameService gameService = GameService();
  late List<List<int>> gameBoard;
  late List<List<int>> solverBoard;
  late List<List<bool>> userInputMap;
  late List<List<bool>> initialPrefilledMap;
  late List<List<Set<int>>> notesBoard;

  final List<MoveHistory> _history = [];
  bool _isNoteMode = false;

  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isPaused = false;
  int selectedContainerIndex = -1;
  int mistakes = 0;
  Key _gridKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  String get _formattedTime {
    int minutes = _elapsedSeconds ~/ 60;
    int seconds = _elapsedSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _startNewGame() {
    _gridKey = UniqueKey();
    final game = gameService.generateGameBoard(widget.difficulty);
    final originalBoard = game.last;
    gameBoard = List.generate(9, (r) => List.from(originalBoard[r]));
    final originalSolution = game.first;
    solverBoard = List.generate(9, (r) => List.from(originalSolution[r]));
    userInputMap = List.generate(9, (_) => List.generate(9, (_) => false));
    initialPrefilledMap = List.generate(9, (r) => List.generate(9, (c) => originalBoard[r][c] != 0));
    notesBoard = List.generate(9, (_) => List.generate(9, (_) => <int>{}));
    _history.clear();
    _isNoteMode = false;
    selectedContainerIndex = -1;
    mistakes = 0;
    hintsRemaining = maxHints;
    _elapsedSeconds = 0;
    _isPaused = false;
    _startTimer();
  }

  void _recordHistory(int row, int col) {
    _history.add(
      MoveHistory(
        row: row,
        col: col,
        previousValue: gameBoard[row][col],
        previousUserInput: userInputMap[row][col],
        previousNotes: Set<int>.from(notesBoard[row][col]),
      ),
    );
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      final lastMove = _history.removeLast();
      gameBoard[lastMove.row][lastMove.col] = lastMove.previousValue;
      userInputMap[lastMove.row][lastMove.col] = lastMove.previousUserInput;
      notesBoard[lastMove.row][lastMove.col] = Set<int>.from(lastMove.previousNotes);
      selectedContainerIndex = lastMove.row * 9 + lastMove.col;
    });
  }

  void _eraseCell() {
    if (selectedContainerIndex == -1) return;
    int row = selectedContainerIndex ~/ 9;
    int col = selectedContainerIndex % 9;
    if (initialPrefilledMap[row][col]) return;

    // Only record history if there is actually something to erase
    if (gameBoard[row][col] == 0 && notesBoard[row][col].isEmpty) return;

    setState(() {
      _recordHistory(row, col);
      gameBoard[row][col] = 0;
      userInputMap[row][col] = false;
      notesBoard[row][col].clear();
    });
  }

  void _clearMatchingPeerNotes(int row, int col, int number) {
    int boxStartRow = (row ~/ 3) * 3;
    int boxStartCol = (col ~/ 3) * 3;

    for (int i = 0; i < 9; i++) {
      notesBoard[row][i].remove(number);
      notesBoard[i][col].remove(number);
    }

    for (int r = boxStartRow; r < boxStartRow + 3; r++) {
      for (int c = boxStartCol; c < boxStartCol + 3; c++) {
        notesBoard[r][c].remove(number);
      }
    }
  }

  void _useHint() {
    if (hintsRemaining <= 0) return;

    List<Point<int>> availableCells = [];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (!initialPrefilledMap[r][c] && gameBoard[r][c] != solverBoard[r][c]) {
          availableCells.add(Point(r, c));
        }
      }
    }
    if (availableCells.isEmpty) return;

    final randomCell = availableCells[Random().nextInt(availableCells.length)];
    int r = randomCell.x;
    int c = randomCell.y;
    int correctValue = solverBoard[r][c];

    setState(() {
      hintsRemaining--;
      _recordHistory(r, c);
      gameBoard[r][c] = correctValue;
      userInputMap[r][c] = true;
      notesBoard[r][c].clear();
      _clearMatchingPeerNotes(r, c, correctValue);
      selectedContainerIndex = r * 9 + c;
      if (_checkGameSuccess()) {
        _showSuccessDialog();
      }
    });
  }

  int get _filledCount {
    int count = 0;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (userInputMap[r][c] && gameBoard[r][c] == solverBoard[r][c]) {
          count++;
        }
      }
    }
    return count;
  }

  void _handleNumberInput(int value) {
    if (selectedContainerIndex == -1) return;
    int row = selectedContainerIndex ~/ 9;
    int col = selectedContainerIndex % 9;

    // Prevent modifying prefilled cells or locked-in correct cells
    if (initialPrefilledMap[row][col]) return;
    if (gameBoard[row][col] != 0 && gameBoard[row][col] == solverBoard[row][col]) {
      return;
    }

    setState(() {
      if (_isNoteMode) {
        _recordHistory(row, col);

        // Clear any wrong number in the cell before adding notes
        if (gameBoard[row][col] != 0) {
          gameBoard[row][col] = 0;
          userInputMap[row][col] = false;
        }

        // Create a new Set instance so NoteGridWidget detects the change
        final updatedNotes = Set<int>.from(notesBoard[row][col]);
        if (updatedNotes.contains(value)) {
          updatedNotes.remove(value);
        } else {
          updatedNotes.add(value);
        }
        notesBoard[row][col] = updatedNotes;
        return;
      }

      // Normal number entry
      if (gameBoard[row][col] == value) return;
      _recordHistory(row, col);
      gameBoard[row][col] = value;
      userInputMap[row][col] = true;
      notesBoard[row][col] = <int>{};

      if (value != solverBoard[row][col]) {
        mistakes++;
        if (mistakes >= 3) {
          _showFailedDialog();
          return;
        }
      } else {
        _clearMatchingPeerNotes(row, col, value);
      }

      if (_checkGameSuccess()) {
        _showSuccessDialog();
      }
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameSuccessDialog(
        onRestart: () {
          setState(() {
            _startNewGame();
          });
        },
      ),
    );
  }

  void _showFailedDialog() {
    _isPaused = true;
    _timer?.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GameFailedDialog(
        onRestart: () {
          setState(() {
            _startNewGame();
          });
        },
      ),
    );
  }

  void _showRestartConfirmDialog() {
    final bool wasAlreadyPaused = _isPaused;
    bool didRestart = false;

    if (!wasAlreadyPaused) {
      setState(() {
        _isPaused = true;
      });
    }

    showDialog(
      context: context,
      builder: (context) => RestartConfirmDialog(
        onConfirm: () {
          didRestart = true;
          setState(() {
            _startNewGame();
          });
        },
      ),
    ).then((_) {
      if (!didRestart && mounted && !wasAlreadyPaused) {
        setState(() {
          _isPaused = false;
        });
      }
    });
  }

  int get _totalHoles {
    int count = 0;
    for (var row in initialPrefilledMap) {
      for (var isPrefilled in row) {
        if (!isPrefilled) count++;
      }
    }
    return count;
  }

  bool _checkGameSuccess() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (gameBoard[r][c] != solverBoard[r][c]) {
          return false;
        }
      }
    }
    return true;
  }

  void _showPauseDialog() {
    setState(() {
      _isPaused = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => GamePauseDialog(
        formattedTime: _formattedTime,
        mistakes: mistakes,
        difficulty: widget.difficulty,
        onResume: () {
          setState(() {
            _isPaused = false;
          });
        },
      ),
    );
  }

  void _showExitConfirmDialog() {
    final bool wasAlreadyPaused = _isPaused;
    bool didExit = false;

    if (!wasAlreadyPaused) {
      setState(() {
        _isPaused = true;
      });
    }

    showDialog(
      context: context,
      builder: (context) => GoBackDialog(
        onConfirm: () {
          didExit = true;
          this.context.go('/'); // Navigates directly to HomeScreen
        },
      ),
    ).then((_) {
      if (!didExit && mounted && !wasAlreadyPaused) {
        setState(() {
          _isPaused = false;
        });
      }
    });
  }

  Color _getCellBackgroundColor({required int row, required int col, required int value, required bool isSelected, required bool isPrefilled}) {
    if (isSelected) {
      return Colors.blue.withOpacity(0.25);
    }

    if (selectedContainerIndex != -1) {
      int selectedRow = selectedContainerIndex ~/ 9;
      int selectedCol = selectedContainerIndex % 9;
      int selectedValue = gameBoard[selectedRow][selectedCol];

      // Highlight matching numbers across the board
      if (value != 0 && value == selectedValue) {
        return Colors.blue.withOpacity(0.18);
      }

      // Highlight same row, column, or 3x3 box
      bool isSameRow = row == selectedRow;
      bool isSameCol = col == selectedCol;
      bool isSameBox = (row ~/ 3 == selectedRow ~/ 3) && (col ~/ 3 == selectedCol ~/ 3);

      if (isSameRow || isSameCol || isSameBox) {
        return Colors.blueGrey.withOpacity(0.12);
      }
    }

    return isPrefilled ? Colors.grey.shade100 : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    int selectedValue = 0;
    if (selectedContainerIndex != -1) {
      selectedValue = gameBoard[selectedContainerIndex ~/ 9][selectedContainerIndex % 9];
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("$_filledCount / $_totalHoles"),
        leading: IconButton(tooltip: 'Back to Main Screen', icon: const Icon(Icons.arrow_back), onPressed: _showExitConfirmDialog),
        actions: [
          IconButton(onPressed: _showRestartConfirmDialog, icon: Icon(Icons.restart_alt)),
          IconButton(
            tooltip: _isPaused ? 'Resume' : 'Pause',
            onPressed: () {
              if (_isPaused) {
                setState(() {
                  _isPaused = false;
                });
              } else {
                _showPauseDialog();
              }
            },
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 7,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: GridView.builder(
                key: _gridKey,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9, crossAxisSpacing: 4, mainAxisSpacing: 4),
                itemCount: 81,
                itemBuilder: (context, index) {
                  int row = index ~/ 9;
                  int col = index % 9;
                  int value = gameBoard[row][col];
                  Set<int> cellNotes = notesBoard[row][col];

                  bool isSelected = index == selectedContainerIndex;
                  bool isPrefilled = initialPrefilledMap[row][col];
                  bool isUserEntered = userInputMap[row][col];

                  bool isCorrect = value == solverBoard[row][col];

                  BorderSide thinSide = BorderSide(color: Colors.grey.shade400, width: 0.8);
                  BorderSide thickSide = const BorderSide(color: Colors.black87, width: 2.0);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _isPaused
                        ? null
                        : () {
                            setState(() {
                              selectedContainerIndex = index;
                            });
                          },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _isPaused
                            ? Colors.grey.shade200
                            : _getCellBackgroundColor(row: row, col: col, value: value, isSelected: isSelected, isPrefilled: isPrefilled),
                        border: isSelected && !_isPaused
                            ? Border.all(color: Colors.blue, width: 2.5)
                            : Border(
                                top: row % 3 == 0 ? thickSide : thinSide,
                                left: col % 3 == 0 ? thickSide : thinSide,
                                right: col == 8 ? thickSide : BorderSide.none,
                                bottom: row == 8 ? thickSide : BorderSide.none,
                              ),
                      ),
                      child: _isPaused
                          ? const SizedBox.shrink()
                          : value != 0
                          ? Text(
                              '$value',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: !isUserEntered ? Colors.black : (isCorrect ? Colors.blue : Colors.red),
                              ),
                            )
                          : cellNotes.isNotEmpty
                          ? NoteGridWidget(notes: cellNotes, highlightedNumber: selectedValue)
                          : const SizedBox.shrink(),
                    ),
                  );
                },
              ),
            ),
          ),
          GameActionButtonWidget(
            canUndo: _history.isNotEmpty,
            isNoteMode: _isNoteMode,
            onUndo: _undo,
            onErase: _eraseCell,
            onToggleNotes: () {
              setState(() {
                _isNoteMode = !_isNoteMode;
              });
            },
            onHint: hintsRemaining > 0 ? _useHint : () {},
          ),
          Expanded(flex: 2, child: NumberPadWidget(numberOnClick: _isPaused ? (_) {} : _handleNumberInput)),
        ],
      ),
    );
  }
}
