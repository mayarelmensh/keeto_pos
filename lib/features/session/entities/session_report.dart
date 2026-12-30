/// The session summary (X report) or the close answer (Z report).
/// The server calculates every number.
class SessionReport {
  const SessionReport({
    required this.cashPointName,
    required this.number,
    this.openedAt,
    this.closedAt,
    this.countedCash,
    this.difference,
    this.differenceType,
    this.note,
    this.cash = const DrawerCash(),
    this.sales = const SalesTotals(),
    this.byOrderType = const [],
    this.byPlatform = const [],
    this.byAccount = const [],
    this.refunds = const CountedAmount(),
    this.voids = const CountedAmount(),
    this.cancelled = const CountedAmount(),
    this.openTables = const CountedAmount(),
    this.uncollectedDelivery = const CountedAmount(),
    this.openOrders = const [],
  });

  final String cashPointName, number;
  final String? openedAt, closedAt, countedCash, difference, note;

  /// over, shortage or balanced.
  final String? differenceType;
  final DrawerCash cash;
  final SalesTotals sales;
  final List<BreakdownLine> byOrderType, byPlatform, byAccount;
  final CountedAmount refunds, voids, cancelled, openTables, uncollectedDelivery;
  final List<OpenOrder> openOrders;
}

class DrawerCash {
  const DrawerCash({
    this.opening,
    this.openingDifference,
    this.openingDifferenceType,
    this.cashSales,
    this.deliveryCashCollected,
    this.cashIn,
    this.cashOut,
    this.refunds,
    this.other,
    this.expected,
  });

  final String? opening,
      openingDifference,
      openingDifferenceType,
      cashSales,
      deliveryCashCollected,
      cashIn,
      cashOut,
      refunds,
      other,
      expected;
}

class SalesTotals {
  const SalesTotals({
    this.count,
    this.gross,
    this.refunded,
    this.discounts,
    this.tax,
    this.includedTax,
    this.deliveryFees,
    this.platformDue,
    this.net,
  });

  final String? count, gross, refunded, discounts, tax, includedTax, deliveryFees, platformDue, net;
}

/// One row of a sales breakdown. [name] is the order type code for order types.
class BreakdownLine {
  const BreakdownLine({required this.name, required this.count, this.net});

  final String name, count;
  final String? net;
}

class CountedAmount {
  const CountedAmount({this.count = '0', this.amount = '0.00'});

  final String count, amount;
}

class OpenOrder {
  const OpenOrder({required this.number, required this.tableNumber, this.totalAmount});

  final String number, tableNumber;
  final String? totalAmount;
}
