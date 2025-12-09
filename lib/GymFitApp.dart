import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'AppColors.dart';
import 'DietPlanScreen.dart';
import 'ProfileScreen.dart';
import 'SubscriptionScreen.dart';

import 'BmiCalculatorScreen.dart';
import 'WorkoutPlanScreen.dart';

// --- NEW PLACEHOLDER SCREENS ---




void main() {
  runApp(const GymFitApp());
}

class GymFitApp extends StatelessWidget {
  const GymFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GymFit Member',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primaryRed,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const MemberHomeScreen(),
    );
  }
}

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({super.key});

  @override
  State<MemberHomeScreen> createState() => _MemberHomeScreenState();
}

class _MemberHomeScreenState extends State<MemberHomeScreen> {
  // --- STATE VARIABLES ---
  String _name = "Alex Johnson";
  File? _profileImage;
  bool _isSubscribed = false;
  String _planName = ""; // To store Basic, Standard, etc.

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // --- LOGIC: LOAD DATA ---
  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? "Alex Johnson";
      _isSubscribed = prefs.getBool('is_subscribed') ?? false;
      // Load the plan name if it exists (e.g., "Premium")
      _planName = prefs.getString('plan_type') ?? "Member";

      String? imagePath = prefs.getString('profile_image_path');
      if (imagePath != null) {
        File imgFile = File(imagePath);
        if (imgFile.existsSync()) {
          _profileImage = imgFile;
        }
      }
    });
  }

  // --- NAVIGATION: GO TO SUBSCRIPTION ---
  void _navigateToSubscription() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SubscriptionScreen()),
    ).then((_) {
      // Refresh home screen data when returning (in case they bought a plan)
      _loadProfileData();
    });
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    ).then((_) {
      _loadProfileData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // --- APP BAR ---
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: GestureDetector(
          onTap: _navigateToProfile,
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.cardSurface,
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!) as ImageProvider
                    : const NetworkImage('https://i.pravatar.cc/150?img=12'),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Welcome back,",
                    style: TextStyle(color: AppColors.textGrey, fontSize: 12),
                  ),
                  Text(
                    _name,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: AppColors.textWhite, size: 28),
                onPressed: () {},
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryRed,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),

      // --- BODY ---
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 1. SUBSCRIPTION CARD (Dynamic)
            _isSubscribed
                ? _buildActiveSubscriptionCard()
                : _buildPromoSubscriptionCard(),

            const SizedBox(height: 25),

            // 2. TODAY'S PLAN
            const Text(
              "TODAY'S PLAN",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildActionCard(
                    icon: Icons.fitness_center,
                    title: "Workout Plan",
                    subtitle: "45 Mins • 6 Exercises",
                    color: AppColors.primaryRed,
                    isFilled: true,
                    // Navigates to WorkoutPlanScreen
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const WorkoutPlanScreen()),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildActionCard(
                    icon: Icons.restaurant_menu,
                    title: "Diet Plan",
                    subtitle: "2400 Kcal • 4 Meals",
                    color: AppColors.textGrey,
                    isFilled: false,
                    // Navigates to DietPlanScreen
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DietPlanScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // 3. WEEKLY PROGRESS
            const Text(
              "WEEKLY PROGRESS",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildAttendanceRow(),

            const SizedBox(height: 25),

            // 4. QUICK TOOLS
            const Text(
              "QUICK TOOLS",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildToolsGrid(),
          ],
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  // OPTION A: PROMO CARD (Navigates to Subscription Screen)
  Widget _buildPromoSubscriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryRed.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Upgrade to Premium",
            style: TextStyle(
              color: AppColors.textWhite,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Get unlimited access to all workouts, diet plans, and personal trainers.",
            style: TextStyle(color: AppColors.textGrey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _navigateToSubscription, // Go to Subscription Page
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                "Subscribe Now - View Plans",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // OPTION B: ACTIVE CARD (Navigates to Subscription Screen to Manage)
  Widget _buildActiveSubscriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textGrey.withOpacity(0.3)),
        gradient: LinearGradient(
          colors: [AppColors.cardSurface, AppColors.cardSurface.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // REMOVED "GOLD MEMBER". Replaced with dynamic plan name or generic text.
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 5),
                  Text(
                    _planName.isNotEmpty ? "${_planName.toUpperCase()} PLAN" : "ACTIVE PLAN",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "Membership Active",
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Renews automatically",
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _navigateToSubscription, // Go to Subscription Page to Manage
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.background,
              side: const BorderSide(color: AppColors.textGrey),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text(
              "Manage",
              style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required bool isFilled,
    VoidCallback? onTap, // <-- NEW PARAMETER
  }) {
    return GestureDetector( // <-- WRAPPED WIDGET
      onTap: onTap, // <-- ATTACHED ONTAP
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isFilled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: isFilled ? null : Border.all(color: AppColors.textGrey.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isFilled ? Colors.white.withOpacity(0.2) : AppColors.cardSurface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isFilled ? Colors.white : AppColors.textWhite,
                size: 24,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(
                color: isFilled ? Colors.white : AppColors.textWhite,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: TextStyle(
                color: isFilled ? Colors.white.withOpacity(0.8) : AppColors.textGrey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceRow() {
    final List<bool> attendance = [true, true, false, true, false, false, false];
    final List<String> days = ["M", "T", "W", "T", "F", "S", "S"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        bool isPresent = attendance[index];
        bool isToday = index == 3;

        return Column(
          children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: isPresent
                    ? AppColors.primaryRed
                    : (isToday ? Colors.transparent : AppColors.cardSurface),
                shape: BoxShape.circle,
                border: isToday
                    ? Border.all(color: AppColors.accentYellow, width: 2)
                    : null,
              ),
              child: Center(
                child: isPresent
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : (isToday
                    ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.accentYellow, shape: BoxShape.circle))
                    : null),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              days[index],
              style: TextStyle(
                color: isToday ? AppColors.accentYellow : AppColors.textGrey,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildToolsGrid() {
    final tools = [
      {"icon": Icons.monitor_weight_outlined, "label": "BMI Calc"},
      {"icon": Icons.receipt_long, "label": "Receipts"},
      {"icon": Icons.shopping_bag_outlined, "label": "Products"},
      {"icon": Icons.history, "label": "History"},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.9,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () {
            if (tools[index]["label"] == "BMI Calc") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BmiCalculatorScreen()),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${tools[index]["label"]} coming soon!")),
              );
            }
          },
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  tools[index]["icon"] as IconData,
                  color: AppColors.textWhite,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tools[index]["label"] as String,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}