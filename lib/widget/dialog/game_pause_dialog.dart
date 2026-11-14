import 'package:material_ui/material_ui.dart';
import 'package:sudoku/model/difficulty.dart';

class GamePauseDialog extends StatelessWidget {
  final String formattedTime;
  final int mistakes;
  final Difficulty? difficulty;
  final VoidCallback onResume;

  const GamePauseDialog({super.key, required this.formattedTime, required this.mistakes, this.difficulty, required this.onResume});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Center(
        child: Text('Pause', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatRow('Time Spent', formattedTime),
          const SizedBox(height: 12),
          _buildStatRow('Mistakes', '$mistakes / 3'),
          const SizedBox(height: 12),
          _buildStatRow('Difficulty', difficulty?.name.toUpperCase() ?? 'NORMAL'),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onResume();
          },
          child: const Text('Resume Game'),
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
