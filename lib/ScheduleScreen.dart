import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


import 'AppColors.dart'; // Ensure this matches your project structure

// --- 1. DATA MODELS ---
class ClassModel {
  String time;
  String title;
  String trainer;
  String status;      // "Join", "Booked", or "Full"
  Color statusColor;
  String duration;
  String session;     // "Morning Sessions" or "Evening Sessions"

  ClassModel({
    required this.time,
    required this.title,
    required this.trainer,
    required this.status,
    required this.statusColor,
    required this.duration,
    required this.session,
  });
}

// --- 2. HELPER FUNCTIONS ---
DateTime normalizeDate(DateTime date) {
  return DateTime(date.year, date.month, date.day);
}

// --- 3. MOCK DATA ---
final Map<String, List<ClassModel>> mockSchedule = {
  // Today's Date
  normalizeDate(DateTime.now()).toIso8601String().substring(0, 10): [
    // 1. Starts as "Booked" -> Shows CANCEL button
    ClassModel(
        time: "07:00 AM",
        title: "Morning Cardio",
        trainer: "Sarah Connor",
        status: "Booked",
        statusColor: AppColors.accentYellow,
        duration: "45 min",
        session: "Morning Sessions"
    ),
    // 2. Starts as "Join" -> Shows JOIN button
    ClassModel(
        time: "09:00 AM",
        title: "Power Lifting",
        trainer: "Mike Tyson",
        status: "Join",
        statusColor: AppColors.primaryRed,
        duration: "60 min",
        session: "Morning Sessions"
    ),
    // 3. Starts as "Full" -> Shows STATIC Badge (No interaction)
    ClassModel(
        time: "06:00 PM",
        title: "HIIT Intensity",
        trainer: "Alex Smith",
        status: "Full",
        statusColor: AppColors.textGrey,
        duration: "30 min",
        session: "Evening Sessions"
    ),
  ],
  // Tomorrow's Date
  normalizeDate(DateTime.now().add(const Duration(days: 1))).toIso8601String().substring(0, 10): [
    ClassModel(
        time: "06:00 PM",
        title: "Spin Class",
        trainer: "John Wick",
        status: "Full",
        statusColor: AppColors.textGrey,
        duration: "45 min",
        session: "Evening Sessions"
    ),
  ],
};

// --- 4. THE WIDGET CLASS ---
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

