import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/textfield.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:fyp/firebase/trip_firebase.dart';

class NewBudget extends StatefulWidget {
  final String tripName;
  const NewBudget({super.key, required this.tripName});

  @override
  State<NewBudget> createState() => _NewBudgetState();
}

class _NewBudgetState extends State<NewBudget> {
  final FirestoreService firestoreService = FirestoreService();

  final TextEditingController currencyController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();

  void _save() async {
    if (budgetController.text.isEmpty) {
      errorMsg("Please enter your budget.");
      return;
    }

    double? budget;
    try {
      budget = double.parse(budgetController.text);
      if (budget <= 0) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    } catch (e) {
      errorMsg('Please enter a valid number for the budget.');
      return;
    }

    // Get the current user
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    final tripName = widget.tripName;

    if (tripName == null || tripName.isEmpty) {
      errorMsg("Invalid trip ID.");
      return;
    }

    // Save budget details to Firestore
    await firestoreService.addBudget(
      user.uid,
      tripName,
      currencyController.text,
      budget,
    );

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Budget saved successfully!')),
    );

    Navigator.pop(context);
  }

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
                onPressed: () {
                  _save();
                },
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
                // Title text
                Text(
                  "Add New Budget",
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

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // Currency label
                const Text(
                  'Currency : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Currency picker
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: TextFormField(
                    controller: currencyController,
                    decoration: InputDecoration(
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color.fromARGB(255, 155, 181, 206)),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color.fromARGB(255, 0, 55, 255)),
                      ),
                      fillColor: const Color.fromARGB(255, 220, 228, 255),
                      filled: false,
                      hintText: 'Select Currency',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                    readOnly: true,
                    onTap: () {
                      showCurrencyPicker(
                        context: context,
                        onSelect: (Currency currency) {
                          setState(() {
                            currencyController.text = currency.symbol + " ";
                          });
                        },
                      );
                    },
                  ),
                ),

                const SizedBox(height: 40),

                // Total Budget label
                const Row(
                  children: [
                    Text(
                      'Total Budget : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '*',
                      style: TextStyle(
                        color: Color.fromARGB(255, 255, 79, 79),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Budget input field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: TextFormField(
                    controller: budgetController,
                    decoration: InputDecoration(
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color.fromARGB(255, 155, 181, 206)),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Color.fromARGB(255, 0, 55, 255)),
                      ),
                      fillColor: const Color.fromARGB(255, 220, 228, 255),
                      filled: false,
                      hintText: 'Enter Budget',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
