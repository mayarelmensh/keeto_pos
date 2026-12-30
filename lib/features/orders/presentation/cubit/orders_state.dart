part of 'orders_cubit.dart';

class OrdersState {
  const OrdersState({
    this.filters = const OrderFilters(),
    this.sessions = const [],
    this.drivers = const [],
    this.platforms = const [],
    this.permissions,
    this.orders = const [],
    this.page = 1,
    this.hasMore = false,
    this.loading = false,
    this.error,
  });

  final OrderFilters filters;

  /// The open drawers, one of which takes collected cash.
  final List<CashierSession> sessions;
  final List<Driver> drivers;
  final List<OrderPlatform> platforms;

  /// What the cashier may do; null when unknown, then the server decides.
  final Set<String>? permissions;
  final List<OrderSummary> orders;
  final int page;
  final bool hasMore, loading;
  final String? error;

  bool may(String permission) => permissions?.contains(permission) ?? true;

  /// The same screen with another query or result.
  OrdersState copy({
    OrderFilters? filters,
    List<Driver>? drivers,
    required List<OrderSummary> orders,
    required int page,
    required bool hasMore,
    bool loading = false,
    String? error,
  }) =>
      OrdersState(
        filters: filters ?? this.filters,
        sessions: sessions,
        drivers: drivers ?? this.drivers,
        platforms: platforms,
        permissions: permissions,
        orders: orders,
        page: page,
        hasMore: hasMore,
        loading: loading,
        error: error,
      );
}
