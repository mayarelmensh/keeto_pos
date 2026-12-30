import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/orders/data/models/order_models.dart';
import 'package:keeto_poss/features/orders/entities/order.dart';

OrderDetails _order(String type, String status, {String paid = '0.00', String refunded = '0.00', bool sent = false}) =>
    OrderModel.details({
      'id': 'o',
      'orderType': type,
      'orderSource': 'pos',
      'status': status,
      'paymentStatus': paid == '0.00' ? 'unpaid' : 'paid',
      'paidAmount': paid,
      'refundedAmount': refunded,
      'items': [
        {'id': 'i', 'name': 'x', 'quantity': 3, 'voidedQuantity': 1, 'refundedQuantity': 1, 'lineTotal': '1.00', 'sentAt': sent ? 'x' : null},
      ],
    });

void main() {
  test('cancel follows the status of each type', () {
    expect(_order('takeaway', 'preparing').canCancel, isTrue);
    expect(_order('takeaway', 'ready').canCancel, isFalse);
    expect(_order('delivery', 'out_for_delivery').canCancel, isTrue);
    expect(_order('dine_in', 'billing').canCancel, isTrue);
    expect(_order('dine_in', 'completed').canCancel, isFalse);
  });

  test('only an untouched table is cancelled without the permission', () {
    expect(_order('dine_in', 'open').cancelIsFree, isTrue);
    expect(_order('dine_in', 'open', sent: true).cancelIsFree, isFalse);
    expect(_order('takeaway', 'accepted').cancelIsFree, isFalse);
  });

  test('money is refunded after completion or cancelling, while some is left', () {
    expect(_order('takeaway', 'completed', paid: '10.00').canRefund, isTrue);
    expect(_order('takeaway', 'completed', paid: '10.00', refunded: '10.00').canRefund, isFalse);
    expect(_order('takeaway', 'accepted', paid: '10.00').canRefund, isFalse);
    expect(_order('takeaway', 'cancelled').canRefund, isFalse);
    expect(_order('takeaway', 'completed', paid: '10.00').items.single.refundable, 1);
  });
}
