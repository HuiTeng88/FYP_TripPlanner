import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/textfield.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:intl/intl.dart';

class CarEdit extends StatefulWidget {
  final String tripName;
  final String startDate;
  final String endDate;
  final String carAgency;
  final String carConf;
  final String pickName;
  final String pickAdd;
  final String pickDate;
  final String pickTime;
  final String dropName;
  final String dropAdd;
  final String dropTime;
  final String dropDate;
  final String carPlate;
  final String carType;
  final double carBudget;
  final double carCost;
  final String carNotes;

  const CarEdit({
    super.key,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.carAgency,
    required this.carConf,
    required this.pickName,
    required this.pickAdd,
    required this.pickDate,
    required this.pickTime,
    required this.dropName,
    required this.dropAdd,
    required this.dropTime,
    required this.dropDate,
    required this.carPlate,
    required this.carType,
    required this.carBudget,
    required this.carCost,
    required this.carNotes,
  });

  @override
  State<CarEdit> createState() => _CarEditState();
}

class _CarEditState extends State<CarEdit> {
  final FirestoreService firestoreService = FirestoreService();

  final carAgencyController = TextEditingController();
  final carConfController = TextEditingController();
  final pickNameController = TextEditingController();
  final pickAddController = TextEditingController();
  final pickDateController = TextEditingController();
  final pickTimeController = TextEditingController();
  final dropNameController = TextEditingController();
  final dropAddController = TextEditingController();
  final dropTimeController = TextEditingController();
  final dropDateController = TextEditingController();
  final carPlateController = TextEditingController();
  final carTypeController = TextEditingController();
  final carBudgetController = TextEditingController();
  final carCostController = TextEditingController();
  final carNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    carAgencyController.text = widget.carAgency;
    carConfController.text = widget.carConf;
    pickNameController.text = widget.pickName;
    pickAddController.text = widget.pickAdd;
    pickDateController.text = widget.pickDate;
    pickTimeController.text = widget.pickTime;
    dropNameController.text = widget.dropName;
    dropAddController.text = widget.dropAdd;
    dropTimeController.text = widget.dropTime;
    dropDateController.text = widget.dropDate;
    carPlateController.text = widget.carPlate;
    carTypeController.text = widget.carType;
    carBudgetController.text = widget.carBudget.toString();
    carCostController.text = widget.carCost.toString();
    carNotesController.text = widget.carNotes;
  }

  Future<void> _save() async {
    double? budget = double.tryParse(carBudgetController.text);
    double? cost = double.tryParse(carCostController.text);
    cost ??= 0;
    budget ??= 0;

    if (pickNameController.text.isEmpty || pickDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }

    if (carBudgetController.text.isNotEmpty) {
      try {
        budget = double.parse(carBudgetController.text);
        if (budget < 0) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    }

    // Parse the dates only after confirming that the date field is not empty
    try {
      final dropDate = DateTime.parse(dropDateController.text);
      final pickDate = DateTime.parse(pickDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      // Validate the selected date
      if (pickDate.isBefore(startDate)) {
        errorMsg('The pick up date cannot be earlier than your trip start date.');
        return;
      } else if (dropDate.isAfter(endDate)) {
        errorMsg('The drop off date cannot be later than your trip end date.');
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
      await firestoreService.updateNewCar(
        user.email!,
        widget.tripName,
        carAgencyController.text,
        pickDateController.text,
        pickTimeController.text,
        dropDateController.text,
        dropTimeController.text,
        pickAddController.text,
        carConfController.text,
        cost,
        carNotesController.text,
        budget,
        pickNameController.text,
        dropNameController.text,
        dropAddController.text,
        carPlateController.text,
        carTypeController.text,
      );

      Navigator.pop(context, {
        'pickName': pickNameController.text,
        'pickDate': pickDateController.text,
        'pickTime': pickTimeController.text,
        'dropDate': dropDateController.text,
        'dropTime': dropTimeController.text,
        'pickAdd': pickAddController.text,
        'carConf': carConfController.text,
        'carCost': carCostController.text,
        'carNotes': carNotesController.text,
        'carBudget': carBudgetController.text,
        'carAgency': carAgencyController.text,
        'dropName': dropNameController.text,
        'dropAdd': dropAddController.text,
        'carPlate': carPlateController.text,
        'carType': carTypeController.text,
      });
    } catch (e) {
      errorMsg('Failed to save car rental');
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

  // Depart Date picker
  Future<void> _pickDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        pickDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // Arrival Date picker
  Future<void> _dropDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(3000),
    );
    if (pickedDate != null) {
      setState(() {
        dropDateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
      });
    }
  }

  // Time picker
  Future<void> _pickTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        pickTimeController.text = pickedTime.format(context);
      });
    }
  }

  // Time picker
  Future<void> _dropTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        dropTimeController.text = pickedTime.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    FocusNode pickNameFocusNode = FocusNode();
    FocusNode dropNameFocusNode = FocusNode();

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
                  'pickName': pickNameController.text,
                  'pickDate': pickDateController.text,
                  'pickTime': pickTimeController.text,
                  'dropDate': dropDateController.text,
                  'dropTime': dropTimeController.text,
                  'pickAdd': pickAddController.text,
                  'carConf': carConfController.text,
                  'carCost': carCostController.text,
                  'carNotes': carNotesController.text,
                  'carBudget': carBudgetController.text,
                  'carAgency': carAgencyController.text,
                  'dropName': dropNameController.text,
                  'dropAdd': dropAddController.text,
                  'carPlate': carPlateController.text,
                  'carType': carTypeController.text,
                });
              },
            ),
          ),
          title: const Padding(
            padding: EdgeInsets.only(top: 30.0, right: 10.0),
            child: Row(
              children: [
                Icon(Icons.directions_car, size: 30),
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
                    'Car Details ',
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
                      'Rental Agency : ',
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
                  controller: carAgencyController,
                  hintText: 'Agency Name',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                // Address
                const Text(
                  'Car Plate : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: carPlateController,
                  hintText: 'Car Plate Number',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                const Text(
                  'Car Type : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Address input field
                MyTextField(
                  controller: carTypeController,
                  hintText: 'Car Type',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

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
                  controller: carConfController,
                  hintText: 'Confirmation Details',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Pick Up ',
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
                      'Pick Up Location : ',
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
                  textEditingController: pickNameController,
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
                  focusNode: pickNameFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    pickNameController.text = mainText;
                    pickAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    pickNameController.text = prediction.structuredFormatting?.mainText ?? '';

                    pickAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    pickNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: pickNameController.text.length),
                    );
                    if (dropNameController.text.isEmpty) {
                      dropNameController.text = pickNameController.text;
                    }
                    if (dropAddController.text.isEmpty) {
                      dropAddController.text = pickAddController.text;
                    }
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Pick Up Address: ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                MyTextField(
                  controller: pickAddController,
                  hintText: 'Pick Up Address',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                const Row(
                  children: [
                    Text(
                      'Pick Up Date : ',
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
                      'Pick Up Time : ',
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
                        _pickDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: pickDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _pickTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: pickTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Drop Off ',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Drop Off Loction : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GooglePlaceAutoCompleteTextField(
                  textEditingController: dropNameController,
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
                  focusNode: dropNameFocusNode,
                  getPlaceDetailWithLatLng: (prediction) {
                    String mainText = prediction.structuredFormatting?.mainText ?? '';
                    String secondaryText = prediction.structuredFormatting?.secondaryText ?? prediction.description!;

                    dropNameController.text = mainText;
                    dropAddController.text = secondaryText;
                  },
                  itemClick: (prediction) {
                    dropNameController.text = prediction.structuredFormatting?.mainText ?? '';
                    dropAddController.text = prediction.structuredFormatting?.secondaryText ?? prediction.description!;
                    dropNameController.selection = TextSelection.fromPosition(
                      TextPosition(offset: dropNameController.text.length),
                    );
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Drop Off Address: ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                MyTextField(
                  controller: dropAddController,
                  hintText: 'Drop Off Address',
                  obscureText: false,
                  inputType: TextInputType.text,
                ),

                const SizedBox(height: 30),

                const Row(
                  children: [
                    Text(
                      'Drop Off Date : ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 70),
                    Text(
                      'Drop Off Time : ',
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
                        _dropDate(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: dropDateController,
                          hintText: 'Select date',
                          obscureText: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () {
                        _dropTime(context);
                      },
                      child: AbsorbPointer(
                        child: Shorttextfield(
                          controller: dropTimeController,
                          hintText: 'Select time',
                          obscureText: false,
                        ),
                      ),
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
                  controller: carBudgetController,
                  hintText: 'Enter Budget',
                  obscureText: false,
                  inputType: TextInputType.number,
                ),
                const SizedBox(height: 30),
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
                  controller: carCostController,
                  hintText: 'Enter Cost',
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

                // Confirmation input field
                MyTextField(
                  controller: carNotesController,
                  hintText: 'Enter notes',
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
