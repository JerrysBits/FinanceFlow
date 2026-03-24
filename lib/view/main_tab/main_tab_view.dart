import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:moneytracker/view/add_transaction/add_transaction_view.dart';
import 'package:moneytracker/view/main_tab/helper.dart';
import 'package:moneytracker/view/settings/settings_view.dart';
import 'package:moneytracker/common/color_extension.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';

import '../calender/calender_view.dart';
import '../home/home_view.dart';
import '../spending_budgets/spending_budgets_view.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  int selectTab = 0;
  PageStorageBucket pageStorageBucket = PageStorageBucket();
  Widget currentTabView = const HomeView();

  bool isFirstLogin = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
    //checkAndTruncateBudget();

    if (isFirstLogin) {
      // fetchRemoteTransactions();
      setState(() {
        isFirstLogin = false;
      });
    }
  }

  Future<void> fetchRemoteTransactions() async {
    final user = FirebaseAuth.instance.currentUser;

    DatabaseReference ref =
        FirebaseDatabase.instance.ref("users/${user?.uid}/transactions");
    DataSnapshot snapshot = await ref.get();

    if (snapshot.exists) {
      Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;

      for (var key in data.keys) {
        if (data[key] != null) {
          Map<String, dynamic> dt = Map<String, dynamic>.from(data[key]);
          dt.remove('id');
          dt['isSynced'] = 1;

          final dbHelper = DatabaseHelper();
          await dbHelper.insertTransaction(dt);
        } else {}
      }
      setState(() {
        currentTabView = const HomeView();
      });
    }
  }

  Widget _buildNavItem({
    required String icon,
    required int index,
    required Widget view,
  }) {
    return IconButton(
      onPressed: () {
        if (selectTab != index) {
          setState(() {
            selectTab = index;
            currentTabView = view;
          });
        }
      },
      icon: Image.asset(
        icon,
        width: 25,
        height: 25,
        color: selectTab == index ? const Color(0xFF1B5E20) : TColor.gray30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.gray,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionView(),
            ),
          );
        },
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add, size: 30, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      body: PageStorage(
        bucket: pageStorageBucket,
        child: currentTabView,
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(15),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black, // BACKGROUND COLOR
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            /// HOME
            _buildNavItem(
              icon: "assets/img/home.png",
              index: 0,
              view: const HomeView(),
            ),

            // /// BUDGET
            // _buildNavItem(
            //   icon: "assets/img/budgets.png",
            //   index: 1,
            //   view: const SpendingBudgetsView(),
            // ),

          

            /// CALENDAR
            _buildNavItem(
              icon: "assets/img/calendar.png",
              index: 2,
              view: const CalenderView(),
            ),

            /// SETTINGS
            _buildNavItem(
              icon: "assets/img/settings.png",
              index: 3,
              view: const SettingsView(),
            ),
          ],
        ),
      ),
    );
  }
}

class Transaction {
  final int id;
  final String description;
  final String transactionType;
  final double amount;
  final String date;
  final String category;
  final String categoryImg;
  final int isSynced;

  Transaction({
    required this.id,
    required this.description,
    required this.transactionType,
    required this.amount,
    required this.date,
    required this.category,
    required this.categoryImg,
    required this.isSynced,
  });

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      description: map['description'],
      transactionType: map['transaction_type'],
      amount: map['amount'],
      date: map['date'],
      category: map['category'],
      categoryImg: map['categoryImg'],
      isSynced: map['isSynced'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'transaction_type': transactionType,
      'amount': amount,
      'date': date,
      'category': category,
      'categoryImg': categoryImg,
      'isSynced': isSynced,
    };
  }
}
