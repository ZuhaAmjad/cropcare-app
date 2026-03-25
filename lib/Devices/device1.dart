import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class Device {
  final String name;
  final String location;
  Device({required this.name, required this.location});
}

class Device1 extends StatefulWidget {
  final Device selectedDevice;
  const Device1({super.key, required this.selectedDevice});

  @override
  State<Device1> createState() => _StateDevice1();
}

class _StateDevice1 extends State<Device1> {
  String selectedMetric = "Moisture";
  String selectedTime = "7D";

  Timer? _timer;
  final Random _random = Random();
  List<FlSpot> currentSpots = [];

  @override
  void initState() {
    super.initState();
    _generateNewData();
    _timer = Timer.periodic(const Duration(minutes: 10), (timer) {
      if (mounted) _generateNewData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _generateNewData() {
    setState(() {
      int count = selectedTime == "7D" ? 7 : (selectedTime == "1M" ? 10 : 15);

      double base = 50;
      if (selectedMetric == "Temp") base = 25;
      if (selectedMetric == "pH") base = 6.5;
      if (selectedMetric == "NPK") base = 45;

      currentSpots = List.generate(count, (i) {
        double randomVar = _random.nextDouble() * 20;
        return FlSpot(i.toDouble(), base + randomVar);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        title: Text(
          "${widget.selectedDevice.name} Statistics",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            // Metric Selector Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ["Moisture", "Temp", "pH", "NPK", "EC"].map((m) {
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedMetric = m);
                      _generateNewData();
                    },
                    child: _buildMetricChip(m, isActive: selectedMetric == m),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Main Chart Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        // ignore: deprecated_member_use
                        ? Colors.black.withOpacity(0.3)
                        // ignore: deprecated_member_use
                        : Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$selectedMetric Trends",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Row(
                        children: ["7D", "1M", "3M"].map((t) {
                          return GestureDetector(
                            onTap: () {
                              setState(() => selectedTime = t);
                              _generateNewData();
                            },
                            child: _buildTimeFilter(
                              t,
                              isActive: selectedTime == t,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(height: 200, child: _buildChart()),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    "AVG $selectedMetric",
                    "${currentSpots.isNotEmpty ? currentSpots.first.y.toStringAsFixed(1) : '0'}${_getUnit()}",
                    "Weekly Range",
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    "Current Status",
                    "${currentSpots.isNotEmpty ? currentSpots.last.y.toStringAsFixed(1) : '0'}${_getUnit()}",
                    "Stable",
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  String _getUnit() {
    if (selectedMetric == "Moisture") return "%";
    if (selectedMetric == "Temp") return "°C";
    if (selectedMetric == "pH") return " pH";
    return "";
  }

  // Chart Builder
  Widget _buildChart() {
    double maxY = 100;
    if (selectedMetric == "pH") maxY = 14;
    if (selectedMetric == "Temp") maxY = 50;
    if (selectedMetric == "NPK") maxY = 500;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (selectedTime == "7D") {
                  const days = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
                  if (value.toInt() >= 0 && value.toInt() < 7) {
                    return Text(
                      days[value.toInt()],
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    );
                  }
                }
                return Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: currentSpots,
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  // ignore: deprecated_member_use
                  Colors.green.withOpacity(0.25),
                  // ignore: deprecated_member_use
                  Colors.green.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Metric Chip
  Widget _buildMetricChip(String label, {bool isActive = false}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green
            : (theme.brightness == Brightness.dark
                  ? Colors.grey.shade800
                  : Colors.grey.shade100),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Time Filter
  Widget _buildTimeFilter(String label, {bool isActive = false}) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.green : colorScheme.onSurfaceVariant,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
    );
  }

  // Summary Card
  Widget _buildSummaryCard(
    String title,
    String value,
    String subtitle,
    Color color,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: isDark ? Colors.grey.shade900 : color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
