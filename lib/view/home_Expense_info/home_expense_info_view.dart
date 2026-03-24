import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:moneytracker/view/home/helper.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';
import 'package:moneytracker/view/home_Expense_info/delete_dialog.dart';

class HomeExpenseInfoView extends StatefulWidget {
  final Map sObj;
  final VoidCallback onCallBack;

  const HomeExpenseInfoView({
    super.key,
    required this.sObj,
    required this.onCallBack,
  });

  @override
  State<HomeExpenseInfoView> createState() => _HomeExpenseInfoViewState();
}

class _HomeExpenseInfoViewState extends State<HomeExpenseInfoView>
    with TickerProviderStateMixin {

  List<Map<String, dynamic>> transactionData = [];
  double categoryTotalExpense = 0.0;

  final DatabaseHelper dbHelper = DatabaseHelper();

  String formattedMonth = "";
  bool isLoading = true;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late DateTime parsedDate;

  @override
  void initState() {
    super.initState();

    parsedDate = DateTime.parse(widget.sObj['date']);
    formattedMonth = DateFormat('MMMM yyyy').format(parsedDate);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _fetchTransactionData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// FETCH CATEGORY TRANSACTIONS FOR SELECTED MONTH
  Future<void> _fetchTransactionData() async {
    setState(() => isLoading = true);

    String category = widget.sObj['name'];

    print("CATEGORY: $category");
    print("MONTH: ${parsedDate.month}");
    print("YEAR: ${parsedDate.year}");
    await dbHelper.debugTransactions();

    List<Map<String, dynamic>> data =
        await dbHelper.getMonthCategoryExpense(
      category,
      parsedDate.month,
      parsedDate.year,
    );

    double total = 0;

    for (var transaction in data) {
      total += (transaction['amount'] ?? 0).toDouble();
    }

    print("TRANSACTION COUNT: ${data.length}");

    setState(() {
      transactionData = data;
      categoryTotalExpense = total;
      isLoading = false;
    });

    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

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

              /// APP BAR
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 20, top: 8),
                child: Row(
                  children: [

                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onCallBack();
                      },
                    ),

                    const Expanded(
                      child: Text(
                        "Expense Details",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 40),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),

                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,

                      child: Column(
                        children: [

                          /// HEADER CARD
                          Container(
                            padding: const EdgeInsets.all(24),
                            margin: const EdgeInsets.only(top: 10),

                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.2)),
                            ),

                            child: Column(
                              children: [

                                Container(
                                  width: 80,
                                  height: 80,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet,
                                    color: Colors.white,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Text(
                                  widget.sObj["name"],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  "Total spent in $formattedMonth",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  HomeHelper.formatNairaCurrency(
                                      categoryTotalExpense),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 42,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          /// TRANSACTION HISTORY TITLE
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Transaction History",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          /// LOADING
                          if (isLoading)
                            const Padding(
                              padding: EdgeInsets.all(30),
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )

                          /// TRANSACTION LIST
                          else if (transactionData.isNotEmpty)

                            ListView.builder(
                              shrinkWrap: true,
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              itemCount: transactionData.length,

                              itemBuilder: (context, index) {

                                var transaction = transactionData[index];

                                return _buildTransactionTile(transaction);

                              },
                            )

                          /// EMPTY STATE
                          else

                            Column(
                              children: [

                                const SizedBox(height: 50),

                                Icon(
                                  Icons.search_off,
                                  size: 60,
                                  color: Colors.white.withOpacity(0.5),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  "No transactions found",
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                    fontSize: 18,
                                  ),
                                ),

                              ],
                            ),
                        ],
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

  Widget _buildTransactionTile(Map<String, dynamic> transaction) {

    String name = transaction['description'];
    String amount =
        HomeHelper.formatNairaCurrency(transaction['amount']);
    String date = transaction['date'];

    return InkWell(

      onTap: () {

        showDialog(
          context: context,
          builder: (_) => TransactionDeleteDialog(
            transactionType: transaction['transaction_type'],
            name: name,
            icon: transaction['categoryImg'],
            price: amount,
            date: date,
            dbHelper: dbHelper,

            onDeleteSuccess: () {
              _fetchTransactionData();
            },
          ),
        );

      },

      child: Container(

        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 12),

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
              child: const Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
              "- $amount",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}