import 'package:flutter/material.dart';

// --- Color Palette Definition ---
class AppColors {
  static const Color background = Color(0xFF131313); // Deep Black
  static const Color primaryRed = Color(0xFFFF5757); // Energy Red
  static const Color accentYellow = Color(0xFFFFCC33); // Highlight Yellow (not used extensively here, but available)
  static const Color textWhite = Color(0xFFFFFFFF); // White
  static const Color textGrey = Color(0xFF757575); // Grey
  static const Color cardSurface = Color(0xFF1E1E1E); // Slightly lighter black for cards
}

void main() {
  // To run this code directly, you need to ensure an entry point like main()
  runApp(const FitnessPlanApp());
}

class FitnessPlanApp extends StatelessWidget {
  const FitnessPlanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Plan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: AppColors.textWhite,
          displayColor: AppColors.textWhite,
          fontFamily: 'Inter', // Assuming Inter font is available or set globally
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryRed,
          brightness: Brightness.dark,
        ).copyWith(background: AppColors.background),
        useMaterial3: true,
      ),
      home: const FitnessPlanScreen(),
    );
  }
}

// --- Data Models ---
class Meal {
  final String name;
  final String description;
  final int calories;
  final IconData icon;
  bool isCompleted;

  Meal({
    required this.name,
    required this.description,
    required this.calories,
    required this.icon,
    this.isCompleted = false,
  });
}

// --- Main Stateful Screen ---
class FitnessPlanScreen extends StatefulWidget {
  const FitnessPlanScreen({super.key});

  @override
  State<FitnessPlanScreen> createState() => _FitnessPlanScreenState();
}

class _FitnessPlanScreenState extends State<FitnessPlanScreen> {
  int _selectedTab = 0; // 0: Diet Plan, 1: Workout Plan
  int _selectedDateIndex = 2; // Index for "Today, 23"

  // New state variables for calorie tracking and meal list management
  late List<Meal> _meals;
  int _currentCalories = 0;
  final int _dailyCalorieGoal = 2500;

  // Initial Mock Data (now non-final, used only for initialization)
  final List<Meal> _initialMeals = [
    Meal(name: 'Breakfast', description: 'Oatmeal with Berries', calories: 450, icon: Icons.coffee_rounded, isCompleted: true),
    Meal(name: 'Lunch', description: 'Grilled Chicken Salad', calories: 650, icon: Icons.dinner_dining_rounded),
    Meal(name: 'Dinner', description: 'Salmon with Quinoa', calories: 700, icon: Icons.set_meal_rounded),
  ];

  // Mock Data for Dates
  final List<String> _dates = ['Mon, 21', 'Tue, 22', 'Today, 23', 'Thu, 24', 'Fri, 25', 'Sat, 26'];

  @override
  void initState() {
    super.initState();
    // Initialize mutable meal list from mock data
    _meals = List.from(_initialMeals);
    // Calculate initial calories
    _calculateTotalCalories();
  }

  void _calculateTotalCalories() {
    int total = 0;
    for (var meal in _meals) {
      total += meal.calories;
    }
    setState(() {
      _currentCalories = total;
    });
  }

  void _toggleMealCompletion(int index) {
    setState(() {
      _meals[index].isCompleted = !_meals[index].isCompleted;
    });
  }

  void _addMeal(String name, String description, int calories) {
    final newMeal = Meal(
      name: name,
      description: description,
      calories: calories,
      icon: Icons.local_dining_rounded, // Default icon for user-added meals
      isCompleted: false,
    );
    setState(() {
      _meals.add(newMeal);
    });
    // Recalculate total calories after adding a new meal
    _calculateTotalCalories();
  }

