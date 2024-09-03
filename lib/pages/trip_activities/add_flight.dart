import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_details.dart';
import 'package:intl/intl.dart';

class AddFlight extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;

  const AddFlight({super.key, required this.userEmail, required this.tripName, required this.startDate, required this.endDate});

  @override
  State<AddFlight> createState() => _AddFlightState();
}

class _AddFlightState extends State<AddFlight> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final departPlaceController = TextEditingController();
  final arrivalPlaceController = TextEditingController();
  final departAirlineController = TextEditingController();
  final arrivalAirlineController = TextEditingController();
  final departFlightNumController = TextEditingController();
  final arrivalFlightNumController = TextEditingController();
  final departTimeController = TextEditingController();
  final arrivalTimeController = TextEditingController();
  final departSeatController = TextEditingController();
  final arrivalSeatController = TextEditingController();
  final departDateController = TextEditingController();
  final arrivalDateController = TextEditingController();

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
        departDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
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
        arrivalDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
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
        departTimeController.text = pickedTime.format(context);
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
        arrivalTimeController.text = pickedTime.format(context);
      });
    }
  }

  Future<void> _save() async {
    // Check if any required fields are empty
    if (departPlaceController.text.isEmpty || arrivalPlaceController.text.isEmpty || arrivalTimeController.text.isEmpty || departTimeController.text.isEmpty || arrivalDateController.text.isEmpty || departDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }

    // Parse the dates only after confirming that the date field is not empty
    try {
      final arrivalDate = DateTime.parse(arrivalDateController.text);
      final departDate = DateTime.parse(departDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      // Validate the selected date
      if (arrivalDate.isBefore(startDate)) {
        errorMsg('The arrival date cannot be earlier than your trip start date.');
        return;
      } else if (departDate.isAfter(endDate)) {
        errorMsg('The deprature date cannot be later than your trip end date.');
        return;
      }
    } catch (e) {
      errorMsg('Invalid. Please select a valid date.');
      return;
    }

    // Continue with saving the data if all checks pass
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    try {
      await firestoreService.addNewFlight(
        user.email!,
        widget.tripName,
        departPlaceController.text,
        arrivalPlaceController.text,
        departAirlineController.text,
        arrivalAirlineController.text,
        departFlightNumController.text,
        arrivalFlightNumController.text,
        departTimeController.text,
        arrivalTimeController.text,
        departSeatController.text,
        arrivalSeatController.text,
        departDateController.text,
        arrivalDateController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flight saved successfully!')),
      );

      Navigator.pop(context);
    } catch (e) {
      errorMsg('Failed to save restaurant');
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
                  Icons.flight,
                  size: 30,
                ),
                SizedBox(
                  width: 10,
                ),
                // Title text
                Text(
                  "Add Flight",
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

                const SizedBox(height: 20),

                // Restaurant name with Google Places Autocomplete
                const Text(
                  'Departure Airport : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GooglePlaceAutoCompleteTextField(
                  textEditingController: departPlaceController,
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
                  getPlaceDetailWithLatLng: (prediction) {
                    departPlaceController.text = prediction.description!; // This is correct for departure
                  },
                  itemClick: (prediction) {
                    departPlaceController.text = prediction.description!; // This is correct for departure
                    departPlaceController.selection = TextSelection.fromPosition(
                      TextPosition(offset: departPlaceController.text.length),
                    );
                  },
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
                    SizedBox(width: 70),
                    Text(
                      'Depart. Time : ',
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
                        _departDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: departDateController,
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
                          controller: departTimeController,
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
                  controller: departAirlineController,
                  hintText: 'Airline Company',
                  obscureText: false,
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
                      controller: departFlightNumController,
                      hintText: 'Flight No.',
                      obscureText: false,
                    ),
                    const SizedBox(width: 30),
                    // Phone number input field
                    Shorttextfield(
                      controller: departSeatController,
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

                const SizedBox(height: 20),

                // Restaurant name with Google Places Autocomplete
                const Text(
                  'Arrival Airport : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GooglePlaceAutoCompleteTextField(
                  textEditingController: arrivalPlaceController,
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
                  getPlaceDetailWithLatLng: (prediction) {
                    arrivalPlaceController.text = prediction.description!; // This is correct for arrival
                  },
                  itemClick: (prediction) {
                    arrivalPlaceController.text = prediction.description!; // This is correct for arrival
                    arrivalPlaceController.selection = TextSelection.fromPosition(
                      TextPosition(offset: arrivalPlaceController.text.length),
                    );
                  },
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
                    SizedBox(width: 90),
                    Text(
                      'Arr. Time : ',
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
                        _arrivalDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: arrivalDateController,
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
                          controller: arrivalTimeController,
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
                  controller: arrivalAirlineController,
                  hintText: 'Airline Company',
                  obscureText: false,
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
                      controller: arrivalFlightNumController,
                      hintText: 'Flight No.',
                      obscureText: false,
                    ),
                    const SizedBox(width: 30),
                    // Phone number input field
                    Shorttextfield(
                      controller: arrivalSeatController,
                      hintText: 'Seat(s) No.',
                      obscureText: false,
                    ),
                  ],
                ),

                const SizedBox(width: 300),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
