// import 'dart:math';

// import 'package:calendar_agenda/calendar_agenda.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:moneytracker/common/color_extension.dart';
// import 'package:moneytracker/common_widget/day_transactions.dart';
// import 'package:moneytracker/view/home/helper.dart';
// import 'package:moneytracker/view/sqflite/db_helper.dart';

// class CalenderView extends StatefulWidget {
//   const CalenderView({super.key});

//   @override
//   State<CalenderView> createState() => _CalenderViewState();
// }

// class _CalenderViewState extends State<CalenderView> {
//   CalendarAgendaController calendarAgendaControllerNotAppBar =
//       CalendarAgendaController();
//   late DateTime selectedDateNotAppBBar;
//   List<Map<String, dynamic>> transactionData = [];
//   String dayTotalExpense = "";
//   String totalMIncome = "";

//   Random random = Random();

//   @override
//   void initState() {
//     super.initState();
//     selectedDateNotAppBBar = DateTime.now();
//     _fetchTransactionData();
//   }

//   Future<void> _fetchTransactionData() async {
//     DatabaseHelper dbHelper = DatabaseHelper();

//     String formattedDate =
//         DateFormat('yyyy-MM-dd').format(selectedDateNotAppBBar);
//     String formattedYear = DateFormat('yyyy').format(selectedDateNotAppBBar);
//     String formattedMonth = DateFormat('MM').format(selectedDateNotAppBBar);
//     // print("helperok:" + selectedDateNotAppBBar.toString());

//     List<Map<String, dynamic>> data =
//         await dbHelper.getAllTransactionsForTheDaySelected(formattedDate);

//     setState(() {
//       transactionData = data;
//     });

//     double totalExpense = await dbHelper.getDateTotalExpense(formattedDate);
//     double totalmonthIncome =
//         await dbHelper.getMonthTotalIncome(formattedMonth, formattedYear);

//     setState(() {
//       dayTotalExpense = HomeHelper.formatNairaCurrency(totalExpense);
//       totalMIncome = HomeHelper.formatNairaCurrency(totalmonthIncome);
//     });

