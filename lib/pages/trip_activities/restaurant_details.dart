import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip_activities/restaurant_edit.dart';
import 'package:intl/intl.dart';

class RestaurantDetails extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  String restName;
  String restStartDate;
  String restStartTime;
  String restEndDate;
  String restEndTime;
  String restAddress;
  double restCost;
  String restNotes;
  String restConf;
  double restBudget;

  RestaurantDetails({
    super.key,
    required this.userEmail,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.restName,
    required this.restStartDate,
    required this.restStartTime,
    required this.restEndDate,
    required this.restEndTime,
    required this.restAddress,
    required this.restCost,
    required this.restNotes,
    required this.restConf,
    required this.restBudget,
  });

  @override
  State<RestaurantDetails> createState() => _RestaurantDetailsState();
}

class _RestaurantDetailsState extends State<RestaurantDetails> {
  final FirestoreService firestoreService = FirestoreService();
  String getSafeValue(String? value) => value ?? '';

  Future<Map<String, dynamic>> fetchRestaurantData() async {
    return await firestoreService.getRestaurantData(widget.userEmail, widget.tripName, widget.restName);
  }

  Future<Map<String, dynamic>> getRestaurantData(String userEmail, String tripName, String restName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not authenticated.");
    }

    DocumentSnapshot snapshot = await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Restaurant').collection('List').doc(widget.restName).get();

    // Check if document exists and has the necessary fields
    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    // Ensure the data has required fields and set defaults if not present
    return {
      'name': data['name'] ?? widget.restName,
      'date': data['date'] ?? widget.restStartDate,
      'time': data['time'] ?? widget.restStartTime,
      'endDate': data['endDate'] ?? widget.restEndDate,
      'endTime': data['endTime'] ?? widget.restEndTime,
      'address': data['address'] ?? widget.restAddress,
      'cost': data['cost'] ?? widget.restCost,
      'notes': data['notes'] ?? widget.restNotes,
      'confirmation': data['confirmation'] ?? widget.restConf,
      'budget': data['budget'] ?? widget.restBudget,
    };
  }

  Future<void> deleteRest() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Restaurant').collection('List').doc(widget.restName).delete();
      Navigator.pop(context);
    } else {
      errorMsg("User not authenticated.");
    }
  }

  Future<void> editRest() async {
    final updatedData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantEdit(
          tripName: widget.tripName,
          startDate: widget.startDate,
          endDate: widget.endDate,
          restName: widget.restName,
          restStartDate: widget.restStartDate,
          restStartTime: widget.restStartTime,
          restEndDate: widget.restEndDate,
          restEndTime: widget.restEndTime,
          restAddress: widget.restAddress,
          restConf: widget.restConf,
          restCost: widget.restCost,
          restNotes: widget.restNotes,
          restBudget: widget.restBudget,
        ),
      ),
    );

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      setState(() {
        widget.restName = updatedData['name'] ?? widget.restName;
        widget.restStartDate = updatedData['date'] ?? widget.restStartDate;
        widget.restStartTime = updatedData['time'] ?? widget.restStartTime;
        widget.restEndDate = updatedData['endDate'] ?? widget.restEndDate;
        widget.restEndTime = updatedData['endTime'] ?? widget.restEndTime;
        widget.restAddress = updatedData['address'] ?? widget.restAddress;
        widget.restConf = updatedData['confirmation'] ?? widget.restConf;
        widget.restCost = updatedData['cost'] ?? widget.restCost;
        widget.restNotes = updatedData['notes'] ?? widget.restNotes;
        widget.restBudget = updatedData['budget'] ?? widget.restBudget;
      });
      await fetchRestaurantData();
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
                  if (value == 'Edit Restaurant') {
                    editRest();
                  } else if (value == 'Delete Restaurant') {
                    deleteRest();
                  }
                },
                itemBuilder: (BuildContext context) => const [
                  PopupMenuItem(
                    value: 'Edit Restaurant',
                    child: Text('Edit Restaurant'),
                  ),
                  PopupMenuItem(
                    value: 'Delete Restaurant',
                    child: Text('Delete Restaurant'),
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
                Icon(Icons.restaurant, size: 30),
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
        future: getRestaurantData(widget.userEmail, widget.tripName, widget.restName),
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
                    const SizedBox(height: 20),
                    Center(
                      child: Column(
                        children: [
                          const Text('Start :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                          Text(data['address'] ?? ''),
                          Text('$formattedDate -- $formattedTime', style: const TextStyle(fontSize: 18)),
                          const Padding(
                            padding: EdgeInsets.all(18.0),
                            child: Icon(Icons.restaurant),
                          ),
                          const Text('End :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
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
                        'Details ',
                        style: TextStyle(
                          color: Color.fromARGB(255, 87, 87, 87),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('#Confirmation : '),
                        Text(data['confirmation'] ?? '', style: const TextStyle(fontSize: 20)),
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
