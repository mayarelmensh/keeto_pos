import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/network/api_client.dart';
import 'package:keeto_poss/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:keeto_poss/features/cart/data/repositories/cart_repository.dart';
import 'package:keeto_poss/features/cart/presentation/cubit/cart_cubit.dart';

/// A cart whose one line is in the kitchen once it was sent.
class _Api implements ApiClient {
  final calls = <String>[];
  bool sent = false;

  Map<String, dynamic> get cart => {
        'id': 'ct1',
        'version': sent ? 2 : 1,
        'orderStatus': sent ? 'preparing' : null,
        'dailyOrderNumber': sent ? 41 : null,
        'totalAmount': '10.00',
        'items': [
          {'id': 'i1', 'name': 'A', 'quantity': 2, 'unitPrice': '5.00', 'lineTotal': '10.00', 'sentAt': sent ? 'now' : null},
        ],
      };

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async => cart;

  @override
  Future<dynamic> post(String path, {Object? body, Map<String, String>? headers}) async {
    calls.add('POST $path');
    if (path.endsWith('send-to-kitchen')) {
      sent = true;
      return {
        'printJobs': [
          {'type': 'kitchen', 'pdfUrl': '/api/pos/carts/ct1/kitchen-receipt?round=1', 'lines': [{'text': 'A'}]},
        ],
      };
    }
    return cart;
  }

  @override
  Future<dynamic> put(String path, {Object? body}) async {
    calls.add('PUT $path $body');
    return cart;
  }

  @override
  Future<dynamic> delete(String path, {Object? body}) async {
    calls.add('DELETE $path $body');
    return {'printJobs': <dynamic>[]};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a cart cooks before paying, and then needs reasons', () async {
    final api = _Api();
    final cubit = CartCubit(CartRepository(CartRemoteDataSource(api)));
    await cubit.open('ct1');
    await cubit.sendToKitchen();
    expect(api.calls.last, 'POST /orders/ct1/send-to-kitchen');
    expect(cubit.state.cart!.inKitchen, isTrue);
    expect(cubit.state.cart!.dailyOrderNumber, '41');
    expect(cubit.state.slips.single.single.pdfUrl, contains('kitchen-receipt'));

    await cubit.setQuantity('i1', 1, voidReason: 'changed mind');
    expect(api.calls.last, contains('voidReason: changed mind'));

    await cubit.clear(reason: 'left');
    expect(api.calls.last, 'DELETE /carts/ct1 {reason: left}');
    await cubit.close();
  });
}
