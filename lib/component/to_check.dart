import 'package:flutter/material.dart';

class ToCheck extends StatelessWidget {
  final String itemList;
  final bool checkItem;
  Function(bool?)? onChanged;

  ToCheck({super.key, required this.itemList, required this.checkItem, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Container(
        padding: const EdgeInsets.only(top: 10, bottom: 10),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 192, 203, 243),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            //checkbox
            Checkbox(value: checkItem, onChanged: onChanged),

            //checklist name
            Text(itemList),
          ],
        ),
      ),
    );
  }
}
