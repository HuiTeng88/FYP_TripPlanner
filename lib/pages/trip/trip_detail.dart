import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/new_trip.dart';
import 'package:fyp/pages/trip/update_trip.dart';
import 'package:fyp/pages/trip_activities/activity.dart';
import 'package:fyp/pages/trip_activities/activity_details.dart';
import 'package:fyp/pages/trip_activities/activity_edit.dart';
import 'package:fyp/pages/trip_activities/new_plan.dart';
import 'package:fyp/pages/trip_activities/restaurant.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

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

  Future<void> editTrip() async {
    Navigator.push(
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
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 20.0, right: 10),
              child: PopupMenuTheme(
                data: const PopupMenuThemeData(
                  color: Color.fromARGB(255, 249, 246, 239),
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
                          ),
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
                    'name': doc['restaurant'],
                    'date': doc['date'],
                    'time': doc['time'],
                    'address': doc['address'],
                  };
                }).toList();

                // Extract flight data
                final flightEntries = flightSnapshots!.docs.map((doc) {
                  return {
                    'type': 'flight',
                    'name': doc['arrivalPlace'],
                    'date': doc['arrivalDate'],
                    'time': doc['arrivalTime'],
                    'address': doc['departPlace'],
                  };
                }).toList();

                // Extract activity data
                final activityEntries = activitySnapshots!.docs.map((doc) {
                  return {
                    'type': 'activity',
                    'name': doc['activityName'], // Make sure field names match Firestore
                    'date': doc['date'], // Use appropriate field for date
                    'time': doc['time'], // Use appropriate field for time
                    'address': doc['address'], // Address or activity location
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
                              builder: (context) => UpdateTrip(
                                tripName: widget.tripName,
                                destination: entry['address'],
                                startDate: entry['date'],
                                endDate: entry['date'],
                                description: entry['name'],
                                currency: widget.currency,
                                budget: widget.budget,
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
                              builder: (context) => Restaurant(
                                userEmail: user!.email!,
                                tripName: widget.tripName,
                                startDate: widget.startDate,
                                endDate: widget.endDate,
                                restName: entry['name'] ?? '',
                                restDate: entry['date'] ?? '',
                                restTime: entry['time'] ?? '',
                                restAddress: entry['address'] ?? '',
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
                                actName: entry['name'] ?? '', // Pass correct activity name
                                actDate: entry['date'] ?? '', // Pass correct activity date
                                actTime: entry['time'] ?? '', // Pass correct activity time
                                actAddress: entry['address'] ?? '', // Pass correct activity address
                                actBudget: entry['budget'] ?? '',
                                actNotes: entry['notes'] ?? '',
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
                      description: entry['address'] ?? '',
                      onTap: onTap, // Pass the onTap callback
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 30),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewPlan(
                  userEmail: user!.email!,
                  tripName: widget.tripName,
                  startDate: widget.startDate,
                  endDate: widget.endDate,
                ),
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
