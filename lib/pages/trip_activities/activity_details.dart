import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip_activities/activity_edit.dart';
import 'package:intl/intl.dart';

class ActivityDetails extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;
  String actName;
  String actPlace;
  String actStartDate;
  String actStartTime;
  String actEndDate;
  String actEndTime;
  String actAddress;
  String actCost;
  String actNotes;
  String actConf;

  ActivityDetails({
    super.key,
    required this.userEmail,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.actName,
    required this.actPlace,
    required this.actStartDate,
    required this.actStartTime,
    required this.actEndDate,
    required this.actEndTime,
    required this.actAddress,
    required this.actCost,
    required this.actNotes,
    required this.actConf, 
  });



  @override
  State<ActivityDetails> createState() => _ActivityDetailsState();
}

class _ActivityDetailsState extends State<ActivityDetails> {
  final FirestoreService firestoreService = FirestoreService();
  String getSafeValue(String? value) => value ?? '';

  Future<Map<String, dynamic>> fetchActivityData() async {
    return await firestoreService.getActivityData(widget.userEmail, widget.tripName, widget.actName);
  }

  Future<Map<String, dynamic>> getActivityData(String userEmail, String tripName, String actName) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    throw Exception("User not authenticated.");
  }

  DocumentSnapshot snapshot = await firestoreService.tripCollection
      .doc(user.email!)
      .collection('trips')
      .doc(widget.tripName)
      .collection('Plan')
      .doc('Activity')
      .collection('List')
      .doc(widget.actName)
      .get();

  // Check if document exists and has the necessary fields
  final data = snapshot.data() as Map<String, dynamic>? ?? {};

  // Ensure the data has required fields and set defaults if not present
  return {
    'name': data['name'] ?? widget.actName,
    'date': data['date'] ?? widget.actStartDate,
    'time': data['time'] ?? widget.actStartTime,
    'endDate': data['endDate'] ?? widget.actEndDate,
    'endTime': data['endTime'] ?? widget.actEndTime,
    'address': data['address'] ?? widget.actAddress,
    'cost': data['cost'] ?? widget.actCost,
    'notes': data['notes'] ?? widget.actNotes,
    'confirmation': data['confirmation'] ?? widget.actConf,
    'place': data['place'] ?? widget.actPlace,
  };
}


  Future<void> deleteAct() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).collection('Plan').doc('Activity').collection('List').doc(widget.actName).delete();
      Navigator.pop(context);
    } else {
      errorMsg("User not authenticated.");
    }
  }

Future<void> editAct() async {
  final updatedData = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => EditActivity(
        tripName: widget.tripName,
        startDate: widget.startDate,
        endDate: widget.endDate,
        actName: widget.actName,
        actPlace: widget.actPlace,
        actStartDate: widget.actStartDate,
        actStartTime: widget.actStartTime,
        actEndDate: widget.actEndDate,
        actEndTime: widget.actEndTime,
        actAddress: widget.actAddress,
        actConf: widget.actConf,
        actCost: widget.actCost,
        actNotes: widget.actNotes,
      ),
    ),
  );

  if (updatedData != null && updatedData is Map<String, dynamic>) {
    setState(() {
      widget.actName = updatedData['name'] ?? widget.actName;
      widget.actPlace = updatedData['place'] ?? widget.actPlace;
      widget.actStartDate = updatedData['date'] ?? widget.actStartDate;
      widget.actStartTime = updatedData['time'] ?? widget.actStartTime;
      widget.actEndDate = updatedData['endDate'] ?? widget.actEndDate;
      widget.actEndTime = updatedData['endTime'] ?? widget.actEndTime;
      widget.actAddress = updatedData['address'] ?? widget.actAddress;
      widget.actConf = updatedData['confirmation'] ?? widget.actConf;
      widget.actCost = updatedData['cost'] ?? widget.actCost;
      widget.actNotes = updatedData['notes'] ?? widget.actNotes;
      
    });await fetchActivityData();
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
    // Handle the parsing error or log it
    print('Date parsing error: $e');
    return 'Invalid Date';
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
                    deleteAct();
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
                Icon(Icons.directions_walk, size: 30),
                SizedBox(width: 10),
                Text(
                  'Activity Details',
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
        future: getActivityData(widget.userEmail, widget.tripName, widget.actName),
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

          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      data['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                    ),
                    Text(
                      data['address'] ?? '',
                      style: const TextStyle(fontSize: 25),
                    ),
                    Text(
                      formattedDate,
                      style: const TextStyle(fontSize: 20),
                    ),
                    Row(
                      children: [
                        const Text('Confirmation : '),
                        Text(
                          data['confirmation'] ?? '',
                          style: const TextStyle(fontSize: 20),
                        ),
                      ],
                    ),
                    Text(
                      data['time'] ?? '',
                      style: const TextStyle(fontSize: 20),
                    ),
                    Text(
                      data['place'] ?? '',
                      style: const TextStyle(fontSize: 20),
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
                                data['cost'] ?? '',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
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
                    Text(
                      data['notes'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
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