import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/network/api_client.dart';
import 'package:keeto_poss/features/delivery/data/datasources/delivery_remote_data_source.dart';
import 'package:keeto_poss/features/delivery/data/repositories/delivery_repository.dart';

class _Api implements ApiClient {
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async => {
        'data': [
          {'id': 'a', 'dailyOrderNumber': 1, 'status': 'accepted', 'totalAmount': '10.00', 'deliveryManId': null},
          {'id': 'b', 'dailyOrderNumber': 2, 'status': 'ready', 'totalAmount': '20.00', 'deliveryManId': 'd1'},
        ],
      };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('an assigned order stays listed, so its driver can be changed', () async {
    final orders = await DeliveryRepository(DeliveryRemoteDataSource(_Api())).beforePickup();
    expect([for (final o in orders) o.driverId], [null, 'd1']);
  });
}
