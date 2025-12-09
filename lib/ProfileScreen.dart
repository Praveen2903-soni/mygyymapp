import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart'; // Import this
import 'package:path/path.dart' as path; // Import for filename handling


import 'AppColors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;

  // Default Data
  String _name = "Alex Johnson";
  String _weight = "75";
  String _height = "175";
  String _streak = "12";

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _weightController = TextEditingController();
    _heightController = TextEditingController();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  // --- 1. LOAD DATA ---
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? "Alex Johnson";
      _weight = prefs.getString('weight') ?? "75";
      _height = prefs.getString('height') ?? "175";

      // Load Image Path
      String? savedPath = prefs.getString('profile_image_path');
      if (savedPath != null) {
        File imageFile = File(savedPath);
        if (imageFile.existsSync()) {
          _selectedImage = imageFile;
        }
      }

      _nameController.text = _name;
      _weightController.text = _weight;
      _heightController.text = _height;
    });
  }

  // --- 2. SAVE DATA (AND IMAGE FILE) ---
  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();

    // A. Save Image Permanently (If a new one was picked)
    if (_selectedImage != null) {
      // 1. Get the app's document directory
      final Directory appDir = await getApplicationDocumentsDirectory();

      // 2. Create a permanent filename (e.g., 'profile_pic.jpg')
      final String fileName = path.basename(_selectedImage!.path);
      final File localImage = await _selectedImage!.copy('${appDir.path}/$fileName');

      // 3. Save the PERMANENT path to Shared Preferences
      await prefs.setString('profile_image_path', localImage.path);
    }

    // B. Save Text Data
    await prefs.setString('name', _nameController.text);
    await prefs.setString('weight', _weightController.text);
    await prefs.setString('height', _heightController.text);

    setState(() {
      _name = _nameController.text;
      _weight = _weightController.text;
      _height = _heightController.text;
      _isEditing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile & Image Saved!"),
          backgroundColor: AppColors.accentYellow,
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text("My Profile", style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(
                _isEditing ? Icons.check : Icons.edit_outlined,
                color: _isEditing ? AppColors.accentYellow : AppColors.textWhite
            ),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() {
                  _isEditing = true;
                });
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.cardSurface,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!) as ImageProvider
                        : const NetworkImage('https://i.pravatar.cc/150?img=12'),
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: AppColors.primaryRed, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_isEditing)
              TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textWhite, fontSize: 22, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(border: InputBorder.none, hintText: "Enter Name", hintStyle: TextStyle(color: AppColors.textGrey)),
              )
            else
              Text(_name, style: const TextStyle(color: AppColors.textWhite, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentYellow.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.accentYellow.withOpacity(0.5)),
              ),
              child: const Text("GOLD MEMBER", style: TextStyle(color: AppColors.accentYellow, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem("Weight (kg)", _weight, _weightController, isEditable: _isEditing),
                Container(width: 1, height: 40, color: AppColors.textGrey.withOpacity(0.3)),
                _buildStatItem("Height (cm)", _height, _heightController, isEditable: _isEditing),
                Container(width: 1, height: 40, color: AppColors.textGrey.withOpacity(0.3)),
                _buildStatItem("Streak", "$_streak Days", null, isEditable: false),
              ],
            ),
            const SizedBox(height: 30),
            _buildSectionHeader("Account"),
            _buildMenuItem(Icons.person_outline, "Personal Details"),
            _buildMenuItem(Icons.credit_card, "Subscription & Payments"),
            _buildMenuItem(Icons.history, "Workout History"),
            const SizedBox(height: 20),
            _buildSectionHeader("Settings"),
            _buildMenuItem(Icons.notifications_outlined, "Notifications"),
            _buildMenuItem(Icons.privacy_tip_outlined, "Privacy Policy"),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear(); // Clears all data
                  // Navigate to Login Page here
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryRed),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Log Out", style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, TextEditingController? controller, {required bool isEditable}) {
    return Column(
      children: [
        if (isEditable && controller != null)
          SizedBox(
            width: 60,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textWhite, fontSize: 20, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.zero, border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primaryRed))),
            ),
          )
        else
          Text(value, style: const TextStyle(color: AppColors.textWhite, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title.toUpperCase(), style: const TextStyle(color: AppColors.textGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: AppColors.cardSurface, borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textWhite),
        title: Text(title, style: const TextStyle(color: AppColors.textWhite, fontSize: 14)),
        trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.textGrey, size: 14),
        onTap: () {},
      ),
    );
  }
}