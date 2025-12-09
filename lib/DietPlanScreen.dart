import 'package:flutter/material.dart';

// --- DATA MODELS ---

// 1. Model for a single food item
class FoodItem {
  final String name;
  final int kcal;

  FoodItem({required this.name, required this.kcal});
}

// 2. Model for a meal (Breakfast, Lunch, Dinner)
class Meal {
  final String mealName;
  final String time;
  final List<FoodItem> items;
  final int totalKcal;

  Meal({
    required this.mealName,
    required this.time,
    required this.items,
  }) : totalKcal = items.fold(0, (sum, item) => sum + item.kcal);
}

// 3. Model for a full day's diet plan
class DailyPlan {
  final String dayLabel; // e.g., 'Today', 'Yesterday'
  final int totalCalorieGoal;
  final int proteinGoal;
  final int carbsGoal;
  final int fatsGoal;
  final List<Meal> meals;

  // Calculated properties
  int get totalCaloriesConsumed => meals.fold(0, (sum, meal) => sum + meal.totalKcal);
  // NOTE: Calculating current macro consumption accurately requires macro data per FoodItem,
  // but for this UI example, we'll hardcode current values for simplicity.
  // In a real app, each FoodItem would have protein, carbs, and fat values.
  final int currentProtein;
  final int currentCarbs;
  final int currentFats;

  DailyPlan({
    required this.dayLabel,
    required this.totalCalorieGoal,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatsGoal,
    required this.meals,
    required this.currentProtein,
    required this.currentCarbs,
    required this.currentFats,
  });
}

// --- MOCK DATA ---

final Map<String, DailyPlan> mockDietData = {
  'Yesterday': DailyPlan(
    dayLabel: 'Yesterday',
    totalCalorieGoal: 2500,
    proteinGoal: 150,
    carbsGoal: 200,
    fatsGoal: 70,
    currentProtein: 145,
    currentCarbs: 180,
    currentFats: 65,
    meals: [
      Meal(mealName: 'Breakfast', time: '8:00 AM', items: [
        FoodItem(name: 'Scrambled Eggs (3)', kcal: 280),
        FoodItem(name: 'Whole Wheat Toast (2)', kcal: 200),
      ]),
      Meal(mealName: 'Lunch', time: '1:00 PM', items: []), // Empty lunch
      Meal(mealName: 'Dinner', time: '7:00 PM', items: [
        FoodItem(name: 'Chicken Breast (5oz)', kcal: 250),
        FoodItem(name: 'Steamed Broccoli', kcal: 50),
      ]),
    ],
  ),
  'Today': DailyPlan(
    dayLabel: 'Today',
    totalCalorieGoal: 2500,
    proteinGoal: 150,
    carbsGoal: 200,
    fatsGoal: 70,
    currentProtein: 80, // Matches original UI
    currentCarbs: 150, // Matches original UI
    currentFats: 40, // Matches original UI
    meals: [
      Meal(mealName: 'Breakfast', time: '8:00 AM', items: [
        FoodItem(name: 'Oatmeal (1 cup)', kcal: 300),
        FoodItem(name: 'Blueberries (1/2 cup)', kcal: 40),
        FoodItem(name: 'Protein Shake', kcal: 110),
      ]),
      Meal(mealName: 'Lunch', time: '1:00 PM', items: []),
      Meal(mealName: 'Dinner', time: '7:00 PM', items: []),
    ],
  ),
  'Tomorrow': DailyPlan(
    dayLabel: 'Tomorrow',
    totalCalorieGoal: 2400,
    proteinGoal: 140,
    carbsGoal: 210,
    fatsGoal: 60,
    currentProtein: 0,
    currentCarbs: 0,
    currentFats: 0,
    meals: [
      Meal(mealName: 'Breakfast', time: '8:00 AM', items: [
        FoodItem(name: 'Yogurt Parfait', kcal: 350),
      ]),
      Meal(mealName: 'Lunch', time: '1:00 PM', items: [
        FoodItem(name: 'Tuna Salad', kcal: 400),
        FoodItem(name: 'Apple', kcal: 80),
      ]),
      Meal(mealName: 'Dinner', time: '7:00 PM', items: [
        FoodItem(name: 'Steak', kcal: 500),
        FoodItem(name: 'Sweet Potato', kcal: 150),
      ]),
    ],
  ),
};

