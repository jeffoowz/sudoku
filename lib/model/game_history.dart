class MoveHistory {
  final int row;
  final int col;
  final int previousValue;
  final bool previousUserInput;
  final Set<int> previousNotes;

  MoveHistory({required this.row, required this.col, required this.previousValue, required this.previousUserInput, required this.previousNotes});
}
