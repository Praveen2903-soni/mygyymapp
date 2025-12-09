import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

import 'AppColors.dart'; // For the BMI calculation

// --- 0. NEW: DATA MODEL FOR HISTORY ---
class BmiRecord {
  final double bmi;
  final String status;
  final DateTime date;

  BmiRecord({required this.bmi, required this.status, required this.date});
}

// --- 1. DEFINE YOUR COLOR PALETTE (Replicated for completeness) ---

// --- UNIT ENUMS ---
enum HeightUnit { cm, feetInches } // Centimeters or Feet/Inches
enum WeightUnit { kg, lbs } // Kilograms or Pounds

// --- BMI CALCULATOR PAGE ---
class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  // Initial values for state
  double _heightCm = 170; // Stores height always in CM
  double _heightFt = 5; // Stores height feet part
  double _heightIn = 7; // Stores height inch part (for display)
  double _weightKg = 70; // Stores weight always in KG

  double _bmi = 0.0;
  String _bmiStatus = "Enter your metrics";

  // New state variables for unit selection
  HeightUnit _heightUnit = HeightUnit.cm;
  WeightUnit _weightUnit = WeightUnit.kg;

  // --- BMI HISTORY STATE ---
  final List<BmiRecord> _bmiHistory = [];

  @override
  void initState() {
    super.initState();
    // Calculate initial BMI for display, but don't save to history
    _calculateBmiInternal(saveHistory: false);
  }

  // --- CONVERSION LOGIC ---

  /// Converts the stored height (in cm or ft/in) into meters for the BMI formula.
  double _convertHeightToMeters() {
    if (_heightUnit == HeightUnit.cm) {
      // CM to Meters: Divide by 100
      return _heightCm / 100;
    } else {
      // Convert feet and inches to total inches
      double totalInches = (_heightFt * 12) + _heightIn;
      // Inches to Meters: Multiply by 0.0254
      return totalInches * 0.0254;
    }
  }

  /// Converts the stored weight (in kg or lbs) into kilograms for the BMI formula.
  double _convertWeightToKg() {
    // Since _weightKg is always stored in KG, we just return it.
    return _weightKg;
  }

  // --- BMI CALCULATION & HISTORY LOGIC ---

  /// Internal calculation method that can optionally save history.
  void _calculateBmiInternal({bool saveHistory = true}) {
    double heightInMeters = _convertHeightToMeters();
    double weightInKg = _convertWeightToKg();

    // Check for valid input to avoid division by zero/NaN
    if (heightInMeters <= 0 || weightInKg <= 0) {
      _bmi = 0.0;
      _bmiStatus = "Invalid Input";
    } else {
      // Formula: weight (kg) / [height (m)]^2
      _bmi = weightInKg / pow(heightInMeters, 2);
      _bmiStatus = _getBmiStatus(_bmi);

      // Save the record to history only if requested
      if (saveHistory) {
        // Only save if the calculated BMI is reasonable (not 0 or NaN)
        if (_bmi > 0) {
          _bmiHistory.insert(0, BmiRecord(bmi: _bmi, status: _bmiStatus, date: DateTime.now()));
        }
      }
    }

    setState(() {}); // Update the UI
  }

  /// Method triggered by the manual calculate button.
  void _calculateAndSaveBmi() {
    _calculateBmiInternal(saveHistory: true);
  }

  // 🔥 UPDATED: Logic to clear history and show SnackBar feedback
  void _clearHistory() {
    // Check if there is anything to clear
    if (_bmiHistory.isEmpty) return;

    setState(() {
      _bmiHistory.clear();
    });

    // Show SnackBar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'BMI History cleared successfully!',
          style: TextStyle(color: AppColors.background),
        ),
        backgroundColor: AppColors.accentYellow,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  // 🔥 NEW: Confirmation Dialog before clearing history
  void _showClearHistoryConfirmation(BuildContext context) {
    if (_bmiHistory.isEmpty) {
      // Optional: Show a quick message if history is already empty
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('History is already empty.', style: TextStyle(color: AppColors.background)),
          backgroundColor: AppColors.textGrey,
          duration: const Duration(seconds: 1),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.cardSurface,
          title: const Text(
            "Clear History?",
            style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            "Are you sure you want to delete all saved BMI records? This action cannot be undone.",
            style: TextStyle(color: AppColors.textWhite),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Dismiss dialog
              },
              child: const Text(
                "CANCEL",
                style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Dismiss dialog
                _clearHistory(); // Execute the clearing action
              },
              child: const Text(
                "CLEAR ALL",
                style: TextStyle(color: AppColors.accentYellow, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }


  String _getBmiStatus(double bmi) {
    if (bmi < 18.5) {
      return "Underweight";
    } else if (bmi >= 18.5 && bmi <= 24.9) {
      return "Healthy Weight";
    } else if (bmi >= 25.0 && bmi <= 29.9) {
      return "Overweight";
    } else if (bmi >= 30.0) {
      return "Obese";
    } else {
      return "Invalid Input";
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case "Healthy Weight":
        return AppColors.accentYellow;
      case "Underweight":
        return AppColors.textGrey;
      case "Overweight":
        return AppColors.textGrey;
      case "Obese":
        return AppColors.primaryRed;
      default:
        return AppColors.textGrey;
    }
  }

  // --- WIDGET BUILDERS ---

  Widget _buildHeightInput() {
    return _buildInputCard(
      title: "HEIGHT",
      unitToggle: _buildUnitToggle(
        onTapKg: () => setState(() {
          _heightUnit = HeightUnit.cm;
          _heightCm = (_heightFt * 30.48) + (_heightIn * 2.54);
          _calculateBmiInternal(saveHistory: false);
        }),
        onTapLbs: () => setState(() {
          double totalInches = _heightCm / 2.54;
          _heightFt = (totalInches / 12).floorToDouble();
          _heightIn = (totalInches % 12).roundToDouble();
          _heightUnit = HeightUnit.feetInches;
          _calculateBmiInternal(saveHistory: false);
        }),
        kgText: "CM",
        lbsText: "FT/IN",
        selectedUnit: _heightUnit == HeightUnit.cm ? "CM" : "FT/IN",
        accentColor: AppColors.primaryRed,
      ),
      color: AppColors.primaryRed,
      content: _heightUnit == HeightUnit.cm
          ? Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _heightCm.round().toString(),
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 8.0),
                child: Text(
                  "cm",
                  style: TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              activeTrackColor: AppColors.primaryRed,
              inactiveTrackColor: AppColors.textGrey.withOpacity(0.5),
              thumbColor: AppColors.primaryRed,
              overlayColor: AppColors.primaryRed.withOpacity(0.2),
            ),
            child: Slider(
              value: _heightCm,
              min: 100,
              max: 220,
              divisions: 120,
              onChanged: (double newValue) {
                setState(() {
                  _heightCm = newValue;
                  _calculateBmiInternal(saveHistory: false);
                });
              },
            ),
          ),
        ],
      )
          : Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFtInControl("FT", _heightFt, 4, 7, (v) {
            _heightFt = v;
            _calculateBmiInternal(saveHistory: false);
          }),
          _buildFtInControl("IN", _heightIn, 0, 11, (v) {
            _heightIn = v;
            _calculateBmiInternal(saveHistory: false);
          }),
        ],
      ),
    );
  }

  Widget _buildWeightInput() {
    double displayWeight = _weightUnit == WeightUnit.kg
        ? _weightKg
        : _weightKg * 2.20462;

    double minWeight = _weightUnit == WeightUnit.kg ? 30 : 66;
    double maxWeight = _weightUnit == WeightUnit.kg ? 150 : 330;

    return _buildInputCard(
      title: "WEIGHT",
      unitToggle: _buildUnitToggle(
        onTapKg: () => setState(() {
          _weightUnit = WeightUnit.kg;
          _calculateBmiInternal(saveHistory: false);
        }),
        onTapLbs: () => setState(() {
          _weightUnit = WeightUnit.lbs;
          _calculateBmiInternal(saveHistory: false);
        }),
        kgText: "KG",
        lbsText: "LBS",
        selectedUnit: _weightUnit == WeightUnit.kg ? "KG" : "LBS",
        accentColor: AppColors.accentYellow,
      ),
      color: AppColors.accentYellow,
      content: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                displayWeight.round().toString(),
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  _weightUnit == WeightUnit.kg ? "kg" : "lbs",
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              activeTrackColor: AppColors.accentYellow,
              inactiveTrackColor: AppColors.textGrey.withOpacity(0.5),
              thumbColor: AppColors.accentYellow,
              overlayColor: AppColors.accentYellow.withOpacity(0.2),
            ),
            child: Slider(
              value: displayWeight,
              min: minWeight,
              max: maxWeight,
              divisions: (maxWeight - minWeight).round(),
              onChanged: (double newValue) {
                setState(() {
                  _weightKg =
                  _weightUnit == WeightUnit.kg ? newValue : newValue / 2.20462;
                  _calculateBmiInternal(saveHistory: false);
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFtInControl(String label, double currentValue, double min, double max,
      Function(double) onChanged) {
    return Column(
      children: [
        Text(
          currentValue.round().toString(),
          style: const TextStyle(
            color: AppColors.textWhite,
            fontSize: 40,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: AppColors.textGrey, fontSize: 18),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildRoundButton(
              icon: Icons.remove,
              onPressed: () {
                setState(() {
                  if (currentValue > min) {
                    onChanged(currentValue - 1);
                    _calculateBmiInternal(saveHistory: false);
                  }
                });
              },
            ),
            const SizedBox(width: 15),
            _buildRoundButton(
              icon: Icons.add,
              onPressed: () {
                setState(() {
                  if (currentValue < max) {
                    onChanged(currentValue + 1);
                    _calculateBmiInternal(saveHistory: false);
                  }
                });
              },
            ),
          ],
        )
      ],
    );
  }

  Widget _buildRoundButton({required IconData icon, required VoidCallback onPressed}) {
    return RawMaterialButton(
      onPressed: onPressed,
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      elevation: 6.0,
      fillColor: AppColors.textGrey.withOpacity(0.4),
      shape: const CircleBorder(),
      child: Icon(icon, color: AppColors.textWhite, size: 20),
    );
  }

  Widget _buildUnitToggle({
    required VoidCallback onTapKg,
    required VoidCallback onTapLbs,
    required String kgText,
    required String lbsText,
    required String selectedUnit,
    required Color accentColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleItem(
            text: kgText,
            isSelected: selectedUnit == kgText,
            onTap: onTapKg,
            accentColor: accentColor,
          ),
          _buildToggleItem(
            text: lbsText,
            isSelected: selectedUnit == lbsText,
            onTap: onTapLbs,
            accentColor: accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    required Color accentColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withOpacity(0.8) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textWhite,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildInputCard({
    required String title,
    required Color color,
    required Widget content,
    required Widget unitToggle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              unitToggle,
            ],
          ),
          const SizedBox(height: 15),
          content,
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textGrey.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            "YOUR BMI",
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 14,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _bmi.toStringAsFixed(1), // Display BMI with one decimal place
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 60,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(_bmiStatus).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _bmiStatus.toUpperCase(),
              style: TextStyle(
                color: _getStatusColor(_bmiStatus),
                fontWeight: FontWeight.bold,
                fontSize: 16,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- BMI HISTORY WIDGET ---
  Widget _buildHistoryCard() {
    if (_bmiHistory.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              "BMI HISTORY",
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 14,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "No records yet. Press the 'CALCULATE BMI' button to save your first entry.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textGrey.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return _buildInputCard(
      title: "BMI HISTORY",
      unitToggle: TextButton(
        // 🔥 UPDATED: Call the confirmation dialog function
        onPressed: () => _showClearHistoryConfirmation(context),
        child: const Text(
          "CLEAR",
          style: TextStyle(
            color: AppColors.primaryRed,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      color: AppColors.cardSurface,
      content: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _bmiHistory.length > 5 ? 5 : _bmiHistory.length, // Show top 5
        itemBuilder: (context, index) {
          final record = _bmiHistory[index];
          // Use DateFormat from intl package for clean date display
          final formattedDate = DateFormat('MMM d, h:mm a').format(record.date);

          return Padding(
            padding: EdgeInsets.only(bottom: index == (_bmiHistory.length > 5 ? 4 : _bmiHistory.length - 1) ? 0 : 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(color: AppColors.textGrey, fontSize: 14),
                ),
                Row(
                  children: [
                    Text(
                      record.bmi.toStringAsFixed(1),
                      style: const TextStyle(
                          color: AppColors.textWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 18),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: _getStatusColor(record.status),
                    )
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardSurface,
          title: const Text(
            "BMI Categories",
            style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBmiInfoRow("Underweight", "< 18.5", AppColors.textGrey),
              _buildBmiInfoRow("Healthy Weight", "18.5 - 24.9", AppColors.accentYellow),
              _buildBmiInfoRow("Overweight", "25.0 - 29.9", AppColors.textGrey),
              _buildBmiInfoRow("Obese", "≥ 30.0", AppColors.primaryRed),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                "GOT IT",
                style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBmiInfoRow(String status, String range, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            status,
            style: TextStyle(color: color, fontSize: 16),
          ),
          Text(
            range,
            style: const TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  // --- CALCULATE BUTTON WIDGET ---
  Widget _buildCalculateButton() {
    return Container(
      width: double.infinity,
      height: 60,
      margin: const EdgeInsets.only(bottom: 20),
      child: ElevatedButton(
        onPressed: _calculateAndSaveBmi,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 5,
        ),
        child: const Text(
          "CALCULATE BMI",
          style: TextStyle(
            color: AppColors.textWhite,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
          onPressed: () => Navigator.pop(context), // Go back to the previous screen
        ),
        title: const Text(
          "BMI Calculator",
          style: TextStyle(
            color: AppColors.textWhite,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // 1. BMI RESULT CARD
            _buildResultCard(),
            const SizedBox(height: 30),

            // 2. HEIGHT INPUT CARD (Refactored)
            _buildHeightInput(),
            const SizedBox(height: 25),

            // 3. WEIGHT INPUT CARD (Refactored)
            _buildWeightInput(),
            const SizedBox(height: 30),

            // 4. CALCULATE BUTTON
            _buildCalculateButton(),
            const SizedBox(height: 5),

            // 5. BMI HISTORY CARD
            _buildHistoryCard(),
            const SizedBox(height: 30),

            // 6. INFO BUTTON
            Center(
              child: TextButton.icon(
                onPressed: () {
                  _showInfoDialog(context);
                },
                icon: const Icon(Icons.info_outline, color: AppColors.textGrey),
                label: const Text(
                  "A soft check on your wellness journey",
                  style: TextStyle(color: AppColors.textGrey, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}