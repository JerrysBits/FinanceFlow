// import 'dart:async';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:moneytracker/common/color_extension.dart';
// import 'package:moneytracker/common_widget/home_income.dart';
// import 'package:moneytracker/view/home/helper.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart';
// import 'package:moneytracker/view/home_Expense_info/delete_dialog.dart';
// import 'package:moneytracker/view/home_Expense_info/home_expense_info_view.dart';

// class HomeView extends StatefulWidget {
//   const HomeView({super.key});

//   @override
//   State<HomeView> createState() => _HomeViewState();
// }

// class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
//   // --- All The Existing Logic is Preserved ---
//   bool isSubscription = true; // true for Expense, false for Income
//   List<Map<String, dynamic>> transactionData = [];
//   double highestExpense = 0.0;
//   double lowestExpense = 0.0;
//   double monthTotalExpense = 0.0;
//   double monthTotal = 0.0;
//   double percentage = 0.0;
//   bool isLoading = false;
//   final dbHelper = DatabaseHelper();
//   late final StreamSubscription _dbSubscription;
//   String username = "";
//   String email = "";
//   bool isWeekly = false; // false = Monthly (default), true = Weekly

//   int unsyncCount = 0;
//   final DatabaseHelper _databaseHelper = DatabaseHelper();

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   Future<void> _loadUserData() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) return; // No logged-in user

//     final userData = await _databaseHelper.getUser(user.uid);
//     if (userData != null) {
//       setState(() {
//         username = userData['username'] ?? '';
//         email = userData['email'] ?? '';
//       });
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//     _fetchTransactionData();
//     _dbSubscription = dbHelper.onChange.listen((_) => _fetchTransactionData());

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _fadeAnimation =
//         Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeIn,
//     ));

//     _slideAnimation =
//         Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
//             CurvedAnimation(
//                 parent: _animationController, curve: Curves.easeOut));
//   }

//   @override
//   void dispose() {
//     _dbSubscription.cancel();
//     _animationController.dispose();
//     super.dispose();
//   }
//   Future<void> _fetchTransactionData() async {
//     setState(() => isLoading = true);

//     String type = isSubscription ? 'Expense' : 'Income';

//     List<Map<String, dynamic>> allTransactions;

//     if (isWeekly) {
//       allTransactions = await dbHelper.getTransactionsForWeek(
//         transactionType: type,
//       );
//     } else {
//       allTransactions = await dbHelper.getTransactionsForMonth();

//       //FILTER TYPE MANUALLY (IMPORTANT)
//       allTransactions =
//           allTransactions.where((t) => t['transaction_type'] == type).toList();
//     }

//     // SORT (important for consistency)
//     allTransactions = List<Map<String, dynamic>>.from(allTransactions);

//     allTransactions.sort((a, b) {
//       return DateTime.parse(b['date']).compareTo(DateTime.parse(a['date']));
//     });

//     double totalExpenses = 0.0;
//     double totalIncome = 0.0;
//     double highestExpenseValue = 0.0;
//     double lowestExpenseValue = double.infinity;

//     for (var t in allTransactions) {
//       double amount = (t['amount'] as num).toDouble();

//       if (t['transaction_type'] == 'Expense') {
//         totalExpenses += amount;
//         if (amount > highestExpenseValue) highestExpenseValue = amount;
//         if (amount < lowestExpenseValue) lowestExpenseValue = amount;
//       } else {
//         totalIncome += amount;
//       }
//     }

//     if (lowestExpenseValue == double.infinity) lowestExpenseValue = 0.0;

//     double computedPercentage =
//         totalIncome == 0 ? 0 : (totalExpenses * 100) / totalIncome;

//     setState(() {
//       transactionData = allTransactions;
//       monthTotalExpense = totalExpenses;
//       monthTotal = totalIncome;
//       highestExpense = highestExpenseValue;
//       lowestExpense = lowestExpenseValue;
//       percentage = computedPercentage.clamp(0, 100);
//       isLoading = false;
//     });

