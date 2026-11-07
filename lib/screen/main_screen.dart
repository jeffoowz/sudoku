import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/screen/game_screen.dart';
import 'package:sudoku/widget/dialog/start_new_game_dialog.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.hasStartedNewGame = null, this.hasStartedNewChallenge = null});
  final hasStartedNewGame;
  final hasStartedNewChallenge;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Future<void> showDialog() async {
    Navigator.push(context, MaterialPageRoute(builder: (context) => GameScreen(difficulty: Difficulty.EASY)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: "Messages",
            onPressed: () {
              // do something
            },
            icon: Badge(isLabelVisible: true, label: const Text("2"), offset: const Offset(8, -8), child: const Icon(Icons.message_outlined, size: 18)),
          ),
        ],
      ),
      body: Center(
        child: Center(
          child: Column(
            spacing: 15,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: MediaQuery.sizeOf(context).height * 0.2,
                width: MediaQuery.sizeOf(context).width * 0.3,
                decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadiusGeometry.all(Radius.circular(15))),
                padding: EdgeInsets.all(10),
                child: Column(
                  spacing: 10,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_month, color: Colors.yellowAccent),
                    Text("Daily Challenge", style: TextStyle(color: Colors.white)),
                    Text(DateFormat.MMMMd().format(DateTime.now()), style: TextStyle(color: Colors.white)),
                    TextButton(
                      onPressed: () {},
                      child: Text("Play", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.04,
                width: MediaQuery.sizeOf(context).width * 0.5,
                child: TextButton(
                  style: TextButton.styleFrom(backgroundColor: Colors.blueAccent),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (BuildContext context) {
                        return Container(child: StartNewGameDialog());
                      },
                    );
                  },
                  child: Text("New Game", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
