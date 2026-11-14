import 'package:material_ui/material_ui.dart';

class GameSuccessDialog extends StatelessWidget {
  final VoidCallback onRestart;

  const GameSuccessDialog({super.key, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
          SizedBox(width: 10),
          Text("恭喜通關！"),
        ],
      ),
      content: const Text("太厲害了！您已經成功解開了這個數獨謎題！"),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // 關閉彈窗
            onRestart(); // 執行新遊戲邏輯
          },
          child: const Text(
            "再玩一局",
            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
