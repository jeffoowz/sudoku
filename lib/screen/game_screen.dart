import 'package:flutter/material.dart';
import 'package:sudoku/model/difficulty.dart';

class GameScreen extends StatefulWidget {
  final Difficulty? difficulty;
  final String? gameId;
  const GameScreen({super.key, this.difficulty, this.gameId});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    return GridView.count(
      primary: false,
      padding: const EdgeInsets.all(20),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      crossAxisCount: 9,
      children: <Widget>[],
    );
  }
}
