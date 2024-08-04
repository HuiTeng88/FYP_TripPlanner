import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/pages/new_trip.dart';

class Home extends StatelessWidget {
  Home({super.key});

  final user = FirebaseAuth.instance.currentUser!;

  // Sign out method
  void signUserOut() {
    FirebaseAuth.instance.signOut();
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
              padding: const EdgeInsets.only(top: 20.0),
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

          //title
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
          //bottom right add button
          Positioned(
            bottom: 50,
            right: 30,
            child: SizedBox(
              width: 70,
              height: 70,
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
                  size: 30,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
