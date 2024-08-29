import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/component/to_check.dart';
import 'package:fyp/firebase/trip_firebase.dart';

class AddToiletries extends StatefulWidget {
  final String userEmail;
  final String tripName;

  const AddToiletries({super.key, required this.userEmail, required this.tripName});

  @override
  State<AddToiletries> createState() => _AddToiletriesState();
}

class _AddToiletriesState extends State<AddToiletries> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();
  final user = FirebaseAuth.instance.currentUser;

  // Text editing controllers
  final newItemController = TextEditingController();

  // Checklist items
  List checklistItem = [
    [
      'Toothbrush',
      false
    ],
    [
      'Toothpaste',
      false
    ],
    [
      'Floss',
      false
    ],
    [
      'Deodorant',
      false
    ],
    [
      'Shampoo',
      false
    ],
    [
      'Conditioner',
      false
    ],
    [
      'Body Wash',
      false
    ],
    [
      'Razor',
      false
    ],
    [
      'Shaving Cream',
      false
    ],
    [
      'Comb',
      false
    ],
    [
      'Hair ties / clips',
      false
    ],
    [
      'Skincare products',
      false
    ],
    [
      'Makeup',
      false
    ],
    [
      'Cotton Swab ',
      false
    ],
    [
      'Nail Clippers',
      false
    ],
    [
      'Face Mask',
      false
    ]
  ];

  // Handle checkbox state change
  void checkboxChanged(bool? value, int index) {
    setState(() {
      checklistItem[index][1] = value ?? false;
    });
  }

  // Add a new item to the checklist
  void addNewItem() {
    if (newItemController.text.isNotEmpty) {
      setState(() {
        checklistItem.insert(0, [
          newItemController.text,
          false
        ]);
        newItemController.clear();
      });
    }
  }

  // Save checklist to Firestore
  void _save() async {
    for (var item in checklistItem) {
      String checklistItemName = item[0];
      bool isChecked = item[1];

      if (isChecked) {
        try {
          await firestoreService.newChecklist(user!.email!, widget.tripName, checklistItemName);
        } catch (e) {
          errorMsg('Failed to save checklist');
          return;
        }
      }
    }

    Navigator.pop(context);
  }

  // Display error message dialog
  void errorMsg(String text) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          title: const Center(
            child: Text(
              'Error',
              style: TextStyle(fontSize: 25, color: Colors.red, fontWeight: FontWeight.w900),
            ),
          ),
          content: Text(
            text,
            style: const TextStyle(fontSize: 20, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Got It', style: TextStyle(color: Colors.black, fontSize: 18)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),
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
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 30,
                color: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, left: 20.0),
            child: Text(
              "Add Toiletries",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            MyTextField(
              controller: newItemController,
              hintText: 'Enter new item',
              obscureText: false,
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: addNewItem,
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
