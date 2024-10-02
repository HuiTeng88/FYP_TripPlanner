import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:intl/intl.dart';

class EditActivity extends StatefulWidget {
  final String tripName;
  final String startDate;
  final String endDate;
  final String actName;
  final String actPlace;
  final String actStartDate;
  final String actStartTime;
  final String actEndDate;
  final String actEndTime;
  final String actAddress;
  final double actCost;
  final String actNotes;
  final String actConf;
  final double actBudget;

  const EditActivity({
    super.key,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.actName,
    required this.actPlace,
    required this.actStartDate,
    required this.actStartTime,
    required this.actEndDate,
    required this.actEndTime,
    required this.actAddress,
    required this.actCost,
    required this.actNotes,
    required this.actConf,
    required this.actBudget,
  });

  @override
  State<EditActivity> createState() => _EditActivityState();
}

class _EditActivityState extends State<EditActivity> {
  final FirestoreService firestoreService = FirestoreService();

  final TextEditingController actNameController = TextEditingController();
  final TextEditingController actPlaceController = TextEditingController();
  final TextEditingController actStartDateController = TextEditingController();
  final TextEditingController actStartTimeController = TextEditingController();
  final TextEditingController actEndDateController = TextEditingController();
  final TextEditingController actEndTimeController = TextEditingController();
  final TextEditingController actAddController = TextEditingController();
  final TextEditingController actConfController = TextEditingController();
  final TextEditingController actCostController = TextEditingController();
  final TextEditingController actNotesController = TextEditingController();
  final TextEditingController actBudgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    actNameController.text = widget.actName;
    actPlaceController.text = widget.actPlace;
    actStartDateController.text = widget.actStartDate;
    actStartTimeController.text = widget.actStartTime;
    actEndDateController.text = widget.actEndDate;
    actEndTimeController.text = widget.actEndTime;
    actAddController.text = widget.actAddress;
    actConfController.text = widget.actConf;
    actCostController.text = widget.actCost.toString();
    actNotesController.text = widget.actNotes;
    actBudgetController.text = widget.actBudget.toString();
  }

  Future<void> _save() async {
    double? budget = double.tryParse(actBudgetController.text);
    double? cost = double.tryParse(actCostController.text);
    cost ??= 0;
    budget ??= 0;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    // Check if any required fields are empty
    if (actPlaceController.text.isEmpty || actStartDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }
    // Parse the dates only after confirming that the date field is not empty
    try {
      final selectedStartDate = DateTime.parse(actStartDateController.text);
      final selectedEndDate = DateTime.parse(actEndDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      // Validate the selected date
      if (selectedStartDate.isBefore(startDate) || selectedEndDate.isBefore(startDate)) {
        errorMsg('The date cannot be earlier than your trip start date.');
        return;
      } else if (selectedStartDate.isAfter(endDate) || selectedEndDate.isAfter(endDate)) {
        errorMsg('The date cannot be later than your trip end date.');
        return;
      }
    } catch (e) {
      errorMsg('Invalid date format. Please select a valid date.');
      return;
    }

    if (actBudgetController.text.isNotEmpty) {
      double? budget;
      try {
        budget = double.parse(actBudgetController.text);
        if (budget < 0) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    }

    if (actCostController.text.isNotEmpty) {
      try {
        cost = double.parse(actCostController.text);
        if (cost < 0) {
          errorMsg('Please enter a valid number for the cost.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the cost.');
        return;
      }
    }

    try {
      await firestoreService.updateNewActivity(
        user.email!,
        widget.tripName,
        actNameController.text,
        actPlaceController.text,
        actStartDateController.text,
        actStartTimeController.text,
        actEndDateController.text,
        actEndTimeController.text,
        actAddController.text,
        actConfController.text,
        cost,
        actNotesController.text,
        budget,
      );

      Navigator.pop(context, {
        'actName': actNameController.text,
        'actPlace': actPlaceController.text,
        'actStartDate': actStartDateController.text,
        'actStartTime': actStartTimeController.text,
        'actEndDate': actEndDateController.text,
        'actEndTime': actEndTimeController.text,
        'actAddress': actAddController.text,
        'actCost': actCostController.text,
        'actNotes': actNotesController.text,
        'actConf': actConfController.text,
        'actBudget': actBudgetController.text,
      });
    } catch (e) {
      errorMsg('Failed to save activity');
    }
  }

  void errorMsg(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 249, 246, 239),
          title: const Center(
            child: Text(
              'Error',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Got It', style: TextStyle(color: Color.fromARGB(255, 150, 172, 252))),
            ),
          ],
        );
      },
    );
  }

  // Date picker for start date
  Future<void> _actDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );

    if (pickedDate != null) {
      setState(() {
        // Set the start date
        actStartDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);

        // If the end date controller is empty, set it to the same value as the start date
        if (actEndDateController.text.isEmpty) {
          actEndDateController.text = actStartDateController.text;
        }
      });
    }
  }

