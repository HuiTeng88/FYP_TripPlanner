import 'package:flutter/material.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/component/to_check.dart';
import 'package:fyp/firebase/trip_firebase.dart';

class AddCloth extends StatefulWidget {
  const AddCloth({super.key});

  @override
  State<AddCloth> createState() => _AddClothState();
}

class _AddClothState extends State<AddCloth> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final newItemController = TextEditingController();

  // Check list item
  List checklistItem = [
    [
      'Underwear',
      false
    ],
    [
      'Socks',
      false
    ],
    [
      'T-Shirts',
      false
    ],
  ];

  // Checkbox tap
  void checkboxChanged(bool? value, int index) {
    setState(() {
      checklistItem[index][1] = !checklistItem[index][1];
    });
  }

  void addNewItem() {
    if (newItemController.text.isNotEmpty) {
      setState(() {
        checklistItem.add([
          newItemController.text,
          false
        ]);
        newItemController.clear();
      });
    }

    //Navigator.pop(context);
  }

  // Save checklist
  void _save() {
    // Implement save functionality here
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
                onPressed: _save,
              ),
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

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Trip name input field
            MyTextField(
              controller: newItemController,
              hintText: 'Enter new item',
              obscureText: false,
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                addNewItem();
              },
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(5),
                      color: const Color.fromARGB(255, 150, 172, 252),
                    ),
                  ),
                  const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // Checklist items
            Expanded(
              child: ListView.builder(
                itemCount: checklistItem.length,
                itemBuilder: (context, index) {
                  return ToCheck(
                    itemList: checklistItem[index][0],
                    checkItem: checklistItem[index][1],
                    onChanged: (value) => checkboxChanged(value, index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
