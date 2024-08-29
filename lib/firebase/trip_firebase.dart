import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final CollectionReference tripCollection = FirebaseFirestore.instance.collection('users');

  //add user to collection
  Future<void> addUser(String userEmail, String password) {
    return tripCollection.doc(userEmail).set({
      'email': userEmail,
      'password': password,
    });
  }

//-----------------------TRIP-----------------------------------------------------
  //add new trip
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

// update trip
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
  Future<void> deleteTrip(String userEmail, tripName) async {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).delete();
  }

  //-----------------------CHECKLIST-----------------------------------------------------
  //add new cloth checklist
  Future<void> newChecklist(String userEmail, String tripName, String checklistItem) {
  return tripCollection
    .doc(userEmail)
    .collection('trips')
    .doc(tripName)
    .collection('Checklist')
    .doc('Clothing')
    .collection('Checked')
    .doc(checklistItem)
    .set({
      'item': checklistItem,
      'checked': false, 
      'timestamp': FieldValue.serverTimestamp(),
    });
}


  //read cloth checklist
  Stream<QuerySnapshot> getClothStream(String userEmail, String tripName) {
    return tripCollection.doc(userEmail).collection('trips').doc(tripName).collection('Checklist').doc('Clothing').collection('Checked').orderBy('timestamp', descending: true).snapshots();
  }

  Future<void> updateChecklist(String userEmail, String tripName, String checklistItem, bool isChecked) async {
    await FirebaseFirestore.instance.collection('trips').doc(userEmail).collection('Checklist').doc('Clothing').collection('Checked').doc(checklistItem).set({
      'checked': isChecked = true
    }, SetOptions(merge: true)); // Use merge to update existing fields
  }
}
