/// A line sent to the server when the cart is created or changed.
sealed class CartItemInput {
  const CartItemInput();
}

/// A line already in the cart.
class KeptItem extends CartItemInput {
  const KeptItem(this.id, this.quantity);

  final String id;
  final num quantity;
}

/// A food being added. The quick add sends none of the optional choices.
class NewItem extends CartItemInput {
  const NewItem({
    required this.foodId,
    this.quantity = 1,
    this.weight,
    this.options,
    this.addonIds,
    this.noteItemIds,
    this.note,
  });

  final String foodId;
  final int quantity;
  final double? weight;

  /// Chosen option ids by variation id.
  final Map<String, List<String>>? options;
  final List<String>? addonIds, noteItemIds;
  final String? note;
}

/// A line of the cart whose choices were changed: it keeps its id.
class ChangedItem extends CartItemInput {
  const ChangedItem({
    required this.id,
    required this.quantity,
    required this.options,
    required this.addons,
    required this.noteItemIds,
    this.weight,
    this.note,
  });

  final String id;
  final num quantity;
  final double? weight;
  final Map<String, List<String>> options;
  final Map<String, num> addons;
  final List<String> noteItemIds;
  final String? note;
}
