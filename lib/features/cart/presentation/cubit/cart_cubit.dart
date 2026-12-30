import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../delivery/entities/customer.dart';
import '../../../dine_in/entities/dine_in.dart';
import '../../data/repositories/cart_repository.dart';
import '../../entities/cart.dart';
import '../../entities/cart_item_input.dart';
import '../../entities/checkout_result.dart';
import '../../entities/held_order.dart';
import '../../entities/payment.dart';
import '../../entities/platform.dart';

part 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this._repository) : super(const CartState());
  final CartRepository _repository;

  /// Reads the bootstrap again, leaving the order and the buttons alone.
  Future<void> reloadSetup() async {
    // A step in progress would put the old lists back.
    while (state.busy) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (isClosed) return;
    }
    try {
      final setup = await _repository.setup();
      if (isClosed) return;
      emit(CartState(
        cart: state.cart,
        accounts: setup.accounts,
        platforms: setup.platforms,
        disabledTypes: setup.disabledTypes,
        platformId: state.platformId,
        orderType: state.orderType,
        target: state.target,
        busy: state.busy,
      ));
    } catch (_) {
      // No open drawer, or offline: the lists on screen stay.
    }
  }

  Future<void> init() => _run(() async {
        final setup = await _repository.setup();
        return CartState(
          // Start on delivery where takeaway is switched off.
          orderType: state.cart == null && setup.disabledTypes.contains('takeaway') && !setup.disabledTypes.contains('delivery')
              ? 'delivery'
              : state.orderType,
          disabledTypes: setup.disabledTypes,
          target: state.target,
          cart: state.cart,
          accounts: setup.accounts,
          platforms: setup.platforms,
          platformId: state.platformId,
        );
      });

  Future<List<List<SlipLine>>> printCheck() => _repository.printCheck(state.cart!.id);

  Future<void> add(NewItem item) => _sync([..._lines(), item]);

  Future<void> change(ChangedItem item) =>
      _sync([for (final line in _lines()) line.id == item.id ? item : line]);

  /// [voidReason] is needed to reduce a line the kitchen has.
  Future<void> setQuantity(String lineId, num quantity, {String? voidReason}) => _sync([
        for (final line in _lines())
          if (line.id != lineId) line else if (quantity > 0) KeptItem(lineId, quantity),
      ], voidReason: voidReason);

  /// Takeaway and delivery can cook before they pay.
  Future<void> sendToKitchen() => _run(() async {
        final id = state.cart!.id;
        final slips = await _repository.sendToKitchen(id);
        return state.next(
            cart: await _repository.open(id), platformId: state.platformId, target: state.target, slips: slips);
      });

  Future<void> markReady(String id) => _repository.markReady(id);


  /// Keeps the items: the server reprices them for the new platform.
  Future<void> selectPlatform(String? id) async {
    if (id == state.platformId) return;
    await _run(() async {
      final cart = state.cart;
      if (cart == null) return state.next(platformId: id, target: state.target);
      return state.next(
          cart: await _repository.update(cart.id, cart.version, id), platformId: id, target: state.target);
    });
  }

  Future<void> setCoupon(String? code) => _run(() async {
        final cart = state.cart!;
        return state.next(
            cart: await _repository.setCoupon(cart.id, cart.version, code),
            platformId: state.platformId,
            target: state.target);
      });

  /// Takeaway and delivery each keep their own cart: switching parks one and
  /// brings the other back. Nothing changes on the server.
  Future<void> setOrderType(String type) async {
    if (type == state.orderType || state.busy) return;
    _park();
    final other = _parked.remove(type);
    emit(state.next(orderType: type, cart: other?.cart, platformId: other?.platformId, target: other?.target));
  }

  final _parked = <String, ({Cart? cart, DeliveryTarget? target, String? platformId})>{};

  void _park() => _parked[state.orderType] = (cart: state.cart, target: state.target, platformId: state.platformId);

  Future<void> setTarget(DeliveryTarget target) => _run(() async {
        final cart = state.cart;
        if (cart == null) return state.next(target: target);
        final updated = await _repository.update(cart.id, cart.version, null, null, {
          'customerId': target.customer.id,
          'addressId': target.address?.id,
        });
        return state.next(cart: updated, target: target);
      });

  /// The customer of a takeaway order, who is optional; null removes them.
  Future<void> setCustomer(Customer? customer) => _run(() async {
        final cart = state.cart;
        final target = customer == null ? null : DeliveryTarget(customer, null);
        final updated = cart == null
            ? null
            : await _repository.update(cart.id, cart.version, state.platformId, null, {'customerId': customer?.id});
        return state.next(cart: updated, platformId: state.platformId, target: target);
      });

  Future<List<HeldOrder>> held() => _repository.held();

  /// A held cart to look at; the current one stays on the screen.
  Future<Cart> peek(String id) => _repository.open(id);

  Future<void> hold(String label) => _run(() async {
        await _repository.hold(state.cart!.id, label);
        return state.next();
      });

  Future<void> clear({String? reason}) => _run(() async {
        final slips = await _repository.abandon(state.cart!.id, reason);
        return state.next(slips: slips);
      });

  Future<void> open(String id) => _run(() async {
        final cart = await _repository.open(id);
        // A held order of the other type leaves this screen's cart where it is.
        if (cart.orderType != state.orderType) {
          _park();
          _parked.remove(cart.orderType);
        }
        return state.next(cart: cart, platformId: cart.platformId, warnings: cart.warnings);
      });

  Future<void> checkout(List<Payment> payments) =>
      _run(() async => state.next(done: await _repository.checkout(state.cart!, payments)));

  List<KeptItem> _lines() => [for (final i in state.items) KeptItem(i.id, i.quantity)];

  /// An empty cart is abandoned.
  Future<void> _sync(List<CartItemInput> items, {String? voidReason}) => _run(() async {
        final cart = state.cart;
        final platformId = state.platformId;
        if (items.isEmpty) {
          final slips = cart == null ? null : await _repository.abandon(cart.id, voidReason);
          return state.next(platformId: platformId, target: state.target, slips: slips ?? const []);
        }
        final updated = cart == null
            ? await _repository.create(items, platformId,
                orderType: state.orderType,
                customerId: state.target?.customer.id,
                addressId: state.target?.address?.id)
            : await _repository.update(cart.id, cart.version, platformId, items, {
                if (voidReason != null) 'voidReason': voidReason,
              });
        return state.next(cart: updated, platformId: platformId, target: state.target, slips: updated.slips);
      });

  Future<void> _run(Future<CartState> Function() action) async {
    if (state.busy) return;
    final before = state;
    emit(before.next(cart: before.cart, platformId: before.platformId, target: before.target, busy: true));
    try {
      emit(await action());
    } catch (e) {
      var cart = before.cart;
      final reason = e is ServerFailure ? e.reason : null;
      if (reason == 'CART_NOT_ACTIVE' || reason == 'CART_CONVERTED') {
        // The cart is gone on the server: start a new one.
        cart = null;
      } else if (cart != null && (reason == 'PRICE_CHANGED' || reason == 'CART_CHANGED' || reason == 'ITEM_ALREADY_SENT')) {
        // The server has a newer total or version: show it before trying again.
        try {
          cart = await _repository.open(cart.id);
        } on Failure {
          // Keep the old cart; the first error is still shown.
        }
      }
      emit(before.next(cart: cart, platformId: before.platformId, target: before.target, error: '$e'));
    }
  }
}
