import 'package:flutter/material.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          title: Text(
            "Smart Schedule",
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(30),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(30),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark ? Colors.grey[400] : Colors.grey,
                tabs: [
                  _buildTabHeader(Icons.opacity, "Irrigation"),
                  _buildTabHeader(Icons.eco_outlined, "Fertilizer"),
                  _buildTabHeader(Icons.bug_report_outlined, "Pesticide"),
                ],
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Upcoming Tasks",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Next 7 Days",
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildIrrigationTab(),
                  _buildFertilizerTab(),
                  _buildPesticideTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabHeader(IconData icon, String label) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // --- IRRIGATION TAB ---
  Widget _buildIrrigationTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTaskCard(
          title: "Tomorrow",
          subtitle: "45 mins duration",
          status: "Scheduled",
          statusColor: Colors.blue,
          accentColor: Colors.blue,
          icon: Icons.calendar_today,
        ),
        const SizedBox(height: 12),
        _buildTaskCard(
          title: "Today",
          subtitle: "Done • 45 mins",
          status: "Completed",
          statusColor: Colors.green,
          accentColor: Colors.green,
          icon: Icons.check_circle_outline,
          isCompleted: true,
        ),
      ],
    );
  }

  // --- FERTILIZER TAB ---
  Widget _buildFertilizerTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTaskCard(
          title: "NPK Application",
          subtitle: "DAP Fertilizer",
          extraInfo: "15 kg / acre",
          extraLabel: "Quantity",
          footer: "Recommended: Oct 12 - Oct 15",
          status: "Due Soon",
          statusColor: Colors.orange,
          accentColor: Colors.orange,
        ),
      ],
    );
  }

  // --- PESTICIDE TAB ---
  Widget _buildPesticideTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildTaskCard(
          title: "Aphid Prevention",
          subtitle: "Apply neem-based pesticide",
          extraInfo: "10 kg / acre",
          extraLabel: "Quantity",
          footer: "Recommended: Oct 17 - Oct 19",
          status: "Due Soon",
          statusColor: Colors.deepPurple,
          accentColor: Colors.deepPurple,
        ),
      ],
    );
  }

  Widget _buildTaskCard({
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required Color accentColor,
    String? extraInfo,
    String? extraLabel,
    String? footer,
    IconData? icon,
    bool isCompleted = false,
  }) {
    return Builder(
      // ← This is the fix
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final isDark = theme.brightness == Brightness.dark;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    // ignore: deprecated_member_use
                    ? Colors.black.withOpacity(0.4)
                    // ignore: deprecated_member_use
                    : Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Side Accent Bar
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                if (icon != null)
                                  Icon(
                                    icon,
                                    size: 18,
                                    color: isCompleted
                                        ? (isDark
                                              ? Colors.grey.shade600
                                              : Colors.grey)
                                        // ignore: deprecated_member_use
                                        : accentColor.withOpacity(0.8),
                                  ),
                                if (icon != null) const SizedBox(width: 8),
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                    letterSpacing: 0.2,
                                    color: isCompleted
                                        ? (isDark
                                              ? Colors.grey.shade400
                                              : Colors.grey)
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                // ignore: deprecated_member_use
                                color: statusColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                        if (extraInfo != null) ...[
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                extraLabel ?? "",
                                style: TextStyle(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                extraInfo,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (footer != null) ...[
                          const Divider(height: 28),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 14,
                                color: accentColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                footer,
                                style: TextStyle(
                                  color: accentColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
