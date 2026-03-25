import 'package:flutter/material.dart';
import 'package:cropcare_app/screens/main_screens/dashboard_screen.dart';
import 'package:cropcare_app/screens/main_screens/live_data_screen.dart';
import 'package:cropcare_app/screens/main_screens/crops_data_screen.dart';
import 'package:cropcare_app/screens/main_screens/schedule_plan_screen.dart';
import 'package:cropcare_app/screens/main_screens/settings_screen.dart';

class NavigationBar extends StatefulWidget {
  const NavigationBar({super.key});

  @override
  State<NavigationBar> createState() => _NavigationBarState();
}

class _NavigationBarState extends State<NavigationBar> {
  int _selectedIndex = 0; // Tracks which tab is active

  // List of the screens we want to switch between
  final List<Widget> screens = [
    const HomeScreen(farmLat: 0.0, farmLon: 0.0), // Index 0
    livedatascreen(), // Index 1
    CropsScreen(), // Index 2 // Index 3
    PlanScreen(),
    SettingsScreen(), // Index 4 (Added!)
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 👈 important
      backgroundColor: Colors.white,
      body: SafeArea(child: screens[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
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
            label: "settings",
          ),
        ],
      ),
    );
  }
}
