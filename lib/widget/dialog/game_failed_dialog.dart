import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../util/app_localizations.dart';

class GameFailedDialog extends StatelessWidget {
  final VoidCallback onRestart;

  const GameFailedDialog({super.key, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 28),
          SizedBox(width: 10),
          Text(context.tr("game_failed")),
        ],
      ),
      content: Text(context.tr("game_failed_content")),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            context.go("/"); // 執行重新開始邏輯
          },
          child: Text(
            context.tr("exit"),
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            onRestart(); // 執行重新開始邏輯
          },
          child: Text(
            context.tr("restart"),
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
