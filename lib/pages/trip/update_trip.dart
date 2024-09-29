import 'package:currency_picker/currency_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';

class UpdateTrip extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final double budget;

  const UpdateTrip({
    super.key,
    required this.tripName,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.currency,
    required this.budget,
  });

  @override
  State<UpdateTrip> createState() => _UpdateTripState();
}

class _UpdateTripState extends State<UpdateTrip> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final tripNameController = TextEditingController();
  final destinationController = TextEditingController();
  final descriptionController = TextEditingController();
  final startDateController = TextEditingController();
  final endDateController = TextEditingController();
  final currencyController = TextEditingController();
  final budgetController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize text controllers with initial values
    tripNameController.text = widget.tripName;
    destinationController.text = widget.destination;
    startDateController.text = widget.startDate;
    endDateController.text = widget.endDate;
    descriptionController.text = widget.description;
    currencyController.text = widget.currency;
    budgetController.text = widget.budget.toString();
  }

  // Save button function
  Future<void> _save() async {
    double? budget = double.tryParse(budgetController.text);
    budget ??= 0;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    if (tripNameController.text.isEmpty || destinationController.text.isEmpty || startDateController.text.isEmpty || endDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
    }
    if (DateTime.parse(endDateController.text).isBefore(DateTime.parse(startDateController.text))) {
      errorMsg('End date cannot be earlier than start date');
    }

    if (budgetController.text.isNotEmpty) {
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
    }

    try {
      await firestoreService.updateTrip(
        user.email!,
        tripNameController.text,
        destinationController.text,
        descriptionController.text,
        startDateController.text,
        endDateController.text,
        currencyController.text,
        budget,
      );
      Navigator.pop(context, {
        'tripName': tripNameController.text,
        'destination': destinationController.text,
        'description': descriptionController.text,
        'startDate': startDateController.text,
        'endDate': endDateController.text,
        'currency': currencyController.text,
        'budget': budgetController.text,
      });
    } catch (e) {
      errorMsg('Failed to save trip');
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

  // Start date picker
  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        startDateController.text = pickedDate.toLocal().toString().split(" ")[0];
      });
    }
  }

  // End date picker
  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        endDateController.text = pickedDate.toLocal().toString().split(" ")[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    FocusNode destinationFocusNode = FocusNode();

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
            padding: EdgeInsets.only(top: 30.0, left: 20.0),
            child: Row(
              children: [
                // Title text
                Text(
                  "Update Trip",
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
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Trip name
                const Row(
                  children: [
                    Text(
                      'Trip name : ',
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

                // Trip name input field
                MyTextField(
                  controller: tripNameController,
                  hintText: 'Enter trip name',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 40),

                // Destination
                const Row(
                  children: [
                    Text(
                      'Destination : ',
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

                // Destination input field
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: GooglePlaceAutoCompleteTextField(
                    textEditingController: destinationController,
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
                    focusNode: destinationFocusNode,
                    getPlaceDetailWithLatLng: (prediction) {
                      String mainText = prediction.structuredFormatting?.mainText ?? '';
                      //String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                      destinationController.text = mainText;
                      //actAddController.text = secondaryText;
                    },
                    itemClick: (prediction) {
                      destinationController.text = prediction.structuredFormatting?.mainText ?? '';
                      //actAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                      destinationController.selection = TextSelection.fromPosition(
                        TextPosition(offset: destinationController.text.length),
                      );
                    },
                  ),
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

                // Description input field
                MyTextField(
                  controller: descriptionController,
                  hintText: 'Enter description',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 40),

                // Start date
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
                  ],
                ),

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
                      inputType: TextInputType.text,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // End date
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

                // end date selection
                GestureDetector(
                  onTap: () {
                    _selectEndDate(context);
                  },
                  child: AbsorbPointer(
                    child: MyTextField(
                      controller: endDateController,
                      hintText: 'Select end date',
                      obscureText: false,
                      inputType: TextInputType.text,
                    ),
                  ),
                ),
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

                // Currency picker
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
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
                            currencyController.text = "${currency.symbol} ";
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
                  ],
                ),

                const SizedBox(height: 10),

                // Budget input field
                MyTextField(
                  controller: budgetController,
                  hintText: 'Enter Budget',
                  obscureText: false,
                  inputType: TextInputType.number,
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

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
