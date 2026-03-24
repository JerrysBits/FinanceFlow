// // DATABASE HELPER (local SQLite)
// import 'dart:async';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:sqflite/sqflite.dart';
// import 'package:path/path.dart';

// class DatabaseHelper {
//   static final DatabaseHelper _instance = DatabaseHelper._internal();
//   factory DatabaseHelper() => _instance;
//   DatabaseHelper._internal();

//   static Database? _database;
//   final StreamController<void> _changeController = StreamController.broadcast();
//   Stream<void> get onChange => _changeController.stream;

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDB();
//     return _database!;
//   }

//   Future<Database> _initDB() async {
//     String path = join(await getDatabasesPath(), 'moneytracker.db');
//     return await openDatabase(
//       path,
//       version: 1,
//       onCreate: _onCreate,
//     );
//   }

//   Future<void> _onCreate(Database db, int version) async {
//     await db.execute('''
//       CREATE TABLE users (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         uid TEXT UNIQUE,
//         username TEXT,
//         email TEXT UNIQUE,
//         dataChange TEXT
//       )
//     ''');

//     await db.execute('''
//       CREATE TABLE transactions (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         description TEXT,
//         userId TEXT,        -- link transaction to a user
//         category TEXT,
//         categoryImg TEXT,
//         amount REAL,
//         date TEXT,
//         transaction_type TEXT,
//         synced INTEGER DEFAULT 0
//       )
//     ''');

//     await db.execute('''
//       CREATE TABLE budgets (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         month INTEGER,
//         userId TEXT,       -- link budget to a user
//         year INTEGER,
//         amount REAL,
//         category TEXT
//       )
//     ''');
//   }

//   // ================= USER METHODS =================
//   /// Fetch a user by UID
//   Future<Map<String, dynamic>?> getUser(String uid) async {
//     final db = await database;
//     final result = await db.query(
//       'users', // your users table
//       where: 'uid = ?', // fetch by UID
//       whereArgs: [uid],
//       limit: 1,
//     );

//     if (result.isNotEmpty) {
//       return result.first;
//     }
//     return null;
//   }

//   Future<void> insertOrUpdateUser(Map<String, dynamic> user) async {
//     final db = await database;
//     await db.insert('users', user,
//         conflictAlgorithm: ConflictAlgorithm.replace);
//     _notifyChange();
//   }

//   Future<void> updateUsername(String newUsername, String email) async {
//     final db = await database;
//     await db.update(
//       'users',
//       {'username': newUsername},
//       where: 'email = ?',
//       whereArgs: [email],
//     );
//     _notifyChange();
//   }

//   // ================= TRANSACTIONS =================
//   Future<int> insertTransaction(Map<String, dynamic> transaction) async {
//     final db = await database;
//     int id = await db.insert('transactions', transaction,
//         conflictAlgorithm: ConflictAlgorithm.replace);
//     _notifyChange();
//     return id;
//   }

//   Future<bool> removeTransactionEntry(
//       String date, String transactionType) async {
//     final db = await database;
//     int count = await db.delete(
//       'transactions',
//       where: 'date = ? AND transaction_type = ?',
//       whereArgs: [date, transactionType.toLowerCase()],
//     );
//     _notifyChange();
//     return count > 0;
//   }

//   Future<void> updateTransactionSyncStatus(int id, int status) async {
//     final db = await database;
//     await db.update(
//       'transactions',
//       {'synced': status},
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//     _notifyChange();
//   }

//   Future<List<Map<String, dynamic>>> getHomeTransactions() async {
//     final db = await database;
//     return await db.query(
//       'transactions',
//       where: 'transaction_type = ?',
//       whereArgs: ['expense'],
//       orderBy: 'date DESC',
//     );
//   }

//   Future<List<Map<String, dynamic>>> getIncomeForCurrentMonth() async {
//     final db = await database;
//     final now = DateTime.now();
//     final month = now.month.toString().padLeft(2, '0');
//     final year = now.year.toString();
//     return await db.query(
//       'transactions',
//       where:
//           'transaction_type = ? AND strftime("%m", date) = ? AND strftime("%Y", date) = ?',
//       whereArgs: ['income', month, year],
//       orderBy: 'date DESC',
//     );
//   }

//   // ================= BUDGET METHODS =================
//   Future<void> insertBudget(Map<String, dynamic> budget) async {
//     final db = await database;
//     await db.insert('budgets', budget,
//         conflictAlgorithm: ConflictAlgorithm.replace);
//     _notifyChange();
//   }

