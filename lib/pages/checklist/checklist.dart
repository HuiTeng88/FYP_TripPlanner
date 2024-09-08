import 'package:flutter/material.dart';
import 'package:fyp/component/shorttextfield.dart';
import 'package:fyp/component/to_check.dart';
import 'package:fyp/pages/budget/budget.dart';
import 'package:fyp/pages/trip/trip_detail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Checklist extends StatefulWidget {
  final String tripName;
  final String destination;
  final String startDate;
  final String endDate;
  final String description;
  final String currency;
  final String budget;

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
  late SharedPreferences _prefs;

  //add new item controller
  final TextEditingController newClothController = TextEditingController();
  final TextEditingController newDocController = TextEditingController();
  final TextEditingController newElectroController = TextEditingController();
  final TextEditingController newHealthController = TextEditingController();
  final TextEditingController newMiscelController = TextEditingController();
  final TextEditingController newOtherController = TextEditingController();
  final TextEditingController newToiletController = TextEditingController();

  //checklist dropdow
  bool isClothingSectionVisible = true;
  bool isDocSectionVisible = false;
  bool isElectroSectionVisible = false;
  bool isHealthSectionVisible = false;
  bool isMiscelSectionVisible = false;
  bool isOtherSectionVisible = false;
  bool isToiletSectionVisible = false;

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
    },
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
              onPressed: () => Navigator.of(context).pop(),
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

  @override
  void initState() {
    super.initState();
    _initializePrefs();
  }

  Future<void> _initializePrefs() async {
    _prefs = await SharedPreferences.getInstance();
    _loadChecklistState();
  }

  void _loadChecklistState() {
    setState(() {
      // Load states for all sections
      clothList = _loadSectionState('clothList', clothList);
      docList = _loadSectionState('docList', docList);
      electroList = _loadSectionState('electroList', electroList);
      healthList = _loadSectionState('healthList', healthList);
      otherList = _loadSectionState('otherList', otherList);
      miscelList = _loadSectionState('miscelList', miscelList);
      toiletList = _loadSectionState('toiletList', toiletList);
    });
  }

  List<Map<String, dynamic>> _loadSectionState(String key, List<Map<String, dynamic>> defaultList) {
    List<String>? savedItems = _prefs.getStringList('${widget.tripName}_$key');
    if (savedItems != null) {
      return savedItems.map((item) {
        final parts = item.split('|');
        return {
          'title': parts[0],
          'isChecked': parts[1] == 'true',
          'subtitle': parts.length > 2 ? parts[2] : '',
        };
      }).toList();
    }
    return defaultList;
  }

  void _saveChecklistState() {
    _saveSectionState('clothList', clothList);
    _saveSectionState('docList', docList);
    _saveSectionState('electroList', electroList);
    _saveSectionState('healthList', healthList);
    _saveSectionState('otherList', otherList);
    _saveSectionState('miscelList', miscelList);
    _saveSectionState('toiletList', toiletList);
  }

  void _saveSectionState(String key, List<Map<String, dynamic>> sectionList) {
    List<String> savedItems = sectionList.map((item) {
      return '${item['title']}|${item['isChecked']}|${item['subtitle']}';
    }).toList();
    _prefs.setStringList('${widget.tripName}_$key', savedItems);
  }

  @override
  void setState(fn) {
    super.setState(fn);
    _saveChecklistState();
  }

  @override
  Widget build(BuildContext context) {
    // Sort unchecked cloth first
    List<Map<String, dynamic>> sortedClothList = List.from(clothList);
    sortedClothList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked doc first
    List<Map<String, dynamic>> sortedDocList = List.from(docList);
    sortedDocList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked electronic first
    List<Map<String, dynamic>> sortedElectroList = List.from(electroList);
    sortedElectroList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked health first
    List<Map<String, dynamic>> sortedHealthList = List.from(healthList);
    sortedHealthList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked micel first
    List<Map<String, dynamic>> sortedMiscelList = List.from(miscelList);
    sortedMiscelList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked other first
    List<Map<String, dynamic>> sortedOtherList = List.from(otherList);
    sortedOtherList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

    // Sort unchecked toilet first
    List<Map<String, dynamic>> sortedToiletList = List.from(toiletList);
    sortedToiletList.sort((a, b) => a['isChecked'] == b['isChecked'] ? 0 : (a['isChecked'] ? 1 : -1));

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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Details
              Text(
                '${widget.tripName}, ${widget.destination}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${widget.startDate} - ${widget.endDate}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),

              // Budget Information
              Row(
                children: [
                  const Text(
                    'Total : ',
                    style: TextStyle(
                      color: Color.fromARGB(255, 87, 87, 87),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${widget.currency}${widget.budget}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Spent Budget
              const Text(
                'Spent :',
                style: TextStyle(
                  color: Color.fromARGB(255, 243, 40, 40),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              // Left Budget
              const Text(
                'Left : ',
                style: TextStyle(
                  color: Color.fromARGB(255, 79, 150, 51),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(thickness: 1.0, color: Colors.black),

              // Navigation Icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TripDetail(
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
                    child: Icon(
                      Icons.pin_drop_outlined,
                      size: 40,
                      color: Colors.grey[800],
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
                    child: Icon(
                      Icons.attach_money,
                      size: 40,
                      color: Colors.grey[800],
                    ),
                  ),
                  Icon(
                    Icons.playlist_add_check,
                    size: 40,
                    color: Colors.grey[800],
                  ),
                ],
              ),
              const Divider(thickness: 1.0, color: Colors.grey),
              const SizedBox(height: 10),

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
                    const SizedBox(width: 10), // spacing between input field and button
                    GestureDetector(
                      onTap: () {
                        if (newClothController.text.isNotEmpty) {
                          setState(() {
                            clothList.insert(0, {
                              'title': newClothController.text,
                              'isChecked': false,
                              'subtitle': '',
                            });
                            newClothController.clear();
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
                  shrinkWrap: true, // Important to avoid overflow
                  physics: const NeverScrollableScrollPhysics(), // Disable scrolling for ListView
                  itemCount: sortedClothList.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () => _showAddRemarkDialog(index, sortedClothList),
                      child: ToCheck(
                        itemList: sortedClothList[index]['title'],
                        checkItem: sortedClothList[index]['isChecked'],
                        subtitle: sortedClothList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedClothList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedDocList[index]['title'],
                        checkItem: sortedDocList[index]['isChecked'],
                        subtitle: sortedDocList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedDocList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedElectroList[index]['title'],
                        checkItem: sortedElectroList[index]['isChecked'],
                        subtitle: sortedElectroList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedElectroList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedHealthList[index]['title'],
                        checkItem: sortedHealthList[index]['isChecked'],
                        subtitle: sortedHealthList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedHealthList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedMiscelList[index]['title'],
                        checkItem: sortedMiscelList[index]['isChecked'],
                        subtitle: sortedMiscelList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedMiscelList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedToiletList[index]['title'],
                        checkItem: sortedToiletList[index]['isChecked'],
                        subtitle: sortedToiletList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedToiletList[index]['isChecked'] = value ?? false;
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
                      child: ToCheck(
                        itemList: sortedOtherList[index]['title'],
                        checkItem: sortedOtherList[index]['isChecked'],
                        subtitle: sortedOtherList[index]['subtitle'],
                        onChanged: (value) {
                          setState(() {
                            sortedOtherList[index]['isChecked'] = value ?? false;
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
      ),
    );
  }
}
