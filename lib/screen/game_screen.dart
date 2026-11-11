import 'package:flutter/material.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/service/game_service.dart';
import 'package:sudoku/util/sudoku_generator.dart';
import 'package:sudoku/widget/dialog/game_failed_dialog.dart';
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
  int selectedContainerIndex = -1;
  int mistakes = 0;
  Key _gridKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _startNewGame();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("錯誤次數: $mistakes / 3", style: const TextStyle(fontSize: 18))),
      body: Column(
        children: [
          Expanded(
            flex: 7,
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: GridView.builder(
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
                        color: isPrefilled ? Colors.grey.withOpacity(0.2) : Colors.white,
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
          Expanded(flex: 2,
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
