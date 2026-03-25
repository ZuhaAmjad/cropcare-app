import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:cropcare_app/screens/main_screens/alerts_screen.dart';
import 'package:cropcare_app/screens/main_screens/live_data_screen.dart';
import 'package:cropcare_app/screens/main_screens/settings_screen.dart';
import 'package:cropcare_app/screens/main_screens/crops_data_screen.dart';
import 'package:cropcare_app/screens/main_screens/schedule_plan_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cropcare_app/Services/recomendation_engine.dart';
import 'package:cropcare_app/Services/weather.dart';
import 'package:provider/provider.dart';
import 'package:cropcare_app/crop_controller.dart';

class DashboardScreen extends StatefulWidget {
  final double farmLat;
  final double farmLon;

  const DashboardScreen({
    super.key,
    required this.farmLat,
    required this.farmLon,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(farmLat: widget.farmLat, farmLon: widget.farmLon),
      const livedatascreen(),
      const CropsScreen(),
      const PlanScreen(),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.cardColor,
        currentIndex: _currentIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: isDark ? Colors.grey[400] : Colors.grey,
        elevation: 8,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            label: "Live",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.eco_outlined),
            label: "Crops",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: "Plan",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  final double farmLat;
  final double farmLon;

  const HomeScreen({super.key, required this.farmLat, required this.farmLon});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String cropName = "Wheat";
  int daysSinceSowing = 0;
  String locationName = "Loading location...";
  List<Map<String, dynamic>> smartSchedule = [];
  List<Map<String, dynamic>> crops = [];
  bool isLoadingSchedule = true;
  bool isLoading = true;
  String? alertMessage;
  int? lastLoadedIndex;
  bool _isLoadingData = false;

  Future<void> loadData() async {
    if (_isLoadingData) return;

    _isLoadingData = true;
    setState(() => isLoadingSchedule = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('crops')
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isEmpty) {
        setState(() => isLoadingSchedule = false);
        return;
      }

      final selectedCropIndex = Provider.of<SelectedCropProvider>(
        // ignore: use_build_context_synchronously
        context,
        listen: false,
      ).selectedIndex;

      if (selectedCropIndex >= snapshot.docs.length) {
        setState(() => isLoadingSchedule = false);
        return;
      }

      final data = snapshot.docs[selectedCropIndex].data();

      final String fetchedCrop = data['cropName'] ?? "Wheat";

      DateTime sowingDate;
      try {
        sowingDate = (data['sowingDate'] as Timestamp).toDate();
      } catch (e) {
        sowingDate = DateTime.now();
      }

      final int calculatedDays = DateTime.now().difference(sowingDate).inDays;

      WeatherModel weather;

      try {
        final weatherFromService = await WeatherService.getWeather(
          widget.farmLat,
          widget.farmLon,
        );

        weather = WeatherModel(
          tempC: weatherFromService.tempC,
          humidity: weatherFromService.humidity,
          rainProbability: weatherFromService.rainProbability,
          condition: weatherFromService.condition,
          forecastRain: weatherFromService.forecastRain,
          forecastDays: weatherFromService.forecastDays,
        );
      } catch (e) {
        weather = WeatherModel(
          tempC: 30,
          humidity: 50,
          rainProbability: 0,
          condition: "Unavailable",
          forecastRain: [],
          forecastDays: [],
        );

        alertMessage = "Weather data unavailable";
      }

      final result = RecommendationEngine.getFullSchedule(
        cropName: fetchedCrop,
        acres: (data['acres'] ?? 1).toDouble(),
        sowingDate: sowingDate,
        weather: weather,
      );

      final scheduleList = result.map((item) {
        return {
          "task": item.title,
          "details": "${item.description} (${item.quantity})",
          "time": item.timing,
          "note": item.extraInfo,
          "type": item.color == Colors.red
              ? "critical"
              : item.color == Colors.orange
              ? "warning"
              : "normal",
        };
      }).toList();

      setState(() {
        cropName = fetchedCrop;
        daysSinceSowing = calculatedDays;
        smartSchedule = scheduleList;
        isLoadingSchedule = false;
      });
    } catch (e) {
      setState(() {
        smartSchedule = [
          {
            "task": "Unable to load schedule",
            "details": "Please check internet",
            "time": "Now",
            "note": "Fallback",
            "type": "warning",
          },
        ];
        isLoadingSchedule = false;
      });
    } finally {
      _isLoadingData = false;
    }
  }

  Widget safeWeatherWidget() {
    try {
      return WeatherForecastCard(lat: widget.farmLat, lon: widget.farmLon);
    } catch (e) {
      return Container(
        padding: EdgeInsets.all(12),
        child: Text("Weather unavailable", style: TextStyle(color: Colors.red)),
      );
    }
  }

