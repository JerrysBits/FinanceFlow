// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:moneytracker/common/color_extension.dart';
// import 'package:moneytracker/common_widget/budgets_row.dart';
// import 'package:moneytracker/common_widget/custom_arc_180_painter.dart';
// import 'package:moneytracker/common_widget/show_add_category_dialog.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart';
// import 'package:intl/intl.dart';

// class SpendingBudgetsView extends StatefulWidget {
//   const SpendingBudgetsView({super.key});

//   @override
//   State<SpendingBudgetsView> createState() => _SpendingBudgetsViewState();
// }

// class _SpendingBudgetsViewState extends State<SpendingBudgetsView> {
//   List<Map<String, dynamic>> budgetArr = [];
//   double totalExpense = 0.0;

//   Map<String, String> categoryImages = {
//     "Food": "assets/add_icons/hot-pot.png",
//     "Transportation": "assets/add_icons/commuting.png",
//     "Miscellaneous": "assets/add_icons/magic-box.png",
//     "Entertainment": "assets/add_icons/popcorn.png",
//   };

//   String getDisplayCategoryName(String category) {
//     switch (category) {
//       case 'Transportation':
//         return 'Transportation';
//       case 'Food':
//         return 'Food';
//       case 'Miscellaneous':
//         return 'Miscellaneous';
//       case 'Entertainment':
//         return 'Entertainment';
//       default:
//         return category;
//     }
//   }

//   List<ArcValueModel> arcValues = []; // List to hold arc values

//   @override
//   void initState() {
//     super.initState();
//     fetchBudgetData();
//   }

//   Future<void> fetchBudgetData() async {
//     final dbHelper = DatabaseHelper();
//     String currentMonth = getCurrentMonth();

//     List<Map<String, dynamic>> budgets =
//         await dbHelper.getBudgetsForMonth(currentMonth);
//     List<Map<String, dynamic>> transactions =
//         await dbHelper.getTransactionsForMonth();

//     Map<String, double> amountSpentMap = {};
//     totalExpense = 0;

//     for (var transaction in transactions) {
//       String category = transaction['category'];
//       double amount = transaction['amount'];
//       totalExpense += amount;

//       if (amountSpentMap.containsKey(category)) {
//         amountSpentMap[category] = amountSpentMap[category]! + amount;
//       } else {
//         amountSpentMap[category] = amount;
//       }
//     }

//     // print("else: " + totalExpense.toString());

//     budgetArr = budgets.map((budget) {
//       String category = budget['category'];
//       double totalBudget = budget['budget'];
//       double amountSpent = amountSpentMap[category] ?? 0.0;
//       double leftAmount = totalBudget - amountSpent;
//       String displayCategory = getDisplayCategoryName(category);

//       if (totalExpense > 0) {
//         double percentage = (amountSpent / totalExpense) * 100;

//         Color arcColor;

//         switch (category) {
//           case 'Food':
//             arcColor = Colors.orange;
//             break;
//           case 'Transportation':
//             arcColor = Colors.blue;
//             break;
//           case 'Entertainment':
//             arcColor = Colors.purple;
//             break;
//           case 'Miscellaneous':
//             arcColor = Colors.green;
//             break;
//           default:
//             arcColor = Colors.grey;
//         }

//         arcValues.add(ArcValueModel(
//           color: arcColor,
//           value: percentage,
//         ));
//       }

//       return {
//         "name": displayCategory,
//         "icon": categoryImages[category] ?? "assets/img/default.png",
//         "spend_amount": amountSpent.toStringAsFixed(2),
//         "total_budget": totalBudget.toStringAsFixed(2),
//         "left_amount": leftAmount.toStringAsFixed(2),
//         "color": TColor.secondaryG,
//       };
//     }).toList();

//     setState(() {});
//   }

//   String getCurrentMonth() {
//     DateTime now = DateTime.now();
//     return DateFormat('MMM').format(now).toUpperCase();
//   }

//   String getBudgetStatus() {
//     // Calculate total budget
//     double totalBudget = budgetArr.fold<double>(
//       0,
//       (sum, budget) => sum + double.parse(budget['total_budget']),
//     );

//     if (totalBudget == 0) {
//       return "No budget allocated";
//     }
//     double percentageSpent = (totalExpense / totalBudget) * 100;