// --- MAIN SCREEN (STATEFUL) ---
class DietPlanScreen extends StatefulWidget {
  const DietPlanScreen({super.key});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  String _selectedDay = 'Today'; // Default selected day
  late DailyPlan _currentPlan;

  // Define main colors for consistency
  static const Color accentRed = Color(0xFFE53935);
  static const Color darkBackground = Color(0xFF1A1A1A);
  static const Color textWhite = Colors.white;
  static const Color textGrey = Color(0xFFB0B0B0);

  @override
  void initState() {
    super.initState();
    _updatePlan(_selectedDay);
  }

  void _updatePlan(String day) {
    setState(() {
      _selectedDay = day;
      _currentPlan = mockDietData[day]!;
    });
  }

  // Helper to find a meal by name (Breakfast, Lunch, Dinner)
  Meal _getMeal(String name) {
    try {
      return _currentPlan.meals.firstWhere((meal) => meal.mealName == name);
    } catch (e) {
      // Return an empty meal placeholder if not found for the layout structure
      return Meal(mealName: name, time: 'TBD', items: []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final breakfast = _getMeal('Breakfast');
    final lunch = _getMeal('Lunch');
    final dinner = _getMeal('Dinner');

    return Scaffold(
      backgroundColor: Colors.black, // Main deep background
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(top: 40.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. App Bar Header and Day Selector (Now dynamic)
                _HeaderAndDaySelector(
                  accentRed: accentRed,
                  darkBackground: darkBackground,
                  textWhite: textWhite,
                  selectedDay: _selectedDay,
                  onDaySelected: _updatePlan,
                ),
                const SizedBox(height: 20.0),

                // 2. Today's Summary Card (Now dynamic)
                _TodaysSummaryCard(
                  plan: _currentPlan,
                  accentRed: accentRed,
                  textWhite: textWhite,
                  textGrey: textGrey,
                ),
                const SizedBox(height: 15.0),

                // 3. Breakfast Details (Now dynamic)
                _MealDetailCard(
                  meal: breakfast,
                  accentRed: accentRed,
                  textWhite: textWhite,
                ),
                const SizedBox(height: 15.0),

                // 4. Lunch Card (Now dynamic)
                _MealDetailCard(
                  meal: lunch,
                  accentRed: accentRed,
                  textWhite: textWhite,
                ),
                const SizedBox(height: 15.0),

                // 5. Dinner Card (Now dynamic)
                _MealDetailCard(
                  meal: dinner,
                  accentRed: accentRed,
                  textWhite: textWhite,
                ),
                const SizedBox(height: 100.0), // Padding for Floating Action Button
              ],
            ),
          ),
          // Floating Action Button
          Positioned(
            bottom: 30,
            right: 30,
            child: FloatingActionButton(
              onPressed: () {
                // TODO: Implement logic to open a food tracking modal/screen
                print('Opening Add Food Item dialog for $_selectedDay');
              },
              backgroundColor: accentRed,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: textWhite, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SUB-WIDGETS (UPDATED) ---

class _HeaderAndDaySelector extends StatelessWidget {
  final Color accentRed;
  final Color darkBackground;
  final Color textWhite;
  final String selectedDay;
  final Function(String) onDaySelected;

  const _HeaderAndDaySelector({
    required this.accentRed,
    required this.darkBackground,
    required this.textWhite,
    required this.selectedDay,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    // A generic button used for 'Yesterday', 'Today', 'Tomorrow'
    Widget dayButton(String label) {
      final bool isSelected = label == selectedDay;
      return GestureDetector(
        onTap: () => onDaySelected(label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? accentRed : darkBackground,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: textWhite,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          // Top Bar (Back Arrow and Title)
          Row(
            children: [
              // Assuming this is just a decorative back button in this context
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Icon(Icons.arrow_back_ios, color: textWhite, size: 24),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  'Diet Plan',
                  style: TextStyle(
                    color: textWhite,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Day Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              dayButton('Yesterday'),
              dayButton('Today'),
              dayButton('Tomorrow'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodaysSummaryCard extends StatelessWidget {
  final DailyPlan plan;
  final Color accentRed;
  final Color textWhite;
  final Color textGrey;

  const _TodaysSummaryCard({
    required this.plan,
    required this.accentRed,
    required this.textWhite,
    required this.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    final double calorieProgress = plan.totalCaloriesConsumed / plan.totalCalorieGoal;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF212121), // Darker gray for the card
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${plan.dayLabel}'s Summary",
            style: TextStyle(
              color: textWhite,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          // Calories Row (Now dynamic)
          Text(
            'Calories',
            style: TextStyle(color: textWhite, fontSize: 16),
          ),
          Text(
            '${plan.totalCaloriesConsumed} / ${plan.totalCalorieGoal} kcal',
            style: TextStyle(color: textGrey, fontSize: 14),
          ),
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: calorieProgress.clamp(0.0, 1.0),
            backgroundColor: textWhite.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(accentRed),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 20),

          // Macro Nutrients Row (Now dynamic)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MacroPill(
                title: 'Protein',
                current: plan.currentProtein,
                goal: plan.proteinGoal,
                color: Colors.blue.shade400,
                textWhite: textWhite,
                textGrey: textGrey,
              ),
              _MacroPill(
                title: 'Carbs',
                current: plan.currentCarbs,
                goal: plan.carbsGoal,
                color: Colors.green.shade400,
                textWhite: textWhite,
                textGrey: textGrey,
              ),
              _MacroPill(
                title: 'Fats',
                current: plan.currentFats,
                goal: plan.fatsGoal,
                color: Colors.yellow.shade700,
                textWhite: textWhite,
                textGrey: textGrey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// _MacroPill remains largely the same
class _MacroPill extends StatelessWidget {
  final String title;
  final int current;
  final int goal;
  final Color color;
  final Color textWhite;
  final Color textGrey;

  const _MacroPill({
    required this.title,
    required this.current,
    required this.goal,
    required this.color,
    required this.textWhite,
    required this.textGrey,
  });

  @override
  Widget build(BuildContext context) {
    double progress = goal > 0 ? current / goal : 0.0;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: textWhite, fontSize: 14)),
            Text(
              '$current / $goal g',
              style: TextStyle(color: textGrey, fontSize: 12),
            ),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: textWhite.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        ),
      ),
    );
  }
}

// _MealDetailCard is now dynamic
class _MealDetailCard extends StatelessWidget {
  final Meal meal;
  final Color accentRed;
  final Color textWhite;

  const _MealDetailCard({
    required this.meal,
    required this.accentRed,
    required this.textWhite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF212121), // Darker gray for the card
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (Meal Title, Kcal, Add Button)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.mealName,
                    style: TextStyle(
                      color: textWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    meal.time,
                    style: TextStyle(
                      color: textWhite.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    '${meal.totalKcal} kcal',
                    style: TextStyle(
                      color: accentRed,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () {
                      // TODO: Implement logic to add food to THIS specific meal
                      print('Adding food to ${meal.mealName}');
                    },
                    child: Icon(
                      Icons.add_circle,
                      color: accentRed,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Meal Items (Now dynamic)
          if (meal.items.isNotEmpty) ...[
            const Divider(color: Colors.white10, height: 20),
            ...meal.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      color: textWhite,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    '${item.kcal} kcal',
                    style: TextStyle(
                      color: textWhite.withOpacity(0.7),
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            )),
          ]
        ],
      ),
    );
  }
}