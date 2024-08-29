import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/checklist/add_cloth.dart';

class NewChecklist extends StatefulWidget {
  final String userEmail;
  final String tripName;

  const NewChecklist({super.key, required this.userEmail, required this.tripName});

  @override
  State<NewChecklist> createState() => _NewChecklistState();
}

class _NewChecklistState extends State<NewChecklist> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  void editChecklist() {
    // TODO: Implement edit checklist functionality
  }

  void deleteChecklist() {
    // TODO: Implement delete checklist functionality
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
                  Icons.playlist_add_check,
                  size: 40,
                ),
                SizedBox(width: 10),
                Text(
                  "Add Checklist",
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.checkroom,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Clothing',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.insert_drive_file,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Document',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.devices,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Electronics',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.wash,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Toiletries',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.health_and_safety,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Health',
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

                //travel comfort
                GestureDetector(
                  onTap: () {
                    if (user != null && user!.email != null) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.airline_seat_recline_extra,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Travel Comfort',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.settings,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Miscellaneous',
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
                          builder: (context) => AddCloth(userEmail: user!.email!, tripName: widget.tripName),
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
                            Icons.more_horiz,
                            size: 40,
                            color: Colors.black,
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Others',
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
