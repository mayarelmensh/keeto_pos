import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../cart/entities/platform.dart';
import '../../../delivery/data/repositories/delivery_repository.dart';
import '../../../delivery/entities/customer.dart';
import '../../../dine_in/entities/dine_in.dart';
import '../../../session/data/repositories/session_repository.dart';
import '../../../session/entities/cashier_session.dart';
import '../../data/repositories/orders_repository.dart';
import '../../entities/order.dart';
import '../../entities/order_filters.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._orders, this._sessions, this._auth, this._delivery) : super(const OrdersState(loading: true));
  final OrdersRepository _orders;
  final SessionRepository _sessions;
  final AuthRepository _auth;
  final DeliveryRepository _delivery;

  /// Only the answer to the latest request is shown.
  int _request = 0;

  /// Starts on the takeaway orders of the POS.
  Future<void> init() async {
    var sessions = const <CashierSession>[];
    var drivers = const <Driver>[];
    var platforms = const <OrderPlatform>[];
    Set<String>? permissions;
    try {
      sessions = await _sessions.openSessions();
    } on Failure {
      // Only cash collection needs one.
    }
    try {
      permissions = (await _auth.profile()).permissions?.toSet();
    } on Failure {
      // The server still refuses what is not allowed.
    }
    try {
      drivers = await _delivery.drivers();
      platforms = await _orders.platforms();
    } on Failure {
      // Without them the list just has fewer filters.
    }
    if (isClosed) return;
    await _load(OrdersState(sessions: sessions, drivers: drivers, platforms: platforms, permissions: permissions));
  }

  /// Each type has its own statuses and filters, so they start over.
  Future<void> selectType(String type) => filter(OrderFilters(orderType: type));

  Future<void> filter(OrderFilters filters) =>
      _load(state.copy(filters: filters, orders: const [], page: 1, hasMore: false));

  Future<void> refresh() => filter(state.filters);

  /// The first page again, keeping the one on screen until it arrives.
  Future<void> reload() async {
    if (state.loading) return refresh();
    final request = ++_request;
    try {
      final drivers = await _delivery.drivers();
      final result = await _orders.list(state.filters);
      if (isClosed || request != _request) return;
      emit(state.copy(orders: result.orders, page: 1, hasMore: result.hasMore, drivers: drivers));
    } on Failure {
      // The list on screen stays; the next event tries again.
    }
  }

  Future<void> loadMore() async {
    if (state.loading || !state.hasMore) return;
    await _load(state, page: state.page + 1);
  }

  Future<OrderDetails> details(String id) => _orders.details(id);

  Future<void> setStatus(String id, String status) => _orders.setStatus(id, status);

  Future<void> assignDriver(String id, String driverId) => _orders.assignDriver(id, driverId);

  Future<String> cancel(String id, String reason) => _orders.cancel(id, reason);

  Future<void> collectCash(String id, {required String amount, required String sessionId, String note = ''}) =>
      _orders.collectCash(id, amount: amount, sessionId: sessionId, note: note);

  Future<List<List<SlipLine>>> slips(String id, String type) => _orders.slips(id, type);

  Future<String> refund(
    String id, {
    Map<String, num>? items,
    required String accountId,
    required String reason,
    required String sessionId,
  }) =>
      _orders.refund(id, items: items, accountId: accountId, reason: reason, sessionId: sessionId);

  Future<void> _load(OrdersState base, {int page = 1}) async {
    final request = ++_request;
    final kept = page == 1 ? const <OrderSummary>[] : base.orders;
    emit(base.copy(orders: kept, loading: true, page: page == 1 ? 1 : base.page, hasMore: base.hasMore));
    try {
      final result = await _orders.list(base.filters, page: page);
      if (isClosed || request != _request) return;
      emit(base.copy(orders: [...kept, ...result.orders], page: page, hasMore: result.hasMore));
    } on Failure catch (e) {
      if (isClosed || request != _request) return;
      emit(base.copy(orders: kept, page: base.page, hasMore: base.hasMore, error: e.message));
    }
  }
}
