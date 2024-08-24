import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('users');

  // Helper function to sanitize email
  String _cleanEmail(String email) {
    return email.replaceAll('@', '_').replaceAll('.', '_');
  }

  // Create user
  Future<void> addUser(String userEmail, String password) {
    // Sanitize the email address
    String sanitizedEmail = _cleanEmail(userEmail);

    // Use the sanitized email as the document ID
    return tripCollection.doc(userEmail).set({
      'email': userEmail,
      'password': password,
    });
  }

  // Create trip
  Future<void> addNewTrip(String userEmail, String tripName, String destination, String description, String startDate, String endDate, String currency, String budget) {
    String sanitizedEmail = _cleanEmail(userEmail);
    return tripCollection.doc(sanitizedEmail).collection('trips').doc(tripName).set({
      'tripName': tripName,
      'destination': destination,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'currency': currency,
      'budget': budget,
    });
  }

  // Read trips
  Stream<QuerySnapshot> getTripsStream(String userEmail) {
    String sanitizedEmail = _cleanEmail(userEmail);
    return tripCollection.doc(sanitizedEmail).collection('trips').orderBy('startDate', descending: true).snapshots();
  }

  // List trips (for debugging)
  Future<void> listTrips(String userEmail) async {
    String sanitizedEmail = _cleanEmail(userEmail);
    CollectionReference tripsRef = tripCollection.doc(sanitizedEmail).collection('trips');

    QuerySnapshot snapshot = await tripsRef.get();
    for (var doc in snapshot.docs) {
      print('Document ID: ${doc.id}');
    }
  }

  // Delete trip
  Future<void> deleteTrip() async {
    String sanitizedEmail = 'qwe_gmail_com'; // Hardcoded sanitized email
    String tripName = '123'; // Hardcoded trip name

    DocumentReference tripDocRef = tripCollection.doc(sanitizedEmail).collection('trips').doc(tripName);
    print('Attempting to delete trip at path: ${tripDocRef.path}');

    DocumentSnapshot docSnapshot = await tripDocRef.get();
    print('Document snapshot details: ${docSnapshot.data()}');

    if (!docSnapshot.exists) {
      print('Document does not exist.');
      throw Exception('Trip does not exist.');
    }

    await tripDocRef.delete();
    print('Trip deleted successfully.');
  }
}