//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: TColor.gray,
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Container(
//               decoration: BoxDecoration(
//                   color: TColor.gray70.withOpacity(0.5),
//                   borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(25),
//                       bottomRight: Radius.circular(25))),
//               child: SafeArea(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Stack(
//                             alignment: Alignment.center,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Padding(
//                                     padding: const EdgeInsets.only(top: 10.0),
//                                     child: Text(
//                                       "Calendar",
//                                       style: TextStyle(
//                                         color: TColor.gray30,
//                                         fontSize: 16,
//                                         fontFamily:
//                                             'assets/font/Inter-Medium.ttf',
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           const SizedBox(
//                             height: 20,
//                           ),
//                           Text(
//                             "Transactions\nCalender",
//                             style: TextStyle(
//                                 color: TColor.white,
//                                 fontSize: 40,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(
//                             height: 15,
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 "${transactionData.length} transaction for the day",
//                                 style: TextStyle(
//                                     color: TColor.gray30,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600),
//                               ),
//                               InkWell(
//                                 borderRadius: BorderRadius.circular(12),
//                                 onTap: () {
//                                   calendarAgendaControllerNotAppBar
//                                       .openCalender();
//                                 },
//                                 child: Container(
//                                   padding: const EdgeInsets.symmetric(
//                                       vertical: 4, horizontal: 8),
//                                   decoration: BoxDecoration(
//                                     border: Border.all(
//                                       color: TColor.border.withOpacity(0.1),
//                                     ),
//                                     color: TColor.gray60.withOpacity(0.2),
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   alignment: Alignment.center,
//                                   child: Row(
//                                     children: [
//                                       Text(
//                                         DateFormat('MMMM')
//                                             .format(selectedDateNotAppBBar),
//                                         style: TextStyle(
//                                             color: TColor.white,
//                                             fontSize: 12,
//                                             fontWeight: FontWeight.w600),
//                                       ),
//                                       Icon(
//                                         Icons.expand_more,
//                                         color: TColor.white,
//                                         size: 16.0,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               )
//                             ],
//                           )
//                         ],
//                       ),
//                     ),
//                     CalendarAgenda(
//                       controller: calendarAgendaControllerNotAppBar,
//                       backgroundColor: Colors.transparent,
//                       fullCalendarBackgroundColor: TColor.gray80,
//                       locale: 'en',
//                       weekDay: WeekDay.short,
//                       fullCalendarDay: WeekDay.short,
//                       selectedDateColor: TColor.white,
//                       initialDate: DateTime.now(),
//                       calendarEventColor: TColor.secondary,
//                       firstDate:
//                           DateTime.now().subtract(const Duration(days: 140)),
//                       lastDate: DateTime.now().add(const Duration(days: 140)),
//                       events: List.generate(
//                           100,
//                           (index) => DateTime.now().subtract(
//                               Duration(days: index * random.nextInt(5)))),
//                       onDateSelected: (date) {
//                         setState(() {
//                           selectedDateNotAppBBar = date;
//                           _fetchTransactionData();
//                         });
//                       },
//                       decoration: BoxDecoration(
//                         border: Border.all(
//                           color: TColor.border.withOpacity(0.15),
//                         ),
//                         color: TColor.gray60.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       selectDecoration: BoxDecoration(
//                         border: Border.all(
//                           color: TColor.border.withOpacity(0.15),
//                         ),
//                         color: TColor.gray60,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       selectedEventLogo: Container(
//                         width: 5,
//                         height: 5,
//                         decoration: BoxDecoration(
//                           color: TColor.secondary,
//                           borderRadius: BorderRadius.circular(3),
//                         ),
//                       ),
//                       eventLogo: Container(
//                         width: 5,
//                         height: 5,
//                         decoration: BoxDecoration(
//                           color: TColor.gray70,
//                           borderRadius: BorderRadius.circular(3),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(20.0),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         DateFormat('MMMM').format(selectedDateNotAppBBar),
//                         style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold),
//                       ),
//                       Text(
//                         dayTotalExpense.toString(),
//                         style: TextStyle(
//                             color: TColor.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold),
//                       )
//                     ],
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         DateFormat('dd-MM-yyyy').format(selectedDateNotAppBBar),
//                         style: TextStyle(
//                             color: TColor.gray30,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w500),
//                       ),
//                       Text(
//                         "Day Expense Of ${totalMIncome.toString()}",
//                         style: TextStyle(
//                             color: TColor.gray30,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w500),
//                       )
//                     ],
//                   )
//                 ],
//               ),
//             ),
//             transactionData.isNotEmpty
//                 ? ListView.builder(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
//                     physics: const NeverScrollableScrollPhysics(),
//                     shrinkWrap: true,
//                     itemCount: transactionData.length,
//                     itemBuilder: (context, index) {
//                       var transaction = transactionData[index];
//                       return DayTransactions(
//                         sObj: {
//                           "transaction_type": transaction['transaction_type'],
//                           "name": transaction['description'],
//                           "icon": transaction['categoryImg'],
//                           "price": HomeHelper.formatNairaCurrency(
//                                   transaction['amount'])
//                               .toString(),
//                         },
//                         onPressed: () {},
//                       );
//                     },
//                   )
//                 : Center(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 20, vertical: 8),
//                       child: InkWell(
//                         borderRadius: BorderRadius.circular(16),
//                         onTap: () {},
//                         child: Container(
//                           height: 64,
//                           padding: const EdgeInsets.all(10),
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                                 color: TColor.border.withOpacity(0.1)),
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           alignment: Alignment.center,
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 "No transactions found for the selected date.",
//                                 style: TextStyle(
//                                     color: TColor.white,
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//             const SizedBox(
//               height: 130,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:math';

import 'package:calendar_agenda/calendar_agenda.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:moneytracker/common/color_extension.dart';
import 'package:moneytracker/common_widget/day_transactions.dart';
import 'package:moneytracker/view/home/helper.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';

class CalenderView extends StatefulWidget {
  const CalenderView({super.key});

  @override
  State<CalenderView> createState() => _CalenderViewState();
}

class _CalenderViewState extends State<CalenderView> with TickerProviderStateMixin {
  CalendarAgendaController calendarAgendaControllerNotAppBar =
      CalendarAgendaController();
  late DateTime selectedDateNotAppBBar;
  List<Map<String, dynamic>> transactionData = [];
  String dayTotalExpense = "";
  String totalMIncome = "";
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;

  Random random = Random();

  @override
  void initState() {
    super.initState();
    selectedDateNotAppBBar = DateTime.now();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fetchTransactionData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactionData() async {
    setState(() {
      _isLoading = true;
    });

    DatabaseHelper dbHelper = DatabaseHelper();

    String formattedDate =
        DateFormat('yyyy-MM-dd').format(selectedDateNotAppBBar);
    String formattedYear = DateFormat('yyyy').format(selectedDateNotAppBBar);
    String formattedMonth = DateFormat('MM').format(selectedDateNotAppBBar);

    List<Map<String, dynamic>> data =
        await dbHelper.getAllTransactionsForTheDaySelected(formattedDate);

    setState(() {
      transactionData = data;
    });

    double totalExpense = await dbHelper.getDateTotalExpense(formattedDate);
    double totalmonthIncome =
        await dbHelper.getMonthTotalIncome(formattedMonth, formattedYear);

    setState(() {
      dayTotalExpense = HomeHelper.formatNairaCurrency(totalExpense);
      totalMIncome = HomeHelper.formatNairaCurrency(totalmonthIncome);
      _isLoading = false;
    });

    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D4F3C), // Dark green background
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            _buildCalendarSection(),
            _buildTransactionSummary(),
            _buildTransactionsList(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF2E7D32), // Medium green
            const Color(0xFF1B5E20), // Dark green
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    color: Colors.white.withOpacity(0.9),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Calendar",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                "Transaction\nCalendar",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.receipt_long,
                      color: Colors.white.withOpacity(0.8),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${transactionData.length} transaction${transactionData.length != 1 ? 's' : ''} today",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarSection() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(selectedDateNotAppBBar),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    calendarAgendaControllerNotAppBar.openCalender();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Select Month",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.expand_more,
                          color: Colors.white.withOpacity(0.8),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: CalendarAgenda(
              controller: calendarAgendaControllerNotAppBar,
              backgroundColor: Colors.transparent,
              fullCalendarBackgroundColor: const Color(0xFF1B5E20),
              locale: 'en',
              weekDay: WeekDay.short,
              fullCalendarDay: WeekDay.short,
              selectedDateColor: Colors.white,
              initialDate: DateTime.now(),
              calendarEventColor: const Color(0xFF4CAF50),
              firstDate: DateTime.now().subtract(const Duration(days: 140)),
              lastDate: DateTime.now().add(const Duration(days: 140)),
              events: List.generate(
                100,
                (index) => DateTime.now().subtract(
                  Duration(days: index * random.nextInt(5)),
                ),
              ),
              onDateSelected: (date) {
                setState(() {
                  selectedDateNotAppBBar = date;
                  _fadeController.reset();
                  _fetchTransactionData();
                });
              },
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              selectDecoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              selectedEventLogo: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              eventLogo: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionSummary() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.15),
            Colors.white.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM d').format(selectedDateNotAppBBar),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('yyyy').format(selectedDateNotAppBBar),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dayTotalExpense,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Day Expense",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.2),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.trending_up,
                color: Colors.white.withOpacity(0.7),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                "Monthly Income: $totalMIncome",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsList() {
    if (_isLoading) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            Colors.white.withOpacity(0.8),
          ),
        ),
      );
    }

    if (transactionData.isEmpty) {
      return FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: Colors.white.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              Text(
                "No Transactions Found",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "No transactions were recorded for\n${DateFormat('MMMM d, yyyy').format(selectedDateNotAppBBar)}",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Text(
                "Today's Transactions",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: transactionData.length,
              itemBuilder: (context, index) {
                var transaction = transactionData[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: transaction['categoryImg'] != null
                              ? Image.asset(
                                  transaction['categoryImg'],
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      transaction['transaction_type'] == 'Income'
                                          ? Icons.trending_up
                                          : Icons.trending_down,
                                      color: Colors.white.withOpacity(0.8),
                                      size: 24,
                                    );
                                  },
                                )
                              : Icon(
                                  transaction['transaction_type'] == 'Income'
                                      ? Icons.trending_up
                                      : Icons.trending_down,
                                  color: Colors.white.withOpacity(0.8),
                                  size: 24,
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction['description'] ?? 'No description',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              transaction['transaction_type'] ?? 'Unknown',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        HomeHelper.formatNairaCurrency(transaction['amount']),
                        style: TextStyle(
                          color: transaction['transaction_type'] == 'Income'
                              ? const Color(0xFF4CAF50)
                              : Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}