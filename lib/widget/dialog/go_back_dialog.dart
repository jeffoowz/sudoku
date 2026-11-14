import 'package:material_ui/material_ui.dart';

class GoBackDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const GoBackDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Leave Game?'),
      content: const Text('Are you sure you want to go back to the main screen? Your current progress will be lost.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog
            onConfirm(); // Navigate back to the main screen
          },
          child: const Text('Leave'),
        ),
      ],
    );
  }
}
