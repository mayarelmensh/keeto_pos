/// The query of GET /orders. A null field is not sent.
class OrderFilters {
  const OrderFilters({
    this.orderType = 'takeaway',
    this.status,
    this.source = 'pos',
    this.paymentStatus,
    this.platformId,
    this.driverId,
    this.from,
    this.to,
    this.search = '',
  });

  final String orderType, source, search;
  final String? status, paymentStatus, platformId, driverId;

  /// yyyy-MM-dd.
  final String? from, to;

  /// Nullable fields are passed as a function, so they can be set back to null.
  OrderFilters copyWith({
    String? source,
    String? search,
    String? Function()? status,
    String? Function()? paymentStatus,
    String? Function()? platformId,
    String? Function()? driverId,
    String? Function()? from,
    String? Function()? to,
  }) =>
      OrderFilters(
        orderType: orderType,
        source: source ?? this.source,
        search: search ?? this.search,
        status: status == null ? this.status : status(),
        paymentStatus: paymentStatus == null ? this.paymentStatus : paymentStatus(),
        platformId: platformId == null ? this.platformId : platformId(),
        driverId: driverId == null ? this.driverId : driverId(),
        from: from == null ? this.from : from(),
        to: to == null ? this.to : to(),
      );
}
