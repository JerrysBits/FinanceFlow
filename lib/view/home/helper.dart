class HomeHelper {
  // Method to format amount in Indian currency style
  static String formatNairaCurrency(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final wholePart = parts[0];
    final decimalPart = parts[1];

    final formatter = RegExp(r'\B(?=(\d{3})+(?!\d))');
    String formattedWhole = wholePart.replaceAllMapped(formatter, (Match m) => ',');

    return '₦$formattedWhole.$decimalPart';
  }

  // Method to get the number of days in the current month
  static int getDaysInCurrentMonth() {
    final now = DateTime.now();

    return DateTime(now.year, now.month + 1, 0).day;
  }
}
