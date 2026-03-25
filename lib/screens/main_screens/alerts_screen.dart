import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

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
        iconTheme: IconThemeData(color: colorScheme.onSurface),
        title: Text(
          "Alerts & Notifications",
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildAlertCard(
            title: "Critical Moisture Level",
            subtitle:
                "Soil moisture in Zone A dropped below 30%. Immediate irrigation recommended.",
            time: "2 hours ago",
            icon: Icons.opacity,
            color: Colors.red,
          ),
          const SizedBox(height: 12),
          _buildAlertCard(
            title: "pH Imbalance Detected",
            subtitle:
                "Soil pH has risen to 7.8. Consider adding sulfur to lower alkalinity.",
            time: "5 hours ago",
            icon: Icons.science_outlined,
            color: Colors.orange,
          ),
          const SizedBox(height: 12),
          _buildAlertCard(
            title: "Heat Wave Warning",
            subtitle:
                "Temperatures expected to reach 38°C tomorrow. Protect sensitive seedlings.",
            time: "1 day ago",
            icon: Icons.wb_sunny_outlined,
            color: Colors.amber,
          ),
          const SizedBox(height: 12),
          _buildAlertCard(
            title: "Irrigation Completed",
            subtitle: "Scheduled irrigation for Zone B finished successfully.",
            time: "Yesterday",
            icon: Icons.check_circle_outline,
            color: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Builder(
      // ← This is the fix
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              // ignore: deprecated_member_use
              color: isDark ? Colors.grey.shade800 : color.withOpacity(0.15),
            ),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: isDark
                    // ignore: deprecated_member_use
                    ? Colors.black.withOpacity(0.3)
                    // ignore: deprecated_member_use
                    : Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      // ignore: deprecated_member_use
                      color: color.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Text(
                              time,
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
