import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/new_trip.dart';
import 'package:fyp/pages/trip/update_trip.dart';
import 'package:fyp/pages/trip_activities/new_plan.dart';
import 'package:intl/intl.dart';

class TripDetail extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final String budget;

  const TripDetail({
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
  State<TripDetail> createState() => _TripDetailState();
}

class _TripDetailState extends State<TripDetail> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  Future<void> deleteTrip() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).delete();
      Navigator.pop(context);
    } else {
      errorMsg("User not authenticated.");
      return;
    }
  }

  // Edit trip function
  Future<void> editTrip() async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateTrip(
          tripName: widget.tripName,
          destination: widget.destination,
          startDate: widget.startDate,
          endDate: widget.endDate,
          description: widget.description,
          currency: widget.currency,
          budget: widget.budget,
        ),
      ),
    );
    //Navigator.pop(context);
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

  // Format date function
  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return DateFormat('EEE, dd MMM yyyy').format(parsedDate);
  }

  @override
  Widget build(BuildContext context) {
    // Format the start and end dates here
    String formattedStartDate = formatDate(widget.startDate);
    String formattedEndDate = formatDate(widget.endDate);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),
      // App bar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 20.0, right: 10),
              child: PopupMenuTheme(
                data: const PopupMenuThemeData(
                  color: Color.fromARGB(255, 249, 246, 239), // Set background color
                ),
                child: PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.black,
                    size: 30,
                  ),
                  onSelected: (String value) {
                    if (value == 'Edit Trip') {
                      editTrip();
                    } else if (value == 'Delete Trip') {
                      deleteTrip();
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    const PopupMenuItem(
                      value: 'Edit Trip',
                      child: Text('Edit Trip'),
                    ),
                    const PopupMenuItem(
                      value: 'Delete Trip',
                      child: Text('Delete Trip'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          title: const Padding(
            padding: EdgeInsets.only(top: 25.0, left: 20),
            child: Row(
              children: [
                Icon(
                  Icons.pin_drop_outlined,
                  size: 40,
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Trip Details",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
              ],
            ),
          ),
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
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //display name
            Text(
              "${widget.currency} ${widget.budget}"
              '${widget.tripName},${widget.destination}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 10),

            //display date
            Text(
              '$formattedStartDate - $formattedEndDate',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),

            //display total budget
            Row(
              children: [
                const Text(
                  'Total : ',
                  style: TextStyle(
                    color: Color.fromARGB(255, 87, 87, 87),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "${widget.currency} ${widget.budget}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            //display used budget
            const Text(
              'Spent :',
              style: TextStyle(
                color: Color.fromARGB(255, 243, 40, 40),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            //display left budget
            const Text(
              'Left : ',
              style: TextStyle(
                color: Color.fromARGB(255, 79, 150, 51),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            //display navigation
            const Divider(
              thickness: 1.0,
              color: Colors.black,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Icon(
                  Icons.pin_drop_outlined,
                  size: 40,
                  color: Colors.grey[800],
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Budget(
                          tripName: widget.tripName,
                          destination: widget.destination,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                          description: widget.description,
                          currency: widget.currency,
                          budget: widget.budget,
                        ),
                      ), // This will remove all previous routes
                    );
                  },
                  child: Icon(
                    Icons.attach_money,
                    size: 40,
                    color: Colors.grey[800],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Checklist(
                          tripName: widget.tripName,
                          destination: widget.destination,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                          description: widget.description,
                          currency: widget.currency,
                          budget: widget.budget,
                        ),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.playlist_add_check,
                    size: 40,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const Divider(
              thickness: 1.0,
              color: Colors.grey,
            ),
          ],
        ),
      ),

      //add activity
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 30),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewPlan(userEmail: user!.email!, tripName: widget.tripName),
              ),
            );
          },
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          child: const Icon(
            Icons.playlist_add,
            size: 20,
          ),
        ),
      ),
    );
  }
}
