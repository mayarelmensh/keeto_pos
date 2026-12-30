import '../../delivery/entities/customer.dart';
import '../../dine_in/entities/dine_in.dart';

/// The cart as the server priced it. Money is text with 2 decimals.
class Cart {
  const Cart({
    required this.id,
    required this.version,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.serviceCharge = '0.00',
    this.deliveryFee = '0.00',
    this.items = const [],
    this.platformId,
    this.couponCode,
    this.holdLabel,
    this.orderType = 'takeaway',
    this.customer,
    this.address,
    this.warnings = const [],
    this.orderStatus,
    this.dailyOrderNumber,
    this.slips = const [],
  });

  final String id;
  final int version;
  final String subtotal, discountAmount, taxAmount, serviceCharge, deliveryFee, totalAmount;
  final List<CartItem> items;
  final String? platformId, couponCode;

  /// The note typed when the cart was held.
  final String? holdLabel;
  final String orderType;
  final Customer? customer;
  final Address? address;
  final List<CartWarning> warnings;

  /// Set once the cart is in the kitchen.
  final String? orderStatus, dailyOrderNumber;

  /// The papers of the last change, such as a void ticket.
  final List<List<SlipLine>> slips;

  bool get inKitchen => items.any((i) => i.sent);
}

class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.foodId,
    this.weight,
    this.options = const {},
    this.addons = const {},
    this.noteItemIds = const [],
    this.note,
    this.available = true,
    this.sent = false,
    this.image,
  });

  final String id, name, unitPrice, lineTotal;
  final String? foodId, note;
  final num quantity;
  final num? weight;

  /// Chosen option ids by variation id.
  final Map<String, List<String>> options;

  /// Quantity by add-on id.
  final Map<String, num> addons;
  final List<String> noteItemIds;
  final bool available;

  /// The kitchen has it: it can only be removed or reduced, with a reason.
  final bool sent;
  final String? image;
}

/// What changed since a held cart was saved.
class CartWarning {
  const CartWarning({required this.reason, this.message, this.oldUnitPrice, this.newUnitPrice});

  final String reason;
  final String? message, oldUnitPrice, newUnitPrice;
}
