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
   String actDate;
   String actTime;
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
    required this.actDate,
    required this.actTime,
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

  Future<void> deleteAct() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await firestoreService.tripCollection
          .doc(user.email!)
          .collection('trips')
          .doc(widget.tripName)
          .collection('Plan')
          .doc('Activity')
          .collection('List')
          .doc(widget.actName)
          .delete();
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
          actDate: widget.actDate,
          actTime: widget.actTime,
          actAddress: widget.actAddress,
          actCost: widget.actCost,
          actNotes: widget.actNotes,
          actConf: widget.actConf,
        ),
      ),
    );

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      setState(() {
        widget.actName = updatedData['actName'] ?? widget.actName;
        widget.actDate = updatedData['actDate'] ?? widget.actDate;
        widget.actTime = updatedData['actTime'] ?? widget.actTime;
        widget.actAddress = updatedData['actAddress'] ?? widget.actAddress;
        widget.actCost = updatedData['actCost'] ?? widget.actCost;
        widget.actNotes = updatedData['actNotes'] ?? widget.actNotes;
        widget.actConf = updatedData['actConf'] ?? widget.actConf;
      });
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
      DateTime parsedDate = DateTime.parse(date);
      return DateFormat('EEE, dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return 'Invalid date format';
    }
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = formatDate(widget.actDate);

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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  widget.actName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                ),
                Text(
                  widget.actAddress,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
                ),
                Text(
                  formattedDate,
                  style: const TextStyle(fontSize: 20),
                ),
                Row(
                  children: [
                    const Text('Confirmation: '),
                    Text(
                      widget.actConf,
                      style: const TextStyle(fontSize: 20),
                    ),
                  ],
                ),
                Text(
                  widget.actTime,
                  style: const TextStyle(fontSize: 20),
                ),
                Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 211, 211, 211),
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Details',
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
                            widget.actCost,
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
                  widget.actNotes,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
