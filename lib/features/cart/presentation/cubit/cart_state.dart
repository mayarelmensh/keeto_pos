part of 'cart_cubit.dart';

class CartState {
  const CartState({
    this.cart,
    this.accounts = const [],
    this.platforms = const [],
    this.disabledTypes = const {},
    this.platformId,
    this.orderType = 'takeaway',
    this.target,
    this.busy = false,
    this.error,
    this.done,
    this.warnings = const [],
    this.slips = const [],
  });

  final Cart? cart;
  final List<PaymentAccount> accounts;
  final List<OrderPlatform> platforms;
  final Set<String> disabledTypes;
  final String? platformId, error;
  final String orderType;

  /// The customer of the order, with the address of a delivery.
  final DeliveryTarget? target;

  bool get isDelivery => orderType == 'delivery';

  /// A delivery order can't be checked out without both.
  bool get readyToPay => !isDelivery || target?.address != null;
  final bool busy;
  final CheckoutResult? done;
  final List<CartWarning> warnings;

  /// Papers to show once.
  final List<List<SlipLine>> slips;

  List<CartItem> get items => cart?.items ?? const [];

  OrderPlatform? get platform {
    for (final p in platforms) {
      if (p.id == platformId) return p;
    }
    return null;
  }

  /// A platform with `due` on pays the restaurant later, so no payments are sent.
  bool get paysLater => platform?.due == true;

  /// The order type and platform stay unless the server says otherwise. The
  /// customer is kept only when passed on, or when the cart has one.
  CartState next({
    Cart? cart,
    String? platformId,
    String? orderType,
    DeliveryTarget? target,
    bool busy = false,
    String? error,
    CheckoutResult? done,
    List<CartWarning> warnings = const [],
    List<List<SlipLine>> slips = const [],
  }) {
    final type = cart?.orderType ?? orderType ?? this.orderType;
    final customer = cart?.customer;
    return CartState(
      warnings: warnings,
      slips: slips,
      cart: cart,
      accounts: accounts,
      platforms: platforms,
      disabledTypes: disabledTypes,
      platformId: type == 'delivery' ? null : platformId,
      orderType: type,
      target: type == 'dine_in'
          ? null
          : (customer == null ? target : DeliveryTarget(customer, cart!.address)),
      busy: busy,
      error: error,
      done: done,
    );
  }
}
