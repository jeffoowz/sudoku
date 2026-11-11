import 'package:flutter/material.dart';

class NumberPadWidget extends StatelessWidget {
  final Function(int value) numberOnClick;

  const NumberPadWidget({super.key, required this.numberOnClick});

  @override
  Widget build(BuildContext context) {
    List<int> numberList = [1, 2, 3, 4, 5, 6, 7, 8, 9];
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(elevation: 0),
                onPressed: () {},
                child: Column(
                  children: [
                    IconButton(onPressed: () {}, icon: Icon(Icons.recycling)),

                    Text("Undo"),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  IconButton(onPressed: () {}, icon: Icon(Icons.recycling)),
                  Text("Erase"),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  IconButton(onPressed: () {}, icon: Icon(Icons.recycling)),
                  Text("Notes"),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  IconButton(onPressed: () {}, icon: Icon(Icons.recycling)),
                  Text("Hints"),
                ],
              ),
            ),
          ],
        ),
        Row(
          children: numberList
              .map(
                (number) => Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.blue,
                      padding: EdgeInsets.all(4),
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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
