import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:fyp/pages/trip_activities/activity_details.dart';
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
                const Text(
                  'Spent:',
                  style: TextStyle(
                    color: Color.fromARGB(255, 243, 40, 40),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Left:',
                  style: TextStyle(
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
                firestoreService.getActivityStream(user!.email!, widget.tripName), // Fetch activity data
              ]),
              builder: (context, snapshots) {
                if (snapshots.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Check if snapshots are not null
                final restaurantSnapshots = snapshots.data?[0];
                final flightSnapshots = snapshots.data?[1];
                final activitySnapshots = snapshots.data?[2]; // Correct index for activity data

                // Check if restaurant, flight, or activity data is missing
                if ((restaurantSnapshots == null || restaurantSnapshots.docs.isEmpty) && (flightSnapshots == null || flightSnapshots.docs.isEmpty) && (activitySnapshots == null || activitySnapshots.docs.isEmpty)) {
                  return const Center(child: Text('No plan yet.'));
                }

                // Extract restaurant data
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
                  };
                }).toList();

                // Extract flight data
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
                  };
                }).toList();

                // Extract activity data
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
                  };
                }).toList();

                // Combine all entries
                final combinedList = [
                  ...restaurantEntries,
                  ...flightEntries,
                  ...activityEntries,
                ];

                // Sort by date and time
                combinedList.sort((a, b) {
                  final dateA = DateTime.parse(a['date']);
                  final dateB = DateTime.parse(b['date']);
                  final timeA = a['time'];
                  final timeB = b['time'];

                  if (dateA.compareTo(dateB) == 0) {
                    return timeA.compareTo(timeB); // Sort by time if dates are equal
                  } else {
                    return dateA.compareTo(dateB); // Sort by date
                  }
                });

                // Display the combined and sorted data
                return ListView.builder(
                  itemCount: combinedList.length,
                  itemBuilder: (context, index) {
                    final entry = combinedList[index];

                    if (entry['cost'] == null || entry['cost'].isEmpty) {
                      return SizedBox.shrink(); // Skip entries without cost
                    }

                    // Use appropriate icons and actions based on the type of entry (restaurant, flight, etc.)
                    IconData icon;
                    VoidCallback onTap; // Declare onTap action

                    switch (entry['type']) {
                      case 'flight':
                        icon = Icons.flight;
                        onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Flight(
                                tripName: widget.tripName,
                                startDate: entry['date'],
                                endDate: entry['date'],
                                userEmail: '',
                              ),
                            ),
                          );
                        };
                        break;
                      case 'restaurant':
                        icon = Icons.restaurant;
                        onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RestaurantDetails(
                                userEmail: user!.email!,
                                tripName: widget.tripName,
                                startDate: widget.startDate,
                                endDate: widget.endDate,
                                restName: entry['name'] ?? '', // Pass correct activity name
                                restStartDate: entry['date'] ?? '', // Pass correct activity date
                                restStartTime: entry['time'] ?? '', // Pass correct activity  time
                                restEndDate: entry['endDate'] ?? '', // Pass correct activity date
                                restEndTime: entry['endTime'] ?? '', // Pass correct activity  time
                                restAddress: entry['address'] ?? '', // Pass correct activity address
                                restCost: entry['cost'] ?? '',
                                restNotes: entry['notes'] ?? '',
                                restConf: entry['confirmation'] ?? '',
                                restBudget: entry['budget'] ?? '',
                              ),
                            ),
                          );
                        };
                        break;
                      case 'activity':
                        icon = Icons.directions_walk;
                        onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ActivityDetails(
                                userEmail: user!.email!,
                                tripName: widget.tripName,
                                startDate: widget.startDate,
                                endDate: widget.endDate,
                                actName: entry['name'] ?? '',
                                actPlace: entry['place'] ?? '', // Pass correct activity name
                                actStartDate: entry['date'] ?? '', // Pass correct activity date
                                actStartTime: entry['time'] ?? '', // Pass correct activity  time
                                actEndDate: entry['endDate'] ?? '', // Pass correct activity date
                                actEndTime: entry['endTime'] ?? '', // Pass correct activity  time
                                actAddress: entry['address'] ?? '', // Pass correct activity address
                                actCost: entry['cost'] ?? '',
                                actNotes: entry['notes'] ?? '',
                                actConf: entry['confirmation'] ?? '',
                                actBudget: entry['budget'] ?? '',
                              ),
                            ),
                          );
                        };
                        break;
                      default:
                        icon = Icons.event;
                        onTap = () {}; // No action for other types
                    }

                    return _buildTimelineEntry(
                      time: entry['time'], // Pass the time
                      icon: icon,
                      title: entry['name'],
                      description: entry['cost'] ?? 'No cost specified', 
                      onTap: onTap, // Pass the onTap callback
                    );
                  },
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
