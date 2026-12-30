class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.hasAccount = false,
    this.addresses = const [],
  });

  final String id, name, phone;

  /// Registered online: their own name, phone and addresses can't be changed.
  final bool hasAccount;
  final List<Address> addresses;
}

class Address {
  const Address({
    this.id,
    this.title = '',
    this.street = '',
    this.number = '',
    this.floor = '',
    this.apartment = '',
    this.landmark = '',
    this.zoneId,
  });

  /// null for an address that is not saved yet.
  final String? id, zoneId;
  final String title, street, number, floor, apartment, landmark;

  String get line => [title, street, number].where((s) => s.isNotEmpty).join('، ');
}

class Zone {
  const Zone({required this.id, required this.name, required this.fee});

  final String id, name, fee;
}

class Driver {
  const Driver({
    required this.id,
    required this.name,
    required this.phone,
    required this.isOnline,
    required this.activeOrders,
    required this.cashOnHand,
  });

  final String id, name, phone, cashOnHand;
  final bool isOnline;
  final int activeOrders;
}

/// Who a delivery order goes to.
class DeliveryTarget {
  const DeliveryTarget(this.customer, this.address);

  final Customer customer;
  final Address? address;
}

/// The cash a driver still has to bring back.
class DriverCash {
  const DriverCash({
    required this.id,
    required this.name,
    required this.cashOnHand,
    required this.onTheWayCash,
    required this.orders,
    this.collected = '0.00',
  });

  final String id, name, cashOnHand, onTheWayCash, collected;
  final List<DeliveryOrder> orders;
}

/// A delivery order in the drivers screen.
class DeliveryOrder {
  const DeliveryOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.total,
    this.customer = '',
    this.paymentStatus = '',
    this.driverId,
  });

  final String id, number, status, total, customer, paymentStatus;
  final String? driverId;
}
