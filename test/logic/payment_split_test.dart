import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/cart/data/models/cart_models.dart';
import 'package:keeto_poss/features/cart/entities/payment.dart';

const cash = PaymentAccount(id: 'c', name: 'Cash', type: 'cash');
const card = PaymentAccount(id: 'k', name: 'Card', type: 'card', requiresReference: true);

void main() {
  test('cash over the total is sent as tendered', () {
    final split = PaymentSplit('87.50');
    expect(split.add(cash, 10000, ''), isTrue);
    expect(PaymentModel.toJson(split.payments.single),
        {'financialAccountId': 'c', 'amount': '87.50', 'tendered': '100.00'});
  });

  test('a part payment leaves the rest, and a card needs a reference', () {
    final split = PaymentSplit('100.00');
    expect(split.add(cash, 3000, ''), isFalse);
    expect(split.remainingCents, 7000);
    expect(split.canAdd(card, 7000, ' '), isFalse);
    expect(split.canAdd(card, 8000, 'T1'), isFalse);
    expect(split.add(card, 7000, ' T1 '), isTrue);
    expect(PaymentModel.toJson(split.payments.last),
        {'financialAccountId': 'k', 'amount': '70.00', 'reference': 'T1'});
  });
}
