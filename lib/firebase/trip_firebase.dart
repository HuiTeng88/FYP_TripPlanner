import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('users');

  // Add user to collection
  Future<void> addUser(String userEmail, String password) {
    return tripCollection.doc(userEmail).set({
      'email': userEmail,
      'password': password,
    });
  }

  //-----------------------TRIP-----------------------------------------------------
  // Add new trip
  Future<void> addNewTrip(String userEmail, String tripName, String destination, String description, String startDate, String endDate, String currency, String budget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).set({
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
    return tripCollection.doc(userEmail).collection('trips').orderBy('startDate', descending: true).snapshots();
  }

  // Update trip
  Future<void> updateTrip(String userEmail, String tripName, String destination, String description, String startDate, String endDate, String currency, String budget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).update({
      'tripName': tripName,
      'destination': destination,
      'description': description,
      'startDate': startDate,
      'endDate': endDate,
      'currency': currency,
      'budget': budget,
    });
  }

  // Delete trip
  Future<void> deleteTrip(String userEmail, String tripName) async {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).delete();
  }


  //----------------RESTAURANT---------------------------------------------------------------------------
  // Add new restaurant
  Future<void> addNewRestaurant(String userEmail, String tripName, String restName, String restDate, String restTime, String restAdd, String restConf, restBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).set({
      'restaurant': restName,
      'date': restDate,
      'time': restTime,
      'address': restAdd,
      'confirmation': restConf,
      'budget': restBudget,
    });
  }

  Stream<QuerySnapshot> getRestaurantStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Restaurant')
        .collection('List')
        .orderBy('date', descending: false)
        //.orderBy('time', descending: false)
        .snapshots();
  }
  //----------------ACTIVITY---------------------------------------------------------------------------
  //Add activity
  Future<void> newActivity(String userEmail, String tripName, String actName, String actStartDate, String actStartTime, String actEndDate, String actEndTime,String actAdd, String actConf, String actCost, String actNotes, String actPlace) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).set({
      'actName': actName,
      'actPlace' : actPlace,
      'actStartDate': actStartDate,
      'actStartTime': actStartTime,
      'actEndDate': actEndDate,
      'actEndTime': actEndTime,
      'actAddress': actAdd,
      'actConfirmation': actConf,
      'actCost': actCost,
      'actNotes': actNotes,
    });
  }

// Update existing activity
  Future<void> updateNewActivity(String userEmail, String tripName, String actName, String actStartDate, String actStartTime, String actEndDate, String actEndTime,String actAdd, String actConf, String actCost, String actNotes, String actPlace){
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).update({
      'actName': actName,
      'place' : actPlace,
      'date': actStartDate,
      'time': actStartTime,
      'actEndDate': actEndDate,
      'actEndTime': actEndTime,
      'address': actAdd,
      'actConfirmation': actConf,
      'actCost': actCost,
      'actNotes': actNotes,
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getActivityData(String userEmail, String tripName, String activityName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(activityName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {}; // Return empty map if data is null
  }

  // Delete activity
  Future<void> deleteActivity(String userEmail, String tripName, String actName, String actStartDate, String actStartTime, String actEndDate, String actEndTime,String actAdd, String actConf, String actCost, String actNotes, String actPlace) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).delete();
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getActivityStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Activity')
        .collection('List')
        .orderBy('actStartDate', descending: false)
        .snapshots();
  }
//----------------FLIGHT---------------------------------------------------------------------------
  // Add new flight
  Future<void> addNewFlight(String userEmail, String tripName, String arrivalPlace, String departPlace, String arrivalAirline, String departAirline, String departFlightNum, String arrivalFlightNum, String departTime, String arrivalTime, String departDate, String arrivalDate, String arrivalSeat, String departSeat) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(arrivalPlace).set({
      'arrivalPlace': arrivalPlace,
      'departPlace': departPlace,
      'arrivalAirline': arrivalAirline,
      'departAirline': departAirline,
      'arrivalFlightNum': arrivalFlightNum,
      'departFlightNum': departFlightNum,
      'arrivalTime': arrivalTime,
      'departTime': departTime,
      'arrivalDate': arrivalDate,
      'departDate': departDate,
      'arrivalSeat': arrivalSeat,
      'departSeat': departSeat,
    });
  }

  //display flight
  Stream<QuerySnapshot> getArrivalStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Flight')
        .collection('List')
        .orderBy('date', descending: false)
        //.orderBy('time', descending: false)
        .snapshots();
  }
}
