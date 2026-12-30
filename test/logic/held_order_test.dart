import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/cart/data/models/cart_models.dart';

void main() {
  test('the hold note is kept beside the customer name', () {
    final order = HeldOrderModel.fromJson({
      'id': 'c',
      'label': 'H-01',
      'holdLabel': 'Blue shirt',
      'orderType': 'delivery',
      'itemsCount': 1,
      'totalAmount': '157.50',
      'customer': {'name': 'samarr'},
    });
    expect(order.customer, 'samarr');
    expect(order.note, 'Blue shirt');
    expect(order.name, 'samarr');
    expect(order.isDelivery, isTrue);
  });

  test('without a customer the note names the order', () {
    final order = HeldOrderModel.fromJson(
        {'id': 'c', 'label': 'H-02', 'holdLabel': 'Table by the door', 'itemsCount': 1, 'totalAmount': '1.00'});
    expect(order.name, 'Table by the door');
  });
}
