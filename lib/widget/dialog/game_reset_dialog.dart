import 'package:material_ui/material_ui.dart';

class RestartConfirmDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const RestartConfirmDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Level'),
      content: const Text('This will start a new game.'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
