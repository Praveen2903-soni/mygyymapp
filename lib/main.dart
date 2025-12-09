import 'package:flutter/material.dart';
import 'AppColors.dart';
import 'FitnessPlanApp.dart' hide AppColors;
import 'GymFitApp.dart';
import 'Homescreen.dart' hide AppColors, MemberHomeScreen;
import 'OurGymScreen.dart';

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
      // We access AppColors via the static class in member_home_screen.dart
      // ideally, move colors to a separate 'colors.dart' file in large apps.
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primaryRed,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const Homescreen(),
    );
  }
}