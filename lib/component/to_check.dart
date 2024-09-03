import 'package:flutter/material.dart';

class ToCheck extends StatelessWidget {
  final String itemList;
  final bool checkItem;
  final String? subtitle; // Add this line for the subtitle
  final Function(bool?)? onChanged;

  ToCheck({
    super.key,
    required this.itemList,
    required this.checkItem,
    this.subtitle, // Add this line for the subtitle
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Container(
        padding: const EdgeInsets.only(top: 2, bottom: 2),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 192, 203, 243),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column( // Use Column to stack main text and subtitle
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Checkbox
                Checkbox(value: checkItem, onChanged: onChanged),

                // Checklist name
                Expanded(
                  child: Text(
                    itemList,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null && subtitle!.isNotEmpty) // Conditionally show the subtitle
              Padding(
                padding: const EdgeInsets.only(left: 40), // Indent the subtitle
                child: Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
