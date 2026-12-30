import '../../entities/customer.dart';

abstract final class CustomerModel {
  static Customer fromJson(dynamic j) => Customer(
        id: '${j['id']}',
        name: '${j['name'] ?? ''}',
        phone: '${j['phone'] ?? ''}',
        hasAccount: j['hasAccount'] == true,
        addresses: [for (final a in (j['addresses'] as List?) ?? const []) address(a)],
      );

  static Address address(dynamic a) => Address(
        id: a['id'],
        title: '${a['title'] ?? ''}',
        street: '${a['street'] ?? ''}',
        number: '${a['number'] ?? ''}',
        floor: '${a['floor'] ?? ''}',
        apartment: '${a['apartment'] ?? ''}',
        landmark: '${a['landmark'] ?? ''}',
        zoneId: a['zoneId'],
      );

  /// A new address has no id and gets a type; a saved one keeps its own.
  static Map<String, dynamic> addressToJson(Address a) => {
        if (a.id == null) 'type': 'home' else 'id': a.id,
        'title': a.title,
        'street': a.street,
        'number': _text(a.number),
        'floor': _text(a.floor),
        'apartment': _text(a.apartment),
        'landmark': _text(a.landmark),
        if (a.zoneId != null) 'zoneId': a.zoneId,
      };

  static String? _text(String s) => s.isEmpty ? null : s;

  static DeliveryOrder order(dynamic o) => DeliveryOrder(
        id: '${o['id']}',
        number: '${o['dailyOrderNumber'] ?? o['orderNumber']}',
        status: '${o['status']}',
        total: '${o['totalAmount']}',
        customer: '${o['customerName'] ?? ''}',
        paymentStatus: '${o['paymentStatus'] ?? ''}',
        driverId: o['deliveryManId'],
      );

  static Zone zone(dynamic z) => Zone(id: '${z['zoneId']}', name: '${z['name']}', fee: '${z['deliveryFee']}');

  static Driver driver(dynamic d) => Driver(
        id: '${d['id']}',
        name: '${d['name']}',
        phone: '${d['phone'] ?? ''}',
        isOnline: d['isOnline'] == true,
        activeOrders: (d['activeOrders'] as num?)?.toInt() ?? 0,
        cashOnHand: '${d['cashOnHand'] ?? '0.00'}',
      );
}
