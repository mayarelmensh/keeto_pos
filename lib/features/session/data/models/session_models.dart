import '../../entities/cashier_session.dart';
import '../../entities/day_report.dart';
import '../../entities/session_report.dart';

String? _text(dynamic value) => value?.toString();

abstract final class CashierSessionModel {
  static CashierSession fromJson(dynamic s) => CashierSession(
        id: s['id'] as String,
        cashPointName: '${s['cashPointName']}',
        number: '${s['number']}',
        openingCash: '${s['openingCash']}',
        openedAt: _text(s['openedAt']),
      );
}

abstract final class SessionReportModel {
  /// The answer of closing a shift, also inside the logout answer.
  static SessionReport shift(Map<String, dynamic> j) => fromJson({
        ...j,
        'cashPointName': j['name'],
        'openedAt': j['startedAt'],
        'closedAt': j['endedAt'],
        'difference': j['cashDifference'],
        'differenceType': j['cashDifferenceType'],
      });

  static DayReport day(Map<String, dynamic> j) => DayReport(
        date: '${j['date'] ?? ''}',
        openSessions: '${j['openSessions'] ?? 0}',
        totals: fromJson({
          ...j,
          'difference': j['cashDifference'],
          'differenceType': j['cashDifferenceType'],
          'countedCash': null,
        }),
        cashiers: [
          for (final c in (j['byCashier'] as List?) ?? const [])
            CashierDay(
              name: '${c['name']}',
              shiftName: '${c['shiftName'] ?? ''}',
              orders: '${c['orders'] ?? 0}',
              sales: '${c['sales'] ?? '0.00'}',
              difference: _text(c['cashDifference']),
              differenceType: _text(c['cashDifferenceType']),
            ),
        ],
      );

  static SessionReport fromJson(Map<String, dynamic> j) {
    final cash = (j['cash'] as Map?) ?? const {};
    final sales = (j['sales'] as Map?) ?? const {};

    List<BreakdownLine> breakdown(String key, String nameKey, [String countKey = 'count']) => [
          for (final row in (j[key] as List?) ?? const [])
            BreakdownLine(name: '${row[nameKey]}', count: '${row[countKey]}', net: _text(row['net'])),
        ];

    CountedAmount counted(String key, [String countKey = 'count']) {
      final value = (j[key] as Map?) ?? const {};
      return CountedAmount(count: '${value[countKey] ?? 0}', amount: '${value['amount'] ?? '0.00'}');
    }

    return SessionReport(
      cashPointName: '${j['cashPointName'] ?? ''}',
      number: '${j['number'] ?? ''}',
      openedAt: _text(j['openedAt']),
      closedAt: _text(j['closedAt']),
      countedCash: _text(j['countedCash']),
      difference: _text(j['difference']),
      differenceType: _text(j['differenceType']),
      note: _text(j['note']),
      cash: DrawerCash(
        opening: _text(cash['opening'] ?? j['openingCash']),
        openingDifference: _text(cash['openingDifference']),
        openingDifferenceType: _text(cash['openingDifferenceType']),
        cashSales: _text(cash['cashSales']),
        deliveryCashCollected: _text(cash['deliveryCashCollected']),
        cashIn: _text(cash['cashIn']),
        cashOut: _text(cash['cashOut']),
        refunds: _text(cash['refunds']),
        other: _text(cash['other']),
        expected: _text(cash['expected']),
      ),
      sales: SalesTotals(
        count: _text(sales['count']),
        gross: _text(sales['gross']),
        refunded: _text(sales['refunded']),
        discounts: _text(sales['discounts']),
        tax: _text(sales['tax']),
        includedTax: _text(sales['includedTax']),
        deliveryFees: _text(sales['deliveryFees']),
        platformDue: _text(sales['platformDue']),
        net: _text(sales['net']),
      ),
      byOrderType: breakdown('byOrderType', 'orderType'),
      byPlatform: breakdown('byPlatform', 'name'),
      byAccount: breakdown('byFinancialAccount', 'name', 'payments'),
      refunds: counted('refunds'),
      voids: counted('voids'),
      cancelled: counted('cancelled'),
      openTables: counted('openTables'),
      uncollectedDelivery: counted('uncollectedDelivery', 'orders'),
      openOrders: [
        for (final o in (j['openOrders'] as List?) ?? const [])
          OpenOrder(
            number: '${o['dailyOrderNumber']}',
            tableNumber: '${o['tableNumber'] ?? ''}',
            totalAmount: _text(o['totalAmount']),
          ),
      ],
    );
  }
}
