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
  final String actCost;
  final String actNotes;
  final String actConf;

  const EditActivity({
    Key? key,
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
  }) : super(key: key);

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
    actCostController.text = widget.actCost;
    actNotesController.text = widget.actNotes;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        actStartDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        actStartTimeController.text = pickedTime.format(context);
      });
    }
  }

  Future<void> _save() async {
    if (actNameController.text.isEmpty || actStartDateController.text.isEmpty) {
      _showErrorDialog("Please enter all required fields.");
      return;
    }

    try {
      final selectedDate = DateTime.parse(actStartDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      if (selectedDate.isBefore(startDate)) {
        _showErrorDialog('The date cannot be earlier than your trip start date.');
        return;
      } else if (selectedDate.isAfter(endDate)) {
        _showErrorDialog('The date cannot be later than your trip end date.');
        return;
      }
    } catch (e) {
      _showErrorDialog('Invalid date format. Please select a valid date.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showErrorDialog("User not authenticated.");
      return;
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
        actCostController.text,
        actNotesController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity saved successfully!')),
      );

      Navigator.pop(context, {
        'actName': actNameController.text,
        'actPlace': actPlaceController.text,
        'actDate': actStartDateController.text,
        'actTime': actStartTimeController.text,
        'actAddress': actAddController.text,
        'actCost': actCostController.text,
        'actNotes': actNotesController.text,
        'actConf': actConfController.text,
      });
    } catch (e) {
      _showErrorDialog('Failed to save activity');
    }
  }

  void _showErrorDialog(String message) {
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
            message,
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
                  'actDate': actStartDateController.text,
                  'actTime': actStartTimeController.text,
                  'actAddress': actAddController.text,
                  'actCost': actCostController.text,
                  'actNotes': actNotesController.text,
                  'actConf': actConfController.text,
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
                  "Activity",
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
                const Row(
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
                      onTap: () => _selectDate(context),
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actStartDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () => _selectTime(context),
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: actStartTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                const Text(
                  'Address : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                MyTextField(
                  controller: actAddController,
                  hintText: 'Address',
                  obscureText: false,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Confirmation : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                MyTextField(
                  controller: actConfController,
                  hintText: 'Confirmation Details',
                  obscureText: false,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Cost : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                MyTextField(
                  controller: actCostController,
                  hintText: 'Cost',
                  obscureText: false,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Notes : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                MyTextField(
                  controller: actNotesController,
                  hintText: 'Notes',
                  obscureText: false,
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
