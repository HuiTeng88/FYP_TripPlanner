import 'package:flutter/material.dart';
import 'package:fyp/component/textfield.dart';
//import 'package:intl/intl.dart';

class NewTrip extends StatefulWidget {
  const NewTrip({super.key});

  @override
  State<NewTrip> createState() => _NewTripState();
}

class _NewTripState extends State<NewTrip> {
  // Text editing controllers
  final tripNameController = TextEditingController();
  final destinationController = TextEditingController();
  final descriptionController = TextEditingController();
  final startDateController = TextEditingController();

  // Method to show date picker and update start date field
  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        startDateController.text = pickedDate.toString().split(" ")[0];
      });
    }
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
              padding: const EdgeInsets.only(top: 20.0, right: 20.0),
              child: IconButton(
                icon: const Icon(
                  Icons.save,
                  size: 30,
                  color: Colors.black,
                ),
                onPressed: () {
                  // Handle save action here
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
                  "Add New Trip",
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
            padding: const EdgeInsets.symmetric(horizontal: 15.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Align items to the start (left)
              children: [
                const SizedBox(height: 40),

                // Trip name
                const Text(
                  'Trip name : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Trip name input field
                MyTextField(
                  controller: tripNameController,
                  hintText: 'Enter trip name',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                // Destination
                const Text(
                  'Destination : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Destination input field
                MyTextField(
                  controller: destinationController,
                  hintText: 'Enter destination',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                // Description
                const Text(
                  'Description : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Description input field
                MyTextField(
                  controller: descriptionController,
                  hintText: 'Enter description',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                // Start date
                const Text(
                  'Start Date : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Start date selection
                GestureDetector(
                  onTap: () {
                    _selectStartDate(context);
                  },
                  child: AbsorbPointer(
                    child: MyTextField(
                      controller: startDateController,
                      hintText: 'Select start date',
                      obscureText: false,
                    ),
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
