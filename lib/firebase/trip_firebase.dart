import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('users');

  // Create user
  Future<void> addUser(String email, password) {
    //String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.add({
      'email': email,
      'password': password,
    });
  }

  /*Future<void> addUser(String email, String password) async {
    String userId = email.replaceAll(RegExp(r'[^\w\s]'), '_');
    await tripCollection.doc(userId).set({
      'email': email,
      'password': password,
    });
  }*/

  //use add insted of set

  //--------------------------------------------------------------------------------

  // Create trip
  Future<DocumentReference<Map<String, dynamic>>> addNewTrip(String userEmail, String tripName, String destination, String description, String startDate, String endDate, String currency, String budget) async {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');

    return tripCollection.doc(userId).collection('trips').add({
      'tripName': tripName,
      'destination': destination,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'currency': currency,
      'budget': budget
    });
  }

  // Read trips
  Stream<QuerySnapshot> getTripsStream(String userEmail) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').orderBy('startDate', descending: true).snapshots();
  }

  /*// Update trip
  Future<void> updateTrip(String userEmail, String tripName, Map<String, dynamic> updatedData) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).update(updatedData);
  }

  // Delete trip
  Future<void> deleteTrip(String userEmail, String tripName) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).delete();
  }*/

//---------------------------------------------------------------------------
  // Create budget

  /* Future<void> addBudget(String userEmail, String tripName, String currency, double budget) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).collection('budget').add({
      'currency': currency,
      'budget': budget,
    });
  }*/

  // Read budgets
  /*Future<QuerySnapshot> getBudgets(String userEmail, String tripName) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).collection('budget').get();
  }*/

/*
  // Update budget
  Future<void> updateBudget(String userEmail, String tripName, String budgetId, String currency, double budget) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).collection('budget').doc(budgetId).update({
      'currency': currency,
      'budget': budget,
    });
  }

  // Delete budget
  Future<void> deleteBudget(String userEmail, String tripName, String budgetId) {
    String userId = userEmail.replaceAll(RegExp(r'[^\w\s]'), '_');
    return tripCollection.doc(userId).collection('trips').doc(tripName).collection('budget').doc(budgetId).delete();
  }*/
}
