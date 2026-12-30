class CashPoint {
  const CashPoint({required this.id, required this.name, this.inUse = false});

  final String id, name;
  final bool inUse;
}
