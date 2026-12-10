import 'package:material_ui/material_ui.dart';

import '../../util/app_localizations.dart';

class RestartConfirmDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const RestartConfirmDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr("change_level")),
      content: Text(context.tr("change_level_content")),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(context.tr("cancel")),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirm();
          },
          child: Text(context.tr("ok")),
        ),
      ],
    );
  }
}