//     _animationController.forward(from: 0.0);
//   }

//   // --- Helper methods for UI colors and text based on data ---
//   Color getSpendingColor() {
//     if (percentage <= 40) return Colors.green;
//     if (percentage <= 70) return Colors.yellow;
//     return Colors.red;
//   }

//   String getSpendingCategory() {
//     if (percentage <= 20) return "Excellent";
//     if (percentage <= 40) return "Good";
//     if (percentage <= 60) return "Moderate";
//     if (percentage <= 80) return "High";
//     return "Critical";
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color(0xFF2E7D32), // Dark Green
//               Color(0xFF1B5E20), // Darker Green
//               Color(0xFF0D4E14), // Darkest Green
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(vertical: 30),
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: SlideTransition(
//                 position: _slideAnimation,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildHeader(),
//                     const SizedBox(height: 20),
//                     _buildBalanceCard(),
//                     const SizedBox(height: 20),
//                     _buildStatsRow(),
//                     const SizedBox(height: 30),
//                     _buildTransactionsSection(),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // --- New UI Builder Widgets ---

//   Widget _buildHeader() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 username.isNotEmpty
//                     ? "$username, You're Welcome to"
//                     : "Loading...",
//                 style: TextStyle(
//                   color: TColor.white,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               Text(
//                 "Yabatech FinSense",
//                 style: TextStyle(
//                   fontSize: 25,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//           Container(
//             width: 50,
//             height: 50,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border:
//                   Border.all(color: Colors.white.withOpacity(0.3), width: 2),
//             ),
//             child: const Icon(
//               Icons.person_outline,
//               color: Colors.white,
//               size: 28,
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildBalanceCard() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(24),
//           border: Border.all(color: Colors.white.withOpacity(0.2)),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'This Month\'s Spending',
//                   style: TextStyle(
//                     color: Colors.white70,
//                     fontSize: 16,
//                   ),
//                 ),
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: getSpendingColor().withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     getSpendingCategory(),
//                     style: TextStyle(
//                       color: getSpendingColor(),
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Text(
//               HomeHelper.formatNairaCurrency(monthTotalExpense),
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 40,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 20),
//             Row(
//               children: [
//                 Expanded(
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(10),
//                     child: LinearProgressIndicator(
//                       value: percentage / 100,
//                       minHeight: 8,
//                       backgroundColor: Colors.white.withOpacity(0.2),
//                       valueColor:
//                           AlwaysStoppedAnimation<Color>(getSpendingColor()),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Text(
//                   '${percentage.toStringAsFixed(0)}%',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'of ${HomeHelper.formatNairaCurrency(monthTotal)} total income',
//               style: const TextStyle(
//                 color: Colors.white70,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatsRow() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Row(
//         children: [
//           Expanded(
//             child: _buildStatCard(
//               title: 'Highest',
//               value: HomeHelper.formatNairaCurrency(highestExpense),
//               icon: Icons.arrow_circle_up_rounded,
//               color: Colors.red.shade300,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: _buildStatCard(
//               title: 'Lowest',
//               value: HomeHelper.formatNairaCurrency(lowestExpense),
//               icon: Icons.arrow_circle_down_rounded,
//               color: Colors.green.shade300,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: _buildStatCard(
//               title: 'Daily Avg',
//               value: HomeHelper.formatNairaCurrency(
//                   monthTotalExpense / HomeHelper.getDaysInCurrentMonth()),
//               icon: Icons.calculate_outlined,
//               color: Colors.blue.shade300,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.2)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: color, size: 28),
//           const SizedBox(height: 8),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 16,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             title,
//             style: const TextStyle(
//               color: Colors.white70,
//               fontSize: 12,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTransactionsSection() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Recent Activity',
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 16),
//           _buildSegmentedControl(),
//           const SizedBox(height: 16),
//           _buildTimeFilter(),
//           const SizedBox(height: 16),
//           if (isLoading)
//             const Center(
//               child: Padding(
//                 padding: EdgeInsets.all(2.0),
//                 child: CircularProgressIndicator(color: Colors.white),
//               ),
//             )
//           else if (transactionData.isNotEmpty)
//             ListView.builder(
//               padding: EdgeInsets.zero,
//               physics: const NeverScrollableScrollPhysics(),
//               shrinkWrap: true,
//               itemCount: transactionData.length,
//               itemBuilder: (context, index) {
//                 var transaction = transactionData[index];
//                 return _buildTransactionTile(transaction);
//               },
//             )
//           else
//             _buildEmptyState(),
//         ],
//       ),
//     );
//   }

