import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


import 'AppColors.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // 1. STATE VARIABLE TO TRACK TODAY'S STATUS
  bool _isMarkedToday = false;

  // Mock Data for History
  final List<Map<String, dynamic>> _attendanceHistory = [
    // Simulating past dates
    {"date": DateTime.now().subtract(const Duration(days: 1)), "method": "QR Scan", "status": "Present", "time": "06:30 AM"},
    {"date": DateTime.now().subtract(const Duration(days: 2)), "method": "Manual", "status": "Present", "time": "07:00 AM"},
    {"date": DateTime.now().subtract(const Duration(days: 4)), "method": "QR Scan", "status": "Present", "time": "06:45 AM"},
  ];

  @override
  void initState() {
    super.initState();
    _checkIfMarkedToday();
  }

  // --- LOGIC: CHECK IF ALREADY MARKED TODAY ---
  void _checkIfMarkedToday() {
    final now = DateTime.now();
    final todayString = DateFormat('yyyy-MM-dd').format(now);

    // Check if any entry in history matches today's date
    bool found = _attendanceHistory.any((record) {
      final recordDateString = DateFormat('yyyy-MM-dd').format(record['date']);
      return recordDateString == todayString;
    });

    setState(() {
      _isMarkedToday = found;
    });
  }

  // --- LOGIC: MANUAL CHECK IN ---
  void _handleManualCheckIn() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: const Text("Manual Check-In", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          "Mark your attendance for today?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Cancel", style: TextStyle(color: AppColors.textGrey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _markPresent("Manual");
            },
            child: const Text("Confirm", style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- LOGIC: QR SCAN ---
  void _handleQRScan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const QRScannerMockScreen()),
    ).then((result) {
      if (result == true) {
        _markPresent("QR Scan");
      }
    });
  }

  // --- COMMON FUNCTION TO SAVE DATA ---
  void _markPresent(String method) {
    setState(() {
      // 1. Add to history
      _attendanceHistory.insert(0, {
        "date": DateTime.now(),
        "method": method,
        "status": "Present",
        "time": DateFormat('hh:mm a').format(DateTime.now())
      });

      // 2. LOCK THE SCREEN FOR TODAY
      _isMarkedToday = true;
    });

    // 3. Show Success Popup
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 20),
            const Text(
              "Attendance Successful!",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "You are all set for today.\nSee you tomorrow!",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("OK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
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
        title: const Text(
          "Attendance",
          style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "TODAY'S STATUS",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            const SizedBox(height: 15),

            // --- CONDITIONAL UI: CHECKED IN vs NOT CHECKED IN ---
            if (_isMarkedToday)
              _buildAlreadyCheckedInCard() // Show "Done" view
            else
              Row(
                children: [
                  Expanded(
                    child: _buildAttendanceOption(
                      title: "Manual",
                      subtitle: "Tap to Check-In",
                      icon: Icons.touch_app_outlined,
                      color: AppColors.accentYellow,
                      onTap: _handleManualCheckIn,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildAttendanceOption(
                      title: "Scan QR",
                      subtitle: "Use Camera",
                      icon: Icons.qr_code_scanner,
                      color: AppColors.primaryRed,
                      onTap: _handleQRScan,
                    ),
                  ),
                ],
              ),
            // ----------------------------------------------------

            const SizedBox(height: 30),

            const Text(
              "RECENT ACTIVITY",
              style: TextStyle(color: AppColors.textGrey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            const SizedBox(height: 15),

            Expanded(
              child: ListView.builder(
                itemCount: _attendanceHistory.length,
                itemBuilder: (context, index) {
                  final record = _attendanceHistory[index];
                  bool isToday = DateFormat('yyyy-MM-dd').format(record['date']) ==
                      DateFormat('yyyy-MM-dd').format(DateTime.now());

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday
                          ? Border.all(color: Colors.green.withOpacity(0.5))
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                record['method'] == "QR Scan" ? Icons.qr_code : Icons.fingerprint,
                                color: isToday ? Colors.green : AppColors.textGrey,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('MMM dd, yyyy').format(record['date']),
                                  style: const TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                const SizedBox(height: 4),
                                Text(record['time'], style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            "Present",
                            style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET: SHOWS WHEN ALREADY CHECKED IN ---
  Widget _buildAlreadyCheckedInCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.5)),
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.1),
            AppColors.cardSurface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.green, size: 40),
          ),
          const SizedBox(height: 15),
          const Text(
            "Attendance Marked",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            "You are done for today. Options will reopen tomorrow.",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: ATTENDANCE OPTION BUTTON ---
  Widget _buildAttendanceOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: AppColors.textWhite, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// --- MOCK QR SCANNER SCREEN ---
class QRScannerMockScreen extends StatefulWidget {
  const QRScannerMockScreen({super.key});

  @override
  State<QRScannerMockScreen> createState() => _QRScannerMockScreenState();
}

class _QRScannerMockScreenState extends State<QRScannerMockScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pop(context, true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryRed, width: 4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text("Scanning...", style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context, false),
            ),
          )
        ],
      ),
    );
  }
}