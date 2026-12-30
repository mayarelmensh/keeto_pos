import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/guard.dart';
import '../../../dine_in/data/models/dine_in_models.dart';
import '../../../dine_in/entities/dine_in.dart';
import '../../entities/cart.dart';
import '../../entities/cart_item_input.dart';
import '../../entities/cart_setup.dart';
import '../../entities/checkout_result.dart';
import '../../entities/held_order.dart';
import '../../entities/payment.dart';
import '../datasources/cart_remote_data_source.dart';
import '../models/cart_models.dart';

class CartRepository {
  CartRepository(this._remote);
  final CartRemoteDataSource _remote;

  /// The session that checkouts are booked on, found by [setup].
  String? _sessionId;

  /// The drawer payments go to, once [setup] ran.
  String? get sessionId => _sessionId;

  /// The same checkout is retried with the same key, so it never charges twice.
  String? _key, _signature;

  Future<CartSetup> setup() => guard(() async {
        final sessions = await _remote.currentSessions() as List;
        final boot = await _remote.bootstrap();
        _sessionId = sessions.first['id'];
        final point = (boot['cashPoints'] as List).firstWhere((c) => c['id'] == sessions.first['cashPointId']);
        final ids = point['financialAccountIds'] as List;
        final types = boot['settings']?['orderTypes'] as Map?;
        return CartSetup(
          disabledTypes: {
            for (final type in const ['takeaway', 'delivery', 'dine_in'])
              if (types?[type]?['enabled'] == false) type,
          },
          accounts: [
            for (final a in boot['financialAccounts'])
              if (ids.contains(a['id'])) PaymentModel.accountFromJson(a),
          ],
          platforms: [for (final p in (boot['groupModules'] as List?) ?? const []) PlatformModel.fromJson(p)],
        );
      });

  Future<Cart> create(
    List<CartItemInput> items,
    String? platformId, {
    String orderType = 'takeaway',
    String? customerId,
    String? addressId,
  }) =>
      guard(() async => CartModel.fromJson(
            await _remote.create({
              'orderType': orderType,
              'groupModuleId': platformId,
              if (customerId != null) 'customerId': customerId,
              if (addressId != null) 'addressId': addressId,
              'items': items.map(CartItemInputModel.toJson).toList(),
            }),
          ));

  /// The platform is always sent: null switches back to the normal price.
  /// [items], when sent, is the full list of lines. [changes] are other fields
  /// to set, such as the order type or the customer.
  Future<Cart> update(
    String id,
    int version,
    String? platformId, [
    List<CartItemInput>? items,
    Map<String, dynamic> changes = const {},
  ]) =>
      guard(() async => CartModel.fromJson(
            await _remote.update(id, {
              'version': version,
              'groupModuleId': platformId,
              ...changes,
              if (items != null) 'items': items.map(CartItemInputModel.toJson).toList(),
            }),
          ));

  /// null removes the coupon.
  Future<Cart> setCoupon(String id, int version, String? code) => guard(
        () async => CartModel.fromJson(await _remote.update(id, {'version': version, 'couponCode': code})),
      );

  Future<Cart> open(String id) => guard(() async => CartModel.fromJson(await _remote.open(id)));

  Future<List<HeldOrder>> held() =>
      guard(() async {
        // The list may come alone or beside its pagination.
        final data = await _remote.held();
        return [for (final o in (data is Map ? data['data'] : data) as List) HeldOrderModel.fromJson(o)];
      });

  Future<void> hold(String id, String label) => guard(() => _remote.hold(id, label));

  /// A reason is required once items are in the kitchen. Returns the void ticket.
  Future<List<List<SlipLine>>> abandon(String id, [String? reason]) => guard(() async {
        final data = await _remote.abandon(id, reason ?? 'Cancelled by cashier');
        return data is Map ? DineInModel.slips(data) : const <List<SlipLine>>[];
      });

  /// Sends what the kitchen did not get yet. Returns its ticket.
  Future<List<List<SlipLine>>> sendToKitchen(String id) =>
      guard(() async => DineInModel.slips(await _remote.sendToKitchen(id)));

  Future<void> markReady(String id) => guard(() => _remote.markReady(id));

  /// The papers of the bill. Nothing in the cart changes.
  Future<List<List<SlipLine>>> printCheck(String id) =>
      guard(() async => DineInModel.slips(await _remote.printCheck(id)));

  /// No payments are sent for a platform that pays later.
  Future<CheckoutResult> checkout(Cart cart, List<Payment> payments) async {
    final body = <String, dynamic>{
      'expectedTotal': cart.totalAmount,
      if (payments.isNotEmpty) 'payments': payments.map(PaymentModel.toJson).toList(),
    };
    final signature = '${cart.id}$body';
    if (signature != _signature) {
      _signature = signature;
      _key = const Uuid().v4();
    }
    try {
      // The setup of this screen may have failed.
      if (_sessionId == null) await setup();
      final result = await guard(() async => CheckoutResultModel.fromJson(
            await _remote.checkout(cart.id, body, {'Idempotency-Key': _key!, 'X-Session-Id': _sessionId!}),
          ));
      _signature = null;
      return result;
    } on ServerFailure catch (e) {
      // The server saw this key with another body: the next try needs a new one.
      if (e.reason == 'IDEMPOTENCY_CONFLICT') _signature = null;
      rethrow;
    }
  }
}