// --- 5. THE STATE CLASS ---
class _ScheduleScreenState extends State<ScheduleScreen> {
  late List<DateTime> _weekDates;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = normalizeDate(DateTime.now());
    _weekDates = _generateWeekDates(_selectedDate);
  }

  // --- LOGIC METHODS ---

  // Generate week days
  List<DateTime> _generateWeekDates(DateTime dateInTheWeek) {
    final startOfWeek = dateInTheWeek.subtract(Duration(days: dateInTheWeek.weekday - 1));
    return List.generate(7, (index) => normalizeDate(startOfWeek.add(Duration(days: index))));
  }

  // Date Picker
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryRed,
              onPrimary: Colors.white,
              surface: AppColors.cardSurface,
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: AppColors.background,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = normalizeDate(picked);
        _weekDates = _generateWeekDates(picked);
      });
    }
  }

  // Reset to Today
  void _goToToday() {
    setState(() {
      _selectedDate = normalizeDate(DateTime.now());
      _weekDates = _generateWeekDates(_selectedDate);
    });
  }

  // Get Data
  List<ClassModel> _getScheduleForSelectedDate() {
    final key = _selectedDate.toIso8601String().substring(0, 10);
    return mockSchedule[key] ?? [];
  }

  // --- ACTION: JOIN ---
  void _joinClass(ClassModel classItem) {
    setState(() {
      classItem.status = "Booked";
      classItem.statusColor = AppColors.accentYellow;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Joined ${classItem.title}"),
        backgroundColor: AppColors.primaryRed,
        duration: const Duration(milliseconds: 800),
      ),
    );
  }

  // --- ACTION: CANCEL ---
  void _cancelBooking(ClassModel classItem) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: const Text("Cancel Booking?", style: TextStyle(color: Colors.white)),
        content: const Text("Are you sure you want to cancel this class?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("No", style: TextStyle(color: AppColors.textGrey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              setState(() {
                // Revert status to Join
                classItem.status = "Join";
                classItem.statusColor = AppColors.primaryRed;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Booking Cancelled"),
                  backgroundColor: AppColors.textGrey,
                  duration: Duration(milliseconds: 800),
                ),
              );
            },
            child: const Text("Yes, Cancel", style: TextStyle(color: AppColors.primaryRed)),
          ),
        ],
      ),
    );
  }

  // --- BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    final dailySchedule = _getScheduleForSelectedDate();
    final morningSessions = dailySchedule.where((c) => c.session == "Morning Sessions").toList();
    final eveningSessions = dailySchedule.where((c) => c.session == "Evening Sessions").toList();
    final today = normalizeDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        // --- SMART BACK BUTTON ---
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.textWhite, size: 20),
          onPressed: () {
            // 1. If not today, go to today
            if (normalizeDate(_selectedDate) != today) {
              _goToToday();
            }
            // 2. If today, pop screen
            else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text(
          "Class Schedule",
          style: TextStyle(
            color: AppColors.textWhite,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: AppColors.textWhite),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. DATE SELECTOR
          _buildDateSelector(),

          const SizedBox(height: 20),

          // 2. SCHEDULE LIST
          Expanded(
            child: dailySchedule.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.event_busy, color: AppColors.textGrey, size: 50),
                  const SizedBox(height: 10),
                  Text(
                    "No classes on\n${DateFormat('EEEE, MMM d').format(_selectedDate)}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textGrey, fontSize: 16),
                  ),
                ],
              ),
            )
                : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                if (morningSessions.isNotEmpty) ...[
                  _buildTimelineHeader("Morning Sessions"),
                  ...morningSessions.map((c) => _buildClassCard(c)),
                  const SizedBox(height: 10),
                ],
                if (eveningSessions.isNotEmpty) ...[
                  _buildTimelineHeader("Evening Sessions"),
                  ...eveningSessions.map((c) => _buildClassCard(c)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SUB-WIDGETS ---

  Widget _buildDateSelector() {
    return Container(
      height: 90,
      padding: const EdgeInsets.only(left: 20),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _weekDates.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final date = _weekDates[index];
          final isSelected = normalizeDate(date) == normalizeDate(_selectedDate);

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 60,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryRed : AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
                border: isSelected
                    ? Border.all(color: AppColors.primaryRed, width: 2)
                    : Border.all(color: Colors.transparent),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textGrey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('d').format(date),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(height: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.accentYellow,
                        shape: BoxShape.circle,
                      ),
                    )
                  ]
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
                color: AppColors.accentYellow,
                borderRadius: BorderRadius.circular(2)
            )
        ),
        const SizedBox(width: 8),
        Text(
            title.toUpperCase(),
            style: const TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold
            )
        ),
      ]),
    );
  }

  Widget _buildClassCard(ClassModel c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16)
      ),
      child: Row(
        children: [
          // Time Column
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.time, style: const TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(c.duration, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
              ]
          ),

          // Divider
          Container(
              width: 1,
              height: 40,
              color: AppColors.textGrey.withOpacity(0.3),
              margin: const EdgeInsets.symmetric(horizontal: 16)
          ),

          // Info Column
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.title, style: const TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(c.trainer, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                  ]
              )
          ),

          // --- DYNAMIC BUTTONS ---
          if (c.status == "Join")
          // 1. JOIN BUTTON
            ElevatedButton(
                onPressed: () => _joinClass(c),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text("Join", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))
            )
          else if (c.status == "Booked")
          // 2. CANCEL BUTTON
            OutlinedButton(
              onPressed: () => _cancelBooking(c),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primaryRed),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: const Size(0, 32),
              ),
              child: const Text("Cancel", style: TextStyle(color: AppColors.primaryRed, fontSize: 12, fontWeight: FontWeight.bold)),
            )
          else
          // 3. FULL/STATIC BADGE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: c.statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.statusColor.withOpacity(0.5)),
              ),
              child: Text(
                c.status,
                style: TextStyle(
                  color: c.statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}