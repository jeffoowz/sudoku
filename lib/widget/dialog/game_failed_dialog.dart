import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class GameFailedDialog extends StatelessWidget {
  final VoidCallback onRestart;

  const GameFailedDialog({super.key, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 28),
          SizedBox(width: 10),
          Text("遊戲失敗"),
        ],
      ),
      content: const Text("您的錯誤次數已超過 3 次，無法繼續遊戲。請重新開始一局新遊戲！"),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            context.go("/"); // 執行重新開始邏輯
          },
          child: const Text(
            "退出",
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            onRestart(); // 執行重新開始邏輯
          },
          child: const Text(
            "重新開始",
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
