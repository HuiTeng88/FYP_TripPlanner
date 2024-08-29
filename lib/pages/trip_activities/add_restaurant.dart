import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';

class AddRestaurant extends StatefulWidget {
  const AddRestaurant({super.key});

  @override
  State<AddRestaurant> createState() => _AddRestaurantState();
}

class _AddRestaurantState extends State<AddRestaurant> {
  // Firestore service
  final FirestoreService firestoreService = FirestoreService();

  // Text editing controllers
  final restNameController = TextEditingController();
  final restTimeController = TextEditingController();
  final restDateController = TextEditingController();
  final restAddController = TextEditingController();
  final restPhoneController = TextEditingController();
  final restConfController = TextEditingController();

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
        restDateController.text = pickedDate.toString().split(" ")[0];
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

  // Save button function
  Future<void> _save() async {
    // Add saving functionality here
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
                Icons.restaurant,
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
                  "Add Restaurant",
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
                const Text(
                  'Restaurant name : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GooglePlaceAutoCompleteTextField(
                  textEditingController: restNameController,
                  googleAPIKey: "AIzaSyBdICDWX-tfLSchGycjUvwR9IYpsg4idhQ",
                  inputDecoration: InputDecoration(
                    hintText: 'Enter restaurant name',
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                  debounceTime: 800,
                  isLatLngRequired: true,
                  getPlaceDetailWithLatLng: (prediction) {
                    // Assuming the 'mainText' is the restaurant name and 'secondaryText' is the full address
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    // Assign to the controllers
                    restNameController.text = mainText; 
                    restAddController.text = secondaryText; 
                  },
                  itemClick: (prediction) {
                    // You may want to handle the item click in the same way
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
                    const SizedBox(width: 50),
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
                  hintText: 'Enter address',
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

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
