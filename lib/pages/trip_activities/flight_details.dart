import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip_activities/flight_edit.dart';
import 'package:intl/intl.dart';

class FlightDetails extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  String depName;
  String arrName;
  String depAdd;
  String arrAdd;
  String depComp;
  String arrComp;
  String depNum;
  String arrNum;
  String depTime;
  String arrTime;
  String depSeat;
  String arrSeat;
  String depDate;
  String arrDate;
  double flightCost;
  String flightNotes;
  double flightBudget;

  FlightDetails({
    super.key,
    required this.userEmail,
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
  State<FlightDetails> createState() => _FlightDetailsState();
}

class _FlightDetailsState extends State<FlightDetails> {
  final FirestoreService firestoreService = FirestoreService();
  String getSafeValue(String? value) => value ?? '';

  Future<Map<String, dynamic>> fetchFlightData() async {
    return await firestoreService.getFlightData(widget.userEmail, widget.tripName, widget.depName);
  }

  Future<Map<String, dynamic>> getFlightData(String userEmail, String tripName, String depName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not authenticated.");
    }

    DocumentSnapshot snapshot = await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Flight').collection('List').doc(widget.depName).get();

    // Check if document exists and has the necessary fields
    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    // Ensure the data has required fields and set defaults if not present
    return {
      'name': data['name'] ?? widget.depName,
      'date': data['date'] ?? widget.depDate,
      'time': data['time'] ?? widget.depTime,
      'endDate': data['endDate'] ?? widget.arrDate,
      'endTime': data['endTime'] ?? widget.arrTime,
      'address': data['address'] ?? widget.depAdd,
      'cost': data['cost'] ?? widget.flightCost,
      'notes': data['notes'] ?? widget.flightNotes,
      'seat': data['seat'] ?? widget.depSeat,
      'num': data['num'] ?? widget.depNum,
      'arrName': data['arrName'] ?? widget.arrName,
      'arrAddress': data['arrAddress'] ?? widget.arrAdd,
      'arrSeat': data['arrSeat'] ?? widget.arrSeat,
      'arrNum': data['arrNum'] ?? widget.arrNum,
      'depComp': data['depComp'] ?? widget.depComp,
      'arrComp': data['arrComp'] ?? widget.arrComp,
      'budget': data['budget'] ?? widget.flightBudget,
    };
  }

  Future<void> deleteFlight() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Flight').collection('List').doc(widget.depName).delete();
      Navigator.pop(context);
    } else {
      errorMsg("User not authenticated.");
    }
  }

  Future<void> editFlight() async {
    final updatedData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlightEdit(
          tripName: widget.tripName,
          startDate: widget.startDate,
          endDate: widget.endDate,
          depName: widget.depName,
          depDate: widget.depDate,
          depTime: widget.depTime,
          arrDate: widget.arrDate,
          arrTime: widget.arrTime,
          depAdd: widget.depAdd,
          flightCost: widget.flightCost,
          flightNotes: widget.flightNotes,
          depSeat: widget.depSeat,
          depNum: widget.depNum,
          arrName: widget.arrName,
          arrAdd: widget.arrAdd,
          arrSeat: widget.arrSeat,
          arrNum: widget.arrNum,
          depComp: widget.depComp,
          arrComp: widget.arrComp,
          flightBudget: widget.flightBudget,
        ),
      ),
    );

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      setState(() {
        widget.depName = updatedData['name'] ?? widget.depName;
        widget.depDate = updatedData['place'] ?? widget.depDate;
        widget.depTime = updatedData['date'] ?? widget.depTime;
        widget.arrDate = updatedData['time'] ?? widget.arrDate;
        widget.arrTime = updatedData['endDate'] ?? widget.arrTime;
        widget.depAdd = updatedData['endTime'] ?? widget.depAdd;
        widget.flightCost = updatedData['cost'] ?? widget.flightCost;
        widget.flightNotes = updatedData['notes'] ?? widget.flightNotes;
        widget.depSeat = updatedData['seat'] ?? widget.depSeat;
        widget.depNum = updatedData['num'] ?? widget.depNum;
        widget.arrName = updatedData['arrName'] ?? widget.arrName;
        widget.arrAdd = updatedData['arrAddress'] ?? widget.arrAdd;
        widget.arrSeat = updatedData['arrSeat'] ?? widget.arrSeat;
        widget.arrNum = updatedData['arrNum'] ?? widget.arrNum;
        widget.depComp = updatedData['depComp'] ?? widget.depComp;
        widget.arrComp = updatedData['arrComp'] ?? widget.arrComp;
        widget.flightBudget = updatedData['budget'] ?? widget.flightBudget;
      });
      await fetchFlightData();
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
                  if (value == 'Edit Flight') {
                    editFlight();
                  } else if (value == 'Delete Flight') {
                    deleteFlight();
                  }
                },
                itemBuilder: (BuildContext context) => const [
                  PopupMenuItem(
                    value: 'Edit Flight',
                    child: Text('Edit Flight'),
                  ),
                  PopupMenuItem(
                    value: 'Delete Flight',
                    child: Text('Delete Flight'),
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
                Icon(Icons.flight, size: 30),
                SizedBox(width: 10),
                Text(
                  'Details',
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
        future: getFlightData(widget.userEmail, widget.tripName, widget.depName),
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
                          Text(data['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['address'] ?? ''),
                          Text('$formattedDate -- $formattedTime', style: const TextStyle(fontSize: 18)),
                          const Padding(
                            padding: EdgeInsets.all(18.0),
                            child: Icon(Icons.flight),
                          ),
                          Text(data['arrName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['arrAddress'] ?? ''),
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
                        "Departure",
                        style: TextStyle(
                          color: Color.fromARGB(255, 87, 87, 87),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('Dep. Airline : '),
                        Text(data['depComp'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Dep. Flight Number : '),
                        Text(data['num'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Dep. Seat(s) : '),
                        Text(data['seat'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                      color: const Color.fromARGB(255, 211, 211, 211),
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        "Arrival",
                        style: TextStyle(
                          color: Color.fromARGB(255, 87, 87, 87),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('Arr. Airline : '),
                        Text(data['arrComp'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Arr. Flight Number : '),
                        Text(data['arrNum'] ?? '', style: const TextStyle(fontSize: 20)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Arr. Seat(s) : '),
                        Text(data['arrSeat'] ?? '', style: const TextStyle(fontSize: 20)),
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
