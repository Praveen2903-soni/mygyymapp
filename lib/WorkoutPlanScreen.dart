import 'package:flutter/material.dart';

// --- DATA MODEL ---
class Workout {
  final String day;
  final String date;
  final String title;
  final String subtitle;
  final String duration;
  final String muscles;
  final IconData icon;
  final Color iconColor;
  final bool isCompleted;
  final bool isActionable;
  final String? imageUrl; // Added for the current workout card

  Workout({
    required this.day,
    required this.date,
    required this.title,
    required this.subtitle,
    this.duration = '',
    this.muscles = '',
    required this.icon,
    required this.iconColor,
    this.isCompleted = false,
    this.isActionable = false,
    this.imageUrl,
  });
}

// --- HARDCODED MOCK DATA ---
final List<Workout> mockWorkoutData = [
  Workout(
    day: 'MON',
    date: '21',
    title: 'Upper Body',
    subtitle: 'Chest, Shoulders',
    duration: '45 Mins',
    muscles: 'Chest, Shoulders',
    icon: Icons.check_circle,
    iconColor: Colors.green,
    isCompleted: true,
  ),
  Workout(
    day: 'TUE',
    date: '22',
    title: 'Leg Day',
    subtitle: 'Quads, Hamstrings',
    duration: '60 Mins',
    muscles: 'Quads, Hamstrings',
    icon: Icons.directions_run,
    iconColor: const Color(0xFFE53935), // accentRed
    isActionable: true,
    imageUrl: 'https://images.unsplash.com/photo-1594916847849-0ed2af05b978?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
  ),
  Workout(
    day: 'WED',
    date: '23',
    title: 'Rest Day',
    subtitle: 'Active recovery & stretching',
    duration: '30 Mins',
    muscles: 'Mobility',
    icon: Icons.self_improvement,
    iconColor: Colors.yellow.shade700,
  ),
  Workout(
    day: 'THU',
    date: '24',
    title: 'Full Body HIIT',
    subtitle: 'Cardio, Strength',
    duration: '40 Mins',
    muscles: 'Full Body',
    icon: Icons.play_arrow_rounded,
    iconColor: Colors.yellow.shade700,
    isActionable: true,
  ),
  Workout(
    day: 'FRI',
    date: '25',
    title: 'Back & Core',
    subtitle: 'Lats, Abs',
    duration: '50 Mins',
    muscles: 'Back, Core',
    icon: Icons.fitness_center,
    iconColor: Colors.cyan,
    isActionable: true,
  ),
  Workout(
    day: 'SAT',
    date: '26',
    title: 'Active Rest',
    subtitle: 'Light walk or swim',
    duration: '60 Mins',
    muscles: 'Recovery',
    icon: Icons.pool,
    iconColor: Colors.lightBlue,
  ),
  Workout(
    day: 'SUN',
    date: '27',
    title: 'Upper Body',
    subtitle: 'Chest, Shoulders',
    duration: '45 Mins',
    muscles: 'Chest, Shoulders',
    icon: Icons.fitness_center,
    iconColor: Colors.purple,
    isActionable: true,
  ),
];


// --- MAIN SCREEN (STATEFUL) ---
class WorkoutPlanScreen extends StatefulWidget {
  const WorkoutPlanScreen({super.key});

  @override
  State<WorkoutPlanScreen> createState() => _WorkoutPlanScreenState();
}

class _WorkoutPlanScreenState extends State<WorkoutPlanScreen> {
  // TUE - 22 is the initial selected day based on the original UI.
  // We'll use the unique 'date' string as the identifier.
  String _selectedDate = '22';
  final List<Workout> workouts = mockWorkoutData;

