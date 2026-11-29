import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sudoku/model/saved_game.dart';
import 'package:sudoku/repository/saved_game_repository.dart';
import 'package:sudoku/widget/dialog/start_new_game_dialog.dart';

import '../util/app_localizations.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.hasStartedNewGame, this.hasStartedNewChallenge});
  final bool? hasStartedNewGame;
  final bool? hasStartedNewChallenge;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final SavedGameRepository _savedGameRepository = SavedGameRepository();
  SavedGame? _activeSavedGame;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkSavedGame();
  }

  Future<void> _checkSavedGame() async {
    final savedGame = await _savedGameRepository.getSavedGame();
    if (mounted) {
      setState(() {
        _activeSavedGame = savedGame;
        _isLoading = false;
      });
    }
  }

  void _openNewGameDialog() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return const StartNewGameDialog();
      },
    ).then((_) {
      _checkSavedGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth = MediaQuery.sizeOf(context).width * 0.55;
    final buttonHeight = MediaQuery.sizeOf(context).height * 0.055;

    return Scaffold(
      body: Center(
        child: Column(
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
            const SizedBox(height: 24.0),
            if (!_isLoading && _activeSavedGame != null) ...[
              SizedBox(
                height: buttonHeight,
                width: buttonWidth,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  onPressed: () {
                    context.go(Uri(path: '/game', queryParameters: {'isContinue': 'true'}).toString());
                  },
                  child: Text(
                    context.tr("continue_game"),
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ] else ...[
              SizedBox(
                height: buttonHeight,
                width: buttonWidth,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  onPressed: _openNewGameDialog,
                  child: Text(
                    context.tr("new_game"),
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12.0),
            SizedBox(
              height: buttonHeight,
              width: buttonWidth,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () {
                  context.go(Uri(path: '/statistic').toString());
                },
                child: Text(context.tr("statistic"), style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 12.0),
            SizedBox(
              height: buttonHeight,
              width: buttonWidth,
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.grey,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () {
                  context.go(Uri(path: '/setting').toString());
                },
                child: const Text(context.tr("setting"), style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
