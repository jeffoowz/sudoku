import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:sudoku/model/submission.dart';
import 'package:sudoku/repository/saved_game_repository.dart';
import 'package:sudoku/repository/submission_repository.dart';
import 'package:sudoku/util/app_localizations.dart';

Widget generateMenuItem(BuildContext context, String difficulty, String displayText) {
  return Expanded(
    child: SizedBox(
      width: double.infinity,
      child: TextButton(
        style: TextButton.styleFrom(),
        onPressed: () async {
          final savedRepo = SavedGameRepository();
          final activeSavedGame = await savedRepo.getSavedGame();
          if (activeSavedGame != null) {
            final submission = Submission(
              difficulty: activeSavedGame.difficulty,
              mistakeCount: activeSavedGame.mistakes,
              maxMistakeAllowed: 3,
              startTime: activeSavedGame.startTime,
              finishedTime: DateTime.now(),
              isWon: false,
              isCompleted: false,
            );
            await SubmissionRepository().insertSubmission(submission);
            await savedRepo.clearSavedGame();
          }

          if (context.mounted) {
            context.go(Uri(path: '/game', queryParameters: {'difficulty': difficulty}).toString());
          }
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
    final List<Map<String, String>> menuItem = [
      {"difficulty": "EASY", "displayText": context.tr("easy")},
      {"difficulty": "MEDIUM", "displayText": context.tr("medium")},
      {"difficulty": "HARD", "displayText": context.tr("hard")},
      {"difficulty": "EXPERT", "displayText": context.tr("expert")},
      {"difficulty": "MASTER", "displayText": context.tr("master")},
      {"difficulty": "EXTREMELY_HARD", "displayText": context.tr("extreme_hard")},
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.4,
      width: MediaQuery.sizeOf(context).width * 0.95,
      child: Column(
        spacing: 5,
        children: menuItem.map((item) {
          return generateMenuItem(context, item["difficulty"]!, item["displayText"]!);
        }).toList(),
      ),
    );
  }
}