  // Defines the primary color palette for the app's dark theme
  static const Color darkBackground = Color(0xFF1A1A1A);
  static const Color accentRed = Color(0xFFE53935);
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB0B0B0);

  // Filter the workouts based on completion status relative to the selected date
  Workout? _getCompletedWorkout() {
    // Finds the last completed workout before the selected day
    final selectedDayIndex = workouts.indexWhere((w) => w.date == _selectedDate);
    for (int i = selectedDayIndex - 1; i >= 0; i--) {
      if (workouts[i].isCompleted) {
        return workouts[i];
      }
    }
    return null;
  }

  Workout? _getCurrentWorkout() {
    // Finds the workout for the currently selected day
    return workouts.firstWhere((w) => w.date == _selectedDate);
  }

  List<Workout> _getUpcomingWorkouts() {
    // Finds all future workouts after the selected day
    final selectedDayIndex = workouts.indexWhere((w) => w.date == _selectedDate);
    return workouts.sublist(selectedDayIndex + 1);
  }

  @override
  Widget build(BuildContext context) {
    final completedWorkout = _getCompletedWorkout();
    final currentWorkout = _getCurrentWorkout();
    final upcomingWorkouts = _getUpcomingWorkouts();

    return Scaffold(
      backgroundColor: Colors.black, // Deep black background for the app
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 40.0, bottom: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header (App Bar Content)
            const _HeaderSection(textWhite: textWhite),
            const SizedBox(height: 20.0),

            // 2. Week Progress Card
            const _WeekProgressCard(
              accentRed: accentRed,
              textWhite: textWhite,
              textGrey: textGrey,
              // Data is still hardcoded in the widget for simplicity but can be state-driven
            ),
            const SizedBox(height: 20.0),

            // 3. Calendar Day Selector (Now dynamic)
            _WorkoutCalendar(
              accentRed: accentRed,
              darkBackground: darkBackground,
              textWhite: textWhite,
              workouts: workouts, // Pass the full list
              selectedDate: _selectedDate,
              onDaySelected: (date) {
                setState(() {
                  _selectedDate = date;
                });
              },
            ),
            const SizedBox(height: 20.0),

            // 4. Completed Workout Tile (Now dynamic)
            if (completedWorkout != null)
              _CompletedWorkoutTile(
                workout: completedWorkout,
                textWhite: textWhite,
                textGrey: textGrey,
              ),
            const SizedBox(height: 10.0),

            // 5. Current Day Card (Now dynamic)
            if (currentWorkout != null)
              _CurrentWorkoutCard(
                workout: currentWorkout,
                accentRed: accentRed,
                textWhite: textWhite,
                textGrey: textGrey,
              ),
            const SizedBox(height: 10.0),

            // 6. Upcoming Workout Tiles (Now dynamic)
            ...upcomingWorkouts.map((workout) => Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: _UpcomingWorkoutTile(
                workout: workout,
                textWhite: textWhite,
                textGrey: textGrey,
                iconColor: workout.iconColor, // Pass color from data
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS (Updated to accept data objects) ---

class _HeaderSection extends StatelessWidget {
  final Color textWhite;
  const _HeaderSection({required this.textWhite});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Workout Plan',
            style: TextStyle(
              color: textWhite,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          // Profile Placeholder
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: textWhite.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            alignment: Alignment.center,
            child: Text(
              'J',
              style: TextStyle(color: textWhite),
            ),
          ),
        ],
      ),
    );
  }
}

// Progress Card and Metric Item remain largely the same, still using hardcoded values
// for progress metrics for simplicity.

