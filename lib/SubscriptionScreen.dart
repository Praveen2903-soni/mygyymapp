import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'AppColors.dart';
import 'MembershipDetailsScreen.dart';

enum PlanType { basic, standard, premium }

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _isAutoRenewalEnabled = true;
  PlanType _selectedPlan = PlanType.standard;
  PlanType? _currentActivePlan;

  @override
  void initState() {
    super.initState();
    _loadSubscriptionData();
  }

  // --- LOAD SAVED PLAN ---
  Future<void> _loadSubscriptionData() async {
    final prefs = await SharedPreferences.getInstance();
    bool isSubscribed = prefs.getBool('is_subscribed') ?? false;
    String? savedPlan = prefs.getString('plan_type');

    setState(() {
      if (isSubscribed && savedPlan != null) {
        if (savedPlan == "basic") _currentActivePlan = PlanType.basic;
        if (savedPlan == "standard") _currentActivePlan = PlanType.standard;
        if (savedPlan == "premium") _currentActivePlan = PlanType.premium;

        if (_currentActivePlan != null) {
          _selectedPlan = _currentActivePlan!;
        }
      }
    });
  }

  void _selectPlan(PlanType plan) {
    setState(() {
      _selectedPlan = plan;
    });
  }

  // --- BUY PLAN & NAVIGATE LOGIC ---
  Future<void> _confirmPlanSelection(PlanType plan) async {
    if (plan != _currentActivePlan) {
      // 1. Simulate Processing
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Processing Payment...')),
      );

      await Future.delayed(const Duration(seconds: 1));

      // 2. Save Data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_subscribed', true);
      await prefs.setString('plan_type', plan.name);

      setState(() {
        _currentActivePlan = plan;
        _selectedPlan = plan;
      });

      if (mounted) {
        // 3. NAVIGATE TO MEMBERSHIP PAGE
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MembershipDetailsScreen()),
        );
      }
    }
  }

  // --- PAUSE MEMBERSHIP LOGIC ---
  void _pauseMembership() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: const Text("Pause Membership?", style: TextStyle(color: Colors.white)),
        content: const Text("You can pause your membership for up to 3 months. You won't be charged during this time.", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: AppColors.textGrey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Membership Paused for 30 days")),
              );
            },
            child: const Text("Pause Now", style: TextStyle(color: AppColors.accentYellow)),
          ),
        ],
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
        title: const Text("Subscription Details", style: TextStyle(color: AppColors.textWhite)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textWhite),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header Text
              const Padding(
                padding: EdgeInsets.only(top: 8.0, bottom: 24.0),
                child: Text(
                  'Your fitness journey\ncontinues here.',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                  ),
                ),
              ),

              // --- SUBSCRIPTION PLANS ---

              // Basic Plan
              SubscriptionPlanCard(
                planType: PlanType.basic,
                title: 'Basic',
                currentPrice: '₹1999',
                originalPrice: '₹2499',
                isSelected: _selectedPlan == PlanType.basic,
                isCurrentActivePlan: _currentActivePlan == PlanType.basic,
                features: const ['Full gym access', 'Basic fitness classes', 'Locker room access'],
                onPlanSelected: _selectPlan,
                onButtonPressed: () => _confirmPlanSelection(PlanType.basic),
              ),
              const SizedBox(height: 16),

              // Standard Plan
              SubscriptionPlanCard(
                planType: PlanType.standard,
                title: 'Standard',
                currentPrice: '₹2999',
                originalPrice: '₹3999',
                isSelected: _selectedPlan == PlanType.standard,
                isCurrentActivePlan: _currentActivePlan == PlanType.standard,
                features: const ['All basic features', 'Advanced classes', 'Sauna access'],
                onPlanSelected: _selectPlan,
                onButtonPressed: () => _confirmPlanSelection(PlanType.standard),
              ),
              const SizedBox(height: 16),

              // Premium Plan
              SubscriptionPlanCard(
                planType: PlanType.premium,
                title: 'Premium',
                currentPrice: '₹4999',
                originalPrice: '₹6499',
                isSelected: _selectedPlan == PlanType.premium,
                isCurrentActivePlan: _currentActivePlan == PlanType.premium,
                features: const ['All standard features', '1 Personal training', '2 Guest passes'],
                onPlanSelected: _selectPlan,
                onButtonPressed: () => _confirmPlanSelection(PlanType.premium),
              ),
              const SizedBox(height: 32),

              // --- MEMBERSHIP MANAGEMENT ---
              const Text(
                'Manage Your Membership',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textWhite),
              ),
              const SizedBox(height: 16),

              // 1. Auto-Renewal
              MembershipTile(
                icon: Icons.refresh,
                title: 'Auto-Renewal',
                subtitle: 'Renews automatically next month',
                trailing: Switch(
                  value: _isAutoRenewalEnabled,
                  onChanged: (bool value) => setState(() => _isAutoRenewalEnabled = value),
                  activeColor: AppColors.primaryRed,
                  inactiveThumbColor: AppColors.textGrey,
                  inactiveTrackColor: AppColors.textGrey.withOpacity(0.3),
                ),
                onTap: () {},
              ),

              // 2. Manual Renewal (Also navigates to Membership Page)
              MembershipTile(
                icon: Icons.credit_card,
                title: 'Manual Renewal',
                subtitle: 'Make a one-time payment now',
                trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MembershipDetailsScreen()),
                  );
                },
              ),

              // 3. Upgrade Plan
              MembershipTile(
                icon: Icons.trending_up,
                title: 'Upgrade Plan',
                subtitle: 'Switch to a higher tier for more benefits',
                trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Select a Premium plan above to upgrade.")));
                },
              ),

              // 4. Pause Membership
              MembershipTile(
                icon: Icons.pause_circle_filled,
                title: 'Pause Membership',
                subtitle: 'Temporarily suspend your plan',
                trailing: const Icon(Icons.chevron_right, color: AppColors.textGrey),
                onTap: _pauseMembership,
              ),

              const SizedBox(height: 40),
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'By continuing, you agree to our Terms of Service. Cancellations must be made 24 hours before renewal.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// --- REUSABLE WIDGETS ---

