// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: ReferEarnScreen(),
//     );
//   }
// }
//
// class ReferEarnScreen extends StatefulWidget {
//   const ReferEarnScreen({super.key});
//
//   @override
//   _ReferEarnScreenState createState() => _ReferEarnScreenState();
// }
//
// class _ReferEarnScreenState extends State<ReferEarnScreen> {
//   int _selectedTabIndex = 0;
//   final String referralCode = 'FIT-XYZ123';
//
//   // Dummy data for the referral list
//   final List<Map<String, String>> _referralList = [
//     {"name": "Jane Doe", "invited": "2 days ago", "status": "Pending", "initials": "JD"},
//     {"name": "Mike Smith", "invited": "5 days ago", "status": "Pending", "initials": "MS"},
//     {"name": "Alex Wang", "invited": "1 week ago", "status": "Pending", "initials": "AW"},
//   ];
//
//   // --- Helper Widgets ---
//
//   Widget _buildReferralCard({
//     required String title,
//     required String subtitle,
//     required IconData icon,
//     required Color iconColor,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(16.0),
//       margin: const EdgeInsets.only(bottom: 12.0),
//       decoration: BoxDecoration(
//         color: Colors.grey[850],
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, color: iconColor, size: 40),
//           const SizedBox(height: 8),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Colors.redAccent,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             subtitle,
//             textAlign: TextAlign.center,
//             style: TextStyle(color: Colors.grey[400], fontSize: 12),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // NOTE: onTap uses a generic VoidCallback for placeholder action
//   Widget _buildShareOption(IconData icon, String label, Color color, VoidCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Column(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.grey[800],
//             child: Icon(icon, color: color, size: 28),
//           ),
//           const SizedBox(height: 4),
//           Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildReferralItem(Map<String, String> data, int index) {
//     Color initialColor = index % 3 == 0 ? Colors.purple : (index % 3 == 1 ? Colors.green : Colors.blue);
//
//     return ListTile(
//       contentPadding: EdgeInsets.zero,
//       leading: CircleAvatar(
//         backgroundColor: initialColor,
//         child: Text(data['initials']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//       ),
//       title: Text(data['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//       subtitle: Text("Invited: ${data['invited']!}", style: TextStyle(color: Colors.grey[400])),
//       trailing: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//         decoration: BoxDecoration(
//           color: Colors.transparent,
//           border: Border.all(color: Colors.grey[700]!),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           data['status']!,
//           style: const TextStyle(color: Colors.grey, fontSize: 12),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusTab(String text, int index, Color color) {
//     bool isSelected = _selectedTabIndex == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedTabIndex = index;
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(
//           color: isSelected ? color.withOpacity(0.2) : Colors.grey[850],
//           border: Border(
//             bottom: BorderSide(
//               color: isSelected ? color : Colors.transparent,
//               width: 3.0,
//             ),
//           ),
//         ),
//         child: Text(
//           text,
//           style: TextStyle(
//             color: isSelected ? Colors.white : Colors.grey[400],
//             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//           ),
//         ),
//       ),
//     );
//   }
//
//
//   // --- Main Build Method ---
//
//   @override
//   Widget build(BuildContext context) {
//     const Color primaryYellow = Color(0xFFFFEB3B);
//     const Color darkBackground = Color(0xFF1E1E1E);
//
//     return Scaffold(
//       backgroundColor: darkBackground,
//       appBar: AppBar(
//         backgroundColor: darkBackground,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () {},
//         ),
//         centerTitle: true,
//         title: const Text(
//           'Refer & Earn',
//           style: TextStyle(color: Colors.white, fontSize: 16),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: <Widget>[
//             // 1. Refer & Earn Header
//             const Center(
//               child: Text(
//                 'Refer a Friend, Get\nRewarded',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Share your code with friends and you both get rewarded when they sign up.',
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.grey[400], fontSize: 14),
//             ),
//             const SizedBox(height: 24),
//
//             // 2. Referral Code Box
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               decoration: BoxDecoration(
//                 color: Colors.grey[900],
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: primaryYellow, width: 2),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     referralCode,
//                     style: const TextStyle(
//                       color: primaryYellow,
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   InkWell(
//                     onTap: () {
//                       // Implement copy to clipboard logic here
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('Code copied!')),
//                       );
//                     },
//                     child: const Icon(Icons.copy, color: primaryYellow),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Center(
//               child: Text(
//                 'Tap to copy',
//                 style: TextStyle(color: Colors.grey, fontSize: 12),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // 3. Reward Cards (You Get / They Get)
//             _buildReferralCard(
//               title: '1 Month Free',
//               subtitle: 'When they subscribe to a yearly plan.',
//               icon: Icons.card_giftcard,
//               iconColor: Colors.red[700]!,
//             ),
//             _buildReferralCard(
//               title: '20% Off',
//               subtitle: 'On their first month\'s subscription.',
//               icon: Icons.discount,
//               iconColor: Colors.red[700]!,
//             ),
//
//             const SizedBox(height: 16),
//
//             // 4. Share Link Section
//             const Text(
//               'Share Your Linkus',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 // WhatsApp Share Button - Placeholder action
//                 _buildShareOption(
//                     Icons.whatsapp,
//                     'WhatsApp',
//                     Colors.green,
//                         () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('WhatsApp share action triggered (Placeholder)')),
//                       );
//                     }
//                 ),
//                 // SMS Share Button - Placeholder
//                 _buildShareOption(
//                     Icons.sms,
//                     'SMS',
//                     Colors.blue,
//                         () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('SMS share action triggered (Placeholder)')),
//                       );
//                     }
//                 ),
//                 // QR Code Share Button - Placeholder
//                 _buildShareOption(
//                     Icons.qr_code_2,
//                     'QR Code',
//                     Colors.grey,
//                         () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text('QR Code action triggered (Placeholder)')),
//                       );
//                     }
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//
//             // 5. Referral Status Tabs
//             const Text(
//               'Your Referral Status',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 _buildStatusTab('Invited (3)', 0, primaryYellow),
//                 const SizedBox(width: 8),
//                 _buildStatusTab('Joined (1)', 1, Colors.grey),
//                 const SizedBox(width: 8),
//                 _buildStatusTab('Rewards (1)', 2, Colors.grey),
//               ],
//             ),
//             const SizedBox(height: 16),
//
//             // 6. Referral List (Filtered based on _selectedTabIndex)
//             if (_selectedTabIndex == 0)
//               ..._referralList.asMap().entries.map((entry) {
//                 return _buildReferralItem(entry.value, entry.key);
//               }).toList(),
//
//             if (_selectedTabIndex != 0)
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 20.0),
//                 child: Center(
//                   child: Text(
//                     'No data in this category yet.',
//                     style: TextStyle(color: Colors.grey[500]),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//
//       // 7. Fixed Bottom Button
//       bottomNavigationBar: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: SizedBox(
//           height: 50,
//           child: ElevatedButton(
//             onPressed: () {
//               // Action for inviting more friends
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: primaryYellow,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'Invite More Friends',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }