import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_details.dart';
import 'package:intl/intl.dart';

class Restaurant extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  final String restName; // Add the missing fields
  final String restDate;
  final String restTime;
  final String restAddress;
  final String restBudget;

  const Restaurant({
    super.key, 
    required this.userEmail, 
    required this.tripName, 
    required this.startDate, 
    required this.endDate, 
    required this.restName, // Add required keyword here
    required this.restDate, 
    required this.restTime,
    required this.restAddress, // Add new field
    required this.restBudget, // Add new field
  });

  @override
  State<Restaurant> createState() => _RestaurantState();
}

class _RestaurantState extends State<Restaurant> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final restNameController = TextEditingController();
  final restTimeController = TextEditingController();
  final restDateController = TextEditingController();
  final restAddController = TextEditingController();
  final restPhoneController = TextEditingController();
  final restConfController = TextEditingController();
  final restBudgetController = TextEditingController();

    @override
  void initState() {
    super.initState();
    restNameController.text = widget.restName;
    restDateController.text = widget.restDate;
    restTimeController.text = widget.restTime;
    restAddController.text = widget.restAddress;
    restBudgetController.text = widget.restBudget;
  }

  // Date picker
  Future<void> _restDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        restDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // Time picker
  Future<void> _restTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        restTimeController.text = pickedTime.format(context);
      });
    }
  }

  Future<void> _save() async {
    // Check if any required fields are empty
    if (restNameController.text.isEmpty || restDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }

    // Parse the dates only after confirming that the date field is not empty
    try {
      final selectedDate = DateTime.parse(restDateController.text);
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

    try {
      await firestoreService.addNewRestaurant(
        user.email!,
        widget.tripName,
        restNameController.text,
        restDateController.text,
        restTimeController.text,
        restAddController.text,
        restConfController.text,
        restBudgetController.text
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restaurant saved successfully!')),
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
                  Icons.restaurant,
                  size: 30,
                ),
                SizedBox(
                  width: 10,
                ),
                // Title text
                Text(
                  "Restaurant",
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

                // Restaurant name with Google Places Autocomplete
                const Row(
                  children: [
                    Text(
                      'Restaurant name : ',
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
                  textEditingController: restNameController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter restaurant name',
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

                    restNameController.text = mainText;
                    restAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    restNameController.text = prediction.structuredFormatting?.mainText ?? '';
                    restAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    restNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: restNameController.text.length),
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

                // Date and Time selection
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        _restDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: restDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _restTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: restTimeController,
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
                  controller: restAddController,
                  hintText: 'Address',
                  obscureText: false,
                ),

                const SizedBox(height: 40),

                // Phone number
                const Text(
                  '#Confirmation : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Phone number input field
                MyTextField(
                  controller: restConfController,
                  hintText: 'Enter confirmation details',
                  obscureText: false,
                ),

                const SizedBox(height: 20),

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

                // Phone number
                const Text(
                  'Budget : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Phone number input field
                MyTextField(
                  controller: restBudgetController,
                  hintText: 'Enter budget',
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
