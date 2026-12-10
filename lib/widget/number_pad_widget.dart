import 'package:material_ui/material_ui.dart';

class NumberPadWidget extends StatelessWidget {
  final Function(int value) numberOnClick;

  const NumberPadWidget({super.key, required this.numberOnClick});

  @override
  Widget build(BuildContext context) {
    List<int> numberList = [1, 2, 3, 4, 5, 6, 7, 8, 9];
    return Column(
      children: [
        Row(
          children: numberList
              .map(
                (number) => Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: EdgeInsets.all(4),
                      textStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      numberOnClick(number);
                    },
                    child: Text("$number"),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
