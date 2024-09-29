import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:fyp/pages/trip_activities/accom_details.dart';
import 'package:fyp/pages/trip_activities/activity_details.dart';
import 'package:fyp/pages/trip_activities/car_details.dart';
import 'package:fyp/pages/trip_activities/flight_details.dart';
import 'package:fyp/pages/trip_activities/flight_new.dart';
import 'package:fyp/pages/trip_activities/new_plan.dart';
import 'package:fyp/pages/trip_activities/restaurant_details.dart';
import 'package:fyp/pages/trip_activities/restaurant_new.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class Budget extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final String budget;

  const Budget({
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
  State<Budget> createState() => _BudgetState();
}

class _BudgetState extends State<Budget> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  // Format date function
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
    // Format the start and end dates here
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
                  Icons.attach_money,
                  size: 40,
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Expenses Details",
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
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${widget.tripName}, ${widget.destination}",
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
          Row(
            children: [
              const Text(
                'Total: ',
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
          Text(
            'Spent: ${widget.currency} ${totalSpent.toStringAsFixed(2)}',  // Display the total spent
            style: const TextStyle(
              color: Color.fromARGB(255, 243, 40, 40),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Left: ${widget.currency} ${(widget.budget - totalSpent).toStringAsFixed(2)}', // Remaining budget
            style: const TextStyle(
              color: Color.fromARGB(255, 79, 150, 51),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: const Color.fromARGB(255, 220, 220, 220),
            child: Row(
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
                Icon(
                  Icons.attach_money,
                  size: 40,
                  color: Colors.grey[800],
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
          ),
        ],
      ),
    ),
    Expanded(
      child: StreamBuilder<List<QuerySnapshot>>(
        stream: CombineLatestStream.list([
          firestoreService.getRestaurantStream(user!.email!, widget.tripName),
          firestoreService.getArrivalStream(user!.email!, widget.tripName),
          firestoreService.getActivityStream(user!.email!, widget.tripName),
          firestoreService.getAccoStream(user!.email!, widget.tripName),
          firestoreService.getCarStream(user!.email!, widget.tripName),
        ]),
        builder: (context, snapshots) {
          if (snapshots.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Check if snapshots are not null
          final restaurantSnapshots = snapshots.data?[0];
          final flightSnapshots = snapshots.data?[1];
          final activitySnapshots = snapshots.data?[2];
          final accoSnapshots = snapshots.data?[3];
          final carSnapshots = snapshots.data?[4];

          if ((restaurantSnapshots == null || restaurantSnapshots.docs.isEmpty) &&
              (flightSnapshots == null || flightSnapshots.docs.isEmpty) &&
              (activitySnapshots == null || activitySnapshots.docs.isEmpty) &&
              (accoSnapshots == null || accoSnapshots.docs.isEmpty) &&
              (carSnapshots == null || carSnapshots.docs.isEmpty)) {
            return const Center(child: Text('No plan yet.'));
          }

          // Extract and combine entries
          final restaurantEntries = restaurantSnapshots!.docs.map((doc) {
            return {
              'type': 'restaurant',
              'name': doc['name'],
              'date': doc['date'],
              'time': doc['time'],
              'endDate': doc['endDate'],
              'endTime': doc['endTime'],
              'address': doc['address'],
              'confirmation': doc['confirmation'],
              'cost': doc['cost'],
              'notes': doc['notes'],
              'budget': doc['budget'],
            };
          }).toList();

          final flightEntries = flightSnapshots!.docs.map((doc) {
            return {
              'type': 'flight',
              'name': doc['name'],
              'date': doc['date'],
              'time': doc['time'],
              'endDate': doc['endDate'],
              'endTime': doc['endTime'],
              'address': doc['address'],
              'cost': doc['cost'],
              'notes': doc['notes'],
              'seat': doc['seat'],
              'num': doc['num'],
              'arrName': doc['arrName'],
              'arrAddress': doc['arrAddress'],
              'arrSeat': doc['arrSeat'],
              'arrNum': doc['arrNum'],
              'depComp': doc['depComp'],
              'arrComp': doc['arrComp'],
              'budget': doc['budget'],
            };
          }).toList();

          final activityEntries = activitySnapshots!.docs.map((doc) {
            return {
              'type': 'activity',
              'name': doc['name'],
              'date': doc['date'],
              'time': doc['time'],
              'endDate': doc['endDate'],
              'endTime': doc['endTime'],
              'address': doc['address'],
              'confirmation': doc['confirmation'],
              'cost': doc['cost'],
              'notes': doc['notes'],
              'place': doc['place'],
              'budget': doc['budget'],
            };
          }).toList();

          final accoEntries = accoSnapshots!.docs.map((doc) {
            return {
              'type': 'accommodation',
              'name': doc['name'],
              'date': doc['date'],
              'time': doc['time'],
              'endDate': doc['endDate'],
              'endTime': doc['endTime'],
              'address': doc['address'],
              'confirmation': doc['confirmation'],
              'cost': doc['cost'],
              'notes': doc['notes'],
              'budget': doc['budget']
            };
          }).toList();

          final carEntries = carSnapshots!.docs.map((doc) {
            return {
              'type': 'car',
              'name': doc['name'] ?? '',
              'date': doc['date'] ?? '',
              'time': doc['time'] ?? '',
              'endDate': doc['endDate'] ?? '',
              'endTime': doc['endTime'] ?? '',
              'address': doc['address'],
              'confirmation': doc['confirmation'] ?? '',
              'cost': doc['cost'] ?? '',
              'notes': doc['notes'] ?? '',
              'budget': doc['budget'] ?? '',
              'agency': doc['agency'] ?? '',
              'dropAdd': doc['dropAdd'] ?? '',
              'dropSecAdd': doc['dropSecAdd'] ?? '',
              'carPlate': doc['carPlate'] ?? '',
              'carType': doc['carType'] ?? '',
            };
          }).toList();

          final combinedList = [
            ...restaurantEntries,
            ...flightEntries,
            ...activityEntries,
            ...accoEntries,
            ...carEntries,
          ];

          double totalSpent = 0.0;

          for (var entry in combinedList) {
            if (entry['cost'] != null && entry['cost'].isNotEmpty) {
              totalSpent += double.tryParse(entry['cost']) ?? 0.0;
            }
          }

          // Group by date
          final Map<String, List<Map<String, dynamic>>> groupedEntries = {};
          for (var entry in combinedList) {
            final date = entry['date'];
            if (date != null) {
              if (!groupedEntries.containsKey(date)) {
                groupedEntries[date] = [];
              }
              groupedEntries[date]!.add(entry);
            }
          }

          return ListView(
            children: groupedEntries.entries.map((entry) {
              final date = entry.key;
              final dayEntries = entry.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...dayEntries.map((entry) {
                    return ListTile(
                      title: Text(entry['name']),
                      subtitle: Text("${entry['type']} - ${entry['cost']}"),
                    );
                  }).toList(),
                ],
              );
            }).toList(),
          );
        },
      ),
    ),
  ],
),

    );
  }
}

// Updated _buildTimelineEntry with onTap callback
Widget _buildTimelineEntry({
  required String time,
  required IconData icon,
  required String title,
  required String description,
  required VoidCallback onTap, // Add the onTap callback parameter
}) {
  return GestureDetector(
    onTap: onTap, // Handle tap event
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Icon(icon, size: 30),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