//   Widget _buildSegmentedControl() {
//     return Container(
//       height: 50,
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.25),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: _buildSegmentButton("Expenses", true),
//           ),
//           Expanded(
//             child: _buildSegmentButton("Income", false),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSegmentButton(String title, bool isExpenseButton) {
//     bool isActive = (isExpenseButton && isSubscription) ||
//         (!isExpenseButton && !isSubscription);
//     return GestureDetector(
//       onTap: () {
//         if ((isExpenseButton && !isSubscription) ||
//             (!isExpenseButton && isSubscription)) {
//           setState(() {
//             isSubscription = isExpenseButton;
//             _fetchTransactionData();
//           });
//         }
//       },
//       child: Container(
//         margin: const EdgeInsets.all(5),
//         decoration: BoxDecoration(
//           color: isActive ? Colors.white : Colors.transparent,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Center(
//           child: Text(
//             title,
//             style: TextStyle(
//               color: isActive ? const Color(0xFF1B5E20) : Colors.white,
//               fontWeight: FontWeight.bold,
//               fontSize: 16,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTransactionTile(Map<String, dynamic> transaction) {
//     bool isExpense = isSubscription;
//     // String name =
//     //     isExpense ? transaction['category'] : transaction['description'];
//     String iconPath = transaction['categoryImg'] ??
//         "assets/img/subscription_icon.png"; // Fallback icon
//     String amount =
//         HomeHelper.formatNairaCurrency(transaction['amount']).toString();
//     String date = transaction['date'];
//     String category = transaction['category'];
//     String description = transaction['description'];

