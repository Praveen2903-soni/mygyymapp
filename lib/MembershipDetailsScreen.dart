import 'package:flutter/material.dart';


import 'AppColors.dart';
import 'PaymentPage.dart';

class MembershipDetailsScreen extends StatelessWidget {
  const MembershipDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: AppColors.textWhite),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Membership & Payments',
          style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: const [
          // 1. Current Membership Section
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'CURRENT MEMBERSHIP',
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 15),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: CurrentMembershipCard(),
          ),

          // 2. Membership History Section
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'MEMBERSHIP HISTORY',
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 15),
          MembershipHistory(),

          // 3. Manage Subscription Section
          SizedBox(height: 30),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text(
              'MANAGE SUBSCRIPTION',
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 15),
          ManageSubscription(),
        ],
      ),

      // 4. Pay Button at the bottom
      bottomNavigationBar: const BottomRenewalBar(),
    );
  }
}

// 1. Current Membership Card Widget
class CurrentMembershipCard extends StatelessWidget {
  const CurrentMembershipCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.textGrey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Premium Annual',
                style: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentYellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.accentYellow.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.accentYellow,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Active',
                      style: TextStyle(
                        color: AppColors.accentYellow,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Your current plan is active and renews on\nDec 24, 2025.',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// 2. Membership History Widget
class MembershipHistory extends StatelessWidget {
  const MembershipHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _HistoryItem(
          title: 'Premium Annual',
          dateRange: 'Jan 2024 - Jan 2025',
          status: 'Expired',
        ),
        Divider(color: AppColors.textGrey.withOpacity(0.2), height: 1.0, indent: 20, endIndent: 20),
        const _HistoryItem(
          title: 'Pro Monthly',
          dateRange: 'Dec 2023 - Jan 2024',
          status: 'Expired',
        ),
      ],
    );
  }
}

// History Item Detail Widget
class _HistoryItem extends StatelessWidget {
  final String title;
  final String dateRange;
  final String status;

  const _HistoryItem({
    required this.title,
    required this.dateRange,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cardSurface, // Background for list items
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: const Icon(Icons.history, color: AppColors.textGrey, size: 20),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateRange,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            status,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// 3. Manage Subscription Widget
class ManageSubscription extends StatelessWidget {
  const ManageSubscription({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ActionItem(
          icon: Icons.cached,
          title: 'Change Plan',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon")));
          },
        ),
        Divider(color: AppColors.textGrey.withOpacity(0.2), height: 1.0, indent: 20, endIndent: 20),
        _ActionItem(
          icon: Icons.credit_card_outlined,
          title: 'Update Payment Method',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Feature coming soon")));
          },
        ),
      ],
    );
  }
}

// Action Item Detail Widget
class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: AppColors.cardSurface,
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Icon(icon, color: AppColors.textWhite, size: 20),
                ),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Icon(Icons.arrow_forward_ios, color: AppColors.textGrey, size: 14),
          ],
        ),
      ),
    );
  }
}

// 4. Bottom Renewal Button Widget (UPDATED)
class BottomRenewalBar extends StatelessWidget {
  const BottomRenewalBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: ElevatedButton(
        onPressed: () {
          // --- NAVIGATION TO PAYMENT PAGE ---
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PaymentPage(
                planName: "Manual Renewal",
                price: 1999.00, // Pass the default renewal price
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          minimumSize: const Size(double.infinity, 55),
          elevation: 0,
        ),
        child: const Text(
          'Make Payment',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}