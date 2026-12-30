class HeldOrder {
  const HeldOrder({
    required this.id,
    required this.label,
    required this.totalAmount,
    required this.itemsCount,
    this.customer,
    this.note,
    this.isDelivery = false,
    this.heldAt,
    this.heldBy,
    this.orderStatus,
    this.dailyOrderNumber,
  });

  final String id, label, totalAmount, itemsCount;

  /// [note] is what the cashier typed when holding the order (holdLabel).
  final String? customer, note, heldAt, heldBy;
  final bool isDelivery;

  /// preparing or ready once the kitchen has it.
  final String? orderStatus, dailyOrderNumber;

  /// What the order is known by: the customer, else the note.
  String? get name => customer ?? note;
}
