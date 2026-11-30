import 'package:material_ui/material_ui.dart';
import 'package:sudoku/model/difficulty.dart';

import '../../util/app_localizations.dart';

class GamePauseDialog extends StatelessWidget {
  final String formattedTime;
  final int mistakes;
  final Difficulty difficulty;
  final VoidCallback onResume;

  const GamePauseDialog({super.key, required this.formattedTime, required this.mistakes, required this.difficulty, required this.onResume});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Center(
        child: Text(context.tr("pause"), style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatRow(context.tr("time_spent"), formattedTime),
          const SizedBox(height: 12),
          _buildStatRow(context.tr("mistakes"), '$mistakes / 3'),
          const SizedBox(height: 12),
          _buildStatRow(context.tr("difficulty"), context.tr(difficulty.name.toUpperCase())),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onResume();
          },
          child: Text(context.tr("resume_game")),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
