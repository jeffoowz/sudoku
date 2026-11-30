import 'dart:async';
import 'dart:math';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/model/game_history.dart';
import 'package:sudoku/model/saved_game.dart';
import 'package:sudoku/model/submission.dart';
import 'package:sudoku/model/user_preference.dart';
import 'package:sudoku/repository/saved_game_repository.dart';
import 'package:sudoku/repository/submission_repository.dart';
import 'package:sudoku/repository/user_preference_repository.dart';
import 'package:sudoku/service/game_service.dart';
import 'package:sudoku/widget/dialog/game_failed_dialog.dart';
import 'package:sudoku/widget/dialog/game_pause_dialog.dart';
import 'package:sudoku/widget/dialog/game_reset_dialog.dart';
import 'package:sudoku/widget/dialog/game_success_dialog.dart';
import 'package:sudoku/widget/dialog/go_back_dialog.dart';
import 'package:sudoku/widget/game_action_button_widget.dart';
import 'package:sudoku/widget/game_board_widget.dart';
import 'package:sudoku/widget/number_pad_widget.dart';

import '../util/app_localizations.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  final String? gameId;
  final bool isContinue;

  const GameScreen({super.key, this.difficulty = Difficulty.MEDIUM, this.gameId, this.isContinue = false});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int hintsRemaining = 3;
  static const int maxHints = 3;
  final GameService gameService = GameService();
  final SavedGameRepository _savedGameRepository = SavedGameRepository();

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
  DateTime? _gameStartTime;
  bool _hasSavedSubmission = false;
  bool _isBoardInitialized = false;
  UserPreference _userPreference = UserPreference();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    if (widget.isContinue) {
      _loadSavedGame();
    } else {
      _startNewGame(isInitial: true);
    }
  }

  Future<void> _loadPreferences() async {
    final pref = await UserPreferenceRepository().getPreferences();
    if (mounted) {
      setState(() {
        _userPreference = pref;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_isBoardInitialized && !_hasSavedSubmission && !_checkGameSuccess() && mistakes < 3) {
      _saveProgress();
    }
    super.dispose();
  }

  Future<void> _loadSavedGame() async {
    final savedGame = await _savedGameRepository.getSavedGame();
    if (savedGame != null && mounted) {
      setState(() {
        _gridKey = UniqueKey();
        gameBoard = savedGame.gameBoard;
        solverBoard = savedGame.solverBoard;
        userInputMap = savedGame.userInputMap;
        initialPrefilledMap = savedGame.initialPrefilledMap;
        notesBoard = savedGame.notesBoard;
        mistakes = savedGame.mistakes;
        hintsRemaining = savedGame.hintsRemaining;
        _elapsedSeconds = savedGame.elapsedSeconds;
        _gameStartTime = savedGame.startTime;
        _hasSavedSubmission = false;
        _history.clear();
        _isNoteMode = false;
        selectedContainerIndex = -1;
        _isPaused = false;
        _isBoardInitialized = true;
        _startTimer();
      });
    } else {
      _startNewGame(isInitial: true);
    }
  }

  void _saveSubmission({required bool isWon, bool isCompleted = true}) {
    if (_hasSavedSubmission) return;
    _hasSavedSubmission = true;
    final startTime = _gameStartTime ?? DateTime.now().subtract(Duration(seconds: _elapsedSeconds));
    final submission = Submission(
      difficulty: (widget.difficulty ?? Difficulty.MEDIUM).name,
      mistakeCount: mistakes,
      maxMistakeAllowed: 3,
      startTime: startTime,
      finishedTime: DateTime.now(),
      isWon: isWon,
      isCompleted: isCompleted,
    );
    SubmissionRepository().insertSubmission(submission);
    _savedGameRepository.clearSavedGame();
  }

  void _recordUncompletedSubmission() {
    _saveSubmission(isWon: false, isCompleted: false);
  }

  void _saveProgress() {
    if (!_isBoardInitialized || _hasSavedSubmission || _checkGameSuccess() || mistakes >= 3) return;
    final savedGame = SavedGame(
      difficulty: (widget.difficulty ?? Difficulty.MEDIUM).name,
      gameBoard: gameBoard,
      solverBoard: solverBoard,
      userInputMap: userInputMap,
      initialPrefilledMap: initialPrefilledMap,
      notesBoard: notesBoard,
      mistakes: mistakes,
      hintsRemaining: hintsRemaining,
      elapsedSeconds: _elapsedSeconds,
      startTime: _gameStartTime ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _savedGameRepository.saveGame(savedGame);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused && mounted) {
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

  void _startNewGame({bool isInitial = false}) {
    if (!isInitial && _isBoardInitialized && !_hasSavedSubmission && _gameStartTime != null) {
      _recordUncompletedSubmission();
    }
    _gridKey = UniqueKey();
    _gameStartTime = DateTime.now();
    _hasSavedSubmission = false;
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
    _isBoardInitialized = true;
    _startTimer();
    _saveProgress();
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
    _saveProgress();
  }

  void _eraseCell() {
    if (selectedContainerIndex == -1) return;
    int row = selectedContainerIndex ~/ 9;
    int col = selectedContainerIndex % 9;
    if (initialPrefilledMap[row][col]) return;

    if (gameBoard[row][col] == 0 && notesBoard[row][col].isEmpty) return;

    setState(() {
      _recordHistory(row, col);
      gameBoard[row][col] = 0;
      userInputMap[row][col] = false;
      notesBoard[row][col].clear();
    });
    _saveProgress();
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
      } else {
        _saveProgress();
      }
    });
  }

  int get _filledCount {
    if (!_isBoardInitialized) return 0;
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

    if (initialPrefilledMap[row][col]) return;
    if (gameBoard[row][col] != 0 && gameBoard[row][col] == solverBoard[row][col]) {
      return;
    }

    setState(() {
      if (_isNoteMode) {
        _recordHistory(row, col);

        if (gameBoard[row][col] != 0) {
          gameBoard[row][col] = 0;
          userInputMap[row][col] = false;
        }

        final updatedNotes = Set<int>.from(notesBoard[row][col]);
        if (updatedNotes.contains(value)) {
          updatedNotes.remove(value);
        } else {
          updatedNotes.add(value);
        }
        notesBoard[row][col] = updatedNotes;
        _saveProgress();
        return;
      }

      if (gameBoard[row][col] == value) return;
      _recordHistory(row, col);
      gameBoard[row][col] = value;
      userInputMap[row][col] = true;
      notesBoard[row][col] = <int>{};

      if (value != solverBoard[row][col]) {
        mistakes++;
        if (_userPreference.enableErrorCount && mistakes >= 3) {
          _showFailedDialog();
          return;
        } else {
          _saveProgress();
        }
      } else {
        _clearMatchingPeerNotes(row, col, value);
        if (_checkGameSuccess()) {
          _showSuccessDialog();
        } else {
          _saveProgress();
        }
      }
    });
  }

  void _showSuccessDialog() {
    _saveSubmission(isWon: true, isCompleted: true);
    _isPaused = true;
    _timer?.cancel();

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
    _saveSubmission(isWon: false, isCompleted: true);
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
    if (!_isBoardInitialized) return 0;
    int count = 0;
    for (var row in initialPrefilledMap) {
      for (var isPrefilled in row) {
        if (!isPrefilled) count++;
      }
    }
    return count;
  }

  bool _checkGameSuccess() {
    if (!_isBoardInitialized) return false;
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
    _saveProgress();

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
    _saveProgress();

    showDialog(
      context: context,
      builder: (context) => GoBackDialog(
        onConfirm: () {
          didExit = true;
          this.context.go('/');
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

  @override
  Widget build(BuildContext context) {
    if (!_isBoardInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("$_filledCount / $_totalHoles"),
        leading: IconButton(tooltip: context.tr("leave_game"), icon: const Icon(Icons.arrow_back), onPressed: _showExitConfirmDialog),
        actions: [
          IconButton(onPressed: _showRestartConfirmDialog, icon: const Icon(Icons.restart_alt)),
          IconButton(
            tooltip: _isPaused ? context.tr("resume") : context.tr("pause"),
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
            child: GameBoardWidget(
              gridKey: _gridKey,
              gameBoard: gameBoard,
              solverBoard: solverBoard,
              userInputMap: userInputMap,
              initialPrefilledMap: initialPrefilledMap,
              notesBoard: notesBoard,
              selectedContainerIndex: selectedContainerIndex,
              isPaused: _isPaused,
              onCellTap: (index) {
                setState(() {
                  selectedContainerIndex = index;
                });
              },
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
            hintsRemaining: hintsRemaining,
            onHint: hintsRemaining > 0 ? _useHint : () {},
          ),
          const Spacer(),
          Expanded(flex: 2, child: NumberPadWidget(numberOnClick: _isPaused ? (_) {} : _handleNumberInput)),
        ],
      ),
    );
  }
}