//   Future<void> truncateBudgets() async {
//     final db = await database;
//     await db.delete('budgets');
//     _notifyChange();
//   }

//   Future<List<Map<String, dynamic>>> getBudgetsForMonth(int month) async {
//     final db = await database;
//     return await db.query(
//       'budgets',
//       where: "strftime('%m', date) = '${month.toString().padLeft(2, '0')}'",
//     );
//   }

//   // ================= STATISTICS =================
//   Future<double> getMonthHighestExpense() async {
//     final db = await database;
//     final now = DateTime.now();
//     final month = now.month.toString().padLeft(2, '0');
//     final year = now.year.toString();
//     final result = await db.rawQuery('''
//       SELECT MAX(amount) as maxAmount
//       FROM transactions
//       WHERE transaction_type = 'expense' AND strftime("%m", date) = ? AND strftime("%Y", date) = ?
//     ''', [month, year]);
//     return result.first['maxAmount'] != null
//         ? result.first['maxAmount'] as double
//         : 0.0;
//   }

//   Future<double> getMonthLowestExpense() async {
//     final db = await database;
//     final now = DateTime.now();
//     final month = now.month.toString().padLeft(2, '0');
//     final year = now.year.toString();
//     final result = await db.rawQuery('''
//       SELECT MIN(amount) as minAmount
//       FROM transactions
//       WHERE transaction_type = 'expense' AND strftime("%m", date) = ? AND strftime("%Y", date) = ?
//     ''', [month, year]);
//     return result.first['minAmount'] != null
//         ? result.first['minAmount'] as double
//         : 0.0;
//   }

//   Future<double> getMonthTotalExpense() async {
//     final db = await database;
//     final now = DateTime.now();
//     final month = now.month.toString().padLeft(2, '0');
//     final year = now.year.toString();
//     final result = await db.rawQuery('''
//       SELECT SUM(amount) as total
//       FROM transactions
//       WHERE transaction_type = 'expense' AND strftime("%m", date) = ? AND strftime("%Y", date) = ?
//     ''', [month, year]);
//     return result.first['total'] != null
//         ? result.first['total'] as double
//         : 0.0;
//   }

//   Future<double> getMonthIncomeTotal() async {
//     final db = await database;
//     final now = DateTime.now();
//     final month = now.month.toString().padLeft(2, '0');
//     final year = now.year.toString();
//     final result = await db.rawQuery('''
//       SELECT SUM(amount) as total
//       FROM transactions
//       WHERE transaction_type = 'income' AND strftime("%m", date) = ? AND strftime("%Y", date) = ?
//     ''', [month, year]);
//     return result.first['total'] != null
//         ? result.first['total'] as double
//         : 0.0;
//   }

//   Future<List<Map<String, dynamic>>> getMonthCategoryExpense(
//     String category, int month, int year) async {

//   final db = await database;

//   String monthStr = month.toString().padLeft(2, '0');
//   String yearStr = year.toString();

//   return await db.query(
//     'transactions',
//     where:
//         "transaction_type = ? AND category = ? AND strftime('%m', date) = ? AND strftime('%Y', date) = ?",
//     whereArgs: ['Expense', category, monthStr, yearStr],
//     orderBy: "date DESC",
//   );
// }
// Future<void> debugTransactions() async {
//   final db = await database;

//   final result = await db.query("transactions");

//   for (var row in result) {
//     print(row);
//   }
// }
// Future<List<Map<String, dynamic>>> getMonthCategoryExpenseByDate(
//     String category, String month, String year) async {
//   final db = await database;
//   return await db.query(
//     'transactions',
//     where:
//         'transaction_type = ? AND category = ? AND strftime("%m", date) = ? AND strftime("%Y", date) = ?',
//     whereArgs: ['Expense', category, month, year],
//   );
// }

//   void _notifyChange() {
//     _changeController.add(null);
//   }

//   void dispose() {
//     _changeController.close();
//   }

//   Future<void> truncateUsers() async {
//     final db = await database;
//     await db.delete('users'); // Deletes all rows
//   }

//   Future<void> truncateTransactions() async {
//     final db = await database;
//     await db.delete('transactions'); // Deletes all rows
//   }

//   Future<int> countUnsyncedTransactions() async {
//     final db = await database;
//     final result = await db.rawQuery(
//         'SELECT COUNT(*) as count FROM transactions WHERE isSynced = 0');
//     return Sqflite.firstIntValue(result) ?? 0;
//   }

