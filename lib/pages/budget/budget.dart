import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class Budget extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final double budget;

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

extension StringExtension on String {
  String capitalize() {
    if (this.isEmpty) return this;
    return this[0].toUpperCase() + this.substring(1).toLowerCase();
  }
}

class _BudgetState extends State<Budget> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  double totalSpent = 0.0;
  bool showTotalByCategory = false;
  Map<String, double> totalByCategory = {
    'restaurant': 0.0,
    'flight': 0.0,
    'activity': 0.0,
    'accommodation': 0.0,
    'car rental': 0.0,
  };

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
                Icon(Icons.attach_money, size: 40),
                SizedBox(width: 10),
                Text("Expenses Details",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                    )),
              ],
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, size: 30, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                          userEmail: user!.email!,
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
                  child: const Icon(Icons.pin_drop_outlined, size: 40, color: Colors.grey),
                ),
                const Icon(Icons.attach_money, size: 40, color: Colors.grey),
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
                  child: const Icon(Icons.playlist_add_check, size: 40, color: Colors.grey),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${widget.tripName}, ${widget.destination}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                const SizedBox(height: 10),
                Text('$formattedStartDate - $formattedEndDate', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                Text('Total Budget : ${widget.currency} ${widget.budget}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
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

                final restaurantSnapshots = snapshots.data?[0];
                final flightSnapshots = snapshots.data?[1];
                final activitySnapshots = snapshots.data?[2];
                final accoSnapshots = snapshots.data?[3];
                final carSnapshots = snapshots.data?[4];

                if ((restaurantSnapshots == null || restaurantSnapshots.docs.isEmpty) && (flightSnapshots == null || flightSnapshots.docs.isEmpty) && (activitySnapshots == null || activitySnapshots.docs.isEmpty) && (accoSnapshots == null || accoSnapshots.docs.isEmpty) && (carSnapshots == null || carSnapshots.docs.isEmpty)) {
                  return const Center(child: Text('No plan yet.'));
                }

                // Reset totalSpent for each new build
                totalSpent = 0.0;
                totalByCategory.clear();

                // Extract and compute costs
                final combinedList = [
                  ..._extractEntries(restaurantSnapshots!, 'restaurant'),
                  ..._extractEntries(flightSnapshots!, 'flight'),
                  ..._extractEntries(activitySnapshots!, 'activity'),
                  ..._extractEntries(accoSnapshots!, 'accommodation'),
                  ..._extractEntries(carSnapshots!, 'car rental'),
                ];

                for (var entry in combinedList) {
                  final category = entry['type'];
                  if (category != null) {
                    totalByCategory[category] = (totalByCategory[category] ?? 0) + entry['cost'];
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

                // Sort dates
                final sortedDates = groupedEntries.keys.toList()..sort((a, b) => DateTime.parse(a).compareTo(DateTime.parse(b)));

                // Display the total spent amount
                return Padding(
                  padding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display budget information once
                      ...[
                        Text(
                          "Spent: ${widget.currency} ${totalSpent.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Color.fromARGB(255, 243, 40, 40),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Left: ${widget.currency} ${(widget.budget - totalSpent).toStringAsFixed(2)}',
                          style: TextStyle(
                            color: (widget.budget - totalSpent) < 0
                                ? const Color.fromARGB(255, 243, 40, 40) // Red color if negative
                                : const Color.fromARGB(255, 79, 150, 51), // Green color if positive or zero
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Now display entries for each date
                      Expanded(
                        child: ListView.builder(
                          itemCount: sortedDates.length,
                          itemBuilder: (context, index) {
                            final date = sortedDates[index];
                            final entries = groupedEntries[date]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Display the date header
                                Padding(
                                  padding: const EdgeInsets.all(5.0),
                                  child: Text(
                                    DateFormat('EEE, dd MMM yyyy').format(DateTime.parse(date)),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 22,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),

                                // Display each entry under the date
                                ...entries.map((entry) {
                                  IconData icon;

                                  switch (entry['type']) {
                                    case 'flight':
                                      icon = Icons.flight;
                                      break;
                                    case 'restaurant':
                                      icon = Icons.restaurant;
                                      break;
                                    case 'activity':
                                      icon = Icons.directions_walk;
                                      break;
                                    case 'accommodation':
                                      icon = Icons.bed;
                                      break;
                                    case 'car rental':
                                      icon = Icons.directions_car;

                                      break;
                                    default:
                                      icon = Icons.event;
                                  }

                                  return _buildTimelineEntry(
                                    time: entry['time'] ?? '',
                                    icon: icon,
                                    title: entry['name'] ?? '',
                                    description: '${entry['type'] ?? ''} - ${widget.currency} ${entry['cost']?.toStringAsFixed(2) ?? '0.00'}',
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            showTotalByCategory = !showTotalByCategory; // Toggle the visibility
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10.0, right: 15),
                          child: Container(
                            padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                            color: const Color.fromARGB(255, 211, 211, 211),
                            alignment: Alignment.centerLeft,
                            child: const Text(
                              'Display Expenses Category ',
                              style: TextStyle(
                                color: Color.fromARGB(255, 87, 87, 87),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (showTotalByCategory)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: totalByCategory.entries.map((entry) {
                            IconData categoryIcon;
                            switch (entry.key) {
                              case 'restaurant':
                                categoryIcon = Icons.restaurant;
                                break;
                              case 'flight':
                                categoryIcon = Icons.flight;
                                break;
                              case 'activity':
                                categoryIcon = Icons.directions_walk;
                                break;
                              case 'accommodation':
                                categoryIcon = Icons.bed;
                                break;
                              case 'car rental':
                                categoryIcon = Icons.directions_car;
                                break;
                              default:
                                categoryIcon = Icons.attach_money;
                            }

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5.0),
                              child: Row(
                                children: [
                                  Icon(categoryIcon, size: 24),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${entry.key.capitalize()} Total: ${widget.currency} ${entry.value.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Extract entries into a list
  List<Map<String, dynamic>> _extractEntries(QuerySnapshot snapshot, String type) {
    return snapshot.docs.map((doc) {
      final cost = doc['cost'];
      totalSpent += cost;
      return {
        'type': type,
        'name': doc['name'],
        'date': doc['date'],
        'cost': cost,
      };
    }).toList();
  }
}

// Updated _buildTimelineEntry with onTap callback
Widget _buildTimelineEntry({
  required String time,
  required IconData icon,
  required String title,
  required String description,
}) {
  return GestureDetector(
    child: Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 16.0),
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
