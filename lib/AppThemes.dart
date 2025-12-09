import 'package:flutter/material.dart';

// You can still use a base set of colors from AppColors.dart if you want consistency,
// but for true theme changes, we define distinct color schemes here.

// Theme 1: Default Gym Fit (Red & Dark)
final ThemeData darkRedTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.red[700],
  scaffoldBackgroundColor: const Color(0xFF121212),
  cardColor: const Color(0xFF1E1E1E),
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1E1E1E)),
  // Use extension for custom colors if needed, but for simplicity, we use standard properties.
  textTheme: Typography.whiteMountainView.apply(bodyColor: Colors.white, displayColor: Colors.white),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: const Color(0xFF1E1E1E),
    selectedItemColor: Colors.red[700],
    unselectedItemColor: Colors.grey[600],
  ),
);

// Theme 2: Ocean Blue (Blue & Dark)
final ThemeData darkBlueTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.blue[700],
  scaffoldBackgroundColor: const Color(0xFF10142A),
  cardColor: const Color(0xFF1A2140),
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1A2140)),
  textTheme: Typography.whiteMountainView.apply(bodyColor: Colors.white, displayColor: Colors.white),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: const Color(0xFF1A2140),
    selectedItemColor: Colors.blue[700],
    unselectedItemColor: Colors.grey[600],
  ),
);

// Theme 3: Forest Green (Green & Light)
final ThemeData lightGreenTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.green[700],
  scaffoldBackgroundColor: const Color(0xFFF0F4F0),
  cardColor: Colors.white,
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFDCE4DC), foregroundColor: Colors.black),
  textTheme: Typography.blackMountainView.apply(bodyColor: Colors.black, displayColor: Colors.black),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Colors.green[700],
    unselectedItemColor: Colors.grey[700],
  ),
);

// Theme 4: Sunset Orange (Orange & Dark)
final ThemeData darkOrangeTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.deepOrange[400],
  scaffoldBackgroundColor: const Color(0xFF1E140A),
  cardColor: const Color(0xFF332414),
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF332414)),
  textTheme: Typography.whiteMountainView.apply(bodyColor: Colors.white, displayColor: Colors.white),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: const Color(0xFF332414),
    selectedItemColor: Colors.deepOrange[400],
    unselectedItemColor: Colors.grey[600],
  ),
);

// Theme 5: Lavender Dream (Purple & Light)
final ThemeData lightPurpleTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.deepPurple[400],
  scaffoldBackgroundColor: const Color(0xFFF5F0F8),
  cardColor: Colors.white,
  appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFEDE4F2), foregroundColor: Colors.black),
  textTheme: Typography.blackMountainView.apply(bodyColor: Colors.black, displayColor: Colors.black),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Colors.deepPurple[400],
    unselectedItemColor: Colors.grey[700],
  ),
);

// Theme 6: Classic Light (Grey & Light)
final ThemeData classicLightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: Colors.black,
  scaffoldBackgroundColor: Colors.white,
  cardColor: const Color(0xFFF5F5F5),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black),
  textTheme: Typography.blackMountainView.apply(bodyColor: Colors.black, displayColor: Colors.black),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: Colors.black,
    unselectedItemColor: Colors.grey,
  ),
);

// Theme 7: High Contrast (Yellow & Black)
final ThemeData highContrastTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.amber,
  scaffoldBackgroundColor: Colors.black,
  cardColor: const Color(0xFF1A1A1A),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.black),
  textTheme: Typography.whiteMountainView.apply(bodyColor: Colors.white, displayColor: Colors.white),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.black,
    selectedItemColor: Colors.amber,
    unselectedItemColor: Colors.grey,
  ),
);


final List<ThemeData> appThemes = [
  darkRedTheme,
  darkBlueTheme,
  lightGreenTheme,
  darkOrangeTheme,
  lightPurpleTheme,
  classicLightTheme,
  highContrastTheme,
];