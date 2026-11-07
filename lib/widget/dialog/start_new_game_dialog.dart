import 'package:flutter/material.dart';

import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/service/game_service.dart';

Widget generateMenuItem(BuildContext context, String difficulty, String displayText) {
  return Expanded(
    child: Container(
      width: double.infinity,
      child: TextButton(
        style: TextButton.styleFrom(),
        onPressed: () {
          context.go(Uri(path: '/game', queryParameters: {'difficulty': difficulty}).toString());
        },
        child: Text(displayText),
      ),
    ),
  );
}

class StartNewGameDialog extends StatelessWidget {
  const StartNewGameDialog({super.key});
  @override
  Widget build(BuildContext context) {
    final List<Map> menuItem = [
      {"difficulty": "EASY", "displayText": "Easy"},
      {"difficulty": "MEDIUM", "displayText": "Medium"},
      {"difficulty": "HARD", "displayText": "Hard"},
      {"difficulty": "EXPERT", "displayText": "Expert"},
      {"difficulty": "MASTER", "displayText": "Master"},
      {"difficulty": "EXTREMELY_HARD", "displayText": "Extremely Hard"},
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.4,
      width: MediaQuery.sizeOf(context).width * 0.95,
      child: Column(
        spacing: 5,
        children: menuItem.map((item) {
          return generateMenuItem(context, item["difficulty"], item["displayText"]);
        }).toList(),
      ),
    );
  }
}
