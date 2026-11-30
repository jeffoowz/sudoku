import 'package:material_ui/material_ui.dart';

import '../util/app_localizations.dart';

class GameActionButtonWidget extends StatelessWidget {
  final VoidCallback onUndo;
  final VoidCallback onErase;
  final VoidCallback onToggleNotes;
  final VoidCallback onHint;
  final int hintsRemaining;
  final bool canUndo;
  final bool isNoteMode;

  const GameActionButtonWidget({
    super.key,
    required this.onUndo,
    required this.onErase,
    required this.onToggleNotes,
    required this.onHint,
    required this.hintsRemaining,
    required this.canUndo,
    required this.isNoteMode,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            style: ElevatedButton.styleFrom(enableFeedback: false, overlayColor: Colors.transparent),
            onPressed: canUndo ? onUndo : null,
            child: Column(
              children: [
                IconButton(onPressed: canUndo ? onUndo : null, icon: const Icon(Icons.replay, size: 32)),
                Text(context.tr("undo")),
              ],
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            style: ElevatedButton.styleFrom(enableFeedback: false, overlayColor: Colors.transparent),
            onPressed: onErase,
            child: Column(
              children: [
                IconButton(onPressed: onErase, icon: const Icon(Icons.backspace_outlined, size: 32)),
                Text(context.tr("erase")),
              ],
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            style: ElevatedButton.styleFrom(enableFeedback: false, overlayColor: Colors.transparent),
            onPressed: onToggleNotes,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: onToggleNotes,
                      icon: Icon(Icons.edit_note, size: 32, color: isNoteMode ? Colors.blue : null),
                    ),
                    Positioned(
                      top: 2,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(color: isNoteMode ? Colors.blue : Colors.grey.shade600, borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          isNoteMode ? context.tr("on") : context.tr("off"),
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  context.tr("note"),
                  style: TextStyle(color: isNoteMode ? Colors.blue : null, fontWeight: isNoteMode ? FontWeight.bold : null),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            style: ElevatedButton.styleFrom(enableFeedback: false, overlayColor: Colors.transparent),
            onPressed: onHint,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onHint,
                  icon: Badge.count(count: hintsRemaining, child: const Icon(Icons.lightbulb, size: 32)),
                ),
                Text(context.tr("hint")),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
