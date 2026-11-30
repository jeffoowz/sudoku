import 'package:material_ui/material_ui.dart';

import '../../util/app_localizations.dart';

class GoBackDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const GoBackDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr("leave_game")),
      content: Text(context.tr("leave_game_content")),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.tr("cancel"))),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(); // Close the dialog
            onConfirm(); // Navigate back to the main screen
          },
          child: Text(context.tr("exit")),
        ),
      ],
    );
  }
}
