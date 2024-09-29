

import 'package:intl/intl.dart';

Future<void> _save() async {
    if (tripNameController.text.isEmpty || destinationController.text.isEmpty || startDateController.text.isEmpty || endDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
    } else if (DateTime.parse(endDateController.text).isBefore(DateTime.parse(startDateController.text))) {
      errorMsg('End date cannot be earlier than start date');
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        errorMsg("User not authenticated.");
        return;
      }

      if (budgetController.text.isNotEmpty) {
        double? budget;
        try {
          budget = double.parse(budgetController.text);
          if (budget <= 0) {
            errorMsg('Please enter a valid number for the budget.');
            return;
          }
        } catch (e) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      }

      try {
        await firestoreService.addNewTrip(
          user.email!,
          tripNameController.text,
          destinationController.text,
          descriptionController.text,
          startDateController.text,
          endDateController.text,
          currencyController.text,
          budgetController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip saved successfully!')),
        );

        Navigator.pop(context);
      } catch (e) {
        errorMsg('Failed to save trip');
      }
    }
  }


//------ERROR msg

void errorMsg(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 249, 246, 239),
          title: const Center(
            child: Text(
              'Error',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Got It', style: TextStyle(color: Color.fromARGB(255, 150, 172, 252))),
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

  //--------COntainer
  Container(
                  padding: const EdgeInsets.only(left: 10, top: 5, bottom: 5),
                  color: const Color.fromARGB(255, 220, 220, 220),
                  child: Row(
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


Future<void> _save() async {
    // Check if any required fields are empty
    if (pickNameController.text.isEmpty || pickDateController.text.isEmpty) {
      errorMsg("Please enter all required fields.");
      return; // Return immediately after showing the error message
    }

    if (carBudgetController.text.isNotEmpty) {
      double? budget;
      try {
        budget = double.parse(carBudgetController.text);
        if (budget <= 0) {
          errorMsg('Please enter a valid number for the budget.');
          return;
        }
      } catch (e) {
        errorMsg('Please enter a valid number for the budget.');
        return;
      }
    }

    // Parse the dates only after confirming that the date field is not empty
    try {
      final dropDate = DateTime.parse(dropDateController.text);
      final pickDate = DateTime.parse(pickDateController.text);
      final startDate = DateTime.parse(widget.startDate);
      final endDate = DateTime.parse(widget.endDate);

      // Validate the selected date
      if (pickDate.isBefore(startDate)) {
        errorMsg('The pick up date cannot be earlier than your trip start date.');
        return;
      } else if (dropDate.isAfter(endDate)) {
        errorMsg('The drop off date cannot be later than your trip end date.');
        return;
      }
    } catch (e) {
      errorMsg('Invalid. Please select a valid date.');
      return;
    }

    // Continue with saving the data if all checks pass
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      errorMsg("User not authenticated.");
      return;
    }

    try {
      await firestoreService.newCar(
        user.email!,
        widget.tripName,
        pickNameController.text,
        pickDateController.text,
        pickTimeController.text,
        dropDateController.text,
        dropTimeController.text,
        pickAddController.text,
        carConfController.text,
        carCostController.text,
        carNotesController.text,
        carBudgetController.text,
        carAgencyController.text,
        dropNameController.text,
        dropAddController.text,
        carPlateController.text,
        carTypeController.text,
      );

      Navigator.pop(context, {
        'actName': actNameController.text,
        'actPlace': actPlaceController.text,
        'actStartDate': actStartDateController.text,
        'actStartTime': actStartTimeController.text,
        'actEndDate': actEndDateController.text,
        'actEndTime': actEndTimeController.text,
        'actAddress': actAddController.text,
        'actCost': actCostController.text,
        'actNotes': actNotesController.text,
        'actConf': actConfController.text,
        'actBudget': actBudgetController.text,
      });
    } catch (e) {
      errorMsg('Failed to save restaurant');
    }
  }





  return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (double.tryParse(widget.budget) != null)
                      Text(
                        'Total Budget: ${widget.currency} ${widget.budget}',
                        style: const TextStyle(
                          color: Color.fromARGB(255, 79, 150, 51),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      "Spent: ${widget.currency} ${totalSpent.toStringAsFixed(2)}",
                      style: const TextStyle(color: Color.fromARGB(255, 243, 40, 40), fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    if (double.tryParse(widget.budget) != null)
                      Text(
                        'Left: ${widget.currency} ${((double.tryParse(widget.budget) ?? 0.0) - totalSpent).toStringAsFixed(2)}',
                        style: TextStyle(
                          color: ((double.tryParse(widget.budget) ?? 0.0) - totalSpent) < 0
                              ? const Color.fromARGB(255, 243, 40, 40) // Red color if negative
                              : const Color.fromARGB(255, 79, 150, 51), // Green color if positive or zero
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: combinedList.length,
                        itemBuilder: (context, index) {
                          final entry = combinedList[index];
                          return ListTile(
                            title: Text(entry['name']),
                            subtitle: Text(entry['type']),
                            trailing: Text("${widget.currency} ${entry['cost'].toStringAsFixed(2)}"),
                          );
                        },
                      ),
                    ),
                  ],
                );