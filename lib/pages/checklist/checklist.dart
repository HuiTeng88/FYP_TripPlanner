import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/to_check.dart';
import 'package:fyp/firebase/trip_firebase.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Checklist extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final double budget;

  const Checklist({
    super.key,
    required this.tripName,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.currency,
    required this.budget,
  });

  @override
  State<Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<Checklist> {
  final FirestoreService firestoreService = FirestoreService();
  final User? user = FirebaseAuth.instance.currentUser;

  double totalSpent = 0.0;

  late SharedPreferences _prefs;

  //add new item controller
  final TextEditingController newClothController = TextEditingController();
  final TextEditingController newDocController = TextEditingController();
  final TextEditingController newElectroController = TextEditingController();
  final TextEditingController newHealthController = TextEditingController();
  final TextEditingController newMiscelController = TextEditingController();
  final TextEditingController newOtherController = TextEditingController();
  final TextEditingController newToiletController = TextEditingController();

  //checklist visibility
  bool isClothingSectionVisible = true;
  bool isDocSectionVisible = false;
  bool isElectroSectionVisible = false;
  bool isHealthSectionVisible = false;
  bool isMiscelSectionVisible = false;
  bool isOtherSectionVisible = false;
  bool isToiletSectionVisible = false;

  //item list
  List<Map<String, dynamic>> globalClothList = [];
  List<Map<String, dynamic>> globalDocList = [];
  List<Map<String, dynamic>> globalElectroList = [];
  List<Map<String, dynamic>> globalHealthList = [];
  List<Map<String, dynamic>> globalMiscelList = [];
  List<Map<String, dynamic>> globalToiletList = [];
  List<Map<String, dynamic>> globalOtherList = [];

  //cloth list
  List<Map<String, dynamic>> clothList = [
    {
      'title': 'Underwear',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Socks',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'T-Shirts',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Long Pants',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Shorts',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Dress',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Skirts',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Jackets',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Cardigans',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Slippers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Dress shoes',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Sport shoes',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Scarf',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Gloves',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Sleepwear',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Belt',
      'isChecked': false,
      'subtitle': ''
    }
  ];

  //docuemnt list
  List<Map<String, dynamic>> docList = [
    {
      'title': 'Passport',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'ID',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Travel Insurance',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Boarding Pass',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Copy of Passport',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Copy of ID',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Copy of Boarding Pass',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Drivers License',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Vaccination Certificate',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Medical Insurance Card',
      'isChecked': false,
      'subtitle': ''
    }
  ];

  //electro list
  List<Map<String, dynamic>> electroList = [
    {
      'title': 'Laptop',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Tablet',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Phone Chargers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Laptop Chargers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Power Adapter',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Power Converter',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Headphones',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Earphones / Earbuds',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Camera',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Camera memory cards',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Camera Chargers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'E-reader',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Camera Chargers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Gloves',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Camera Battery Chargers',
      'isChecked': false,
      'subtitle': ''
    },
  ];

  //health list
  List<Map<String, dynamic>> healthList = [
    {
      'title': 'Hand sanitizer',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Vitamins',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Prescription medications',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Pain Reliever Pills',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Band-aids',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Antiseptic wipes',
      'isChecked': false,
      'subtitle': ''
    }
  ];

  //miscel list
  List<Map<String, dynamic>> miscelList = [
    {
      'title': 'Neck Pillow',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Eye Mask',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Earplugs',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Travel Blanket',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Snacks',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Magazines',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Pen',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'House Key',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Wallet',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Watch',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Sunglasses',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Tripod',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Bug Spray',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Sunscreen',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Tissue',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Wet Tissue',
      'isChecked': false,
      'subtitle': ''
    },
  ];

  //others list
  List<Map<String, dynamic>> otherList = [];

  //toiletries list
  List<Map<String, dynamic>> toiletList = [
    {
      'title': 'Toothbrush',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Toothpaste',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Floss',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Deodorant',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Shampoo',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Conditioner',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Body Wash',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Razor',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Shaving Cream',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Comb',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Hair ties / clips',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Skincare products',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Makeup',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Cotton Swab',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Nail Clippers',
      'isChecked': false,
      'subtitle': ''
    },
    {
      'title': 'Face Mask',
      'isChecked': false,
      'subtitle': ''
    },
  ];

//for delete data entered randomly
  // ignore: unused_element
  void _clearAllData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // This will remove all stored data
    _loadChecklistState(); // Reload the state after clearing
  }

  //for delete data entered randomly
  // ignore: unused_element
  void _clearTripData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Remove all stored data related to this trip
    await prefs.remove('${widget.tripName}_clothList');
    await prefs.remove('${widget.tripName}_docList');
    await prefs.remove('${widget.tripName}_electroList');
    await prefs.remove('${widget.tripName}_healthList');
    await prefs.remove('${widget.tripName}_miscelList');
    await prefs.remove('${widget.tripName}_toiletList');
    await prefs.remove('${widget.tripName}_otherList');
    _loadChecklistState();
  }

  @override
  void initState() {
    super.initState();
    _initializePrefs();
    //_loadChecklistState();
  }

  Future<void> _initializePrefs() async {
    _prefs = await SharedPreferences.getInstance();
    //_clearTripData(); //for delete data
    //_clearAllData(); //for delete data
    _loadChecklistState();
  }

  void _loadChecklistState() {
    setState(() {
      // Load global items (for adding and deleting)
      globalClothList = _loadGlobalItems('clothList');
      globalDocList = _loadGlobalItems('docList');
      globalElectroList = _loadGlobalItems('electroList');
      globalHealthList = _loadGlobalItems('healthList');
      globalMiscelList = _loadGlobalItems('miscelList');
      globalToiletList = _loadGlobalItems('toiletList');
      globalOtherList = _loadGlobalItems('otherList');

      // Load trip-specific checked/unchecked states
      clothList = _loadTripSectionState('clothList', clothList);
      docList = _loadTripSectionState('docList', docList);
      electroList = _loadTripSectionState('electroList', electroList);
      healthList = _loadTripSectionState('healthList', healthList);
      miscelList = _loadTripSectionState('miscelList', miscelList);
      toiletList = _loadTripSectionState('toiletList', toiletList);
      otherList = _loadTripSectionState('otherList', otherList);

      // Merge global items into the trip-specific list if not already in
      clothList.insertAll(0, globalClothList.where((globalItem) => !clothList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      docList.insertAll(0, globalDocList.where((globalItem) => !docList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      electroList.insertAll(0, globalElectroList.where((globalItem) => !electroList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      healthList.insertAll(0, globalHealthList.where((globalItem) => !healthList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      miscelList.insertAll(0, globalMiscelList.where((globalItem) => !miscelList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      toiletList.insertAll(0, globalToiletList.where((globalItem) => !toiletList.any((tripItem) => tripItem['title'] == globalItem['title'])));
      otherList.insertAll(0, globalOtherList.where((globalItem) => !otherList.any((tripItem) => tripItem['title'] == globalItem['title'])));
    });
  }

  // Global items loading (unchanged)
  List<Map<String, dynamic>> _loadGlobalItems(String key) {
    List<String>? savedItems = _prefs.getStringList('global_$key');
    if (savedItems != null) {
      return savedItems.map((item) {
        return jsonDecode(item) as Map<String, dynamic>;
      }).toList();
    }
    return [];
  }

  // Load trip-specific state
  List<Map<String, dynamic>> _loadTripSectionState(String key, List<Map<String, dynamic>> defaultList) {
    List<String>? savedItems = _prefs.getStringList('${widget.tripName}_$key');
    if (savedItems != null) {
      return savedItems.map((item) {
        return jsonDecode(item) as Map<String, dynamic>;
      }).toList();
    }
    return defaultList;
  }

  // Save global items (add/delete functionality remains the same)
  void _saveGlobalItems(String key, List<Map<String, dynamic>> globalList) {
    List<String> savedItems = globalList.map((item) {
      return jsonEncode(item);
    }).toList();
    _prefs.setStringList('global_$key', savedItems);
  }

  // Save trip-specific checked/unchecked items
  void _saveTripItems(String key, List<Map<String, dynamic>> tripList) {
    List<String> savedItems = tripList.map((item) {
      return jsonEncode(item);
    }).toList();
    _prefs.setStringList('${widget.tripName}_$key', savedItems);
  }

  void _addItem(String key, List<Map<String, dynamic>> globalList, List<Map<String, dynamic>> tripList, String newItemTitle) {
    if (newItemTitle.isNotEmpty) {
      setState(() {
        globalList.insert(0, {
          'title': newItemTitle,
          'isChecked': false,
          'subtitle': ''
        });
        tripList.insert(0, {
          'title': newItemTitle,
          'isChecked': false,
          'subtitle': ''
        });
        _saveGlobalItems(key, globalList);
        _saveTripItems(key, tripList);
      });
    }
  }

  //add remark popup
  void _showAddRemarkDialog(int index, List<Map<String, dynamic>> list) {
    final TextEditingController subtitleController = TextEditingController();
    subtitleController.text = list[index]['subtitle'];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remark'),
          content: TextField(
            controller: subtitleController,
            decoration: const InputDecoration(hintText: 'Enter remarks'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); 
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Long press on item if you wish to delete it.'),
                  ),
                );
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  list[index]['subtitle'] = subtitleController.text;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  //delete item popup
  void _showDeleteConfirmationDialog(String key, List<Map<String, dynamic>> itemList, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Click on item if you wish to add remark it.'),
                  ),
                );
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  // Remove the item from the list in the specific trip
                  itemList.removeAt(index);

                  // Save the updated list for this trip
                  _saveTripItems(key, itemList); // Save the trip-specific list
                  _saveGlobalItems(key, itemList); // Save the global list (if needed)
                });

                Navigator.of(context).pop(); // Close dialog
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  String formatDate(String date) {
    DateTime parsedDate = DateTime.parse(date);
    return DateFormat('EEE, dd MMM yyyy').format(parsedDate);
  }

  //sort item from uncheked to checked
  List<Map<String, dynamic>> _sortList(List<Map<String, dynamic>> list) {
    return List.from(list)..sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));
  }

  void _toggleCheckState(String key, List<Map<String, dynamic>> tripList, int index) {
    setState(() {
      tripList[index]['isChecked'] = !tripList[index]['isChecked'];
      _saveTripItems(key, tripList); // Save updated state
    });
  }

  @override
  Widget build(BuildContext context) {
    String formattedStartDate = formatDate(widget.startDate);
    String formattedEndDate = formatDate(widget.endDate);

    List<Map<String, dynamic>> sortedClothList = _sortList(clothList);
    List<Map<String, dynamic>> sortedDocList = _sortList(docList);
    List<Map<String, dynamic>> sortedElectroList = _sortList(electroList);
    List<Map<String, dynamic>> sortedHealthList = _sortList(healthList);
    List<Map<String, dynamic>> sortedMiscelList = _sortList(miscelList);
    List<Map<String, dynamic>> sortedOtherList = _sortList(otherList);
    List<Map<String, dynamic>> sortedToiletList = _sortList(toiletList);

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 239),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0),
        child: AppBar(
          backgroundColor: const Color.fromARGB(255, 150, 172, 252),
          title: const Padding(
            padding: EdgeInsets.only(top: 25.0, left: 20),
            child: Row(
              children: [
                Icon(
                  Icons.playlist_add_check,
                  size: 40,
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  "Checklist",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
              ],
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: 20.0),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 30,
                color: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
              color: const Color.fromARGB(255, 220, 220, 220),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TripDetail(
                          userEmail: user!.email!,
                          tripName: widget.tripName,
                          destination: widget.destination,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                          description: widget.description,
                          currency: widget.currency,
                          budget: widget.budget,
                        ),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.pin_drop_outlined,
                    size: 40,
                    color: Colors.grey,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Budget(
                          tripName: widget.tripName,
                          destination: widget.destination,
                          startDate: widget.startDate,
                          endDate: widget.endDate,
                          description: widget.description,
                          currency: widget.currency,
                          budget: widget.budget,
                        ),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.attach_money,
                    size: 40,
                    color: Colors.grey,
                  ),
                ),
                const Icon(
                  Icons.playlist_add_check,
                  size: 40,
                  color: Colors.grey,
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${widget.tripName}, ${widget.destination}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                  const SizedBox(height: 10),
                  Text('$formattedStartDate - $formattedEndDate', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 10),
                  Text('Total Budget : ${widget.currency} ${widget.budget}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            StreamBuilder<List<QuerySnapshot>>(
              stream: CombineLatestStream.list([
                firestoreService.getRestaurantStream(user!.email!, widget.tripName),
                firestoreService.getArrivalStream(user!.email!, widget.tripName),
                firestoreService.getActivityStream(user!.email!, widget.tripName),
                firestoreService.getAccoStream(user!.email!, widget.tripName),
                firestoreService.getCarStream(user!.email!, widget.tripName),
              ]),
              builder: (context, snapshots) {
                if (snapshots.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final restaurantSnapshots = snapshots.data?[0];
                final flightSnapshots = snapshots.data?[1];
                final activitySnapshots = snapshots.data?[2];
                final accoSnapshots = snapshots.data?[3];
                final carSnapshots = snapshots.data?[4];

                if ((restaurantSnapshots == null || restaurantSnapshots.docs.isEmpty) && (flightSnapshots == null || flightSnapshots.docs.isEmpty) && (activitySnapshots == null || activitySnapshots.docs.isEmpty) && (accoSnapshots == null || accoSnapshots.docs.isEmpty) && (carSnapshots == null || carSnapshots.docs.isEmpty)) {}

                // Reset totalSpent for each new build
                totalSpent = 0.0;

                // Extract and compute costs
                final combinedList = [
                  ..._extractEntries(restaurantSnapshots!, 'restaurant'),
                  ..._extractEntries(flightSnapshots!, 'flight'),
                  ..._extractEntries(activitySnapshots!, 'activity'),
                  ..._extractEntries(accoSnapshots!, 'accommodation'),
                  ..._extractEntries(carSnapshots!, 'car rental'),
                ];

                // Group by date
                final Map<String, List<Map<String, dynamic>>> groupedEntries = {};
                for (var entry in combinedList) {
                  final date = entry['date'];
                  if (date != null) {
                    if (!groupedEntries.containsKey(date)) {
                      groupedEntries[date] = [];
                    }
                    groupedEntries[date]!.add(entry);
                  }
                }

                // Display the total spent amount
                return Padding(
                  padding: const EdgeInsets.only(left: 16.0, bottom: 16.0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // Display budget information once
                    ...[
                      Text(
                        "Spent: ${widget.currency} ${totalSpent.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: Color.fromARGB(255, 243, 40, 40),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Left: ${widget.currency} ${(widget.budget - totalSpent).toStringAsFixed(2)}',
                        style: TextStyle(
                          color: (widget.budget - totalSpent) < 0
                              ? const Color.fromARGB(255, 243, 40, 40) // Red color if negative
                              : const Color.fromARGB(255, 79, 150, 51), // Green color if positive or zero
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ]),
                );
              },
            ),

            // Clothing Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isClothingSectionVisible = !isClothingSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.checkroom, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Clothing ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Clothing Section Content (toggle visibility)
            if (isClothingSectionVisible) ...[
              Row(
                children: [
                  Shorttextfield(
                    controller: newClothController,
                    hintText: 'Enter new item',
                    obscureText: false,
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      _addItem('clothList', globalClothList, clothList, newClothController.text);
                      newClothController.clear();
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 70,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(5),
                            color: const Color.fromARGB(255, 150, 172, 252),
                          ),
                        ),
                        const Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true, // Important to avoid overflow
                physics: const NeverScrollableScrollPhysics(), // Disable scrolling for ListView
                itemCount: sortedClothList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedClothList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('clothList', clothList, index);
                    },
                    child: ToCheck(
                      itemList: sortedClothList[index]['title'],
                      checkItem: sortedClothList[index]['isChecked'],
                      subtitle: sortedClothList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedClothList[index]['isChecked'] = value ?? false;
                          _saveTripItems('clothList', sortedClothList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),

            // Document Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isDocSectionVisible = !isDocSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.insert_drive_file, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Document ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Document Section Content (toggle visibility)
            if (isDocSectionVisible) ...[
              Row(
                children: [
                  Shorttextfield(
                    controller: newDocController,
                    hintText: 'Enter new item',
                    obscureText: false,
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      if (newDocController.text.isNotEmpty) {
                        setState(() {
                          docList.insert(0, {
                            'title': newDocController.text,
                            'isChecked': false,
                            'subtitle': '',
                          });
                          newDocController.clear();
                        });
                      }
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 70,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            borderRadius: BorderRadius.circular(5),
                            color: const Color.fromARGB(255, 150, 172, 252),
                          ),
                        ),
                        const Text(
                          'Add',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedDocList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedDocList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('docList', docList, index);
                    },
                    child: ToCheck(
                      itemList: sortedDocList[index]['title'],
                      checkItem: sortedDocList[index]['isChecked'],
                      subtitle: sortedDocList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedDocList[index]['isChecked'] = value ?? false;
                          _saveTripItems('docList', sortedDocList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),
            // Electro Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isElectroSectionVisible = !isElectroSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.devices, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Electronics ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Electro Section Content (toggle visibility)
            if (isElectroSectionVisible) ...[
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Row(
                  children: [
                    Shorttextfield(
                      controller: newElectroController,
                      hintText: 'Enter new item',
                      obscureText: false,
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (newElectroController.text.isNotEmpty) {
                          setState(() {
                            electroList.insert(0, {
                              'title': newElectroController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newElectroController.clear();
                          });
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(5),
                              color: const Color.fromARGB(255, 150, 172, 252),
                            ),
                          ),
                          const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedElectroList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedElectroList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('electroList', electroList, index);
                    },
                    child: ToCheck(
                      itemList: sortedElectroList[index]['title'],
                      checkItem: sortedElectroList[index]['isChecked'],
                      subtitle: sortedElectroList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedElectroList[index]['isChecked'] = value ?? false;
                          _saveTripItems('electroList', sortedElectroList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),

            // health Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isHealthSectionVisible = !isHealthSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.health_and_safety, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Healths ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // health Section Content (toggle visibility)
            if (isHealthSectionVisible) ...[
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Row(
                  children: [
                    Shorttextfield(
                      controller: newHealthController,
                      hintText: 'Enter new item',
                      obscureText: false,
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (newHealthController.text.isNotEmpty) {
                          setState(() {
                            healthList.insert(0, {
                              'title': newHealthController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newHealthController.clear();
                          });
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(5),
                              color: const Color.fromARGB(255, 150, 172, 252),
                            ),
                          ),
                          const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedHealthList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedHealthList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('healthList', healthList, index);
                    },
                    child: ToCheck(
                      itemList: sortedHealthList[index]['title'],
                      checkItem: sortedHealthList[index]['isChecked'],
                      subtitle: sortedHealthList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedHealthList[index]['isChecked'] = value ?? false;
                          _saveTripItems('healthList', sortedHealthList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),

            // miscel Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isMiscelSectionVisible = !isMiscelSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.settings, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Miscellaneous ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // miscel Section Content (toggle visibility)
            if (isMiscelSectionVisible) ...[
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Row(
                  children: [
                    Shorttextfield(
                      controller: newMiscelController,
                      hintText: 'Enter new item',
                      obscureText: false,
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (newMiscelController.text.isNotEmpty) {
                          setState(() {
                            miscelList.insert(0, {
                              'title': newMiscelController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newMiscelController.clear();
                          });
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(5),
                              color: const Color.fromARGB(255, 150, 172, 252),
                            ),
                          ),
                          const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedMiscelList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedMiscelList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('miscelList', miscelList, index);
                    },
                    child: ToCheck(
                      itemList: sortedMiscelList[index]['title'],
                      checkItem: sortedMiscelList[index]['isChecked'],
                      subtitle: sortedMiscelList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedMiscelList[index]['isChecked'] = value ?? false;
                          _saveTripItems('miscelList', sortedMiscelList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),

            // toilet Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isToiletSectionVisible = !isToiletSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.wash, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Toiletries ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // toilet Section Content (toggle visibility)
            if (isToiletSectionVisible) ...[
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Row(
                  children: [
                    Shorttextfield(
                      controller: newToiletController,
                      hintText: 'Enter new item',
                      obscureText: false,
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (newToiletController.text.isNotEmpty) {
                          setState(() {
                            toiletList.insert(0, {
                              'title': newToiletController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newToiletController.clear();
                          });
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(5),
                              color: const Color.fromARGB(255, 150, 172, 252),
                            ),
                          ),
                          const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedToiletList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedToiletList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('toiletList', toiletList, index);
                    },
                    child: ToCheck(
                      itemList: sortedToiletList[index]['title'],
                      checkItem: sortedToiletList[index]['isChecked'],
                      subtitle: sortedToiletList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedToiletList[index]['isChecked'] = value ?? false;
                          _saveTripItems('toiletList', sortedToiletList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 10),

            // other Section Header (clickable)
            GestureDetector(
              onTap: () {
                setState(() {
                  isOtherSectionVisible = !isOtherSectionVisible;
                });
              },
              child: Container(
                padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                color: const Color.fromARGB(255, 211, 211, 211),
                alignment: Alignment.centerLeft,
                child: const Row(
                  children: [
                    Icon(Icons.more_horiz, color: Color.fromARGB(255, 87, 87, 87)),
                    SizedBox(width: 10),
                    Text(
                      'Others ',
                      style: TextStyle(
                        color: Color.fromARGB(255, 87, 87, 87),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // other Section Content (toggle visibility)
            if (isOtherSectionVisible) ...[
              Padding(
                padding: const EdgeInsets.only(left: 40.0),
                child: Row(
                  children: [
                    Shorttextfield(
                      controller: newOtherController,
                      hintText: 'Enter new item',
                      obscureText: false,
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (newOtherController.text.isNotEmpty) {
                          setState(() {
                            otherList.insert(0, {
                              'title': newOtherController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newOtherController.clear();
                          });
                        }
                      },
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 70,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(5),
                              color: const Color.fromARGB(255, 150, 172, 252),
                            ),
                          ),
                          const Text(
                            'Add',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sortedOtherList.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showAddRemarkDialog(index, sortedOtherList),
                    onLongPress: () {
                      _showDeleteConfirmationDialog('otherList', otherList, index);
                    },
                    child: ToCheck(
                      itemList: sortedOtherList[index]['title'],
                      checkItem: sortedOtherList[index]['isChecked'],
                      subtitle: sortedOtherList[index]['subtitle'],
                      onChanged: (value) {
                        setState(() {
                          sortedOtherList[index]['isChecked'] = value ?? false;
                          _saveTripItems('otherList', sortedOtherList);
                        });
                      },
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _extractEntries(QuerySnapshot snapshot, String type) {
    return snapshot.docs.map((doc) {
      final cost = doc['cost'];
      totalSpent += cost; // Add to total spent
      return {
        'type': type,
        'name': doc['name'],
        'date': doc['date'],
        'cost': cost,
      };
    }).toList();
  }
}
