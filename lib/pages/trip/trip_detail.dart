import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/checklist/checklist.dart';
import 'package:fyp/pages/trip/update_trip.dart';
import 'package:fyp/pages/trip_activities/accom_details.dart';
import 'package:fyp/pages/trip_activities/activity_details.dart';
import 'package:fyp/pages/trip_activities/car_details.dart';
import 'package:fyp/pages/trip_activities/flight_details.dart';
import 'package:fyp/pages/trip_activities/new_plan.dart';
import 'package:fyp/pages/trip_activities/restaurant_details.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class TripDetail extends StatefulWidget {
  final String userEmail;
  String tripName;
  String destination;
  String startDate;
  String endDate;
  String description;
  String currency;
  double budget;

  TripDetail({
    super.key,
    required this.tripName,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.currency,
    required this.budget,
    required this.userEmail,
  });

  @override
  State<TripDetail> createState() => _TripDetailState();
}

class _TripDetailState extends State<TripDetail> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;
  String getSafeValue(String? value) => value ?? '';

  double totalSpent = 0.0;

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

  Future<Map<String, dynamic>> fetchTripData() async {
    return await firestoreService.getTripData(widget.userEmail, widget.tripName);
  }

  Future<Map<String, dynamic>> getTripData(String userEmail, String tripName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not authenticated.");
    }

    DocumentSnapshot snapshot = await firestoreService.tripCollection.doc(user.email!).collection('trips').doc(widget.tripName).get();

    // Check if document exists and has the necessary fields
    final data = snapshot.data() as Map<String, dynamic>? ?? {};

    // Ensure the data has required fields and set defaults if not present
    return {
      'tripName': data['tripName'] ?? widget.tripName,
      'destination': data['destination'] ?? widget.destination,
      'description': data['description'] ?? widget.description,
      'startDate': data['startDate'] ?? widget.startDate,
      'endDate': data['endDate'] ?? widget.endDate,
      'currency': data['currency'] ?? widget.currency,
      'budget': data['budget'] ?? widget.budget,
    };
  }

  Future<void> editTrip() async {
    final updatedData = await Navigator.push(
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

    if (updatedData != null && updatedData is Map<String, dynamic>) {
      print("Updated budget: ${updatedData['budget']} (type: ${updatedData['budget'].runtimeType})");

      setState(() {
        widget.tripName = updatedData['tripName'] ?? widget.tripName;
        widget.destination = updatedData['destination'] ?? widget.destination;
        widget.description = updatedData['description'] ?? widget.description;
        widget.startDate = updatedData['startDate'] ?? widget.startDate;
        widget.endDate = updatedData['endDate'] ?? widget.endDate;
        widget.currency = updatedData['currency'] ?? widget.currency;
        if (updatedData['budget'] != null) {
          // Ensure that we attempt to convert it only if it's a string
          if (updatedData['budget'] is String) {
            widget.budget = double.tryParse(updatedData['budget']) ?? widget.budget;
          } else if (updatedData['budget'] is double) {
            widget.budget = updatedData['budget'];
          }
        }
      });
      await fetchTripData();
    }
  }

  void errorMsg(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 249, 246, 239),
          title: const Center(
            child: Text(
              'Error',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Got It', style: TextStyle(color: Color.fromARGB(255, 150, 172, 252))),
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
          Container(
            padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
            color: const Color.fromARGB(255, 220, 220, 220),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Icon(
                  Icons.pin_drop_outlined,
                  size: 40,
                  color: Colors.grey,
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
                  child: const Icon(
                    Icons.attach_money,
                    size: 40,
                    color: Colors.grey,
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
                  child: const Icon(
                    Icons.playlist_add_check,
                    size: 40,
                    color: Colors.grey,
                  ),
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

                // Extract and combine entries
                final restaurantEntries = restaurantSnapshots!.docs.map((doc) {
                  return {
                    'type': 'restaurant',
                    'name': doc['name'] ?? '',
                    'date': doc['date'] ?? '',
                    'time': doc['time'] ?? '',
                    'endDate': doc['endDate'] ?? '',
                    'endTime': doc['endTime'] ?? '',
                    'address': doc['address'] ?? '',
                    'confirmation': doc['confirmation'] ?? '',
                    'cost': doc['cost'] ?? '' ?? '',
                    'notes': doc['notes'] ?? '',
                    'budget': doc['budget'] ?? '',
                  };
                }).toList();

                final flightEntries = flightSnapshots!.docs.map((doc) {
                  return {
                    'type': 'flight',
                    'name': doc['name'] ?? '',
                    'date': doc['date'] ?? '',
                    'time': doc['time'] ?? '',
                    'endDate': doc['endDate'] ?? '',
                    'endTime': doc['endTime'] ?? '',
                    'address': doc['address'] ?? '',
                    'cost': doc['cost'] ?? '',
                    'notes': doc['notes'] ?? '',
                    'seat': doc['seat'] ?? '',
                    'num': doc['num'] ?? '',
                    'arrName': doc['arrName'] ?? '',
                    'arrAddress': doc['arrAddress'] ?? '',
                    'arrSeat': doc['arrSeat'] ?? '',
                    'arrNum': doc['arrNum'] ?? '',
                    'depComp': doc['depComp'] ?? '',
                    'arrComp': doc['arrComp'] ?? '',
                    'budget': doc['budget'] ?? '',
                  };
                }).toList();

                final activityEntries = activitySnapshots!.docs.map((doc) {
                  return {
                    'type': 'activity',
                    'name': doc['name'] ?? '',
                    'date': doc['date'] ?? '',
                    'time': doc['time'] ?? '',
                    'endDate': doc['endDate'] ?? '',
                    'endTime': doc['endTime'] ?? '',
                    'address': doc['address'] ?? '',
                    'confirmation': doc['confirmation'] ?? '',
                    'cost': doc['cost'] ?? '' ?? '',
                    'notes': doc['notes'] ?? '',
                    'place': doc['place'] ?? '',
                    'budget': doc['budget'] ?? '',
                  };
                }).toList();

                final accoEntries = accoSnapshots!.docs.map((doc) {
                  return {
                    'type': 'accommodation',
                    'name': doc['name'] ?? '',
                    'date': doc['date'] ?? '',
                    'time': doc['time'] ?? '',
                    'endDate': doc['endDate'] ?? '',
                    'endTime': doc['endTime'] ?? '',
                    'address': doc['address'] ?? '',
                    'confirmation': doc['confirmation'] ?? '',
                    'cost': doc['cost'] ?? '',
                    'notes': doc['notes'] ?? '',
                    'budget': doc['budget'] ?? ''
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
                    'pickName': doc['pickName'] ?? '',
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

                for (var entry in combinedList) {
                  final cost = entry['cost'];
                  if (cost is double) {
                    totalSpent += cost; // Add up only if it's a double
                  } else if (cost is String) {
                    totalSpent += double.tryParse(cost) ?? 0.0; // Attempt to parse if it's a string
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

                      Expanded(
                        child: ListView.builder(
                          itemCount: sortedDates.length,
                          itemBuilder: (context, index) {
                            final date = sortedDates[index];
                            final entries = groupedEntries[date]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                ...entries.map((entry) {
                                  IconData icon;
                                  VoidCallback onTap;

                                  switch (entry['type']) {
                                    case 'flight':
                                      icon = Icons.flight;
                                      onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => FlightDetails(
                                              userEmail: user!.email!,
                                              tripName: widget.tripName,
                                              startDate: widget.startDate,
                                              endDate: widget.endDate,
                                              depName: entry['name'] ?? '',
                                              depDate: entry['date'] ?? '',
                                              depTime: entry['time'] ?? '',
                                              arrDate: entry['endDate'] ?? '',
                                              arrTime: entry['endTime'] ?? '',
                                              depAdd: entry['address'] ?? '',
                                              flightCost: entry['cost'] ?? '',
                                              flightNotes: entry['notes'] ?? '',
                                              depSeat: entry['seat'] ?? '',
                                              depNum: entry['num'] ?? '',
                                              arrName: entry['arrName'] ?? '',
                                              arrAdd: entry['arrAddress'] ?? '',
                                              depComp: entry['depComp'] ?? '',
                                              flightBudget: entry['budget'] ?? '',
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
                                              restName: entry['name'] ?? '',
                                              restStartDate: entry['date'] ?? '',
                                              restStartTime: entry['time'] ?? '',
                                              restEndDate: entry['endDate'] ?? '',
                                              restEndTime: entry['endTime'] ?? '',
                                              restAddress: entry['address'] ?? '',
                                              restConf: entry['confirmation'] ?? '',
                                              restCost: entry['cost'] ?? '',
                                              restNotes: entry['notes'] ?? '',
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
                                              actPlace: entry['place'] ?? '',
                                              actStartDate: entry['date'] ?? '',
                                              actStartTime: entry['time'] ?? '',
                                              actEndDate: entry['endDate'] ?? '',
                                              actEndTime: entry['endTime'] ?? '',
                                              actAddress: entry['address'] ?? '',
                                              actConf: entry['confirmation'] ?? '',
                                              actCost: entry['cost'] ?? '',
                                              actNotes: entry['notes'] ?? '',
                                              actBudget: entry['budget'] ?? '',
                                            ),
                                          ),
                                        );
                                      };
                                      break;

                                    case 'accommodation':
                                      icon = Icons.bed;
                                      onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AccomDetails(
                                              userEmail: user!.email!,
                                              tripName: widget.tripName,
                                              startDate: widget.startDate,
                                              endDate: widget.endDate,
                                              accoName: entry['name'] ?? '',
                                              accoStartDate: entry['date'] ?? '',
                                              accoStartTime: entry['time'] ?? '',
                                              accoEndDate: entry['endDate'] ?? '',
                                              accoEndTime: entry['endTime'] ?? '',
                                              accoAdd: entry['address'] ?? '',
                                              accoConf: entry['confirmation'] ?? '',
                                              accoCost: entry['cost'] ?? '',
                                              accoNotes: entry['notes'] ?? '',
                                              accoBudget: entry['budget'] ?? '',
                                            ),
                                          ),
                                        );
                                      };
                                      break;

                                    case 'car':
                                      icon = Icons.directions_car;
                                      onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => CarDetails(
                                              userEmail: user!.email!,
                                              tripName: widget.tripName,
                                              startDate: widget.startDate,
                                              endDate: widget.endDate,
                                              carAgency: entry['name'] ?? '',
                                              pickDate: entry['date'] ?? '',
                                              pickTime: entry['time'] ?? '',
                                              dropDate: entry['endDate'] ?? '',
                                              dropTime: entry['endTime'] ?? '',
                                              pickAdd: entry['address'] ?? '',
                                              carConf: entry['confirmation'] ?? '',
                                              carCost: entry['cost'] ?? '',
                                              carNotes: entry['notes'] ?? '',
                                              carBudget: entry['budget'] ?? '',
                                              pickName: entry['pickName'] ?? '',
                                              dropName: entry['dropAdd'] ?? '',
                                              dropAdd: entry['dropSecAdd'] ?? '',
                                              carPlate: entry['carPlate'] ?? '',
                                              carType: entry['carType'] ?? '',
                                            ),
                                          ),
                                        );
                                      };
                                      break;

                                    default:
                                      icon = Icons.event;
                                      onTap = () {};
                                  }

                                  return _buildTimelineEntry(
                                    time: entry['time'] ?? '',
                                    icon: icon,
                                    title: entry['name'] ?? '',
                                    description: entry['address'] ?? '',
                                    onTap: onTap,
                                  );
                                }).toList(),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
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
