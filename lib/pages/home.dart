import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/square_tile.dart';
import 'package:fyp/pages/auth/auth_google.dart';
import 'package:fyp/pages/trip/new_trip.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:intl/intl.dart';

class Home extends StatelessWidget {
  Home({super.key});

  final FirestoreService firestoreService = FirestoreService();
  final User user = FirebaseAuth.instance.currentUser!;

  // Sign out method
  void signUserOut() {
    FirebaseAuth.instance.signOut();
  }

  // Format date
  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return DateFormat('dd MMM yyyy').format(parsedDate);
  }

  // Calculate number of days
  int calculateTripDays(String startDate, String endDate) {
    DateTime start = DateTime.parse(startDate);
    DateTime end = DateTime.parse(endDate);
    return end.difference(start).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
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
              child: IconButton(
                onPressed: signUserOut,
                icon: const Icon(
                  Icons.home,
                  color: Colors.black,
                  size: 30,
                ),
              ),
            ),
          ],

          // Title
          title: const Padding(
            padding: EdgeInsets.only(top: 25.0, left: 20),
            child: Row(
              children: [
                // Logo icon
                Icon(
                  Icons.map,
                  size: 40,
                ),

                SizedBox(width: 10),

                // Welcome back text
                Text(
                  "Your Trips",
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

      // Body
      body: Stack(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream: firestoreService.getTripsStream(
              user.email!,
            ), // Pass user.uid here
            builder: (context, snapshot) {
              // Check if there is data
              if (snapshot.hasData) {
                List<DocumentSnapshot> tripList = snapshot.data!.docs;

                // Display list
                return ListView.builder(
                  itemCount: tripList.length,
                  itemBuilder: (context, index) {
                    // Get each individual doc
                    DocumentSnapshot document = tripList[index];

                    // Get trip data from each doc
                    Map<String, dynamic> data = document.data() as Map<String, dynamic>;
                    String tripName = data['tripName'];
                    String description = data['description'];
                    String destination = data['destination'];
                    String startDate = data['startDate'];
                    String endDate = data['endDate'];
                    String currency = data['currency'] ?? ' ';
                    double budget = data['budget'] ?? 'No Budget';

                    // Format date
                    String formattedStartDate = formatDate(startDate);
                    String formattedEndDate = formatDate(endDate);

                    // Calculate number of days
                    int tripDays = calculateTripDays(startDate, endDate);

                    return ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TripDetail(
                              userEmail: user!.email!,
                              tripName: tripName,
                              destination: destination,
                              description: description,
                              startDate: startDate,
                              endDate: endDate,
                              currency: currency,
                              budget: budget,
                            ),
                          ),
                        );
                      },
                      leading: SquareTile(
                        imagePath: 'lib/images/trip.jpg',
                        height: 90,
                        width: 70,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TripDetail(
                                userEmail: user!.email!,
                                tripName: tripName,
                                destination: destination,
                                description: description,
                                startDate: startDate,
                                endDate: endDate,
                                currency: currency,
                                budget: budget,
                                // Pass other required data here
                              ),
                            ),
                          );
                        },
                      ),
                      title: Text(
                        tripName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'To: $destination',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('$formattedStartDate - $formattedEndDate'),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_month,
                                size: 18,
                                color: Colors.grey[800],
                              ),
                              Text('$tripDays days'),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              } else if (snapshot.hasError) {
                return const Center(child: Text('Error loading trips.'));
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),

          // Bottom right add button
          Positioned(
            bottom: 50,
            right: 30,
            child: SizedBox(
              width: 55,
              height: 55,
              child: FloatingActionButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NewTrip(),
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
          ),
        ],
      ),
    );
  }
}
