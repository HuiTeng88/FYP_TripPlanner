import 'package:flutter/material.dart';

class AddCloth extends StatefulWidget {
  const AddCloth({super.key});

  @override
  State<AddCloth> createState() => _AddClothState();
}

class _AddClothState extends State<AddCloth> {
  void _save() {
    //save checklist
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),

      // App bar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 10.0, right: 20.0),
              child: IconButton(
                  icon: const Icon(
                    Icons.save,
                    size: 35,
                    color: Colors.black,
                  ),
                  onPressed: _save),
            ),
          ],

          // Leading back button with padding
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 30,
                color: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context); // Go back to the previous screen
              },
            ),
          ),

          // Title
          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, left: 20.0),
            child: Row(
              children: [
                // Title text
                Text(
                  "Add Clothing",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),

                  
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
