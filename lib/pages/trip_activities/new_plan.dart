import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/trip_activities/activity.dart';
import 'package:fyp/pages/trip_activities/flight.dart';
import 'package:fyp/pages/trip_activities/restaurant.dart';

class NewPlan extends StatefulWidget {
  final String userEmail;
  final String tripName;
  final String startDate;
  final String endDate;

  const NewPlan({super.key, required this.userEmail, required this.tripName, required this.startDate, required this.endDate});

  @override
  State<NewPlan> createState() => _NewPlanState();
}

class _NewPlanState extends State<NewPlan> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  Widget _buildPlanOption(IconData icon, String label) {
    return Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color.fromARGB(255, 150, 172, 252),
              ),
            ),
            Icon(
              icon,
              size: 40,
              color: Colors.black,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            label,
            style: const TextStyle(
              color: Color.fromARGB(255, 87, 87, 87),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  Icons.pin_drop_outlined,
                  size: 40,
                ),
                SizedBox(width: 10),
                Text(
                  "Add Plan",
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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 10),

                // Flight
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Flight(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.flight, 'Flight'),
                ),
                const SizedBox(height: 30),

                // Accommodation
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Restaurant(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            restName: '',
                            restDate: '',
                            restTime: '',
                            restAddress: '',
                            restBudget: '',
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.bed, 'Accommodation'),
                ),
                const SizedBox(height: 30),

                // Restaurant
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Restaurant(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            restName: '',
                            restDate: '',
                            restTime: '',
                            restAddress: '',
                            restBudget: '',
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.restaurant, 'Restaurant'),
                ),
                const SizedBox(height: 30),

                // Activity
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Activity(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            actName: '',
                            actDate: '',
                            actTime: '',
                            actAddress: '',
                            actBudget: '',
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.directions_walk, 'Activity'),
                ),
                const SizedBox(height: 30),

                // Car Rental
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Restaurant(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            restName: '',
                            restDate: '',
                            restTime: '',
                            restAddress: '',
                            restBudget: '',
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.directions_car, 'Car Rental'),
                ),
                const SizedBox(height: 30),

                // Transportation
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Restaurant(
                            userEmail: user!.email!,
                            tripName: widget.tripName,
                            startDate: widget.startDate,
                            endDate: widget.endDate,
                            restName: '',
                            restDate: '',
                            restTime: '',
                            restAddress: '',
                            restBudget: '',
                          ),
                        ),
                      );
                    }
                  },
                  child: _buildPlanOption(Icons.emoji_transportation, 'Transportation'),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
