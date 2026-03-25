import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cropcare_app/screens/farm/farm_setup1.dart';
import 'package:cropcare_app/screens/farm/farm_setup2.dart';
import 'package:cropcare_app/Devices/Device1.dart';
import 'package:cropcare_app/crop_controller.dart';
import 'package:provider/provider.dart';

final List<Device> connectedSensors = [
  Device(name: "Zone A Sensor", location: "Wheat Field"),
  Device(name: "Zone B Sensor", location: "Wheat Field"),
];

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> {
  List<Map<String, dynamic>> crops = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCrops();
  }

  Future<void> fetchCrops() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => isLoading = false);
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('crops')
          .orderBy('createdAt', descending: true)
          .get();

      final List<Map<String, dynamic>> loadedCrops = snapshot.docs.map((doc) {
        final data = doc.data();

        DateTime sowingDate;
        try {
          sowingDate = (data['sowingDate'] as Timestamp).toDate();
        } catch (e) {
          sowingDate = DateTime.now();
        }

        return {
          "id": doc.id,
          "cropName": data['cropName'] ?? "Unknown",
          "area": "${data['acres'] ?? 1} Acres",
          "date": "${sowingDate.day}/${sowingDate.month}/${sowingDate.year}",
          "location": data['locationName'] ?? "Unknown",
          "status": "Active",
        };
      }).toList();

      setState(() {
        crops = loadedCrops;
        isLoading = false;
      });
    } catch (e) {
      // ignore: avoid_print
      print("Error loading crops: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final selectedIndex = context.watch<SelectedCropProvider>().selectedIndex;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "My Crops",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "${crops.length} Total",
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FarmSetup1Page()),
          );
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : crops.isEmpty
                ? Center(
                    child: Text(
                      "No crops added yet",
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 16,
                      ),
                    ),
                  )
                : Column(
                    children: List.generate(crops.length, (index) {
                      final crop = crops[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildCropCard(
                          context,
                          index: index,
                          selectedIndex: selectedIndex,
                          cropId: crop['id'],
                          cropName: crop['cropName'],
                          area: crop['area'],
                          date: crop['date'],
                          location: crop['location'],
                          status: crop['status'],
                          statusColor: Colors.green,
                        ),
                      );
                    }),
                  ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCropCard(
    BuildContext context, {
    required int index,
    required int selectedIndex,
    required String cropId,
    required String cropName,
    required String area,
    required String date,
    required String location,
    required String status,
    required Color statusColor,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selectedIndex == index
              ? Colors.green
              : (isDark ? Colors.grey.shade800 : Colors.grey.shade200),
          width: selectedIndex == index ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                // ignore: deprecated_member_use
                ? Colors.black.withOpacity(0.4)
                // ignore: deprecated_member_use
                : Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Image Section
          Stack(
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  image: DecorationImage(
                    image: AssetImage(getCropImage(cropName)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // 🌑 Gradient Overlay
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    // ignore: deprecated_member_use
                    colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  ),
                ),
              ),

              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 12,
                left: 12,
                child: Text(
                  cropName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          // Info Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _infoTile(Icons.landscape_outlined, "Area", area),
                    ),
                    Expanded(
                      child: _infoTile(
                        Icons.calendar_today_outlined,
                        "Sown Date",
                        date,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Connected Devices
                Text(
                  "Connected Devices (${connectedSensors.length})",
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),

                ...connectedSensors.map(
                  (sensor) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                Device1(selectedDevice: sensor),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey.shade900 : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              sensor.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Add Another Device Button
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.blue),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                FarmSetupPage2(cropId: cropId),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18, color: Colors.blue),
                      label: const Text(
                        "Add Device",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),

                const Divider(height: 30),

                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.green),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        location,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        Provider.of<SelectedCropProvider>(
                          context,
                          listen: false,
                        ).setCrop(index);

                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(user.uid)
                              .update({"selectedCropIndex": index});
                        }
                      },
                      child: Text(
                        selectedIndex == index ? "Selected ✓" : "View",
                        style: TextStyle(
                          color: selectedIndex == index
                              ? Colors.green
                              : Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String getCropImage(String cropName) {
  final crop = cropName.trim().toLowerCase();
  switch (crop) {
    case "wheat":
      return "images/Wheat.jpg";
    case "rice":
      return "images/Rice.jpg";
    case "sugarcane":
      return "images/Sugarcane.jpg";
    case "cotton":
      return "images/Cotton.jpg";
    case "maize":
    case "corn":
      return "images/Maize.jpg";
    case "barley":
      return "images/Barley.jpg";
    case "mustard":
      return "images/Mustard.jpg";
    case "gram":
      return "images/Gram.jpg";
    case "lentil":
      return "images/Lentil.jpg";
    case "bajra":
      return "images/Bajra.jpg";
    case "potato":
      return "images/Potato.jpg";
    case "tomato":
      return "images/Tomato.jpg";
    default:
      return "images/Default.png";
  }
}
