import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:moneytracker/common/color_extension.dart';
import 'package:moneytracker/view/sqflite/db_helper.dart';

class TransactionDeleteDialog extends StatelessWidget {
  final String transactionType;
  final String name;
  final String icon;
  final String price;
  final String date;
  final DatabaseHelper dbHelper;
  final VoidCallback onDeleteSuccess;

  const TransactionDeleteDialog({
    Key? key,
    required this.transactionType,
    required this.name,
    required this.icon,
    required this.price,
    required this.date,
    required this.dbHelper,
    required this.onDeleteSuccess,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    if (transactionType == "Income") {
      borderColor = TColor.primary5;
    } else if (transactionType == "Expense") {
      borderColor = Colors.orange.shade500;
    } else {
      borderColor = TColor.border.withOpacity(0.15);
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Center(
        child: Text(
          'Transaction Details',
          style: TextStyle(
            color: TColor.secondaryG,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      backgroundColor: TColor.gray70,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDescriptionContainer(icon, name, borderColor),
            const SizedBox(height: 10),
            _buildInfoContainer("Type", transactionType, borderColor),
            const SizedBox(height: 10),
            _buildInfoContainer("Amount", price, borderColor),
            const SizedBox(height: 10),
            _buildInfoContainer("Date", date.substring(0, 10), borderColor),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Close', style: TextStyle(color: Colors.green.shade300)),
        ),
        TextButton(
          onPressed: () async {
            final success =
                await dbHelper.removeTransactionEntry(date, transactionType);
            Navigator.pop(context);
            if (success) {
              Fluttertoast.showToast(
                msg: "Transaction deleted successfully",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.green,
                textColor: Colors.white,
                fontSize: 16.0,
              );
              onDeleteSuccess();
            } else {
              Fluttertoast.showToast(
                msg: "Failed to delete transaction",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.red,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            }
          },
          child: Text('Delete', style: TextStyle(color: TColor.secondary50)),
        ),
      ],
    );
  }

  /// Description container with dynamic height and scrollable text
  Widget _buildDescriptionContainer(String? icon, String description, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null)
            Image.asset(
              icon,
              width: 40,
              height: 40,
              fit: BoxFit.contain,
            ),
          if (icon != null) const SizedBox(width: 10),

          // Flexible description text
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal, // horizontal scroll if needed
              physics: const BouncingScrollPhysics(),
              child: Text(
                description,
                style: TextStyle(fontSize: 16, color: TColor.secondaryG),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Normal info container for other fields
  Widget _buildInfoContainer(String label, String value, Color borderColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          if (label.isNotEmpty)
            Text(
              "$label: ",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: TColor.secondaryG),
            ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 16, color: TColor.secondaryG),
            ),
          ),
        ],
      ),
    );
  }
}