//   Future<List<Map<String, dynamic>>> getUnsyncedTransactions() async {
//     final db = await database;
//     final currentUser = FirebaseAuth.instance.currentUser;
//     final userId = currentUser!.uid;
//     return await db.query(
//       'transactions',
//       where: 'isSynced = ? AND userId = ?',
//       whereArgs: [0, userId],
//     );
//   }

//   Future<List<Map<String, dynamic>>> getTransactionsForMonth(
//       {int? monthNumber}) async {
//     final db = await database;

//     String monthCondition;
//     if (monthNumber != null) {
//       // If you pass a month number (1-12), filter by that month
//       monthCondition =
//           "strftime('%m', date) = '${monthNumber.toString().padLeft(2, '0')}'";
//     } else {
//       // Default: current month
//       final now = DateTime.now();
//       monthCondition =
//           "strftime('%m', date) = '${now.month.toString().padLeft(2, '0')}'";
//     }

//     final currentUser = FirebaseAuth.instance.currentUser;
//     final userId = currentUser!.uid;

//     return await db.query(
//       'transactions',
//       where: "$monthCondition AND userId = ?",
//       whereArgs: [userId],
//     );
    
//   }

//   /// Fetch all transactions for a specific day
//   Future<List<Map<String, dynamic>>> getAllTransactionsForTheDaySelected(
//       String date) async {
//     final db = await database; // Make sure you have a `database` getter
//     final currentUser = FirebaseAuth.instance.currentUser;
//     final userId = currentUser!.uid;

//     return await db.query(
//       'transactions',
//       where: "date(date) = ? AND userId = ?",
//       whereArgs: [date, userId],
//       orderBy: "date DESC",
//     );
//   }

//   /// Fetch total expense for a specific day
//   Future<double> getDateTotalExpense(String date) async {
//     final db = await database;
//     final currentUser = FirebaseAuth.instance.currentUser;
//     final userId = currentUser!.uid;

//     final result = await db.rawQuery(
//       "SELECT SUM(amount) as total FROM transactions WHERE transaction_type='Expense' AND date(date) = ? AND userId = ?",
//       [date, userId],
//     );
//     return result[0]['total'] != null
//         ? double.parse(result[0]['total'].toString())
//         : 0.0;
//   }

//   /// Fetch total income for a specific month and year
//   Future<double> getMonthTotalIncome(String month, String year) async {
//     final db = await database;
//     final currentUser = FirebaseAuth.instance.currentUser;
//     final userId = currentUser!.uid;

//     final result = await db.rawQuery(
//       "SELECT SUM(amount) as total FROM transactions WHERE transaction_type='Income' AND strftime('%m', date) = ? AND strftime('%Y', date) = ? AND userId = ?",
//       [month, year, userId],
//     );
//     return result[0]['total'] != null
//         ? double.parse(result[0]['total'].toString())
//         : 0.0;
//   }
// }


