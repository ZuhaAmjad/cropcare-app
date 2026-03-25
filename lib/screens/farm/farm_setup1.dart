import 'package:flutter/material.dart';
import 'farm_setup2.dart';
import 'package:cropcare_app/step_circle.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// Remove the underscores if you move this to a separate file
// so you can call them from your main page.

class FarmSetup1Page extends StatefulWidget {
  const FarmSetup1Page({super.key});

  @override
  State<FarmSetup1Page> createState() => _FarmSetup1PageState();
}

class _FarmSetup1PageState extends State<FarmSetup1Page> {
  String? selectedCrop;
  final TextEditingController acresController = TextEditingController();
  bool isLoading = false;
  final TextEditingController _dateController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  @override
  void dispose() {
    _dateController.dispose();
    acresController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    // 2. Capture the date from the picker
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    // 3. If the user didn't hit 'cancel', update the UI
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        // Format the date for the user to see
        _dateController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  void _saveFarmData() async {
    if (selectedCrop == null ||
        acresController.text.isEmpty ||
        _dateController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => isLoading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));
        return;
      }

      String uid = user.uid;

      DocumentReference cropRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('crops')
          .add({
            'cropName': selectedCrop,
            'acres': double.parse(acresController.text),
            'sowingDate': Timestamp.fromDate(selectedDate),
            'createdAt': Timestamp.now(),
          });

      String cropId = cropRef.id;

      // ✅ Move to next screen
      Navigator.pushReplacement(
        // ignore: use_build_context_synchronously
        context,
        MaterialPageRoute(builder: (context) => FarmSetupPage2(cropId: cropId)),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title
                const Text(
                  'Farm Setup',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    StepCircle(number: "1", label: "Details", active: true),
                    StepCircle(number: "2", label: "Sensors"),
                    StepCircle(number: "3", label: "Location"),
                  ],
                ),

                /// Steps
                const SizedBox(height: 30),

                /// Icon
                Center(
                  child: Icon(
                    Icons.eco,
                    color: Color.fromRGBO(34, 139, 34, 1.0),
                    size: 40,
                  ),
                ),

                const SizedBox(height: 16),

                /// Heading
                const Center(
                  child: Text(
                    'Crop Details',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 6),

                const Center(
                  child: Text(
                    'Tell us what you are growing',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 30),

                /// Crop Type
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Crop Type',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Wheat', child: Text('Wheat')),
                    DropdownMenuItem(value: 'Rice', child: Text('Rice')),
                    DropdownMenuItem(
                      value: 'Sugarcane',
                      child: Text('Sugarcane'),
                    ),
                    DropdownMenuItem(value: 'Cotton', child: Text('Cotton')),
                    DropdownMenuItem(value: 'Maize', child: Text('Maize')),
                    DropdownMenuItem(value: 'Barley', child: Text('Barley')),
                    DropdownMenuItem(value: 'Mustard', child: Text('Mustard')),
                    DropdownMenuItem(value: 'Gram', child: Text('Gram')),
                    DropdownMenuItem(value: 'Lentil', child: Text('Lentil')),
                    DropdownMenuItem(value: 'Bajra', child: Text('Bajra')),
                    DropdownMenuItem(value: 'Potato', child: Text('Potato')),
                    DropdownMenuItem(value: 'Tomato', child: Text('Tomato')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCrop = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                /// Farm Area
                TextField(
                  controller: acresController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Farm Area (Acres)',
                    hintText: 'e.g. 5.5',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// Sowing Date
                TextField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: 'Sowing Date',
                    hintText: 'Select sowing date',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    prefixIcon: const Icon(Icons.calendar_today),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: const Color.fromRGBO(34, 139, 34, 1.0),
                      ),
                    ),
                  ),
                  readOnly: true,
                  onTap: () {
                    _selectDate();
                  },
                ),

                const SizedBox(height: 30),

                /// Next Step Button
                isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _saveFarmData,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromRGBO(34, 139, 34, 1.0),
                          ),
                          child: const Text(
                            'Next Step',
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
