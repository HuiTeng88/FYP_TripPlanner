import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference userCollection = FirebaseFirestore.instance.collection('users');
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('trips');
  final CollectionReference budgetCollection = FirebaseFirestore.instance.collection('budget');

//create user collection
  Future<void> addUserp(String email, password) {
    return userCollection.add({
      'emai': email,
      'password': password
    });
  }

//----------------------------------------------------------------------------------------------
  // Create trip
  Future<void> addNewTrip(String tripName, destination, description, startDate, endDate) {
    return tripCollection.add({
      'tripName': tripName,
      'destination': destination,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
    });
  }

  // Read trip
  Stream<QuerySnapshot> getTripStream() {
    final tripStream = tripCollection.orderBy('startDate', descending: true).snapshots();
    return tripStream;
  }

  // Update trip
  //Future<void> updateTrip

  // Delete trip

  //--------------------------------------------------------------------------------
  //create budget
  // Add budget as a subcollection of a trip
  Future<void> addBudget(String tripName, String currency, double budget) {
    return tripCollection.doc(tripName).collection('budget').add({
      'currency': currency,
      'budget': budget,
    });
  }

  //read budget
  Future<QuerySnapshot> getBudgets(String tripName) {
    return tripCollection.doc(tripName).collection('budget').get();
  }

  //update budget

  //delete budget
}
