import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:keeto_poss/features/cart/data/repositories/cart_repository.dart';
import 'package:keeto_poss/features/cart/entities/cart_item_input.dart';
import 'package:keeto_poss/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:keeto_poss/features/delivery/entities/customer.dart';
import 'package:keeto_poss/features/orders/entities/order.dart';

class _Remote implements CartRemoteDataSource {
  Map<String, dynamic>? created, checkedOut;

  @override
  Future<dynamic> currentSessions() async => [
        {'id': 's1', 'cashPointId': 'p1'},
      ];

  @override
  Future<dynamic> bootstrap() async => {
        'cashPoints': [
          {'id': 'p1', 'financialAccountIds': <String>[]},
        ],
        'financialAccounts': <dynamic>[],
      };

  @override
  Future<dynamic> create(Map<String, dynamic> body) async {
    created = body;
    return {
      'id': 'c1',
      'version': 1,
      'orderType': 'delivery',
      'customer': {'id': 'u1', 'name': 'Mona', 'phone': '01005550123'},
      'address': {'id': 'ad1', 'title': 'Home', 'street': 'Abbas'},
      'deliveryFee': '25.00',
      'totalAmount': '125.00',
      'items': <dynamic>[],
    };
  }

  @override
  Future<dynamic> checkout(String id, Map<String, dynamic> body, Map<String, String> headers) async {
    checkedOut = body;
    return {
      'order': {'dailyOrderNumber': 3},
      'change': '0.00',
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

OrderDetails _order(String status, {String payment = 'unpaid', String? driver, String source = 'pos'}) =>
    OrderDetails(
      id: 'o', orderType: 'delivery', source: source, status: status, paymentStatus: payment, driverName: driver,
      items: const [], payments: const [], subtotal: '0', discountAmount: '0', taxAmount: '0', totalAmount: '0',
    );

void main() {
  test('a delivery cart carries the customer, and cash on delivery sends no payments', () async {
    final remote = _Remote();
    final cubit = CartCubit(CartRepository(remote));
    await cubit.init();
    await cubit.setOrderType('delivery');
    expect(cubit.state.readyToPay, isFalse);
    await cubit.setTarget(const DeliveryTarget(
        Customer(id: 'u1', name: 'Mona', phone: '0100'), Address(id: 'ad1', title: 'Home', street: 'Abbas')));
    await cubit.add(const NewItem(foodId: 'f1'));
    expect(remote.created!['orderType'], 'delivery');
    expect(remote.created!['customerId'], 'u1');
    expect(remote.created!['addressId'], 'ad1');
    expect(remote.created!['groupModuleId'], isNull);
    expect(cubit.state.readyToPay, isTrue);
    await cubit.checkout(const []);
    expect(remote.checkedOut, {'expectedTotal': '125.00'});
    // The next order starts with nobody, still as a delivery.
    expect(cubit.state.target, isNull);
    expect(cubit.state.isDelivery, isTrue);
  });

  test('delivery steps follow the status table', () {
    expect(_order('accepted').nextStatus, 'preparing');
    expect(_order('ready').nextStatus, isNull);
    expect(_order('ready', driver: 'Hassan').nextStatus, 'out_for_delivery');
    expect(_order('delivered').canCollectCash, isTrue);
    expect(_order('delivered', payment: 'paid').canCollectCash, isFalse);
    expect(_order('out_for_delivery').canAssignDriver, isFalse);
    expect(_order('delivered').canCancel, isFalse);
    expect(_order('accepted', source: 'online').nextStatus, isNull);
  });
}
