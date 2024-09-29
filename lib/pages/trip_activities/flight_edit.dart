import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:intl/intl.dart';

class FlightEdit extends StatefulWidget {
  final String tripName;
  final String startDate;
  final String endDate;
  final String depName;
  final String arrName;
  final String depAdd;
  final String arrAdd;
  final String depComp;
  final String arrComp;
  final String depNum;
  final String arrNum;
  final String depTime;
  final String arrTime;
  final String depSeat;
  final String arrSeat;
  final String depDate;
  final String arrDate;
  final double flightCost;
  final String flightNotes;
  final double flightBudget;

  const FlightEdit({
    super.key,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.depName,
    required this.arrName,
    required this.depAdd,
    required this.arrAdd,
    required this.depComp,
    required this.arrComp,
    required this.depNum,
    required this.arrNum,
    required this.depTime,
    required this.arrTime,
    required this.depSeat,
    required this.arrSeat,
    required this.depDate,
    required this.arrDate,
    required this.flightCost,
    required this.flightNotes,
    required this.flightBudget,
  });

  @override
  State<FlightEdit> createState() => _FlightEditState();
}

class _FlightEditState extends State<FlightEdit> {
  final FirestoreService firestoreService = FirestoreService();

  final depNameController = TextEditingController();
  final arrNameController = TextEditingController();
  final depAddController = TextEditingController();
  final arrAddController = TextEditingController();
  final depCompController = TextEditingController();
  final arrCompController = TextEditingController();
  final depNumController = TextEditingController();
  final arrNumController = TextEditingController();
  final depTimeController = TextEditingController();
  final arrTimeController = TextEditingController();
  final depSeatController = TextEditingController();
  final arrSeatController = TextEditingController();
  final depDateController = TextEditingController();
  final arrDateController = TextEditingController();
  final flightCostController = TextEditingController();
  final flightNotesController = TextEditingController();
  final flightBudgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    depNameController.text = widget.depName;
    arrNameController.text = widget.arrName;
    depAddController.text = widget.depAdd;
    arrAddController.text = widget.arrAdd;
    depCompController.text = widget.depComp;
    arrCompController.text = widget.arrComp;
    depNumController.text = widget.depNum;
    arrNumController.text = widget.arrNum;
    depTimeController.text = widget.depTime;
    arrTimeController.text = widget.arrTime;
    depSeatController.text = widget.depSeat;
    arrSeatController.text = widget.arrSeat;
    depDateController.text = widget.depDate;
    arrDateController.text = widget.arrDate;
    flightCostController.text = widget.flightCost.toString();
    flightNotesController.text = widget.flightNotes;
    flightBudgetController.text = widget.flightBudget.toString();
  }

  Future<void> _save() async {
    double? budget = double.tryParse(flightBudgetController.text);
    double? cost = double.tryParse(flightCostController.text);

    cost ??= 0;
    budget ??= 0;

    if (depNameController.text.isEmpty || depDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return;
    }

    try {
      final selectedDate = DateTime.parse(depDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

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

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    if (flightBudgetController.text.isNotEmpty) {
      try {
        budget = double.parse(flightBudgetController.text);
        if (budget <= 0) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    }

    try {
      await firestoreService.updateNewFlight(
        user.email!,
        widget.tripName,
        depNameController.text,
        depAddController.text,
        depDateController.text,
        depTimeController.text,
        depNumController.text,
        depSeatController.text,
        arrNameController.text,
        arrAddController.text,
        arrDateController.text,
        arrTimeController.text,
        arrNumController.text,
        arrSeatController.text,
        cost,
        flightNotesController.text,
        depCompController.text,
        arrCompController.text,
        budget,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flight saved successfully!')),
      );

      Navigator.pop(context, {
        'depName': depNameController.text,
        'depDate': depDateController.text,
        'depTime': depTimeController.text,
        'arrDate': arrDateController.text,
        'arrTime': arrTimeController.text,
        'depAdd': depAddController.text,
        'flightCost': flightCostController.text,
        'flightNotes': flightNotesController.text,
        'depSeat': depSeatController.text,
        'depNum': depNumController.text,
        'arrName': arrNameController.text,
        'arrAdd': arrAddController.text,
        'arrSeat': arrSeatController.text,
        'arrNum': arrNumController.text,
        'depComp': depCompController.text,
        'arrComp': arrCompController.text,
        'flightBudget': flightBudgetController.text,
      });
    } catch (e) {
      errorMsg('Failed to save flight');
    }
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

  // Depart Date picker
  Future<void> _departDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        depDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);

        if (arrDateController.text.isEmpty) {
          arrDateController.text = depDateController.text;
        }
      });
    }
  }

  // Arrival Date picker
  Future<void> _arrivalDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        arrDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // Time picker
  Future<void> _departTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        depTimeController.text = pickedTime.format(context);

        final now = DateTime.now();
        final startDateTime = DateTime(now.year, now.month, now.day, pickedTime.hour, pickedTime.minute);

        if (arrTimeController.text.isEmpty) {
          final endDateTime = startDateTime.add(const Duration(hours: 2));
          final endTime = TimeOfDay.fromDateTime(endDateTime);
          arrTimeController.text = endTime.format(context);
        }
      });
    }
  }

  // Time picker
  Future<void> _arrivalTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        arrTimeController.text = pickedTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    FocusNode arrNameFocusNode = FocusNode();
    FocusNode depNameFocusNode = FocusNode();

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
                  'depName': depNameController.text,
                  'depDate': depDateController.text,
                  'depTime': depTimeController.text,
                  'arrDate': arrDateController.text,
                  'arrTime': arrTimeController.text,
                  'depAdd': depAddController.text,
                  'flightCost': flightCostController.text,
                  'flightNotes': flightNotesController.text,
                  'depSeat': depSeatController.text,
                  'depNum': depNumController.text,
                  'arrName': arrNameController.text,
                  'arrAdd': arrAddController.text,
                  'arrSeat': arrSeatController.text,
                  'arrNum': arrNumController.text,
                  'depComp': depCompController.text,
                  'arrComp': arrCompController.text,
                  'flightBudget': flightBudgetController.text,
                });
              },
            ),
          ),
          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, right: 10.0),
            child: Row(
              children: [
                Icon(Icons.flight, size: 30),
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

                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Departure ',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Row(
                  children: [
                    Text(
                      'Departure Airport : ',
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
                  textEditingController: depNameController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter airport name',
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
                  focusNode: depNameFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    depNameController.text = mainText;
                    depAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    depNameController.text = prediction.structuredFormatting?.mainText ?? '';
                    depAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    depNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: depNameController.text.length),
                    );
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Airport Address: ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                MyTextField(
                  controller: depAddController,
                  hintText: 'Airport Address',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                const Row(
                  children: [
                    Text(
                      'Depart. Date : ',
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
                    SizedBox(width: 70),
                    Text(
                      'Depart. Time : ',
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

                // Date and Time selection
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _departDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: depDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _departTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: depTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Address
                const Text(
                  'Airline : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: depCompController,
                  hintText: 'Airline Company',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                // Phone number
                const Row(
                  children: [
                    Text(
                      'Flight Number : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 60),
                    Text(
                      'Seat(s) : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 10,
                ),

                Row(
                  children: [
                    Shorttextfield(
                      controller: depNumController,
                      hintText: 'Flight No.',
                      obscureText: false,
                    ),
                    const SizedBox(width: 30),
                    // Phone number input field
                    Shorttextfield(
                      controller: depSeatController,
                      hintText: 'Seat(s) No.',
                      obscureText: false,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Arrival ',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Restaurant name with Google Places Autocomplete
                const Row(
                  children: [
                    Text(
                      'Arrival Airport : ',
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
                  textEditingController: arrNameController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter airport name',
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
                  focusNode: arrNameFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    arrNameController.text = mainText;
                    arrAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    arrNameController.text = prediction.structuredFormatting?.mainText ?? '';
                    arrAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    arrNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: arrNameController.text.length),
                    );
                  },
                ),

                const SizedBox(height: 30),

                const Text(
                  'Airport Address: ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                MyTextField(
                  controller: arrAddController,
                  hintText: 'Airport Address',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),
                const Row(
                  children: [
                    Text(
                      'Arr. Date : ',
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
                    SizedBox(width: 90),
                    Text(
                      'Arr. Time : ',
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

                // Date and Time selection
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _arrivalDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: arrDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _arrivalTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: arrTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Address
                const Text(
                  'Airline : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: arrCompController,
                  hintText: 'Airline Company',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                // Phone number
                const Row(
                  children: [
                    Text(
                      'Flight Number : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 60),
                    Text(
                      'Seat(s) : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),

                Row(
                  children: [
                    Shorttextfield(
                      controller: arrNumController,
                      hintText: 'Flight No.',
                      obscureText: false,
                    ),
                    const SizedBox(width: 30),
                    // Phone number input field
                    Shorttextfield(
                      controller: arrSeatController,
                      hintText: 'Seat(s) No.',
                      obscureText: false,
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Others ',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Address
                const Text(
                  'Budget : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: flightBudgetController,
                  hintText: 'Budget',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 30),
                const Text(
                  'Actual Cost : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: flightCostController,
                  hintText: 'Actual cost',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 30),

                const Text(
                  'Notes : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: flightNotesController,
                  hintText: 'Notes',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 30),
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
