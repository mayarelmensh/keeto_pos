import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/guard.dart';
import '../../../cart/data/models/cart_models.dart';
import '../../../cart/entities/cart_item_input.dart';
import '../../../cart/entities/payment.dart';
import '../../entities/dine_in.dart';
import '../datasources/dine_in_remote_data_source.dart';
import '../models/dine_in_models.dart';

class DineInRepository {
  DineInRepository(this._remote);
  final DineInRemoteDataSource _remote;

  /// A request that is retried keeps its key, so it happens once.
  final _keys = <String, String>{};

  Future<List<Hall>> halls() => guard(() async {
        final data = await _remote.tables();
        return [for (final h in data['halls'] as List) DineInModel.hall(h)];
      });

  Future<List<Captain>> captains() => guard(() async {
        final boot = await _remote.bootstrap();
        return [for (final c in (boot['captains'] as List?) ?? const []) DineInModel.captain(c)];
      });

  Future<TableOrder> order(String id) => guard(() async => DineInModel.order(await _remote.order(id)));

  /// Returns the id of the new order.
  Future<String> open({required String tableId, required int guests, String? captainId, String? sessionId}) {
    final body = {
      'orderType': 'dine_in',
      'tableId': tableId,
      'guests': guests,
      if (captainId != null) 'captainId': captainId,
    };
    return _once('$body', (key) async {
      final data = await _remote.open(body, {
        'Idempotency-Key': key,
        if (sessionId != null) 'X-Session-Id': sessionId,
      });
      return '${data['id']}';
    });
  }

  Future<void> addItem(String id, NewItem item) =>
      guard(() => _remote.addItems(id, {'items': [CartItemInputModel.toJson(item)]}));

  /// Only for items the kitchen did not get. Quantity 0 removes the item.
  Future<void> changeItem(String id, String itemId, {required num quantity, required String note}) =>
      guard(() => _remote.changeItem(id, itemId, {'quantity': quantity, 'note': note}));

  Future<void> voidItem(String id, String itemId, {required num quantity, required String reason}) =>
      guard(() => _remote.voidItem(id, itemId, {'quantity': quantity, 'reason': reason}));

  Future<void> send(String id) => guard(() => _remote.send(id));

  Future<List<List<SlipLine>>> printCheck(String id) => guard(() async => DineInModel.slips(await _remote.printCheck(id)));

  Future<void> splitEqual(String id, int parts) => guard(() => _remote.split(id, {'mode': 'equal', 'parts': parts}));

  /// Each check is a map of item id to quantity.
  Future<void> splitByItems(String id, List<Map<String, int>> checks) => guard(() => _remote.split(id, {
        'mode': 'items',
        'checks': [
          for (final check in checks)
            {
              'items': [for (final e in check.entries) {'orderItemId': e.key, 'quantity': e.value}],
            },
        ],
      }));

  Future<void> removeSplit(String id) => guard(() => _remote.split(id, {'mode': 'none'}));

  /// Returns the change to give back.
  Future<String> pay(String id, List<Payment> payments, {String? checkId, required String sessionId}) {
    final body = {
      if (checkId != null) 'checkId': checkId,
      'payments': payments.map(PaymentModel.toJson).toList(),
    };
    return _once('$id $body $sessionId', (key) async {
      final data = await _remote.pay(id, body, {'Idempotency-Key': key, 'X-Session-Id': sessionId});
      return '${data['change'] ?? '0.00'}';
    });
  }

  Future<void> move(String id, String tableId) => guard(() => _remote.move(id, tableId));

  /// Frees one merged table; the order stays as it is.
  Future<void> release(String id, String tableId) => guard(() => _remote.release(id, tableId));

  Future<void> merge(String id, List<String> sources) => guard(() => _remote.merge(id, sources));

  Future<void> cancel(String id, String reason) => guard(() => _remote.cancel(id, reason));

  Future<T> _once<T>(String signature, Future<T> Function(String key) send) async {
    final key = _keys.putIfAbsent(signature, () => const Uuid().v4());
    try {
      final result = await guard(() => send(key));
      _keys.remove(signature);
      return result;
    } on ServerFailure catch (e) {
      if (e.reason == 'IDEMPOTENCY_CONFLICT') _keys.remove(signature);
      rethrow;
    }
  }
}
