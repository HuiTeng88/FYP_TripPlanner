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
  //Add restaurant
  Future<void> newRestaurant(String userEmail, String tripName, String restName, String restStartDate, String restStartTime, String restEndDate, String restEndTime,String restAdd, String restConf, String restCost, String restNotes) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).set({
      'name' : restName,
      'date': restStartDate,
      'time': restStartTime,
      'endDate': restEndDate,
      'endTime': restEndTime,
      'address': restAdd,
      'confirmation': restConf,
      'cost': restCost,
      'notes': restNotes,
    });
  }

// Update existing restaurant
   Future<void> updateNewRestaurant(String userEmail, String tripName, String restName, String restStartDate, String restStartTime, String restEndDate, String restEndTime,String restAdd, String restConf, String restCost, String restNotes) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).update({
      'name' : restName,
      'date': restStartDate,
      'time': restStartTime,
      'endDate': restEndDate,
      'endTime': restEndTime,
      'address': restAdd,
      'confirmation': restConf,
      'cost': restCost,
      'notes': restNotes,
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getRestaurantData(String userEmail, String tripName, String restaurantPlace) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restaurantPlace).get();

    return snapshot.data() as Map<String, dynamic>? ?? {}; 
  }

  // Delete activity
  Future<void> deleteRestaurant(String userEmail, String tripName, String restName, String restStartDate, String restStartTime, String restEndDate, String restEndTime,String restAdd, String restConf, String restCost, String restNotes) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).delete();
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getRestaurantStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Restaurant')
        .collection('List')
        .orderBy('date', descending: false)
        .snapshots();
  }
//
  
  //----------------ACTIVITY---------------------------------------------------------------------------
  //Add activity
  Future<void> newActivity(String userEmail, String tripName, String actName, String actPlace, String actStartDate, String actStartTime, String actEndDate, String actEndTime,String actAdd, String actConf, String actCost, String actNotes) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).set({
      'name': actName,
      'place' : actPlace,
      'date': actStartDate,
      'time': actStartTime,
      'endDate': actEndDate,
      'endTime': actEndTime,
      'address': actAdd,
      'confirmation': actConf,
      'cost': actCost,
      'notes': actNotes,
    });
  }

// Update existing activity
  Future<void> updateNewActivity(String userEmail, String tripName, String actName, String actPlace, String actStartDate, String actStartTime, String actEndDate, String actEndTime,String actAdd, String actConf, String actCost, String actNotes){
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).update({
      'name': actName,
      'place' : actPlace,
      'date': actStartDate,
      'time': actStartTime,
      'endDate': actEndDate,
      'endTime': actEndTime,
      'address': actAdd,
      'confirmation': actConf,
      'cost': actCost,
      'notes': actNotes,
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getActivityData(String userEmail, String tripName, String activityName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(activityName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {}; 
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
        .orderBy('date', descending: false)
        .snapshots();
  }
//----------------FLIGHT---------------------------------------------------------------------------
  Future<void> newFlight(String userEmail, String tripName, String depName, String depAdd, String depDate, String depTime, String depNum, String depSeat, String arrName, String arrAdd, String arrDate, String arrTime, String arrNum, String arrSeat,String flightCost, String flightNotes, String depComp, String arrComp) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(depName).set({
      'name': depName,
      'date': depDate,
      'time': depTime,
      'endDate': arrDate,
      'endTime': arrTime,
      'address': depAdd,
      'cost': flightCost,
      'notes': flightNotes,
      'seat' : depSeat,
      'num' : depNum,
      'arrName' : arrName,
      'arrAddress' : arrAdd,
      'arrSeat' : arrSeat,
      'arrNum' : arrNum,
      'depComp' : depComp,
      'arrComp' : arrComp,
    });
  }
  


  // Update existing flight
  Future<void> updateNewFlight(String userEmail, String tripName, String depName, String depAdd, String depDate, String depTime, String depNum, String depSeat, String arrName, String arrAdd, String arrDate, String arrTime, String arrNum, String arrSeat,String flightCost, String flightNotes, String depComp, String arrComp){
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(depName).update({
      'name': depName,
      'date': depDate,
      'time': depTime,
      'endDate': arrDate,
      'endTime': arrTime,
      'address': depAdd,
      'cost': flightCost,
      'notes': flightNotes,
      'seat' : depSeat,
      'num' : depNum,
      'arrName' : arrName,
      'arrAddress' : arrAdd,
      'arrSeat' : arrSeat,
      'arrNum' : arrNum,
      'depComp' : depComp,
      'arrComp' : arrComp,
    });
  }

  //retrive flight data
  Future<Map<String, dynamic>> getFlightData(String userEmail, String tripName, String activityName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(activityName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {}; 
  }

  // Delete activity
  Future<void> deleteFlight(String userEmail, String tripName, String depName, String depAdd, String depDate, String depTime, String depNum, String depSeat, String arrName, String arrAdd, String arrDate, String arrTime, String arrNum, String arrSeat,String flightCost, String flightNotes) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(depName).delete();
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getFlightStream(String userEmail, String tripName) {
    return tripCollection
        .doc(userEmail)
        .collection('trips')
        .doc(tripName)
        .collection('Plan')
        .doc('Flight')
        .collection('List')
        .orderBy('date', descending: false)
        .snapshots();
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


