import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/guard.dart';
import '../../entities/customer.dart';
import '../datasources/delivery_remote_data_source.dart';
import '../models/delivery_models.dart';

class DeliveryRepository {
  DeliveryRepository(this._remote);
  final DeliveryRemoteDataSource _remote;

  /// Digits search by phone (at least 4), anything else by name. Empty text
  /// lists the first customers.
  Future<List<Customer>> search(String text) => guard(() async {
        final byPhone = RegExp(r'^\+?[0-9 ]{4,}$').hasMatch(text);
        final data = await _remote.search({
          if (text.isNotEmpty) byPhone ? 'phone' : 'search': byPhone ? text.replaceAll(' ', '') : text,
          'limit': 50,
        });
        return [for (final c in data as List) CustomerModel.fromJson(c)];
      });

  Future<Customer> customer(String id) => guard(() async => CustomerModel.fromJson(await _remote.customer(id)));

  Future<Customer> create(String name, String phone, [Address? address]) => guard(
        () async => CustomerModel.fromJson(await _remote.create({
          'name': name,
          'phone': phone,
          if (address != null) 'addresses': [CustomerModel.addressToJson(address)],
        })),
      );

  /// Sends only what is given. An address without an id is added.
  Future<Customer> update(String id, {String? name, String? phone, Address? address}) => guard(
        () async => CustomerModel.fromJson(await _remote.update(id, {
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (address != null) 'addresses': [CustomerModel.addressToJson(address)],
        })),
      );

  Future<List<Zone>> zones() =>
      guard(() async => [for (final z in await _remote.zones() as List) CustomerModel.zone(z)]);

  /// Fails with OUT_OF_ZONE when the address can't be delivered to.
  Future<void> checkAddress(String addressId) => guard(() => _remote.quote(addressId));

  Future<List<Driver>> drivers() =>
      guard(() async => [for (final d in await _remote.drivers() as List) CustomerModel.driver(d)]);

  /// What the drivers still hold, or with [collected] what they handed over.
  Future<List<DriverCash>> driversCash({String? driverId, bool collected = false}) => guard(() async {
        final data = await _remote.driversCash({
          if (driverId != null) 'deliveryManId': driverId,
          if (collected) 'status': 'collected',
        });
        return [
          for (final d in (data['deliveryMen'] as List?) ?? const [])
            DriverCash(
              id: '${d['id']}',
              name: '${d['name']}',
              cashOnHand: '${d['cashOnHand'] ?? '0.00'}',
              onTheWayCash: '${d['onTheWayCash'] ?? '0.00'}',
              collected: '${d['collectedCash'] ?? '0.00'}',
              orders: [
                for (final o in (d['orders'] as List?) ?? const [])
                  CustomerModel.order(collected ? {...o as Map, 'totalAmount': o['collectedAmount'] ?? o['totalAmount']} : o),
              ],
            ),
        ];
      });

  /// Orders a driver can still be given to, or swapped on: not picked up yet.
  Future<List<DeliveryOrder>> beforePickup() => guard(() async {
        final data = await _remote.orders(
            {'orderType': 'delivery', 'source': 'pos', 'status': 'accepted,preparing,ready', 'limit': 100});
        final rows = (data is Map ? data['data'] : data) as List;
        return [for (final o in rows) CustomerModel.order(o)];
      });

  /// All of them, or none. The server takes up to 50.
  Future<void> assignMany(String driverId, List<String> orderIds) =>
      guard(() => _remote.assignMany({'deliveryManId': driverId, 'orderIds': orderIds}));

  /// The key of a collection that may have to be retried.
  String? _key, _signature;

  /// The full cash of the orders goes into the drawer of [sessionId]. Returns
  /// the amount collected.
  Future<String> collectMany(String driverId, List<String> orderIds, {required String sessionId}) async {
    final signature = '$driverId ${([...orderIds]..sort()).join(',')} $sessionId';
    if (signature != _signature) {
      _signature = signature;
      _key = const Uuid().v4();
    }
    try {
      final data = await guard(() => _remote.collectMany(
          {'deliveryManId': driverId, 'orderIds': orderIds, 'note': ''},
          {'Idempotency-Key': _key!, 'X-Session-Id': sessionId}));
      _signature = null;
      return '${data['amount']}';
    } on ServerFailure catch (e) {
      if (e.reason == 'IDEMPOTENCY_CONFLICT') _signature = null;
      rethrow;
    }
  }
}
