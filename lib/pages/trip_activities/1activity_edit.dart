import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_details.dart';
import 'package:intl/intl.dart';

class ActivityEdit extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  final String actName; // Add the missing fields
  final String actDate;
  final String actTime;
  final String actAddress;
  final String actCost;
  final String actNotes;
  final String actConf;

  const ActivityEdit({
    super.key,
    required this.userEmail,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.actName, // Add required keyword here
    required this.actDate,
    required this.actTime,
    required this.actAddress, // Add new field
    required this.actCost,
    required this.actNotes, // Add new field
    required this.actConf,
  });

  @override
  State<ActivityEdit> createState() => _ActivityEditState();
}

class _ActivityEditState extends State<ActivityEdit> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final actNameController = TextEditingController();
  final actTimeController = TextEditingController();
  final actDateController = TextEditingController();
  final actAddController = TextEditingController();
  final actConfController = TextEditingController();
  final actCostController = TextEditingController();
  final actNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize text controllers with activity details
    actNameController.text = widget.actName;
    actDateController.text = widget.actDate;
    actTimeController.text = widget.actTime;
    actAddController.text = widget.actAddress;
    actCostController.text = widget.actCost;
    actNotesController.text = widget.actNotes;
    actConfController.text = widget.actConf; // This is correct
  }

  // Date picker
  Future<void> _actDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        actDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // Time picker
  Future<void> _actTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        actTimeController.text = pickedTime.format(context);
      });
    }
  }

  Future<void> _save() async {
    // Check if any required fields are empty
    if (actNameController.text.isEmpty || actDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
    }

    // Parse the dates only after confirming that the date field is not empty
    try {
      final selectedDate = DateTime.parse(actDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      // Validate the selected date
      if (selectedDate.isBefore(startDate)) {
        errorMsg('The date cannot be earlier than your trip start date.');
        return;
      } else if (selectedDate.isAfter(endDate)) {
        errorMsg('The date cannot be later than your trip end date.');
        return;
      }
    } catch (e) {
      errorMsg('Invalid date format. Please select a valid date.');
      return;
    }

    // Continue with saving the data if all checks pass
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    Navigator.pop(context, {
      'actName': actNameController.text,
      'actDate': actDateController.text,
      'actTime': actTimeController.text,
      'actAddress': actAddController.text,
      'actCost': actCostController.text,
      'actNotes': actNotesController.text,
      'actConf': actConfController.text, // Pass the updated confirmation data
    });

    try {
      await firestoreService.updateNewActivity(
        user.email!,
        widget.tripName,
        actNameController.text,
        actDateController.text,
        actTimeController.text,
        actAddController.text,
        actConfController.text, // This value should reflect the changes
        actCostController.text,
        actNotesController.text,
      );

      print('After save: ${actConfController.text}'); // Debugging line

      // After saving, optionally reload data or update the UI
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity updated successfully!')),
      );

      // Optionally, fetch updated data and refresh UI
      Navigator.pop(context, true);
    } catch (e) {
      errorMsg('Failed to save activity');
    }
    // Check if any required fields are empty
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
            padding: EdgeInsets.only(top: 30.0, right: 10.0),
            child: Row(
              children: [
                Icon(
                  Icons.directions_walk,
                  size: 30,
                ),
                SizedBox(
                  width: 10,
                ),
                // Title text
                Text(
                  "Edit Activity",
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
                const SizedBox(height: 20),

                //Activity name
                const Row(
                  children: [
                    Text(
                      'Activity name : ',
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

                // Activity name input field
                MyTextField(
                  controller: actNameController,
                  hintText: 'Enter trip name',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                //Activity Date & Time
                const Row(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Date : ',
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
                    SizedBox(width: 120),
                    Text(
                      'Time : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _actDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _actTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Address
                const Text(
                  'Address : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: actAddController,
                  hintText: 'Address',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                // Confirmation
                const Text(
                  '#Confirmation : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: actConfController,
                  hintText: 'Confirmation Details',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                const SizedBox(height: 17),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '* are required fields',
                        style: TextStyle(
                          color: Color.fromARGB(255, 255, 79, 79),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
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
