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

  //-----------------------CHECKLIST-----------------------------------------------------
  // Add new cloth checklist
  Future<void> newChecklist(String userEmail, String tripName, String checklistItem) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Checklist').doc('Cloth').collection('Checked').doc(checklistItem).set({
      'item': checklistItem,
      'checked': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Read cloth checklist
  Stream<QuerySnapshot> getChecklistStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Checklist').doc('Cloth').collection('Checked').orderBy('timestamp', descending: true).snapshots();
  }

  //----------------PLAN---------------------------------------------------------------------------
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

 // Add new activity
Future<void> addNewActivity(
  String userEmail,
  String tripName,
  String actName,
  String actDate,
  String actTime,
  String actAdd,
  String actConf,
  String actCost,
  String actNotes,
) {
  return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).set({
    'activityName': actName,
    'date': actDate,
    'time': actTime,
    'address': actAdd,
    'confirmation': actConf,
    'cost': actCost,
    'notes': actNotes, // Ensure that notes are included in both methods
  }).catchError((error) {
    print('Failed to add activity: $error');
  });
}

// Update existing activity
Future<void> updateNewActivity(
  String userEmail,
  String tripName,
  String actName,
  String actDate,
  String actTime,
  String actAdd,
  String actConf,
  String actCost,
  String actNotes,
) {
  return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).update({
    'activityName': actName,
    'date': actDate,
    'time': actTime,
    'address': actAdd,
    'confirmation': actConf,
    'cost': actCost,
    'notes': actNotes,
  }).catchError((error) {
    print('Failed to update activity: $error');
  });
}


  // Delete activity
  Future<void> deleteActivity(String userEmail, String tripName, String actName, String actDate, String actTime, String actAdd, String actConf, actCost) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).delete();
  }

  Stream<QuerySnapshot> getActivityStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Activity')
        .collection('List')
        .orderBy('date', descending: false)
        //.orderBy('time', descending: false)
        .snapshots();
  }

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