// Date picker for end date
  Future<void> _actEndDate(BuildContext context) async {
    final DateTime? pickedEndDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );

    if (pickedEndDate != null) {
      setState(() {
        // Set the end date
        actEndDateController.text = DateFormat('yyyy-MM-dd').format(pickedEndDate);
      });
    }
  }

  // Time picker for start time
  Future<void> _actTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        // Set the picked time as the start time
        actStartTimeController.text = pickedTime.format(context);

        // Convert the TimeOfDay to DateTime
        final now = DateTime.now();
        final startDateTime = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);

        // If endTime is not already edited by the user, set it to one hour after startTime
        if (actEndTimeController.text.isEmpty) {
          final endDateTime = startDateTime.add(const Duration(hours: 1));
          final endTime = TimeOfDay.fromDateTime(endDateTime);
          actEndTimeController.text = endTime.format(context);
        }
      });
    }
  }

// Time picker for end time
  Future<void> _actEndTime(BuildContext context) async {
    final TimeOfDay? pickedEndTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedEndTime != null) {
      setState(() {
        // Set the picked time as the end time
        actEndTimeController.text = pickedEndTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    FocusNode actAddFocusNode = FocusNode();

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
                icon: const Icon(Icons.save, size: 35, color: Colors.black),
                onPressed: _save,
              ),
            ),
          ],
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 30, color: Colors.black),
              onPressed: () {
                Navigator.pop(context, {
                  'actName': actNameController.text,
                  'actPlace': actPlaceController.text,
                  'actStartDate': actStartDateController.text,
                  'actStartTime': actStartTimeController.text,
                  'actEndDate': actEndDateController.text,
                  'actEndTime': actEndTimeController.text,
                  'actAddress': actAddController.text,
                  'actConf': actConfController.text,
                  'actCost': actCostController.text,
                  'actNotes': actNotesController.text,
                  'actBudget': actBudgetController.text,
                });
              },
            ),
          ),
          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, right: 10.0),
            child: Row(
              children: [
                Icon(Icons.directions_walk, size: 30),
                SizedBox(width: 10),
                Text(
                  "Edit ",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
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

                MyTextField(
                  controller: actNameController,
                  hintText: 'Activity name',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),
                const SizedBox(height: 40),

                const Row(
                  children: [
                    Text(
                      'Activity place : ',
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

                GooglePlaceAutoCompleteTextField(
                  textEditingController: actPlaceController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter activity place',
                    hintStyle: TextStyle(color: Colors.grey[500]),
                    filled: false,
                    fillColor: const Color.fromARGB(255, 220, 228, 255),
                    border: InputBorder.none,
                    enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Color.fromARGB(255, 155, 181, 206)),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Color.fromARGB(255, 0, 55, 255)),
                    ),
                  ),
                  debounceTime: 300,
                  isLatLngRequired: true,
                  focusNode: actAddFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    actPlaceController.text = mainText;
                    actAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    actPlaceController.text = prediction.structuredFormatting?.mainText ?? '';
                    actAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    actPlaceController.selection = TextSelection.fromPosition(
                      TextPosition(offset: actPlaceController.text.length),
                    );
                  },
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
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 40),

                const Row(
                  children: [
                    Text(
                      'Start Date : ',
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
                    SizedBox(width: 100),
                    Text(
                      'Start Time : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Date and Time selection
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _actDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actStartDateController,
                          hintText: 'Select start date',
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
                          controller: actStartTimeController,
                          hintText: 'Select start time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                const Row(
                  children: [
                    Text(
                      'End Date : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 120),
                    Text(
                      'End Time : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Date and Time selection
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _actEndDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actEndDateController,
                          hintText: 'Select end date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _actEndTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actEndTimeController,
                          hintText: 'Select end time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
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

                // Confirmation input field
                MyTextField(
                  controller: actConfController,
                  hintText: 'Confirmation Details',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 40),

                const Text(
                  'Budget : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Confirmation input field
                MyTextField(
                  controller: actBudgetController,
                  hintText: 'Enter Budget',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),

                const SizedBox(height: 40),

                // cost
                const Text(
                  'Cost : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Confirmation input field
                MyTextField(
                  controller: actCostController,
                  hintText: 'Enter Cost',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),

                const SizedBox(height: 40),

                // notes
                const Text(
                  'Notes : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Confirmation input field
                MyTextField(
                  controller: actNotesController,
                  hintText: 'Enter Notes',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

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