//     return InkWell(
//       onTap: () {
//         if (isExpense) {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => HomeExpenseInfoView(
//                 sObj: {
//                   "date": date,
//                   "icon": iconPath,
//                   "name": category, // ALWAYS CATEGORY
//                   "price": amount,
//                 },
//                 onCallBack: () => _fetchTransactionData(),
//               ),
//             ),
//           );
//         } else {
//           showDialog(
//             context: context,
//             builder: (BuildContext context) {
//               return TransactionDeleteDialog(
//                 transactionType: transaction['transaction_type'],
//                 name: category,
//                 icon: iconPath,
//                 price: amount,
//                 date: date,
//                 dbHelper: dbHelper,
//                 onDeleteSuccess: () => _fetchTransactionData(),
//               );
//             },
//           );
//         }
//       },
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 12),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 50,
//               height: 50,
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Image.asset(iconPath, color: Colors.white),
//               ),
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     category,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     date,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.7),
//                       fontSize: 12,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Text(
//               isExpense ? '- $amount' : '+ $amount',
//               style: TextStyle(
//                 color: isExpense ? Colors.white : Colors.greenAccent,
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 60),
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.receipt_long_outlined,
//               size: 60,
//               color: Colors.white.withOpacity(0.5),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No transactions yet',
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.7),
//                 fontSize: 18,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Add a new ${isSubscription ? 'expense' : 'income'} to see it here.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.5),
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTimeFilter() {
//     return Container(
//       height: 35,
//       margin: const EdgeInsets.symmetric(horizontal: 20),
//       decoration: BoxDecoration(
//         color: Colors.black.withOpacity(0.25),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 if (isWeekly) {
//                   setState(() {
//                     isWeekly = false;
//                     _fetchTransactionData();
//                   });
//                 }
//               },
//               child: Container(
//                 margin: const EdgeInsets.all(5),
//                 decoration: BoxDecoration(
//                   color: !isWeekly ? Colors.white : Colors.transparent,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Center(
//                   child: Text(
//                     "Monthly",
//                     style: TextStyle(
//                       color: !isWeekly ? const Color(0xFF1B5E20) : Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 if (!isWeekly) {
//                   setState(() {
//                     isWeekly = true;
//                     _fetchTransactionData();
//                   });
//                 }
//               },
//               child: Container(
//                 margin: const EdgeInsets.all(5),
//                 decoration: BoxDecoration(
//                   color: isWeekly ? Colors.white : Colors.transparent,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Center(
//                   child: Text(
//                     "Weekly",
//                     style: TextStyle(
//                       color: isWeekly ? const Color(0xFF1B5E20) : Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:moneytracker/common/color_extension.dart';
import 'package:moneytracker/common_widget/home_income.dart';
import 'package:moneytracker/view/home/helper.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';
import 'package:moneytracker/view/home_Expense_info/delete_dialog.dart';
import 'package:moneytracker/view/home_Expense_info/home_expense_info_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  // --- All The Existing Logic is Preserved ---
  bool isSubscription = true; // true for Expense, false for Income
  List<Map<String, dynamic>> transactionData = [];
  double highestExpense = 0.0;
  double lowestExpense = 0.0;
  double monthTotalExpense = 0.0;
  double monthTotal = 0.0;
  double percentage = 0.0;
  bool isLoading = false;
  final dbHelper = DatabaseHelper();
  late final StreamSubscription _dbSubscription;
  String username = "";
  String email = "";
  bool isWeekly = false; // false = Monthly (default), true = Weekly

  int unsyncCount = 0;
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // No logged-in user

    final userData = await _databaseHelper.getUser(user.uid);
    if (userData != null) {
      setState(() {
        username = userData['username'] ?? '';
        email = userData['email'] ?? '';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _fetchTransactionData();
    _dbSubscription = dbHelper.onChange.listen((_) => _fetchTransactionData());

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
            CurvedAnimation(
                parent: _animationController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _dbSubscription.cancel();
    _animationController.dispose();
    super.dispose();
  }
  
  // Future<void> _fetchTransactionData() async {
  //   setState(() => isLoading = true);

  //   String type = isSubscription ? 'Expense' : 'Income';

  //   List<Map<String, dynamic>> allTransactions;

  //   if (isWeekly) {
  //     allTransactions = await dbHelper.getTransactionsForWeek(
  //       transactionType: type,
  //     );
  //   } else {
  //     allTransactions = await dbHelper.getTransactionsForMonth();

  //     //FILTER TYPE MANUALLY (IMPORTANT)
  //     allTransactions =
  //         allTransactions.where((t) => t['transaction_type'] == type).toList();
  //   }

  //   // SORT (important for consistency)
  //   allTransactions = List<Map<String, dynamic>>.from(allTransactions);

  //   allTransactions.sort((a, b) {
  //     return DateTime.parse(b['date']).compareTo(DateTime.parse(a['date']));
  //   });

  //   double totalExpenses = 0.0;
  //   double totalIncome = 0.0;
  //   double highestExpenseValue = 0.0;
  //   double lowestExpenseValue = double.infinity;

  //   for (var t in allTransactions) {
  //     double amount = (t['amount'] as num).toDouble();

  //     if (t['transaction_type'] == 'Expense') {
  //       totalExpenses += amount;
  //       if (amount > highestExpenseValue) highestExpenseValue = amount;
  //       if (amount < lowestExpenseValue) lowestExpenseValue = amount;
  //     } else {
  //       totalIncome += amount;
  //     }
  //   }

  //   if (lowestExpenseValue == double.infinity) lowestExpenseValue = 0.0;

  //   double computedPercentage =
  //       totalIncome == 0 ? 0 : (totalExpenses * 100) / totalIncome;

  //   setState(() {
  //     transactionData = allTransactions;
  //     monthTotalExpense = totalExpenses;
  //     monthTotal = totalIncome;
  //     highestExpense = highestExpenseValue;
  //     lowestExpense = lowestExpenseValue;
  //     percentage = computedPercentage.clamp(0, 100);
  //     isLoading = false;
  //   });

  //   _animationController.forward(from: 0.0);
  // }
  Future<void> _fetchTransactionData() async {
  setState(() => isLoading = true);

  // Fetch all transactions for the month (or week if needed)
  final allTransactions = await dbHelper.getTransactionsForMonth();

  // Calculate totals for the balance card (always include all transactions)
  double totalExpenses = 0.0;
  double totalIncome = 0.0;
  double highestExpenseValue = 0.0;
  double lowestExpenseValue = double.infinity;

  for (var t in allTransactions) {
    double amount = (t['amount'] as num).toDouble();
    if (t['transaction_type'] == 'Expense') {
      totalExpenses += amount;
      if (amount > highestExpenseValue) highestExpenseValue = amount;
      if (amount < lowestExpenseValue) lowestExpenseValue = amount;
    } else if (t['transaction_type'] == 'Income') {
      totalIncome += amount;
    }
  }

  if (lowestExpenseValue == double.infinity) lowestExpenseValue = 0.0;

  // Filter transactions **only for the list display**
  final filteredTransactions = allTransactions
      .where((t) =>
          t['transaction_type'] == (isSubscription ? 'Expense' : 'Income'))
      .toList();

  // Sort filtered list by date (latest first)
  filteredTransactions.sort((a, b) {
    DateTime dateA = DateTime.parse(a['date']);
    DateTime dateB = DateTime.parse(b['date']);
    return dateB.compareTo(dateA);
  });

  // Compute percentage for the balance card
  double computedPercentage =
      totalIncome == 0 ? 0 : (totalExpenses * 100) / totalIncome;
  computedPercentage = computedPercentage.clamp(0, 100);

  // Optional delay for smooth UI
  await Future.delayed(const Duration(milliseconds: 200));

  // Update state
  setState(() {
    transactionData = filteredTransactions; 
    monthTotalExpense = totalExpenses;      
    monthTotal = totalIncome;               
    highestExpense = highestExpenseValue;
    lowestExpense = lowestExpenseValue;
    percentage = computedPercentage;
    isLoading = false;
  });

  _animationController.forward(from: 0.0);
}

  // --- Helper methods for UI colors and text based on data ---
  Color getSpendingColor() {
    if (percentage <= 40) return Colors.green;
    if (percentage <= 70) return Colors.yellow;
    return Colors.red;
  }

  String getSpendingCategory() {
    if (percentage <= 20) return "Excellent";
    if (percentage <= 40) return "Good";
    if (percentage <= 60) return "Moderate";
    if (percentage <= 80) return "High";
    return "Critical";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2E7D32), // Dark Green
              Color(0xFF1B5E20), // Darker Green
              Color(0xFF0D4E14), // Darkest Green
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildBalanceCard(),
                    const SizedBox(height: 20),
                    _buildStatsRow(),
                    const SizedBox(height: 30),
                    _buildTransactionsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- New UI Builder Widgets ---

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                username.isNotEmpty
                    ? "$username, You're Welcome to"
                    : "Loading...",
                style: TextStyle(
                  color: TColor.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                "Yabatech FinSense",
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: const Icon(
              Icons.person_outline,
              color: Colors.white,
              size: 28,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'This Month\'s Spending',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: getSpendingColor().withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    getSpendingCategory(),
                    style: TextStyle(
                      color: getSpendingColor(),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              HomeHelper.formatNairaCurrency(monthTotalExpense),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percentage / 100,
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor:
                          AlwaysStoppedAnimation<Color>(getSpendingColor()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'of ${HomeHelper.formatNairaCurrency(monthTotal)} total income',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'Highest',
              value: HomeHelper.formatNairaCurrency(highestExpense),
              icon: Icons.arrow_circle_up_rounded,
              color: Colors.red.shade300,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'Lowest',
              value: HomeHelper.formatNairaCurrency(lowestExpense),
              icon: Icons.arrow_circle_down_rounded,
              color: Colors.green.shade300,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'Daily Avg',
              value: HomeHelper.formatNairaCurrency(
                  monthTotalExpense / HomeHelper.getDaysInCurrentMonth()),
              icon: Icons.calculate_outlined,
              color: Colors.blue.shade300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activity',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSegmentedControl(),
          const SizedBox(height: 16),
          _buildTimeFilter(),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(2.0),
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          else if (transactionData.isNotEmpty)
            ListView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: transactionData.length,
              itemBuilder: (context, index) {
                var transaction = transactionData[index];
                return _buildTransactionTile(transaction);
              },
            )
          else
            _buildEmptyState(),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSegmentButton("Expenses", true),
          ),
          Expanded(
            child: _buildSegmentButton("Income", false),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentButton(String title, bool isExpenseButton) {
    bool isActive = (isExpenseButton && isSubscription) ||
        (!isExpenseButton && !isSubscription);
    return GestureDetector(
      onTap: () {
        if ((isExpenseButton && !isSubscription) ||
            (!isExpenseButton && isSubscription)) {
          setState(() {
            isSubscription = isExpenseButton;
            _fetchTransactionData();
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isActive ? const Color(0xFF1B5E20) : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(Map<String, dynamic> transaction) {
    bool isExpense = isSubscription;
    // String name =
    //     isExpense ? transaction['category'] : transaction['description'];
    String iconPath = transaction['categoryImg'] ??
        "assets/img/subscription_icon.png"; // Fallback icon
    String amount =
        HomeHelper.formatNairaCurrency(transaction['amount']).toString();
    String date = transaction['date'];
    String category = transaction['category'];
    String description = transaction['description'];

    return InkWell(
      onTap: () {
        if (isExpense) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HomeExpenseInfoView(
                sObj: {
                  "date": date,
                  "icon": iconPath,
                  "name": category, // ALWAYS CATEGORY
                  "price": amount,
                },
                onCallBack: () => _fetchTransactionData(),
              ),
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return TransactionDeleteDialog(
                transactionType: transaction['transaction_type'],
                name: category,
                icon: iconPath,
                price: amount,
                date: date,
                dbHelper: dbHelper,
                onDeleteSuccess: () => _fetchTransactionData(),
              );
            },
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.asset(iconPath, color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              isExpense ? '- $amount' : '+ $amount',
              style: TextStyle(
                color: isExpense ? Colors.white : Colors.greenAccent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 60,
              color: Colors.white.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a new ${isSubscription ? 'expense' : 'income'} to see it here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeFilter() {
    return Container(
      height: 35,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (isWeekly) {
                  setState(() {
                    isWeekly = false;
                    _fetchTransactionData();
                  });
                }
              },
              child: Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: !isWeekly ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "Monthly",
                    style: TextStyle(
                      color: !isWeekly ? const Color(0xFF1B5E20) : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (!isWeekly) {
                  setState(() {
                    isWeekly = true;
                    _fetchTransactionData();
                  });
                }
              },
              child: Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: isWeekly ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    "Weekly",
                    style: TextStyle(
                      color: isWeekly ? const Color(0xFF1B5E20) : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