  Future<void> fetchLocationName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final selectedCropIndex = Provider.of<SelectedCropProvider>(
        context,
        listen: false,
      ).selectedIndex;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('crops')
          .orderBy('createdAt', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty &&
          selectedCropIndex < snapshot.docs.length) {
        final doc = snapshot.docs[selectedCropIndex];

        setState(() {
          locationName = doc['locationName'] ?? "Unknown location";
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print("Error fetching location: $e");
    }
  }

  Future<void> loadCrops() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('crops')
        .orderBy('createdAt', descending: true)
        .get();

    setState(() {
      crops = snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    fetchLocationName();
    Future.microtask(() async {
      await loadCrops();
      await loadData();
      await fetchLocationName();

      Provider.of<SelectedCropProvider>(
        // ignore: use_build_context_synchronously
        context,
        listen: false,
      ).loadFromFirestore();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final selectedIndex = Provider.of<SelectedCropProvider>(
      context,
    ).selectedIndex;

    if (lastLoadedIndex != selectedIndex) {
      lastLoadedIndex = selectedIndex;

      Future.microtask(() async {
        await loadData();
        await fetchLocationName();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // ignore: unused_local_variable
    final selectedCropIndex = context
        .watch<SelectedCropProvider>()
        .selectedIndex;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: colorScheme.onSurface),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AlertsScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🌿 My Farm Header Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color.fromRGBO(34, 139, 34, 1.0),
                    Color.fromRGBO(60, 179, 113, 1.0),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "My Farm 🌾".tr(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          locationName,
                          style: const TextStyle(color: Colors.white70),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      // ignore: deprecated_member_use
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "$cropName (Day $daysSinceSowing)",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Weather Card
            safeWeatherWidget(),

            const SizedBox(height: 20),

            // Recent Alerts
            Text(
              "Recent Alerts".tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),

            buildAlertTile(
              icon: Icons.error_outline,
              iconColor: Colors.red,
              title: "Low pH Levels".tr(),
              subtitle: "Zone A".tr(),
              tag: "Critical".tr(),
              time: "2h ago".tr(),
              tagBg: Colors.red,
            ),

            const SizedBox(height: 10),

            buildAlertTile(
              icon: Icons.wb_sunny_outlined,
              iconColor: Colors.orange,
              title: "Heat Wave Warning".tr(),
              subtitle: "Temp reaching 38°C".tr(),
              tag: "Warning".tr(),
              time: "1 day ago".tr(),
              tagBg: Colors.orange,
            ),

            const SizedBox(height: 20),

            // Schedule Calendar Header
            Row(
              children: [
                Icon(Icons.calendar_month, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  "Schedule Calendar".tr(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Schedule Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        // ignore: deprecated_member_use
                        ? Colors.black.withOpacity(0.4)
                        // ignore: deprecated_member_use
                        : Colors.grey.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔽 Schedule List
                  isLoadingSchedule
                      ? const Center(child: CircularProgressIndicator())
                      : Column(
                          children: smartSchedule.map((item) {
                            Color color = item['type'] == "critical"
                                ? Colors.red
                                : item['type'] == "warning"
                                ? Colors.orange
                                : Colors.green;

                            IconData icon = item['type'] == "critical"
                                ? Icons.warning
                                : item['type'] == "warning"
                                ? Icons.error_outline
                                : Icons.check_circle;

                            return _buildScheduleRow(
                              task: item['task'] ?? "",
                              details: item['details'] ?? "",
                              timeLeft: item['time'] ?? "",
                              icon: icon,
                              color: color,
                              note: item['note'],
                            );
                          }).toList(),
                        ),

                  const SizedBox(height: 20),

                  // 🌱 Section Divider
                  // ignore: deprecated_member_use
                  Divider(thickness: 1, color: Colors.grey.withOpacity(0.2)),

                  const SizedBox(height: 16),

                  // 🌱 Title
                  Row(
                    children: [
                      Icon(Icons.eco, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        "Season Recommendations".tr(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // 🌱 Cards
                  SizedBox(
                    height: 130,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: RecommendationEngine.getSeasonRecommendations(
                        cropName,
                      ).length,
                      itemBuilder: (context, index) {
                        final rec =
                            RecommendationEngine.getSeasonRecommendations(
                              cropName,
                            )[index];

                        return _buildSeasonCard(
                          title: rec.title.tr(),
                          detail: rec.description.tr(),
                          icon: rec.icon,
                          color: Colors.green,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleRow({
    required String task,
    required String details,
    required String timeLeft,
    required IconData icon,
    required Color color,
    String? note,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    // ignore: deprecated_member_use
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                    boxShadow: [
                      // ignore: deprecated_member_use
                      BoxShadow(color: color.withOpacity(0.3), blurRadius: 6),
                    ],
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        task,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        timeLeft,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    details,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  if (note != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      // ignore: prefer_interpolation_to_compose_strings
                      "info".tr() + ": $note",
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Divider(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonCard({
    required String title,
    required String detail,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          // ignore: deprecated_member_use
          colors: [color.withOpacity(0.08), theme.cardColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        // ignore: deprecated_member_use
        border: Border.all(color: color.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔽 Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),

          const SizedBox(height: 10),

          // 🔽 Title
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 6),

          // 🔽 Description
          Expanded(
            child: Text(
              detail,
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.3,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildAlertTile({
  required IconData icon,
  required Color iconColor,
  required String title,
  required String subtitle,
  required String tag,
  required Color tagBg,
  required String time,
}) {
  return Builder(
    builder: (context) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border.all(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: tagBg.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tag,
                style: TextStyle(
                  color: tagBg,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
