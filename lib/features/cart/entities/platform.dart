/// An ordering platform (Talabat...). With [due] on it pays the restaurant later.
class OrderPlatform {
  const OrderPlatform({required this.id, required this.name, this.icon, this.due = false});

  final String id, name;
  final String? icon;
  final bool due;
}
