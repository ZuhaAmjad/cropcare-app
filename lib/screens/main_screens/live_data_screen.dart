import 'dart:async';
import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:cropcare_app/Devices/Device1.dart';
import 'package:flutter/material.dart';

// ignore: camel_case_types
class livedatascreen extends StatefulWidget {
  const livedatascreen({super.key});

  @override
  State<livedatascreen> createState() => _livedatascreenState();
}

// ignore: camel_case_types
class _livedatascreenState extends State<livedatascreen> {
  // Sensor variables
  double moisture = 62.0;
  double temperature = 24.5;
  double ph = 6.5;
  double npk = 45.0;
  double ec = 1.2;

  // Device Selection
  bool isExpanded = false;
  late Device selectedDevice;

  final List<Device> myDevices = [
    Device(name: "Zone A Sensor", location: "Wheat Field"),
    Device(name: "Zone B Sensor", location: "Wheat Field"),
    Device(name: "Main Sensor", location: "Corn Field"),
  ];

  Timer? _timer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    selectedDevice = myDevices[0];
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      _simulateData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _simulateData() {
    if (!mounted) return;
    setState(() {
      moisture = (moisture + (_random.nextDouble() * 2 - 1)).clamp(0, 100);
      temperature = (temperature + (_random.nextDouble() * 0.4 - 0.2)).clamp(
        15,
        45,
      );
      ph = (ph + (_random.nextDouble() * 0.1 - 0.05)).clamp(0, 14);
      npk = (npk + (_random.nextInt(3) - 1)).clamp(0, 500);
      ec = (ec + (_random.nextDouble() * 0.02 - 0.01)).clamp(0, 5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // ignore: unused_local_variable
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "live_monitor".tr(), // ← Translated
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      body: Column(
        children: [
          // Device Selector
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildDeviceSelector(),
                if (isExpanded) _buildDeviceList(),
              ],
            ),
          ),

          // Sensor Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.08,
                children: [
                  _buildSensorCard(
                    "soil_moisture".tr(),
                    moisture.toStringAsFixed(1),
                    "%",
                    Icons.water_drop_outlined,
                    Colors.blue,
                    "normal".tr(),
                    Colors.green,
                  ),
                  _buildSensorCard(
                    "temperature".tr(),
                    temperature.toStringAsFixed(1),
                    "°C",
                    Icons.thermostat,
                    Colors.orange,
                    "normal".tr(),
                    Colors.green,
                  ),
                  _buildSensorCard(
                    "soil_ph".tr(),
                    ph.toStringAsFixed(1),
                    "pH",
                    Icons.science_outlined,
                    Colors.purple,
                    "normal".tr(),
                    Colors.green,
                  ),
                  _buildSensorCard(
                    "npk".tr(),
                    npk.toStringAsFixed(0),
                    "mg/kg",
                    Icons.eco_outlined,
                    Colors.green,
                    "critical".tr(),
                    Colors.red,
                    isCritical: true,
                  ),
                  _buildSensorCard(
                    "ec".tr(),
                    ec.toStringAsFixed(1),
                    "dS/m",
                    Icons.flash_on_outlined,
                    Colors.deepPurple,
                    "normal".tr(),
                    Colors.green,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Device Selector (Blue Box)
  Widget _buildDeviceSelector() {
    return GestureDetector(
      onTap: () => setState(() => isExpanded = !isExpanded),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1D61FF),
          borderRadius: isExpanded
              ? const BorderRadius.vertical(top: Radius.circular(16))
              : BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Colors.white24,
              child: Icon(Icons.bolt, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "selected_device".tr(), // ← Translated
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  selectedDevice.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  selectedDevice.location,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                "online".tr(), // ← Translated
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }

  // Device List (Dropdown)
  Widget _buildDeviceList() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: isDark
                // ignore: deprecated_member_use
                ? Colors.black.withOpacity(0.4)
                // ignore: deprecated_member_use
                : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ...myDevices.map((device) {
            bool isThisSelected = selectedDevice.name == device.name;
            return ListTile(
              leading: Icon(
                Icons.circle,
                size: 10,
                color: isThisSelected
                    ? Colors.green
                    : (isDark ? Colors.grey.shade600 : Colors.grey.shade300),
              ),
              title: Text(
                device.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                device.location,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: isThisSelected
                  ? const Icon(Icons.check_circle, size: 20, color: Colors.blue)
                  : null,
              onTap: () {
                setState(() {
                  selectedDevice = device;
                  isExpanded = false;
                });
              },
            );
          }),

          const Divider(height: 1),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        Device1(selectedDevice: selectedDevice),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Text(
                  "view_details_graphs".tr(), // ← Translated
                  style: const TextStyle(
                    color: Color(0xFF1D61FF),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Sensor Card
  Widget _buildSensorCard(
    String title,
    String value,
    String unit,
    IconData icon,
    Color iconColor,
    String status,
    Color statusColor, {
    bool isCritical = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    Color cardBg = isDark
        ? colorScheme.surface
        : (isCritical ? Colors.red.shade50 : Colors.grey.shade50);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: TextStyle(
                      fontSize: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
