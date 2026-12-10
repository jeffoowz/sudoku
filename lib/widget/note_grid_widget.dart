import 'package:material_ui/material_ui.dart';

class NoteGridWidget extends StatelessWidget {
  final Set<int>? notes;
  final int? highlightedNumber;

  const NoteGridWidget({super.key, this.notes, this.highlightedNumber});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
        itemCount: 9,
        itemBuilder: (context, noteIndex) {
          int noteNumber = noteIndex + 1;
          bool? hasNote = notes?.contains(noteNumber);
          bool isMatchingNote = hasNote == true && highlightedNumber != 0 && noteNumber == highlightedNumber;
          return Center(
            child: Text(
              hasNote == true ? '$noteNumber' : '',
              style: TextStyle(
                fontSize: 9,
                height: 1.0,
                fontWeight: isMatchingNote ? FontWeight.bold : FontWeight.normal,
                color: isMatchingNote ? Colors.blue : Colors.grey.shade700,
              ),
            ),
          );
        },
      ),
    );
  }
}
