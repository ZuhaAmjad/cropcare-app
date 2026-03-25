import 'package:flutter/material.dart';
import 'farm_setup3.dart';
import 'package:cropcare_app/step_circle.dart';
import 'farm_setup1.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FarmSetupPage2 extends StatefulWidget {
  final String cropId;
  const FarmSetupPage2({super.key, required this.cropId});

  @override
  State<FarmSetupPage2> createState() => _FarmSetupPage2State();
}

class _FarmSetupPage2State extends State<FarmSetupPage2> {
  final TextEditingController deviceNameController = TextEditingController();
  final TextEditingController deviceIdController = TextEditingController();

  Future<void> saveDevice() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final deviceName = deviceNameController.text.trim();
    final deviceId = deviceIdController.text.trim();

    if (deviceName.isEmpty || deviceId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('crops')
        .doc(widget.cropId)
        .collection('devices')
        .add({
          "deviceName": deviceName,
          "deviceId": deviceId,
          "createdAt": Timestamp.now(),
        });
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

                const SizedBox(height: 12),

                /// Step Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    StepCircle(number: "1", label: "Details"),
                    StepCircle(number: "2", label: "Sensors", active: true),
                    StepCircle(number: "3", label: "Location"),
                  ],
                ),

                const SizedBox(height: 15),

                /// Icon
                const Center(
                  child: Icon(Icons.wifi, color: Colors.blue, size: 40),
                ),

                const SizedBox(height: 15),

                /// Heading
                const Center(
                  child: Text(
                    'Connect Sensors',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 6),

                const Center(
                  child: Text(
                    'Link your IoT device',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 15),

                /// Device ID
                TextField(
                  controller: deviceNameController,
                  decoration: InputDecoration(
                    labelText: 'Device Name',
                    hintText: 'Enter device name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: deviceIdController,
                  decoration: InputDecoration(
                    labelText: 'Device ID',
                    hintText: 'Enter ESP32 Serial Number',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                /// Sensor Chips
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(232, 245, 233, 1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "1. Enter your microcontroller's serial number to link it with the app. Once connected, you can monitor real-time data from your farm.",
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                /// Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FarmSetup1Page(),
                            ),
                          );
                        },
                        child: const Text("Back"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          await saveDevice();

                          Navigator.pushReplacement(
                            // ignore: use_build_context_synchronously
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  FarmSetupPage3(cropId: widget.cropId),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromRGBO(34, 139, 34, 1.0),
                        ),
                        child: const Text(
                          "Next Step",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
