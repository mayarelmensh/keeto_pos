import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/session/data/models/session_models.dart';

void main() {
  test('the shift report keeps its name and cash difference', () {
    final report = SessionReportModel.shift({
      'name': 'Morning',
      'startedAt': 'a',
      'endedAt': 'b',
      'cashDifference': '15.00',
      'cashDifferenceType': 'shortage',
      'sales': {'count': 5, 'net': '308.26'},
    });
    expect(report.cashPointName, 'Morning');
    expect(report.difference, '15.00');
    expect(report.differenceType, 'shortage');
    expect(report.sales.net, '308.26');
  });

  test('the day report does not carry the expected cash', () {
    final day = SessionReportModel.day({
      'date': '2026-12-14',
      'openSessions': 1,
      'expectedCash': '714.16',
      'byCashier': [
        {'name': 'Ahmed', 'orders': 5, 'sales': '308.26'},
      ],
    });
    expect(day.totals.cash.expected, isNull);
    expect(day.cashiers.single.sales, '308.26');
  });
}
