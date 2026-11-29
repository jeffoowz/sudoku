import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/model/difficulty.dart';
import 'package:sudoku/screen/game_screen.dart';
import 'package:sudoku/screen/setting_screen.dart';
import 'package:sudoku/screen/statistic_screen.dart';
import 'package:sudoku/widget/dialog/start_new_game_dialog.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.hasStartedNewGame, this.hasStartedNewChallenge});
  final bool? hasStartedNewGame;
  final bool? hasStartedNewChallenge;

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
      body: Center(
        child: Center(
          child: Column(
            spacing: 15,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                child: Image.asset(
                  'asset/image/logo.png',
                  width: MediaQuery.sizeOf(context).width * 0.5,
                  height: MediaQuery.sizeOf(context).width * 0.5,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16.0),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.05,
                width: MediaQuery.sizeOf(context).width * 0.5,
                child: TextButton(
                  style: TextButton.styleFrom(backgroundColor: Colors.blueAccent),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (BuildContext context) {
                        return StartNewGameDialog();
                      },
                    );
                  },
                  child: Text("New Game", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.05,
                width: MediaQuery.sizeOf(context).width * 0.5,
                child: TextButton(
                  style: TextButton.styleFrom(backgroundColor: Colors.deepOrangeAccent),
                  onPressed: () {
                    context.go(Uri(path: '/statistic').toString());
                  },
                  child: Text("Statistic", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.05,
                width: MediaQuery.sizeOf(context).width * 0.5,
                child: TextButton(
                  style: TextButton.styleFrom(backgroundColor: Colors.grey),
                  onPressed: () {
                    context.go(Uri(path: '/setting').toString());
                  },
                  child: Text("Setting", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
