import 'package:material_ui/material_ui.dart';
import 'package:sudoku/widget/note_grid_widget.dart';

class GameBoardWidget extends StatelessWidget {
  final Key gridKey;
  final List<List<int>> gameBoard;
  final List<List<int>> solverBoard;
  final List<List<bool>> userInputMap;
  final List<List<bool>> initialPrefilledMap;
  final List<List<Set<int>>> notesBoard;
  final int selectedContainerIndex;
  final bool isPaused;
  final ValueChanged<int> onCellTap;

  const GameBoardWidget({
    super.key,
    required this.gridKey,
    required this.gameBoard,
    required this.solverBoard,
    required this.userInputMap,
    required this.initialPrefilledMap,
    required this.notesBoard,
    required this.selectedContainerIndex,
    required this.isPaused,
    required this.onCellTap,
  });

  Color _getCellBackgroundColor({required int row, required int col, required int value, required bool isSelected, required bool isPrefilled}) {
    if (isSelected) {
      return Colors.blue.withValues(alpha: 0.25);
    }

    if (selectedContainerIndex != -1) {
      int selectedRow = selectedContainerIndex ~/ 9;
      int selectedCol = selectedContainerIndex % 9;
      int selectedValue = gameBoard[selectedRow][selectedCol];

      if (value != 0 && value == selectedValue) {
        return Colors.blue.withValues(alpha: 0.18);
      }

      bool isSameRow = row == selectedRow;
      bool isSameCol = col == selectedCol;
      bool isSameBox = (row ~/ 3 == selectedRow ~/ 3) && (col ~/ 3 == selectedCol ~/ 3);

      if (isSameRow || isSameCol || isSameBox) {
        return Colors.blueGrey.withValues(alpha: 0.12);
      }
    }

    return isPrefilled ? Colors.grey.shade100 : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    int selectedValue = 0;
    if (selectedContainerIndex != -1) {
      selectedValue = gameBoard[selectedContainerIndex ~/ 9][selectedContainerIndex % 9];
    }

    return Padding(
      padding: const EdgeInsets.all(5),
      child: GridView.builder(
        key: gridKey,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 9, crossAxisSpacing: 4, mainAxisSpacing: 4),
        itemCount: 81,
        itemBuilder: (context, index) {
          int row = index ~/ 9;
          int col = index % 9;
          int value = gameBoard[row][col];
          Set<int> cellNotes = notesBoard[row][col];

          bool isSelected = index == selectedContainerIndex;
          bool isPrefilled = initialPrefilledMap[row][col];
          bool isUserEntered = userInputMap[row][col];
          bool isCorrect = value == solverBoard[row][col];

          BorderSide thinSide = BorderSide(color: Colors.grey.shade400, width: 0.8);
          BorderSide thickSide = BorderSide(color: Colors.grey.shade400, width: 0.8);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isPaused ? null : () => onCellTap(index),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isPaused
                    ? Colors.grey.shade200
                    : _getCellBackgroundColor(row: row, col: col, value: value, isSelected: isSelected, isPrefilled: isPrefilled),
                border: isSelected && !isPaused
                    ? Border.all(color: Colors.blue, width: 2.5)
                    : Border(
                        top: row % 3 == 0 ? thickSide : thinSide,
                        left: col % 3 == 0 ? thickSide : thinSide,
                        right: col == 8 ? thickSide : BorderSide.none,
                        bottom: row == 8 ? thickSide : BorderSide.none,
                      ),
              ),
              child: isPaused
                  ? const SizedBox.shrink()
                  : value != 0
                  ? Text(
                      '$value',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: !isUserEntered ? Colors.black : (isCorrect ? Colors.blue : Colors.red),
                      ),
                    )
                  : cellNotes.isNotEmpty
                  ? NoteGridWidget(notes: cellNotes, highlightedNumber: selectedValue)
                  : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