// DATABASE HELPER (local SQLite)
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;
  final StreamController<void> _changeController = StreamController.broadcast();
  Stream<void> get onChange => _changeController.stream;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'moneytracker.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        uid TEXT UNIQUE,
        username TEXT,
        email TEXT UNIQUE,
        dataChange TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        description TEXT,
        userId TEXT,        -- link transaction to a user
        category TEXT,
        categoryImg TEXT,
        amount REAL,
        date TEXT,
        transaction_type TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month INTEGER,
        userId TEXT,       -- link budget to a user
        year INTEGER,
        amount REAL,
        category TEXT
      )
    ''');
  }

  // ================= USER METHODS =================
  /// Fetch a user by UID
  Future<Map<String, dynamic>?> getUser(String uid) async {
    final db = await database;
    final result = await db.query(
      'users', // your users table
      where: 'uid = ?', // fetch by UID
      whereArgs: [uid],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<void> insertOrUpdateUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.insert('users', user,
        conflictAlgorithm: ConflictAlgorithm.replace);
    _notifyChange();
  }

  Future<void> updateUsername(String newUsername, String email) async {
    final db = await database;
    await db.update(
      'users',
      {'username': newUsername},
      where: 'email = ?',
      whereArgs: [email],
    );
    _notifyChange();
  }

  // ================= TRANSACTIONS =================
  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    final db = await database;
    int id = await db.insert('transactions', transaction,
        conflictAlgorithm: ConflictAlgorithm.replace);
    _notifyChange();
    return id;
  }

  Future<bool> removeTransactionEntry(
      String date, String transactionType) async {
    final db = await database;
    int count = await db.delete(
      'transactions',
      where: 'date = ? AND transaction_type = ?',
      whereArgs: [date, transactionType.toLowerCase()],
    );
    _notifyChange();
    return count > 0;
  }

  Future<void> updateTransactionSyncStatus(int id, int status) async {
    final db = await database;
    await db.update(
      'transactions',
      {'synced': status},
      where: 'id = ?',
      whereArgs: [id],
    );
    _notifyChange();
  }

  Future<List<Map<String, dynamic>>> getHomeTransactions() async {
  final db = await database;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  return await db.query(
    'transactions',
    where: 'transaction_type = ? AND userId = ?',
    whereArgs: ['Expense', userId],
    orderBy: 'date DESC',
  );
}

Future<List<Map<String, dynamic>>> getIncomeForCurrentMonth() async {
  final db = await database;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final year = now.year.toString();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  return await db.query(
    'transactions',
    where:
        'transaction_type = ? AND strftime("%m", date) = ? AND strftime("%Y", date) = ? AND userId = ?',
    whereArgs: ['Income', month, year, userId],
    orderBy: 'date DESC',
  );
}
  // ================= BUDGET METHODS =================
  Future<void> insertBudget(Map<String, dynamic> budget) async {
    final db = await database;
    await db.insert('budgets', budget,
        conflictAlgorithm: ConflictAlgorithm.replace);
    _notifyChange();
  }

  Future<void> truncateBudgets() async {
    final db = await database;
    await db.delete('budgets');
    _notifyChange();
  }

  Future<List<Map<String, dynamic>>> getBudgetsForMonth(int month) async {
    final db = await database;
    return await db.query(
      'budgets',
      where: "strftime('%m', date) = '${month.toString().padLeft(2, '0')}'",
    );
  }

  // ================= STATISTICS =================
 Future<double> getMonthHighestExpense() async {
  final db = await database;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final year = now.year.toString();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final result = await db.rawQuery('''
    SELECT MAX(amount) as maxAmount
    FROM transactions
    WHERE transaction_type = 'Expense' 
    AND strftime("%m", date) = ? 
    AND strftime("%Y", date) = ?
    AND userId = ?
  ''', [month, year, userId]);

  return result.first['maxAmount'] != null
      ? result.first['maxAmount'] as double
      : 0.0;
}

  Future<double> getMonthLowestExpense() async {
  final db = await database;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final year = now.year.toString();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final result = await db.rawQuery('''
    SELECT MIN(amount) as minAmount
    FROM transactions
    WHERE transaction_type = 'Expense' 
    AND strftime("%m", date) = ? 
    AND strftime("%Y", date) = ?
    AND userId = ?
  ''', [month, year, userId]);

  return result.first['minAmount'] != null
      ? result.first['minAmount'] as double
      : 0.0;
}

Future<double> getMonthTotalExpense() async {
  final db = await database;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final year = now.year.toString();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final result = await db.rawQuery('''
    SELECT SUM(amount) as total
    FROM transactions
    WHERE transaction_type = 'Expense' 
    AND strftime("%m", date) = ? 
    AND strftime("%Y", date) = ?
    AND userId = ?
  ''', [month, year, userId]);

  return result.first['total'] != null
      ? result.first['total'] as double
      : 0.0;
}

 Future<double> getMonthIncomeTotal() async {
  final db = await database;
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  final year = now.year.toString();
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final result = await db.rawQuery('''
    SELECT SUM(amount) as total
    FROM transactions
    WHERE transaction_type = 'Income' 
    AND strftime("%m", date) = ? 
    AND strftime("%Y", date) = ?
    AND userId = ?
  ''', [month, year, userId]);

  return result.first['total'] != null
      ? result.first['total'] as double
      : 0.0;
}

  Future<List<Map<String, dynamic>>> getMonthCategoryExpense(
    String category, int month, int year) async {

  final db = await database;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  String monthStr = month.toString().padLeft(2, '0');
  String yearStr = year.toString();

  return await db.query(
    'transactions',
    where:
        "transaction_type = ? AND category = ? AND strftime('%m', date) = ? AND strftime('%Y', date) = ? AND userId = ?",
    whereArgs: ['Expense', category, monthStr, yearStr, userId],
    orderBy: "date DESC",
  );
}

Future<void> debugTransactions() async {
  final db = await database;

  final result = await db.query("transactions");

  for (var row in result) {
    print(row);
  }
}

Future<List<Map<String, dynamic>>> getMonthCategoryExpenseByDate(
    String category, String month, String year) async {

  final db = await database;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  return await db.query(
    'transactions',
    where:
        'transaction_type = ? AND category = ? AND strftime("%m", date) = ? AND strftime("%Y", date) = ? AND userId = ?',
    whereArgs: ['Expense', category, month, year, userId],
  );
}

  void _notifyChange() {
    _changeController.add(null);
  }

  void dispose() {
    _changeController.close();
  }

  Future<void> truncateUsers() async {
    final db = await database;
    await db.delete('users'); // Deletes all rows
  }

  Future<void> truncateTransactions() async {
    final db = await database;
    await db.delete('transactions'); // Deletes all rows
  }

  Future<int> countUnsyncedTransactions() async {
  final db = await database;
  final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM transactions WHERE synced = 0');
  return Sqflite.firstIntValue(result) ?? 0;
}

Future<List<Map<String, dynamic>>> getUnsyncedTransactions() async {
  final db = await database;
  final currentUser = FirebaseAuth.instance.currentUser;
  final userId = currentUser!.uid;

  return await db.query(
    'transactions',
    where: 'synced = ? AND userId = ?',
    whereArgs: [0, userId],
  );
}

Future<List<Map<String, dynamic>>> getTransactionsForMonth(
    {int? monthNumber}) async {
  final db = await database;

  final now = DateTime.now();
  final month =
      (monthNumber ?? now.month).toString().padLeft(2, '0');
  final year = now.year.toString();

  final currentUser = FirebaseAuth.instance.currentUser;
  final userId = currentUser!.uid;

  return await db.query(
    'transactions',
    where:
        "strftime('%m', date) = ? AND strftime('%Y', date) = ? AND userId = ?",
    whereArgs: [month, year, userId],
    orderBy: "date DESC",
  );
}
Future<List<Map<String, dynamic>>> getTransactionsForWeek({
  String? category,
  String? transactionType,
}) async {
  final db = await database;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  final start = getStartOfWeek().toIso8601String().split('T')[0];
  final end = getEndOfWeek().toIso8601String().split('T')[0];

  String whereClause = "date BETWEEN ? AND ? AND userId = ?";
  List<dynamic> whereArgs = [start, end, userId];

  if (transactionType != null) {
    whereClause += " AND transaction_type = ?";
    whereArgs.add(transactionType);
  }

  if (category != null) {
    whereClause += " AND category = ?";
    whereArgs.add(category);
  }

  return await db.query(
    'transactions',
    where: whereClause,
    whereArgs: whereArgs,
    orderBy: "date DESC",
  );
}

  /// Fetch all transactions for a specific day
  Future<List<Map<String, dynamic>>> getAllTransactionsForTheDaySelected(
      String date) async {
    final db = await database; // Make sure you have a `database` getter
    final currentUser = FirebaseAuth.instance.currentUser;
    final userId = currentUser!.uid;

    return await db.query(
      'transactions',
      where: "date(date) = ? AND userId = ?",
      whereArgs: [date, userId],
      orderBy: "date DESC",
    );
  }

  /// Fetch total expense for a specific day
  Future<double> getDateTotalExpense(String date) async {
    final db = await database;
    final currentUser = FirebaseAuth.instance.currentUser;
    final userId = currentUser!.uid;

    final result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE transaction_type='Expense' AND date(date) = ? AND userId = ?",
      [date, userId],
    );
    return result[0]['total'] != null
        ? double.parse(result[0]['total'].toString())
        : 0.0;
  }

  /// Fetch total income for a specific month and year
  Future<double> getMonthTotalIncome(String month, String year) async {
    final db = await database;
    final currentUser = FirebaseAuth.instance.currentUser;
    final userId = currentUser!.uid;

    final result = await db.rawQuery(
      "SELECT SUM(amount) as total FROM transactions WHERE transaction_type='Income' AND strftime('%m', date) = ? AND strftime('%Y', date) = ? AND userId = ?",
      [month, year, userId],
    );
    return result[0]['total'] != null
        ? double.parse(result[0]['total'].toString())
        : 0.0;
  }
  DateTime getStartOfWeek() {
  final now = DateTime.now();
  return now.subtract(Duration(days: now.weekday - 1));
}

DateTime getEndOfWeek() {
  final start = getStartOfWeek();
  return start.add(const Duration(days: 6));
}
}
