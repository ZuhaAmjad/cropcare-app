import 'package:flutter/material.dart';
import 'package:cropcare_app/screens/main_screens/dashboard_screen.dart';
import 'package:cropcare_app/step_circle.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'farm_setup2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cropcare_app/services/location.dart';

class FarmSetupPage3 extends StatefulWidget {
  final String cropId;
  const FarmSetupPage3({super.key, required this.cropId});

  @override
  State<FarmSetupPage3> createState() => _FarmSetupPage3State();
}

class _FarmSetupPage3State extends State<FarmSetupPage3> {
  final MapController _mapController = MapController();
  latlong.LatLng? selectedLocation;

  // Logic to grab the device's current GPS position
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enable location services in your settings."),
        ),
      );
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Location permissions are denied")),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Permissions are permanently denied. Please enable them in settings.",
          ),
        ),
      );
      return;
    }

    // Get position
    Position position = await Geolocator.getCurrentPosition(
      // ignore: deprecated_member_use
      desiredAccuracy: LocationAccuracy.high,
    );

    if (!mounted) return;

    setState(() {
      selectedLocation = latlong.LatLng(position.latitude, position.longitude);
    });

    // Animate map to current location
    _mapController.move(selectedLocation!, 15.0);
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
                const Text(
                  'Farm Setup',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StepCircle(number: "1", label: "Details"),
                    StepCircle(number: "2", label: "Sensors"),
                    StepCircle(number: "3", label: "Location", active: true),
                  ],
                ),
                const SizedBox(height: 30),
                const Center(
                  child: Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Farm Location',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
                const Center(
                  child: Text(
                    'Pin your farm on the map',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 30),

                /// MAP SECTION
                Container(
                  height: 250, // Slightly taller for better UX
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: const latlong.LatLng(
                          30.3753,
                          69.3451,
                        ), // Default center (e.g., Pakistan)
                        initialZoom: 5,
                        onTap: (tapPosition, point) {
                          setState(() {
                            selectedLocation = point;
                          });
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.cropcare.app',
                        ),
                        if (selectedLocation != null)
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: selectedLocation!,
                                width: 40,
                                height: 40,
                                child: const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 40,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Current Location Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _getCurrentLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text("Use Current Location"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Color.fromRGBO(34, 139, 34, 1.0),
                      side: const BorderSide(
                        color: Color.fromRGBO(34, 139, 34, 1.0),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Navigation Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FarmSetupPage2(cropId: widget.cropId),
                          ),
                        ),
                        child: const Text("Back"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (selectedLocation == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please select your farm location on the map",
                                ),
                              ),
                            );
                            return;
                          }

                          try {
                            User? user = FirebaseAuth.instance.currentUser;

                            if (user == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("User not logged in"),
                                ),
                              );
                              return;
                            }

                            String uid = user.uid;
                            String placeName = await LocationService()
                                .getPlaceName(
                                  selectedLocation!.latitude,
                                  selectedLocation!.longitude,
                                );

                            // 🔥 SAVE LOCATION TO FIREBASE
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(uid)
                                .collection('crops')
                                .doc(widget.cropId)
                                .update({
                                  'latitude': selectedLocation!.latitude,
                                  'longitude': selectedLocation!.longitude,
                                  'locationName': placeName,
                                });

                            // ✅ GO TO DASHBOARD
                            Navigator.pushAndRemoveUntil(
                              // ignore: use_build_context_synchronously
                              context,
                              MaterialPageRoute(
                                builder: (context) => DashboardScreen(
                                  farmLat: selectedLocation!.latitude,
                                  farmLon: selectedLocation!.longitude,
                                ),
                              ),
                              (route) => false,
                            );
                          } catch (e) {
                            // ignore: use_build_context_synchronously
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Error: $e")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromRGBO(
                            34,
                            139,
                            34,
                            1.0,
                          ), // Your signature green
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Finish Setup"),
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
