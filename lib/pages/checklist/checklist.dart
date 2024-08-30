import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/to_check.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/checklist/new_checklist.dart';
import 'package:fyp/pages/trip/new_trip.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:intl/intl.dart';

class Checklist extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final String budget;

  const Checklist({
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
  State<Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<Checklist> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;
  late SharedPreferences _prefs;
  final Map<String, bool> _checklistItems = {};

  @override
  void initState() {
    super.initState();
    _loadSharedPreferences();
    _loadChecklistItems();
  }

  Future<void> _loadSharedPreferences() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> _loadChecklistItems() async {
  final snapshot = await firestoreService.getChecklistStream(user!.email!, widget.tripName).first;
  final items = snapshot.docs;

  setState(() {
    for (var item in items) {
      final itemName = item['item'] as String;
      final key = '${widget.tripName}_$itemName';  // Namespace the key with trip name
      final isChecked = item['checked'] as bool? ?? false;
      _checklistItems[itemName] = _prefs.getBool(key) ?? isChecked;
    }
  });
}


  void _toggleItem(String itemName, bool isChecked) {
  setState(() {
    _checklistItems[itemName] = isChecked;
  });
  final key = '${widget.tripName}_$itemName';  // Namespace the key with trip name
  _prefs.setBool(key, isChecked);
}


  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return DateFormat('EEE, dd MMM yyyy').format(parsedDate);
  }

  @override
  Widget build(BuildContext context) {
    String formattedStartDate = formatDate(widget.startDate);
    String formattedEndDate = formatDate(widget.endDate);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          title: const Padding(
            padding: EdgeInsets.only(top: 25.0, left: 20),
            child: Row(
              children: [
                Icon(
                  Icons.playlist_add_check,
                  size: 40,
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Checklist",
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
            Text(
              '${widget.tripName}, ${widget.destination}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$formattedStartDate - $formattedEndDate',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 10),
            // Display total budget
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
                  "${widget.currency}${widget.budget}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Display used budget
            const Text(
              'Spent :',
              style: TextStyle(
                color: Color.fromARGB(255, 243, 40, 40),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // Display left budget
            const Text(
              'Left : ',
              style: TextStyle(
                color: Color.fromARGB(255, 79, 150, 51),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(
              thickness: 1.0,
              color: Colors.black,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TripDetail(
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
                    Icons.pin_drop_outlined,
                    size: 40,
                    color: Colors.grey[800],
                  ),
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
                      ),
                    );
                  },
                  child: Icon(
                    Icons.attach_money,
                    size: 40,
                    color: Colors.grey[800],
                  ),
                ),
                Icon(
                  Icons.playlist_add_check,
                  size: 40,
                  color: Colors.grey[800],
                ),
              ],
            ),
            const Divider(
              thickness: 1.0,
              color: Colors.grey,
            ),
            const SizedBox(height: 10),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestoreService.getChecklistStream(user!.email!, widget.tripName),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No items found.'));
                  }

                  final items = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final itemName = item['item'] as String;
                      final isChecked = _checklistItems[itemName] ?? false;

                      return ToCheck(
                        itemList: itemName,
                        checkItem: isChecked,
                        onChanged: (bool? newValue) {
                          if (newValue != null) {
                            _toggleItem(itemName, newValue);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 30),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewChecklist(userEmail: user!.email!, tripName: widget.tripName),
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
