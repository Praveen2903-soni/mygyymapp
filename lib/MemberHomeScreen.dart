import 'package:flutter/material.dart';
import 'OurGymScreen.dart'; // Import the file with the UI content

class MemberHomeScreen extends StatelessWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The MemberHomeScreen now directly displays the content from the image.
    return const OurGymScreen();
  }
}