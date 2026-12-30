import '../../../core/utils/money.dart';

/// A row of the orders list.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.dailyNumber,
    required this.orderType,
    required this.source,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    this.platformId,
    this.customerName,
    this.tableNumber,
    this.guests,
    this.createdAt,
  });

  final String id, dailyNumber, orderType, source, status, paymentStatus, totalAmount;
  final String? platformId, customerName, createdAt;
  final String? tableNumber;
  final int? guests;
}

class OrderPage {
  const OrderPage({this.orders = const [], this.hasMore = false});

  final List<OrderSummary> orders;
  final bool hasMore;
}

class OrderDetails {
  const OrderDetails({
    required this.id,
    required this.orderType,
    required this.source,
    required this.status,
    required this.paymentStatus,
    required this.items,
    required this.payments,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.couponCode,
    this.deliveryFee = '0.00',
    this.customer,
    this.address,
    this.driverName,
    this.cashCollected = false,
    this.table,
    this.guests = 0,
    this.captain,
    this.paidAmount = '0.00',
    this.refundedAmount = '0.00',
    this.checks = const [],
    this.cancelReason,
  });

  final String id, orderType, source, status, paymentStatus, deliveryFee;

  /// Name and phone.
  final String? customer, address, driverName;
  final bool cashCollected;

  /// Dine-in: the table with its hall, and who serves it.
  final String? table, captain, cancelReason;
  final int guests;
  final String paidAmount, refundedAmount;

  /// Label, total and whether it is paid, for each part of a split bill.
  final List<(String, String, bool)> checks;

  final List<OrderLine> items;

  /// Account name and amount.
  final List<(String, String)> payments;
  final String subtotal, discountAmount, taxAmount, totalAmount;
  final String? couponCode;
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.quantity,
    required this.lineTotal,
    this.details = '',
    this.id = '',
    this.voided = 0,
    this.refunded = 0,
    this.sent = false,
    this.image,
  });

  final String id, name, lineTotal, details;
  final String? image;
  final num voided, refunded;

  /// The kitchen has it (dine-in).
  final bool sent;

  /// What can still be refunded.
  num get refundable => quantity - voided - refunded;
  final num quantity;
}

/// What the cashier can do with an order now, by the contract's status rules.
extension OrderActions on OrderDetails {
  /// Online orders are view only, and dine-in has its own steps.
  bool get _ours => source == 'pos' && orderType != 'dine_in';
  bool get _delivery => orderType == 'delivery';

  /// The next status, or null.
  String? get nextStatus {
    if (!_ours) return null;
    return switch (status) {
      'accepted' => 'preparing',
      'preparing' => 'ready',
      // A delivery leaves with a driver; a takeaway must be paid to complete.
      'ready' when _delivery => driverName == null ? null : 'out_for_delivery',
      'ready' when paymentStatus != 'unpaid' && paymentStatus != 'partial' => 'completed',
      'out_for_delivery' => 'delivered',
      _ => null,
    };
  }

  /// Only until the driver picks the order up.
  bool get canAssignDriver => _ours && _delivery && const ['accepted', 'preparing', 'ready'].contains(status);

  bool get canCollectCash =>
      _ours &&
      _delivery &&
      !cashCollected &&
      (paymentStatus == 'unpaid' || paymentStatus == 'partial') &&
      (status == 'out_for_delivery' || status == 'delivered');

  bool get canCancel =>
      source == 'pos' &&
      switch (orderType) {
        'dine_in' => const ['open', 'billing'].contains(status),
        'delivery' => const ['accepted', 'preparing', 'ready', 'out_for_delivery'].contains(status),
        _ => const ['accepted', 'preparing'].contains(status),
      };

  /// A table order with nothing cooked and nothing paid needs no permission.
  bool get cancelIsFree => orderType == 'dine_in' && toCents(paidAmount) == 0 && !items.any((i) => i.sent);

  bool get canRefund =>
      source == 'pos' &&
      const ['completed', 'cancelled'].contains(status) &&
      toCents(paidAmount) > toCents(refundedAmount);

  /// The table is still being served.
  bool get onTable => orderType == 'dine_in' && const ['open', 'billing'].contains(status);
}
