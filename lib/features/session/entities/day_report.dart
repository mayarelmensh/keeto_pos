import 'session_report.dart';

/// All the sessions of the branch on one business day.
class DayReport {
  const DayReport({required this.date, required this.totals, required this.openSessions, this.cashiers = const []});

  final String date, openSessions;

  /// Sales, breakdowns and the total cash difference.
  final SessionReport totals;
  final List<CashierDay> cashiers;
}

class CashierDay {
  const CashierDay({
    required this.name,
    required this.shiftName,
    required this.orders,
    required this.sales,
    this.difference,
    this.differenceType,
  });

  final String name, shiftName, orders, sales;
  final String? difference, differenceType;
}