//     // print("else: " + percentageSpent.toString());
//     if (percentageSpent <= 20) {
//       return "Your budget is Excellent! \n${percentageSpent.toStringAsFixed(2)}% 👍";
//     } else if (percentageSpent <= 50) {
//       return "Your budgets are on track! \n${percentageSpent.toStringAsFixed(2)}% 😊";
//     } else if (percentageSpent <= 80) {
//       return "Your budget will be depleting soon! \n${percentageSpent.toStringAsFixed(2)}% 😳";
//     } else if (percentageSpent <= 99) {
//       return "Spend a little less! ${percentageSpent.toStringAsFixed(2)}% 😒";
//     } else {
//       return "Your budgets depleted!👎";
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     var media = MediaQuery.sizeOf(context);
//     return Scaffold(
//       backgroundColor: TColor.gray,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(top: 35.0, bottom: 15.0),
//                   child: Text(
//                     "Budget",
//                     style: TextStyle(
//                       color: TColor.gray30,
//                       fontSize: 16,
//                       fontFamily: 'assets/font/Inter-Medium.ttf',
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             Stack(
//               alignment: Alignment.bottomCenter,
//               children: [
//                 SizedBox(
//                   width: media.width * 0.5,
//                   height: media.width * 0.30,
//                   child: CustomPaint(
//                     painter: CustomArc180Painter(
//                       drwArcs: arcValues,
//                       end: 100,
//                       width: 12,
//                       bgWidth: 8,
//                     ),
//                   ),
//                 ),
//                 Column(
//                   children: [
//                     Text(
//                       "₦${(arcValues.fold<double>(0, (sum, arc) => sum + (arc.value * totalExpense / 100))).toStringAsFixed(2)}",
//                       style: TextStyle(
//                           color: TColor.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.w700),
//                     ),
//                     Text(
//                       "of ₦${(budgetArr.fold<double>(0, (sum, budget) => sum + double.parse(budget['total_budget']))).toStringAsFixed(2)} budget",
//                       style: TextStyle(
//                           color: TColor.gray30,
//                           fontSize: 12,
//                           fontWeight: FontWeight.w500),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const SizedBox(height: 40),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(16),
//                 onTap: () {},
//                 child: Container(
//                   height: 64,
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     border: Border.all(color: TColor.border.withOpacity(0.1)),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   alignment: Alignment.center,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         getBudgetStatus(),
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             ListView.builder(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//               physics: const NeverScrollableScrollPhysics(),
//               shrinkWrap: true,
//               itemCount: budgetArr.length,
//               itemBuilder: (context, index) {
//                 var bObj = budgetArr[index];

//                 return BudgetsRow(
//                   bObj: bObj,
//                   onPressed: () {},
//                 );
//               },
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(16),
//                 onTap: () {},
//                 child: DottedBorder(
//                   dashPattern: const [5, 4],
//                   strokeWidth: 1,
//                   borderType: BorderType.RRect,
//                   radius: const Radius.circular(16),
//                   color: TColor.border.withOpacity(0.1),
//                   child: GestureDetector(
//                     onTap: () {
//                       showAddCategoryDialog(context);
//                     },
//                     child: Container(
//                       height: 64,
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       alignment: Alignment.center,
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             "Add new category ",
//                             style: TextStyle(
//                                 color: TColor.gray30,
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600),
//                           ),
//                           Image.asset(
//                             "assets/img/add.png",
//                             width: 12,
//                             height: 12,
//                             color: TColor.gray30,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 110),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:moneytracker/common_widget/custom_arc_180_painter.dart';
// import 'package:moneytracker/common_widget/show_add_category_dialog.dart'; // This import is no longer needed
import 'package:moneytracker/view/sqflite/db_helper.dart';
import 'package:intl/intl.dart';

class SpendingBudgetsView extends StatefulWidget {
  const SpendingBudgetsView({super.key});

  @override
  State<SpendingBudgetsView> createState() => _SpendingBudgetsViewState();
}

class _SpendingBudgetsViewState extends State<SpendingBudgetsView>
    with TickerProviderStateMixin {
  // --- All Existing Logic is Preserved ---
  List<Map<String, dynamic>> budgetArr = [];
  double totalExpense = 0.0;
  double totalBudget = 0.0;
  List<ArcValueModel> arcValues = [];

  bool isLoading = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  Map<String, String> categoryImages = {
    "Food": "assets/add_icons/hot-pot.png",
    "Transportation": "assets/add_icons/commuting.png",
    "Miscellaneous": "assets/add_icons/magic-box.png",
    "Entertainment": "assets/add_icons/popcorn.png",
  };

  // New color map for consistency
  Map<String, Color> categoryColors = {
    "Food": Colors.orange,
    "Transportation": Colors.blue,
    "Entertainment": Colors.purple,
    "Miscellaneous": Colors.green,
  };

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeIn));
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
            CurvedAnimation(
                parent: _animationController, curve: Curves.easeOut));

    fetchBudgetData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String getDisplayCategoryName(String category) {
    return category;
  }

  Future<void> fetchBudgetData() async {
    setState(() => isLoading = true);
    final dbHelper = DatabaseHelper();
    String currentMonth = getCurrentMonth();

   int currentMonthNumber = DateTime.now().month;

List<Map<String, dynamic>> budgets =
    await dbHelper.getBudgetsForMonth(currentMonthNumber);
    List<Map<String, dynamic>> transactions =
        await dbHelper.getTransactionsForMonth();

    Map<String, double> amountSpentMap = {};
    totalExpense = 0;
    totalBudget = 0;
    arcValues.clear();

    for (var transaction in transactions) {
      String category = transaction['category'];
      double amount = transaction['amount'];
      totalExpense += amount;
      amountSpentMap.update(category, (value) => value + amount,
          ifAbsent: () => amount);
    }

    budgetArr = budgets.map((budget) {
      String category = budget['category'];
      double categoryBudget = budget['budget'];
      double amountSpent = amountSpentMap[category] ?? 0.0;

      totalBudget += categoryBudget;

      if (totalExpense > 0) {
        double percentage = (amountSpent / totalExpense) * 100;
        arcValues.add(ArcValueModel(
          color: categoryColors[category] ?? Colors.grey,
          value: percentage,
        ));
      }

      return {
        "name": getDisplayCategoryName(category),
        "icon": categoryImages[category] ?? "assets/img/default.png",
        "spend_amount": amountSpent.toStringAsFixed(2),
        "total_budget": categoryBudget.toStringAsFixed(2),
        "left_amount": (categoryBudget - amountSpent).toStringAsFixed(2),
        "color": categoryColors[category] ?? Colors.grey,
      };
    }).toList();

    budgetArr.sort((a, b) => double.parse(b['spend_amount'])
        .compareTo(double.parse(a['spend_amount'])));

    setState(() => isLoading = false);
    _animationController.forward(from: 0.0);
  }

  String getCurrentMonth() {
    return DateFormat('MMM').format(DateTime.now()).toUpperCase();
  }

  Map<String, dynamic> getBudgetStatus() {
    if (totalBudget == 0) {
      return {
        "text": "No budgets set for this month.",
        "icon": Icons.info_outline_rounded,
        "color": Colors.blue
      };
    }
    double percentageSpent =
        totalExpense > 0 ? (totalExpense / totalBudget) * 100 : 0;

    if (percentageSpent <= 50) {
      return {
        "text":
            "Excellent! You've spent ${percentageSpent.toStringAsFixed(0)}% of your budget.",
        "icon": Icons.thumb_up_alt_rounded,
        "color": Colors.green
      };
    } else if (percentageSpent <= 80) {
      return {
        "text":
            "On track. You've spent ${percentageSpent.toStringAsFixed(0)}% of your budget.",
        "icon": Icons.check_circle_outline_rounded,
        "color": Colors.yellow
      };
    } else if (percentageSpent <= 100) {
      return {
        "text":
            "Warning! You've spent ${percentageSpent.toStringAsFixed(0)}% of your budget.",
        "icon": Icons.warning_amber_rounded,
        "color": Colors.orange
      };
    } else {
      return {
        "text":
            "Over budget by ${(percentageSpent - 100).toStringAsFixed(0)}%!",
        "icon": Icons.error_outline_rounded,
        "color": Colors.red
      };
    }
  }

  // --- DIALOG IMPLEMENTATION ---
  Future<void> _showAddBudgetDialog() {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap button to close
      builder: (BuildContext dialogContext) {
        return const _AddBudgetDialogWidget();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 300.0),
        child: FloatingActionButton(
          
          onPressed: () async {
            await _showAddBudgetDialog(); // Call the internal method
            fetchBudgetData(); // Refresh data after dialog closes
          },
          backgroundColor: Colors.white,
          child: const Icon(
            Icons.add_rounded,
            color: Color(0xFF1B5E20),
            size: 32,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2E7D32),
              Color(0xFF1B5E20),
              Color(0xFF0D4E14),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            _buildSummaryCard(media),
                            const SizedBox(height: 24),
                            if (isLoading)
                              const Center(
                                  child: CircularProgressIndicator(
                                      color: Colors.white))
                            else if (budgetArr.isNotEmpty)
                              _buildBudgetList()
                            else
                              _buildEmptyState(),
                            const SizedBox(height: 100), // Space for FAB
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 8, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48), // Spacer
          const Text(
            "Spending & Budgets",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: fetchBudgetData,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(Size media) {
    final status = getBudgetStatus();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: media.width * 0.6,
            height: media.width * 0.3,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(media.width * 0.6, media.width * 0.3),
                  painter: CustomArc180Painter(
                    drwArcs: arcValues,
                    end: 100,
                    width: 14,
                    bgWidth: 10,
                  ),
                ),
                Positioned(
                  bottom: 10,
                  child: Column(
                    children: [
                      Text(
                        NumberFormat.currency(symbol: '₦', decimalDigits: 0)
                            .format(totalExpense),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "of ${NumberFormat.currency(symbol: '₦', decimalDigits: 0).format(totalBudget)}",
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
                color: status['color'].withOpacity(0.2),
                borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Icon(status['icon'], color: status['color'], size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    status['text'],
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBudgetList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Category Budgets",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: budgetArr.length,
          itemBuilder: (context, index) {
            var bObj = budgetArr[index];
            return _buildBudgetRow(bObj);
          },
        ),
      ],
    );
  }

  Widget _buildBudgetRow(Map<String, dynamic> bObj) {
    double spent = double.parse(bObj['spend_amount']);
    double budget = double.parse(bObj['total_budget']);
    double progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Image.asset(bObj["icon"], color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bObj["name"],
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${NumberFormat.currency(symbol: '₦', decimalDigits: 0).format(spent)} of ${NumberFormat.currency(symbol: '₦', decimalDigits: 0).format(budget)}",
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 13,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Text(
                "${(progress * 100).toStringAsFixed(0)}%",
                style: TextStyle(
                    color: bObj['color'],
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              )
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(bObj['color']),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.archive_outlined,
                size: 60, color: Colors.white.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              "No Budgets Found",
              style:
                  TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap the '+' button to add your first budget category.",
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

// This is the private dialog widget, living inside the same file.
class _AddBudgetDialogWidget extends StatefulWidget {
  const _AddBudgetDialogWidget();

  @override
  State<_AddBudgetDialogWidget> createState() => __AddBudgetDialogWidgetState();
}

class __AddBudgetDialogWidgetState extends State<_AddBudgetDialogWidget> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController budgetController = TextEditingController();
  String? selectedCategory;
  String? selectedMonth;
  bool _isSaving = false;

  final List<String> categories = [
    'Food',
    'Transportation',
    'Entertainment',
    'Miscellaneous'
  ];

  final List<String> months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC'
  ];

  @override
  void initState() {
    super.initState();
    // Pre-select the current month
    selectedMonth = DateFormat('MMM').format(DateTime.now()).toUpperCase();
  }

  Future<void> _saveBudget() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      final budgetValue = double.tryParse(
              budgetController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
          0.0;

      final budgetData = {
        'category': selectedCategory!,
        'budget': budgetValue,
        'month': selectedMonth!,
      };

      try {
        final dbHelper = DatabaseHelper();
        await dbHelper.insertBudget(budgetData);

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Budget added successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error adding budget: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0D4E14).withOpacity(0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withOpacity(0.2)),
      ),
      title: const Text(
        'Add New Budget',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDropdownField(
                hint: 'Select Category',
                value: selectedCategory,
                items: categories,
                onChanged: (value) => setState(() => selectedCategory = value),
                validator: (value) =>
                    value == null ? 'Please select a category' : null,
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                hint: 'Select Month',
                value: selectedMonth,
                items: months,
                onChanged: (value) => setState(() => selectedMonth = value),
                validator: (value) =>
                    value == null ? 'Please select a month' : null,
              ),
              const SizedBox(height: 16),
              _buildBudgetField(),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        const SizedBox(width: 16),
        _isSaving
            ? const CircularProgressIndicator(color: Colors.white)
            : ElevatedButton(
                onPressed: _saveBudget,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1B5E20),
                ),
                child: const Text('Save Budget'),
              ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required FormFieldValidator<String> validator,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
      dropdownColor: const Color(0xFF1B5E20),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
      ),
    );
  }

  Widget _buildBudgetField() {
    return TextFormField(
      controller: budgetController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
      decoration: InputDecoration(
        labelText: 'Budget Amount',
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        prefixText: '₦ ',
        prefixStyle:
            TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a budget amount';
        }
        if (double.tryParse(value.replaceAll(RegExp(r'[^0-9.]'), '')) == null) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }
}
