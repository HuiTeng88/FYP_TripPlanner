import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:intl/intl.dart';

class AccomEdit extends StatefulWidget {
  final String tripName;
  final String startDate;
  final String endDate;
  final String accoName;
  final String accoStartTime;
  final String accoEndDate;
  final String accoEndTime;
  final String accoStartDate;
  final String accoAdd;
  final String accoConf;
  final double accoCost;
  final String accoNotes;
  final double accoBudget;

  const AccomEdit({
    super.key,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.accoName,
    required this.accoStartTime,
    required this.accoEndDate,
    required this.accoEndTime,
    required this.accoStartDate,
    required this.accoAdd,
    required this.accoConf,
    required this.accoCost,
    required this.accoNotes,
    required this.accoBudget,
  });

  @override
  State<AccomEdit> createState() => _AccomEditState();
}

class _AccomEditState extends State<AccomEdit> {
  final FirestoreService firestoreService = FirestoreService();

  final accoNameController = TextEditingController();
  final accoStartTimeController = TextEditingController();
  final accoEndDateController = TextEditingController();
  final accoEndTimeController = TextEditingController();
  final accoStartDateController = TextEditingController();
  final accoAddController = TextEditingController();
  final accoConfController = TextEditingController();
  final accoCostController = TextEditingController();
  final accoNotesController = TextEditingController();
  final accoBudgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    accoNameController.text = widget.accoName;
    accoStartTimeController.text = widget.accoStartTime;
    accoEndDateController.text = widget.accoEndDate;
    accoEndTimeController.text = widget.accoEndTime;
    accoStartDateController.text = widget.accoStartDate;
    accoAddController.text = widget.accoAdd;
    accoConfController.text = widget.accoConf;
    accoCostController.text = widget.accoCost.toString();
    accoNotesController.text = widget.accoNotes;
    accoBudgetController.text = widget.accoBudget.toString();
  }

  Future<void> _save() async {
    double? budget = double.tryParse(accoBudgetController.text);
    double? cost = double.tryParse(accoCostController.text);
    cost ??= 0;
    budget ??= 0;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    if (accoNameController.text.isEmpty || accoStartDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }

    try {
      final selectedStartDate = DateTime.parse(accoStartDateController.text);
      final selectedEndDate = DateTime.parse(accoEndDateController.text);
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

    if (accoBudgetController.text.isNotEmpty) {
      try {
        budget = double.parse(accoBudgetController.text);
        if (budget < 0) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    }

    if (accoCostController.text.isNotEmpty) {
      try {
        cost = double.parse(accoCostController.text);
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
      await firestoreService.updateNewAcco(
        user.email!,
        widget.tripName,
        accoNameController.text,
        accoStartDateController.text,
        accoStartTimeController.text,
        accoEndDateController.text,
        accoEndTimeController.text,
        accoAddController.text,
        accoConfController.text,
        cost,
        accoNotesController.text,
        budget,
      );

      Navigator.pop(context, {
        'accoName': accoNameController.text,
        'accoStartDate': accoStartDateController.text,
        'accoStartTime': accoStartTimeController.text,
        'accoEndDate': accoEndDateController.text,
        'accoEndTime': accoEndTimeController.text,
        'accoAddress': accoAddController.text,
        'accoCost': accoCostController.text,
        'accoNotes': accoNotesController.text,
        'accoConf': accoConfController.text,
        'accoBudget': accoBudgetController.text,
      });
    } catch (e) {
      errorMsg('Failed to save accomaodation');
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
  Future<void> _accoDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );

    if (pickedDate != null) {
      setState(() {
        // Set the start date
        accoStartDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);

        // If the end date controller is empty, set it to the same value as the start date
        if (accoEndDateController.text.isEmpty) {
          accoEndDateController.text = accoStartDateController.text;
        }
      });
    }
  }

// Date picker for end date
  Future<void> _accoEndDate(BuildContext context) async {
    final DateTime? pickedEndDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );

    if (pickedEndDate != null) {
      setState(() {
        // Set the end date
        accoEndDateController.text = DateFormat('yyyy-MM-dd').format(pickedEndDate);
      });
    }
  }

  // Time picker for start time
  Future<void> _accoTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        // Set the picked time as the start time
        accoStartTimeController.text = pickedTime.format(context);

        // Convert the TimeOfDay to DateTime
        final now = DateTime.now();
        final startDateTime = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);

        // If endTime is not already edited by the user, set it to one hour after startTime
        if (accoEndTimeController.text.isEmpty) {
          final endDateTime = startDateTime.add(const Duration(hours: 1));
          final endTime = TimeOfDay.fromDateTime(endDateTime);
          accoEndTimeController.text = endTime.format(context);
        }
      });
    }
  }

// Time picker for end time
  Future<void> _accoEndTime(BuildContext context) async {
    final TimeOfDay? pickedEndTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedEndTime != null) {
      setState(() {
        // Set the picked time as the end time
        accoEndTimeController.text = pickedEndTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    FocusNode accoNameFocusNode = FocusNode();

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
                Navigator.pop(context, {
                  'accoName': accoNameController.text,
                  'accoStartDate': accoStartDateController.text,
                  'accoStartTime': accoStartTimeController.text,
                  'accoEndDate': accoEndDateController.text,
                  'accoEndTime': accoEndTimeController.text,
                  'accoAddress': accoAddController.text,
                  'accoCost': accoCostController.text,
                  'accoNotes': accoNotesController.text,
                  'accoConf': accoConfController.text,
                  'accoBudget': accoBudgetController.text,
                });
              },
            ),
          ),

          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, right: 10.0),
            child: Row(
              children: [
                Icon(Icons.bed, size: 30),
                SizedBox(width: 10),
                Text(
                  "Edit",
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
                      'Accommodation place : ',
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
                  textEditingController: accoNameController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter accommodation place',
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
                  focusNode: accoNameFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    accoNameController.text = mainText;
                    accoAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    accoNameController.text = prediction.structuredFormatting?.mainText ?? '';
                    accoAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    accoNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: accoNameController.text.length),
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
                  controller: accoAddController,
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
                        _accoDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: accoStartDateController,
                          hintText: 'Select start date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _accoTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: accoStartTimeController,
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
                        _accoEndDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: accoEndDateController,
                          hintText: 'Select end date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _accoEndTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: accoEndTimeController,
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
                  controller: accoConfController,
                  hintText: 'Confirmation Details',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 40),

                // Confirmation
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
                  controller: accoBudgetController,
                  hintText: 'Enter budget',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),

                const SizedBox(height: 40),

                // Confirmation
                const Text(
                  'Actual cost : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Confirmation input field
                MyTextField(
                  controller: accoCostController,
                  hintText: 'Enter actual cost',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 40),

                // Confirmation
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
                  controller: accoNotesController,
                  hintText: 'Enter notes',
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
