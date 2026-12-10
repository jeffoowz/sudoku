import 'package:material_ui/material_ui.dart';

import '../../util/app_localizations.dart';

class GameSuccessDialog extends StatelessWidget {
  final VoidCallback onRestart;

  const GameSuccessDialog({super.key, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
          const SizedBox(width: 10),
          Text(context.tr("game_success")),
        ],
      ),
      content: Text(context.tr("game_success_content")),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            onRestart(); // 執行新遊戲邏輯
          },
          child: Text(
            context.tr("play_again"),
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
