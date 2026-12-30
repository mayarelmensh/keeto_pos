/// An open drawer of the cashier.
class CashierSession {
  const CashierSession({
    required this.id,
    required this.cashPointName,
    required this.number,
    required this.openingCash,
    this.openedAt,
  });

  final String id, cashPointName, number, openingCash;
  final String? openedAt;
}
