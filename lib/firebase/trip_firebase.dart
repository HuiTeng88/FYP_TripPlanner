import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyp/pages/budget/budget.dart';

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

  //----------------RESTAURANT---------------------------------------------------------------------------
  //Add restaurant
  Future<void> newRestaurant(String userEmail, String tripName, String restName, String restStartDate, String restStartTime, String restEndDate, String restEndTime, String restAdd, String restConf, String restCost, String restNotes, String restBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).set({
      'name': restName,
      'date': restStartDate,
      'time': restStartTime,
      'endDate': restEndDate,
      'endTime': restEndTime,
      'address': restAdd,
      'confirmation': restConf,
      'cost': restCost,
      'notes': restNotes,
      'budget': restBudget,
    });
  }

// Update existing restaurant
  Future<void> updateNewRestaurant(String userEmail, String tripName, String restName, String restStartDate, String restStartTime, String restEndDate, String restEndTime, String restAdd, String restConf, String restCost, String restNotes, String restBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restName).update({
      'name': restName,
      'date': restStartDate,
      'time': restStartTime,
      'endDate': restEndDate,
      'endTime': restEndTime,
      'address': restAdd,
      'confirmation': restConf,
      'cost': restCost,
      'notes': restNotes,
      'budget': restBudget,
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getRestaurantData(String userEmail, String tripName, String restaurantPlace) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').doc(restaurantPlace).get();

    return snapshot.data() as Map<String, dynamic>? ?? {};
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getRestaurantStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Restaurant').collection('List').orderBy('date', descending: false).snapshots();
  }
//

  //----------------ACTIVITY---------------------------------------------------------------------------
  //Add activity
  Future<void> newActivity(String userEmail, String tripName, String actName, String actPlace, String actStartDate, String actStartTime, String actEndDate, String actEndTime, String actAdd, String actConf, String actCost, String actNotes, String actBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).set({
      'name': actName,
      'place': actPlace,
      'date': actStartDate,
      'time': actStartTime,
      'endDate': actEndDate,
      'endTime': actEndTime,
      'address': actAdd,
      'confirmation': actConf,
      'cost': actCost,
      'notes': actNotes,
      'budget': actBudget
    });
  }

