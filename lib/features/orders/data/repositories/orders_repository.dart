import 'package:uuid/uuid.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/guard.dart';
import '../../../cart/data/models/cart_models.dart';
import '../../../cart/entities/platform.dart';
import '../../../dine_in/data/models/dine_in_models.dart';
import '../../../dine_in/entities/dine_in.dart';
import '../../entities/order.dart';
import '../../entities/order_filters.dart';
import '../datasources/orders_remote_data_source.dart';
import '../models/order_models.dart';

class OrdersRepository {
  OrdersRepository(this._remote);
  final OrdersRemoteDataSource _remote;

  static const pageSize = 20;

  Future<OrderPage> list(OrderFilters f, {int page = 1}) => guard(() async {
        final data = await _remote.list({
          'orderType': f.orderType,
          'source': f.source,
          if (f.status != null) 'status': f.status,
          if (f.paymentStatus != null) 'paymentStatus': f.paymentStatus,
          if (f.platformId != null) 'groupModuleId': f.platformId,
          if (f.driverId != null) 'deliveryManId': f.driverId,
          if (f.from != null) 'from': f.from,
          if (f.to != null) 'to': f.to,
          if (f.search.isNotEmpty) 'search': f.search,
          'page': page,
          'limit': pageSize,
        });
        // The list may come alone or beside its pagination.
        final rows = (data is Map ? data['data'] : data) as List;
        final pagination = data is Map ? data['pagination'] : null;
        final pages = pagination == null ? null : pagination['totalPages'] as num;
        return OrderPage(
          orders: [for (final o in rows) OrderModel.summary(o)],
          hasMore: pages != null ? page < pages : rows.length == pageSize,
        );
      });

  /// For the platform filter.
  Future<List<OrderPlatform>> platforms() => guard(() async => [
        for (final p in ((await _remote.bootstrap())['groupModules'] as List?) ?? const []) PlatformModel.fromJson(p),
      ]);

  Future<OrderDetails> details(String id) => guard(() async => OrderModel.details(await _remote.details(id)));

  Future<void> setStatus(String id, String status) => guard(() => _remote.setStatus(id, status));

  Future<void> assignDriver(String id, String driverId) => guard(() => _remote.assign(id, driverId));

  /// Returns what has to be given back to the customer.
  Future<String> cancel(String id, String reason) =>
      guard(() async => '${(await _remote.cancel(id, reason))['refundDue'] ?? '0.00'}');

  /// The key of a collection that may have to be retried.
  String? _key, _signature;

  /// The cash goes into the drawer of [sessionId]. [note] is needed when the
  /// amount is less than the total.
  Future<void> collectCash(String id, {required String amount, required String sessionId, String note = ''}) async {
    final signature = '$id $amount $note $sessionId';
    if (signature != _signature) {
      _signature = signature;
      _key = const Uuid().v4();
    }
    try {
      await guard(() => _remote.collectCash(
          id, {'amount': amount, 'note': note}, {'Idempotency-Key': _key!, 'X-Session-Id': sessionId}));
      _signature = null;
    } on ServerFailure catch (e) {
      if (e.reason == 'IDEMPOTENCY_CONFLICT') _signature = null;
      rethrow;
    }
  }

  /// The papers of the receipt or the kitchen ticket. [type] is receipt or kitchen.
  Future<List<List<SlipLine>>> slips(String id, String type) =>
      guard(() async => DineInModel.slips(await _remote.print(id, type)));

  String? _refundKey, _refundSignature;

  /// [items] is item id to quantity; null gives back everything that is left.
  /// The money leaves [accountId], and cash also leaves the drawer of
  /// [sessionId]. Returns the amount.
  Future<String> refund(
    String id, {
    Map<String, num>? items,
    required String accountId,
    required String reason,
    required String sessionId,
  }) async {
    final body = {
      if (items != null) 'items': [for (final e in items.entries) {'orderItemId': e.key, 'quantity': e.value}],
      'financialAccountId': accountId,
      'reason': reason,
    };
    final signature = '$id $body $sessionId';
    if (signature != _refundSignature) {
      _refundSignature = signature;
      _refundKey = const Uuid().v4();
    }
    try {
      final data = await guard(
          () => _remote.refund(id, body, {'Idempotency-Key': _refundKey!, 'X-Session-Id': sessionId}));
      _refundSignature = null;
      return '${data['amount']}';
    } on ServerFailure catch (e) {
      if (e.reason == 'IDEMPOTENCY_CONFLICT') _refundSignature = null;
      rethrow;
    }
  }
}
