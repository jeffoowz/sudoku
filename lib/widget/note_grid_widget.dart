import 'package:material_ui/material_ui.dart';

class NoteGridWidget extends StatelessWidget {
  final Set<int> notes;

  const NoteGridWidget({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(2.0),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
        itemCount: 9,
        itemBuilder: (context, idx) {
          int num = idx + 1;
          return Center(
            child: Text(
              notes.contains(num) ? '$num' : '',
              style: const TextStyle(fontSize: 9, height: 1.0, color: Colors.black54, fontWeight: FontWeight.w600),
            ),
          );
        },
      ),
    );
  }
}
