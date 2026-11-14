import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/service/game_service.dart';
import 'package:sudoku/widget/dialog/go_back_dialog.dart';
import 'package:sudoku/widget/dialog/game_failed_dialog.dart';
import 'package:sudoku/widget/dialog/game_pause_dialog.dart';
import 'package:sudoku/widget/dialog/game_reset_dialog.dart';
import 'package:sudoku/widget/dialog/game_success_dialog.dart';
import 'package:sudoku/widget/number_pad_widget.dart';

class GameScreen extends StatefulWidget {
  final Difficulty? difficulty;
  final String? gameId;
  const GameScreen({super.key, this.difficulty, this.gameId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameService gameService = GameService();
  late List<List<int>> gameBoard;
  late List<List<int>> solverBoard;
  late List<List<bool>> userInputMap;
  late List<List<bool>> initialPrefilledMap;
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
    selectedContainerIndex = -1;
    mistakes = 0;

    _elapsedSeconds = 0;
    _isPaused = false;
    _startTimer();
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

  int get _filledCount {
    int count = 0;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        // Counts boxes the user has entered a non-zero number into
        if (userInputMap[r][c] && gameBoard[r][c] != 0) {
          count++;
        }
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

  void _showRestartConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => RestartConfirmDialog(
        onConfirm: () {
          setState(() {
            _startNewGame();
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

  @override
  Widget build(BuildContext context) {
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
                  bool isSelected = index == selectedContainerIndex;
                  bool isPrefilled = initialPrefilledMap[row][col];
                  bool isUserEntered = userInputMap[row][col];

                  bool isCorrect = value == solverBoard[row][col];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (isPrefilled) {
                        return;
                      }
                      setState(() {
                        selectedContainerIndex = index;
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: isSelected ? Colors.blue : Colors.grey, width: isSelected ? 2.5 : 1.0),
                        color: isPrefilled ? Colors.grey.withValues(alpha: 0.2) : Colors.white,
                      ),
                      child: Text(
                        value == 0 ? '' : '$value',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: !isUserEntered ? Colors.black : (isCorrect ? Colors.blue : Colors.red),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: NumberPadWidget(
              numberOnClick: (value) {
                if (selectedContainerIndex != -1) {
                  int row = selectedContainerIndex ~/ 9;
                  int col = selectedContainerIndex % 9;

                  setState(() {
                    gameBoard[row][col] = value;
                    userInputMap[row][col] = true;

                    if (value != solverBoard[row][col]) {
                      mistakes++;

                      if (mistakes >= 3) {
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
                        return;
                      }
                    }

                    if (_checkGameSuccess()) {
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
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
