import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  // Get collection of trips
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('trips');

  // Create
  Future<void> addNewTrip(String tripName, destination, description, startDate, endDate) {
    return tripCollection.add({
      'tripName': tripName,
      'destination': destination,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
    });
  }

  // Read
  Stream<QuerySnapshot> getTripStream() {
    final tripStream = tripCollection.orderBy('startDate', descending: true).snapshots();
    return tripStream;
  }

  // Update
  //Future<void> updateTrip

  // Delete
}
