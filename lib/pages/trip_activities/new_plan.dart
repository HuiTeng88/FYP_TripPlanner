import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/checklist/add_cloth.dart';
import 'package:fyp/pages/checklist/add_doc.dart';
import 'package:fyp/pages/checklist/add_electro.dart';
import 'package:fyp/pages/checklist/add_health.dart';
import 'package:fyp/pages/checklist/add_miscel.dart';
import 'package:fyp/pages/checklist/add_other.dart';
import 'package:fyp/pages/checklist/add_toiletries.dart';
import 'package:fyp/pages/trip_activities/add_flight.dart';
import 'package:fyp/pages/trip_activities/add_restaurant.dart';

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

                //clothing
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddFlight(userEmail: user!.email!, tripName: widget.tripName, startDate: widget.startDate, endDate: widget.endDate),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          const Icon(
                            Icons.flight,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Flight',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                //document
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddDoc(userEmail: user!.email!, tripName: widget.tripName),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.bed,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Accomodation',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //devices
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddRestaurant(userEmail: user!.email!, tripName: widget.tripName, startDate: widget.startDate, endDate: widget.endDate,),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.restaurant,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Restaurant',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //toiletries
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddToiletries(userEmail: user!.email!, tripName: widget.tripName),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.directions_walk,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Activity',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //health
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddHealth(userEmail: user!.email!, tripName: widget.tripName),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.directions_car,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Car Rental',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                //Miscellaneous
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddMiscel(userEmail: user!.email!, tripName: widget.tripName),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.emoji_transportation,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Transportation',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                //others
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddOther(userEmail: user!.email!, tripName: widget.tripName),
                        ),
                      );
                    } else {
                      // Handle the case where user is null or email is null
                    }
                  },
                  child: Row(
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
                          // Hanger icon
                          const Icon(
                            Icons.group,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Meeting',
                          style: TextStyle(
                            color: Color.fromARGB(255, 87, 87, 87),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