// Update existing activity
  Future<void> updateNewActivity(String userEmail, String tripName, String actName, String actPlace, String actStartDate, String actStartTime, String actEndDate, String actEndTime, String actAdd, String actConf, String actCost, String actNotes, String actBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(actName).update({
      'name': actName,
      'place': actPlace,
      'date': actStartDate,
      'time': actStartTime,
      'endDate': actEndDate,
      'endTime': actEndTime,
      'address': actAdd,
      'confirmation': actConf,
      'cost': actCost,
      'notes': actNotes,
      'budget': actBudget
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getActivityData(String userEmail, String tripName, String activityName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').doc(activityName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {};
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getActivityStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Activity').collection('List').orderBy('date', descending: false).snapshots();
  }

//----------------FLIGHT---------------------------------------------------------------------------
  Future<void> newFlight(String userEmail, String tripName, String depName, String depAdd, String depDate, String depTime, String depNum, String depSeat, String arrName, String arrAdd, String arrDate, String arrTime, String arrNum, String arrSeat, String flightCost, String flightNotes, String depComp, String arrComp, String flightBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(depName).set({
      'name': depName,
      'date': depDate,
      'time': depTime,
      'endDate': arrDate,
      'endTime': arrTime,
      'address': depAdd,
      'cost': flightCost,
      'notes': flightNotes,
      'seat': depSeat,
      'num': depNum,
      'arrName': arrName,
      'arrAddress': arrAdd,
      'arrSeat': arrSeat,
      'arrNum': arrNum,
      'depComp': depComp,
      'arrComp': arrComp,
      'budget': flightBudget
    });
  }

  // Update existing flight
  Future<void> updateNewFlight(String userEmail, String tripName, String depName, String depAdd, String depDate, String depTime, String depNum, String depSeat, String arrName, String arrAdd, String arrDate, String arrTime, String arrNum, String arrSeat, String flightCost, String flightNotes, String depComp, String arrComp, String flightBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(depName).update({
      'name': depName,
      'date': depDate,
      'time': depTime,
      'endDate': arrDate,
      'endTime': arrTime,
      'address': depAdd,
      'cost': flightCost,
      'notes': flightNotes,
      'seat': depSeat,
      'num': depNum,
      'arrName': arrName,
      'arrAddress': arrAdd,
      'arrSeat': arrSeat,
      'arrNum': arrNum,
      'depComp': depComp,
      'arrComp': arrComp,
      'budget': flightBudget
    });
  }

  //retrive flight data
  Future<Map<String, dynamic>> getFlightData(String userEmail, String tripName, String activityName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').doc(activityName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {};
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getFlightStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Flight').collection('List').orderBy('date', descending: false).snapshots();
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

  //----------------ACCOMMODATIO---------------------------------------------------------------------------
  //Add activity
  Future<void> newAcco(String userEmail, String tripName, String accoName, String accoStartDate, String accoStartTime, String accoEndDate, String accoEndTime, String accoAdd, String accoConf, String accoCost, String accoNotes, String accoBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Acco').collection('List').doc(accoName).set({
      'name': accoName,
      'date': accoStartDate,
      'time': accoStartTime,
      'endDate': accoEndDate,
      'endTime': accoEndTime,
      'address': accoAdd,
      'confirmation': accoConf,
      'cost': accoCost,
      'notes': accoNotes,
      'budget': accoBudget
    });
  }

// Update existing activity
  Future<void> updateNewAcco(String userEmail, String tripName, String accoName, String accoStartDate, String accoStartTime, String accoEndDate, String accoEndTime, String accoAdd, String accoConf, String accoCost, String accoNotes, String accoBudget) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Acco').collection('List').doc(accoName).update({
      'name': accoName,
      'date': accoStartDate,
      'time': accoStartTime,
      'endDate': accoEndDate,
      'endTime': accoEndTime,
      'address': accoAdd,
      'confirmation': accoConf,
      'cost': accoCost,
      'notes': accoNotes,
      'budget': accoBudget
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getAccoData(String userEmail, String tripName, String accoName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Acco').collection('List').doc(accoName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {};
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getAccoStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Acco').collection('List').orderBy('date', descending: false).snapshots();
  }

//--------------CAR RENTAL-----------------------------------------------

  //Add restaurant
  Future<void> newCar(String userEmail, String tripName, String pickName, String pickDate, String pickTime, String dropDate, String dropTime, String pickAdd, String carConf, String carCost, String carNotes, String carBudget, String carAgency, String dropName, String dropAdd, String carPlate, String carType) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Car').collection('List').doc(pickName).set({
      'name': pickName,
      'date': pickDate,
      'time': pickTime,
      'endDate': dropDate,
      'endTime': dropTime,
      'address': pickAdd,
      'confirmation': carConf,
      'cost': carCost,
      'notes': carNotes,
      'budget': carBudget,
      'agency': carAgency,
      'dropAdd': dropName,
      'dropSecAdd': dropAdd,
      'carPlate': carPlate,
      'carType': carType,
    });
  }

// Update existing restaurant
  Future<void> updateNewCar(String userEmail, String tripName, String pickName, String pickDate, String pickTime, String dropDate, String dropTime, String pickAdd, String carConf, String carCost, String carNotes, String carBudget, String carAgency, String dropName, String dropAdd, String carPlate, String carType) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Car').collection('List').doc(pickName).update({
      'name': pickName,
      'date': pickDate,
      'time': pickTime,
      'endDate': dropDate,
      'endTime': dropTime,
      'address': pickAdd,
      'confirmation': carConf,
      'cost': carCost,
      'notes': carNotes,
      'budget': carBudget,
      'agency': carAgency,
      'dropAdd': dropName,
      'dropSecAdd': dropAdd,
      'carPlate': carPlate,
      'carType': carType,
    });
  }

  //retrive data
  Future<Map<String, dynamic>> getCarData(String userEmail, String tripName, String pickName) async {
    DocumentSnapshot snapshot = await tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Car').collection('List').doc(pickName).get();

    return snapshot.data() as Map<String, dynamic>? ?? {};
  }

  //retrive data for trip details
  Stream<QuerySnapshot> getCarStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Plan').doc('Car').collection('List').orderBy('date', descending: false).snapshots();
  }
}