  void _showAddMealDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final TextEditingController calController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.cardSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          title: Text('Add Custom Meal', style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildInputField(nameController, 'Meal Name', isNumeric: false),
                  const SizedBox(height: 15),
                  _buildInputField(descController, 'Description', isNumeric: false),
                  const SizedBox(height: 15),
                  _buildInputField(calController, 'Calories (kcal)', isNumeric: true),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w600)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                foregroundColor: AppColors.textWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
              child: const Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  // Add the new meal
                  _addMeal(
                    nameController.text,
                    descController.text,
                    int.parse(calController.text),
                  );
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildInputField(TextEditingController controller, String label, {required bool isNumeric}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: AppColors.textWhite),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.textGrey),
        hintStyle: TextStyle(color: AppColors.textGrey.withOpacity(0.5)),
        filled: true,
        fillColor: AppColors.background,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: AppColors.textGrey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: AppColors.primaryRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        if (isNumeric) {
          final intValue = int.tryParse(value);
          if (intValue == null) {
            return 'Must be a whole number';
          }
          if (intValue < 0) {
            return 'Must be a positive number';
          }
        }
        return null;
      },
    );
  }

  // --- Widgets ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildTabSelector(),
              const SizedBox(height: 16),
              _buildDateSelector(),
              const SizedBox(height: 20),
              if (_selectedTab == 0) ...[
                _buildDailyCaloriesCard(),
                const SizedBox(height: 16),
                _buildMealCards(),
              ] else ...[
                // Placeholder for Workout Plan
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 50.0),
                    child: Text(
                      'Workout Plan Content (Tab ${_selectedTab + 1})',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      // Floating Action Button to add meals
      floatingActionButton: _selectedTab == 0
          ? FloatingActionButton(
        onPressed: _showAddMealDialog,
        backgroundColor: AppColors.primaryRed,
        foregroundColor: AppColors.textWhite,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      )
          : null,
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textWhite),
          onPressed: () {},
        ),
        const Text(
          'My Plan',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textWhite),
        ),
        IconButton(
          icon: const Icon(Icons.add, color: AppColors.textWhite),
          onPressed: () {
            // Re-using the header '+' button to add meals when on the diet tab
            if (_selectedTab == 0) {
              _showAddMealDialog();
            }
          },
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: 'Diet Plan',
              index: 0,
            ),
          ),
          Expanded(
            child: _buildTabButton(
              title: 'Workout Plan',
              index: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({required String title, required int index}) {
    final bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryRed : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: AppColors.primaryRed.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            )
          ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.textWhite : AppColors.textGrey,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _dates.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isSelected = index == _selectedDateIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDateIndex = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryRed : AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: AppColors.primaryRed.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  )
                ]
                    : null,
              ),
              child: Text(
                _dates[index],
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDailyCaloriesCard() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calorie Goal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daily Calories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textWhite),
              ),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 14),
                  children: [
                    TextSpan(
                      // Uses calculated current calories
                      text: '$_currentCalories',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textWhite),
                    ),
                    TextSpan(
                      // Uses defined calorie goal
                      text: ' / $_dailyCalorieGoal kcal',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Macronutrient Breakdown (Still static for this example)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF2a2a2a)),
                bottom: BorderSide(color: Color(0xFF2a2a2a)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem('120g', 'Protein'),
                Container(
                  width: 1,
                  height: 40,
                  color: const Color(0xFF2a2a2a),
                ),
                _buildMacroItem('150g', 'Carbs'),
                Container(
                  width: 1,
                  height: 40,
                  color: const Color(0xFF2a2a2a),
                ),
                _buildMacroItem('60g', 'Fat'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroItem(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textWhite),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: AppColors.textGrey, letterSpacing: 0.5),
        ),
      ],
    );
  }

  Widget _buildMealCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_meals.length, (index) {
        final meal = _meals[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _buildMealCard(meal, index),
        );
      }),
    );
  }

  Widget _buildMealCard(Meal meal, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          // Meal Title Row
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(100.0),
                      ),
                      child: Icon(meal.icon, color: AppColors.primaryRed, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textWhite),
                        ),
                        Text(
                          '${meal.calories} kcal',
                          style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textGrey,
                ),
              ],
            ),
          ),

          // Separator
          const Divider(color: Color(0xFF2a2a2a), height: 1),

          // Meal Description & Checkbox Row
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  meal.description,
                  style: TextStyle(
                    fontSize: 15,
                    color: meal.isCompleted ? AppColors.textWhite : AppColors.textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                GestureDetector(
                  onTap: () => _toggleMealCompletion(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: meal.isCompleted ? AppColors.primaryRed : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: meal.isCompleted ? AppColors.primaryRed : AppColors.textGrey,
                        width: 2,
                      ),
                    ),
                    child: meal.isCompleted
                        ? const Icon(
                      Icons.check,
                      color: AppColors.textWhite,
                      size: 16,
                    )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}