class SubscriptionPlanCard extends StatelessWidget {
  final PlanType planType;
  final String title;
  final String currentPrice;
  final String originalPrice;
  final bool isSelected;
  final bool isCurrentActivePlan;
  final List<String> features;
  final void Function(PlanType) onPlanSelected;
  final VoidCallback onButtonPressed;

  const SubscriptionPlanCard({
    super.key,
    required this.planType,
    required this.title,
    required this.currentPrice,
    required this.originalPrice,
    required this.isSelected,
    required this.isCurrentActivePlan,
    required this.features,
    required this.onPlanSelected,
    required this.onButtonPressed,
  });

  String get buttonText {
    if (isCurrentActivePlan) return 'Current Plan';
    if (isSelected) return 'Continue to Payment';
    return 'Select Plan';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onPlanSelected(planType),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primaryRed, width: 2)
              : Border.all(color: Colors.transparent),
        ),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textWhite),
                ),
                if (isCurrentActivePlan)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: AppColors.accentYellow.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.accentYellow)
                    ),
                    child: const Text(
                      'Current Plan',
                      style: TextStyle(color: AppColors.accentYellow, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(currentPrice, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textWhite)),
                const SizedBox(width: 8),
                Text(
                  originalPrice,
                  style: const TextStyle(fontSize: 16, color: AppColors.textGrey, decoration: TextDecoration.lineThrough, decorationColor: AppColors.textGrey),
                ),
                const SizedBox(width: 8),
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text('/ mo', style: TextStyle(fontSize: 16, color: AppColors.textGrey)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ...features.map((feature) => FeatureTile(feature: feature)),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isCurrentActivePlan ? null : onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCurrentActivePlan ? AppColors.cardSurface : AppColors.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: isCurrentActivePlan ? const BorderSide(color: AppColors.textGrey) : BorderSide.none,
                  ),
                ),
                child: Text(
                  buttonText,
                  style: TextStyle(
                    color: isCurrentActivePlan ? AppColors.textGrey : AppColors.textWhite,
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

class FeatureTile extends StatelessWidget {
  final String feature;
  const FeatureTile({super.key, required this.feature});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check, color: AppColors.primaryRed, size: 18),
          const SizedBox(width: 10),
          Text(feature, style: const TextStyle(fontSize: 16, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

class MembershipTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  const MembershipTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.textGrey),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textWhite)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 14, color: AppColors.textGrey)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}