class _WeekProgressCard extends StatelessWidget {
  final Color accentRed;
  final Color textWhite;
  final Color textGrey;
  const _WeekProgressCard({
    required this.accentRed,
    required this.textWhite,
    required this.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Week Progress',
            style: TextStyle(
              color: textGrey,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Text(
            'Oct 21 - Oct 27',
            style: TextStyle(color: _WorkoutPlanScreenState.textGrey, fontSize: 14),
          ),
          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: 3 / 5, // Hardcoded: 60% progress
                      strokeWidth: 5,
                      backgroundColor: textWhite.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(accentRed),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('3/5', style: TextStyle(color: accentRed, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Workouts', style: TextStyle(color: textGrey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              Row(
                children: [
                  _MetricItem(
                    icon: Icons.local_fire_department_outlined,
                    value: '1,250',
                    label: 'Calories',
                    color: accentRed,
                    textWhite: textWhite,
                  ),
                  const SizedBox(width: 30),
                  _MetricItem(
                    icon: Icons.access_time,
                    value: '2h 15m',
                    label: 'Time Logged',
                    color: Colors.yellow.shade700,
                    textWhite: textWhite,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color textWhite;

  const _MetricItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.textWhite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: textWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: textWhite.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// Calendar is now dynamic
class _WorkoutCalendar extends StatelessWidget {
  final Color accentRed;
  final Color darkBackground;
  final Color textWhite;
  final List<Workout> workouts;
  final String selectedDate;
  final Function(String) onDaySelected;

  const _WorkoutCalendar({
    required this.accentRed,
    required this.darkBackground,
    required this.textWhite,
    required this.workouts,
    required this.selectedDate,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    // Helper function to create the day button
    Widget dayButton(Workout workout) {
      final bool isSelected = workout.date == selectedDate;
      return GestureDetector(
        onTap: () => onDaySelected(workout.date), // Call the callback on tap
        child: Container(
          width: 60,
          margin: const EdgeInsets.only(right: 8.0),
          decoration: BoxDecoration(
            color: isSelected ? accentRed : darkBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                workout.day,
                style: TextStyle(
                  color: textWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                workout.date,
                style: TextStyle(
                  color: textWhite.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SizedBox(
        height: 70, // Set fixed height for the horizontal calendar
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: workouts.map(dayButton).toList(),
        ),
      ),
    );
  }
}

// Completed Workout Tile is now dynamic
class _CompletedWorkoutTile extends StatelessWidget {
  final Workout workout;
  final Color textWhite;
  final Color textGrey;
  const _CompletedWorkoutTile({
    required this.workout,
    required this.textWhite,
    required this.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Icon is dynamic (e.g., check_circle for completed)
              Icon(
                Icons.check_circle,
                color: workout.iconColor, // Should be green for completed
                size: 20,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${workout.day} - ${workout.title}',
                    style: TextStyle(color: textWhite, fontSize: 16),
                  ),
                  Text(
                    '${workout.duration} • ${workout.muscles}',
                    style: TextStyle(color: textGrey, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          Icon(Icons.more_vert, color: textGrey),
        ],
      ),
    );
  }
}

// Current Workout Card is now dynamic
class _CurrentWorkoutCard extends StatelessWidget {
  final Workout workout;
  final Color accentRed;
  final Color textWhite;
  final Color textGrey;
  const _CurrentWorkoutCard({
    required this.workout,
    required this.accentRed,
    required this.textWhite,
    required this.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        decoration: BoxDecoration(
          color: accentRed.withOpacity(0.1),
          border: Border.all(color: accentRed, width: 2),
          borderRadius: BorderRadius.circular(16.0),
        ),
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Subtitle
            Text(
              '${workout.day} - ${workout.title}',
              style: TextStyle(
                color: textWhite,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${workout.duration} • ${workout.muscles}',
              style: TextStyle(color: textGrey, fontSize: 14),
            ),
            const SizedBox(height: 15),

            // Workout Image (uses the imageUrl from the data model)
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                image: DecorationImage(
                  image: NetworkImage(workout.imageUrl ?? ''), // Use dynamic URL
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Start Workout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // TODO: Implement navigation to the actual workout start screen
                  print('Starting ${workout.title}...');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                child: Text(
                  'Start Workout',
                  style: TextStyle(
                    color: textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Upcoming Workout Tile is now dynamic
class _UpcomingWorkoutTile extends StatelessWidget {
  final Workout workout;
  final Color textWhite;
  final Color textGrey;
  final Color iconColor;

  const _UpcomingWorkoutTile({
    required this.workout,
    required this.textWhite,
    required this.textGrey,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              // Icon Container (uses dynamic icon and color)
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Icon(
                  workout.icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 15),
              // Text Content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${workout.day} - ${workout.title}',
                    style: TextStyle(color: textWhite, fontSize: 16),
                  ),
                  Text(
                    workout.subtitle,
                    style: TextStyle(color: textGrey, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          // Action Icon (if actionable)
          if (workout.isActionable)
            Icon(
              Icons.play_arrow_rounded,
              color: textGrey,
              size: 30,
            ),
        ],
      ),
    );
  }
}