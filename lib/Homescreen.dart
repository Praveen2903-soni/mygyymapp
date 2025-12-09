import 'package:flutter/material.dart';
import 'AppColors.dart';
import 'AttendanceScreen.dart';
import 'GymFitApp.dart';
import 'ProfileScreen.dart';
import 'StatsScreen.dart';
import 'schedulescreen.dart';   // Your ScheduleScreen
         // Your ProfileScreen

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  int _currentIndex = 0;

  // --- LIST OF PAGES ---
  // The order here must match the icons in the BottomNavigationBar
  final List<Widget> _pages = [
    const MemberHomeScreen(),
    const ScheduleScreen(),
    const AttendanceScreen(), // <--- Switched from ScanScreen to AttendanceScreen
    const StatsScreen(),
    const ProfileScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      // Show the selected page
      body: _pages[_currentIndex],

      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFF2C2C2C), width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.primaryRed,
          unselectedItemColor: AppColors.textGrey,
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            // 1. HOME
            BottomNavigationBarItem(
                icon: Icon(Icons.home_filled),
                label: 'Home'
            ),

            // 2. SCHEDULE
            BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today),
                label: 'Schedule'
            ),

            // 3. ATTENDANCE (Center)
            BottomNavigationBarItem(
                icon: Icon(Icons.co_present_outlined, size: 28),
                activeIcon: Icon(Icons.co_present, size: 28),
                label: 'Attendance' // Label changed from Scan
            ),

            // 4. STATS
            BottomNavigationBarItem(
                icon: Icon(Icons.insert_chart_outlined),
                label: 'Stats'
            ),

            // 5. PROFILE
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: 'Profile'
            ),
          ],
        ),
      ),
    );
  }
}