import 'package:flutter/material.dart';

import 'AppColors.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          "Your Statistics",
          style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.textGrey.withOpacity(0.3)),
            ),
            child: Row(
              children: const [
                Text("This Week", style: TextStyle(color: AppColors.textWhite, fontSize: 12)),
                SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down, color: AppColors.primaryRed, size: 16)
              ],
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TOTAL CALORIES BURNED (HERO SECTION)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryRed.withOpacity(0.8), AppColors.primaryRed],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Total Calories Burned",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        "14,200",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.trending_up, color: AppColors.accentYellow, size: 16),
                            SizedBox(width: 4),
                            Text(
                              "+12%",
                              style: TextStyle(color: AppColors.accentYellow, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Kcal",
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. ACTIVITY CHART (Custom Built)
            _buildSectionHeader("Weekly Activity"),
            const SizedBox(height: 15),
            _buildCustomBarChart(),

            const SizedBox(height: 30),

            // 3. BMI & METRICS
            _buildSectionHeader("Health Overview"),
            const SizedBox(height: 15),
            _buildBMISection(),
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    icon: Icons.monitor_heart_outlined,
                    label: "Heart Rate",
                    value: "78",
                    unit: "bpm",
                    color: AppColors.primaryRed,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildMetricCard(
                    icon: Icons.timer_outlined,
                    label: "Avg Time",
                    value: "55",
                    unit: "min",
                    color: AppColors.accentYellow,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textGrey,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  // A Custom Bar Chart Widget (No external packages needed)
  Widget _buildCustomBarChart() {
    final List<Map<String, dynamic>> data = [
      {"day": "M", "pct": 0.6},
      {"day": "T", "pct": 0.8},
      {"day": "W", "pct": 0.4},
      {"day": "T", "pct": 0.9}, // Peak day
      {"day": "F", "pct": 0.7},
      {"day": "S", "pct": 0.3},
      {"day": "S", "pct": 0.5},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((entry) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 12,
                height: 150 * (entry["pct"] as double), // Dynamic height
                decoration: BoxDecoration(
                  color: entry["pct"] > 0.8 ? AppColors.accentYellow : AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                entry["day"],
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBMISection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.textGrey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Current BMI",
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "22.5",
                    style: TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Normal Weight",
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // BMI Bar
          Stack(
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(child: Container(decoration: const BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.horizontal(left: Radius.circular(4))))),
                    Expanded(child: Container(color: Colors.green)),
                    Expanded(child: Container(color: Colors.orange)),
                    Expanded(child: Container(decoration: const BoxDecoration(color: Colors.red, borderRadius: BorderRadius.horizontal(right: Radius.circular(4))))),
                  ],
                ),
              ),
              // Indicator dot (Positioned at approx 22.5 bmi range)
              Positioned(
                left: 120, // Approx position
                top: -3,
                bottom: -3,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.textWhite,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.cardSurface, width: 3),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            "$unit $label",
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}