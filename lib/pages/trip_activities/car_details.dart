import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip_activities/activity_edit.dart';
import 'package:fyp/pages/trip_activities/car_edit.dart';
import 'package:intl/intl.dart';

class CarDetails extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  String carAgency;
  String carConf;
  String pickName;
  String pickAdd;
  String pickDate;
  String pickTime;
  String dropName;
  String dropAdd;
  String dropTime;
  String dropDate;
  String carPlate;
  String carType;
  double carBudget;
  double carCost;
  String carNotes;

  CarDetails({
    super.key,
    required this.userEmail,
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
  State<CarDetails> createState() => _CarDetailsState();
}

class _CarDetailsState extends State<CarDetails> {
  final FirestoreService firestoreService = FirestoreService();
  String getSafeValue(String? value) => value ?? '';

  Future<Map<String, dynamic>> fetchCarData() async {
    return await firestoreService.getCarData(widget.userEmail, widget.tripName, widget.pickName);
  }

  Future<Map<String, dynamic>> getCarData(String userEmail, String tripName, String pickName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not authenticated.");
    }

    DocumentSnapshot snapshot = await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Car').collection('List').doc(widget.pickName).get();

    // Check if document exists and has the necessary fields
    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    // Ensure the data has required fields and set defaults if not present
    return {
      'name': data['name'] ?? widget.carAgency,
      'date': data['date'] ?? widget.pickDate,
      'time': data['time'] ?? widget.pickTime,
      'endDate': data['endDate'] ?? widget.dropDate,
      'endTime': data['endTime'] ?? widget.dropTime,
      'address': data['address'] ?? widget.pickAdd,
      'confirmation': data['confirmation'] ?? widget.carConf,
      'cost': data['cost'] ?? widget.carCost,
      'notes': data['notes'] ?? widget.carNotes,
      'budget': data['budget'] ?? widget.carBudget,
      'pickName': data['pickName'] ?? widget.pickName,
      'dropAdd': data['dropAdd'] ?? widget.dropName,
      'dropSecAdd': data['dropSecAdd'] ?? widget.dropAdd,
      'carPlate': data['carPlate'] ?? widget.carPlate,
      'carType': data['carType'] ?? widget.carType,
    };
  }

  Future<void> deleteCar() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Car').collection('List').doc(widget.carAgency).delete();
      Navigator.pop(context);
    } else {
      errorMsg("User not authenticated.");
    }
  }

  Future<void> editAct() async {
    final updatedData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CarEdit(
          tripName: widget.tripName,
          startDate: widget.startDate,
          endDate: widget.endDate,
          carAgency: widget.carAgency,
          carConf: widget.carConf,
          pickName: widget.pickName,
          pickAdd: widget.pickAdd,
          pickDate: widget.pickDate,
          pickTime: widget.pickTime,
          dropName: widget.dropName,
          dropAdd: widget.dropAdd,
          dropTime: widget.dropTime,
          dropDate: widget.dropDate,
          carPlate: widget.carPlate,
          carType: widget.carType,
          carBudget: widget.carBudget,
          carCost: widget.carCost,
          carNotes: widget.carNotes,
        ),
      ),
    );

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      setState(() {
        widget.carAgency = updatedData['name'] ?? widget.carAgency;
        widget.pickDate = updatedData['date'] ?? widget.pickDate;
        widget.pickTime = updatedData['time'] ?? widget.pickTime;
        widget.dropDate = updatedData['endDate'] ?? widget.dropDate;
        widget.dropTime = updatedData['endTime'] ?? widget.dropTime;
        widget.pickAdd = updatedData['address'] ?? widget.pickAdd;
        widget.carConf = updatedData['confirmation'] ?? widget.carConf;
        widget.carCost = updatedData['cost'] ?? widget.carCost;
        widget.carNotes = updatedData['notes'] ?? widget.carNotes;
        widget.carBudget = updatedData['budget'] ?? widget.carBudget;
        widget.pickName = updatedData['pickName'] ?? widget.pickName;
        widget.dropName = updatedData['dropAdd'] ?? widget.dropName;
        widget.dropAdd = updatedData['dropSecAdd'] ?? widget.dropAdd;
        widget.carPlate = updatedData['carPlate'] ?? widget.carPlate;
        widget.carType = updatedData['carType'] ?? widget.carType;
      });
      await fetchCarData();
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

  String formatDate(String date) {
    try {
      // Assuming 'date' is in a format like 'yyyy-MM-dd' or 'dd-MM-yyyy'
      DateFormat inputFormat = DateFormat('yyyy-MM-dd'); // Change format according to your date format
      DateTime parsedDate = inputFormat.parse(date);
      return DateFormat('EEE, dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String formatTime(String time) {
    try {
      DateTime parsedTime = DateFormat('HH:mm:ss').parse(time); // Parse the time (modify the pattern if needed)
      return DateFormat('HH:mm').format(parsedTime); // Format to hh:mm
    } catch (e) {
      return time; // Return original string if parsing fails
    }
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
              padding: const EdgeInsets.only(top: 20.0, right: 10),
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.black, size: 30),
                onSelected: (String value) {
                  if (value == 'Edit Activity') {
                    editAct();
                  } else if (value == 'Delete Activity') {
                    deleteCar();
                  }
                },
                itemBuilder: (BuildContext context) => const [
                  PopupMenuItem(
                    value: 'Edit Activity',
                    child: Text('Edit Activity'),
                  ),
                  PopupMenuItem(
                    value: 'Delete Activity',
                    child: Text('Delete Activity'),
                  ),
                ],
              ),
            ),
          ],
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 30, color: Colors.black),
              onPressed: () {
                Navigator.pop(context);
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
                  ' Details',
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
      body: FutureBuilder<Map<String, dynamic>>(
        future: getCarData(widget.userEmail, widget.tripName, widget.pickName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
            return const Center(child: Text('No data found.'));
          }

          final data = snapshot.data!;

          String formattedDate = formatDate(data['date'] ?? '');
          String formattedEndDate = formatDate(data['endDate'] ?? '');
          String formattedTime = formatTime(data['time'] ?? '');
          String formattedEndTime = formatTime(data['endTime'] ?? '');

          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Center(
                      child: Column(
                        children: [
                          const Text("Pick Up : ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['pickName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          Text(data['address'] ?? ''),
                          Text('$formattedDate -- $formattedTime', style: const TextStyle(fontSize: 18)),
                          const Padding(
                            padding: EdgeInsets.all(18.0),
                            child: Icon(Icons.directions_car),
                          ),
                          const Text("Drop Off : ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['dropAdd'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['dropSecAdd'] ?? ''),
                          Text('$formattedEndDate -- $formattedEndTime', style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                      color: const Color.fromARGB(255, 211, 211, 211),
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        "Car Details",
                        style: TextStyle(
                          color: Color.fromARGB(255, 87, 87, 87),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('Rental Agency : '),
                        Text(data['name'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('#Confirmation : '),
                        Text(data['confirmation'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Car Plate : '),
                        Text(data['carPlate'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Car Type : '),
                        Text(data['carType'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                    Row(
                      children: [
                        const Text(
                          'Budget',
                          style: TextStyle(fontSize: 20, color: Color.fromARGB(255, 87, 87, 87)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                data['budget'] != null ? data['budget'].toStringAsFixed(2) : '0.00',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text(
                          'Cost',
                          style: TextStyle(fontSize: 20, color: Color.fromARGB(255, 87, 87, 87)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                data['cost'] != null ? data['cost'].toStringAsFixed(2) : '0.00',
                                style: const TextStyle(fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Notes',
                      style: TextStyle(fontSize: 20, color: Color.fromARGB(255, 87, 87, 87)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(data['notes'] ?? ''),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
