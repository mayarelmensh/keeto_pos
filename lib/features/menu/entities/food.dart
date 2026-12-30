/// Money is text; the server calculates it.
class Food {
  const Food({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.finalPrice,
    this.image,
    this.available = true,
    this.soldBy = 'unit',
    this.weightUnit,
    this.maxQuantity,
    this.noteItems = const [],
    this.variations = const [],
    this.addons = const [],
  });

  final String id, categoryId, name, price, finalPrice, soldBy;
  final String? image, weightUnit;
  final bool available;
  final num? maxQuantity;
  final List<NoteItem> noteItems;
  final List<Variation> variations;
  final List<Addon> addons;

  bool get isWeighed => soldBy == 'weight';

  /// false: the food can be added without asking anything.
  bool get hasChoices => isWeighed || variations.isNotEmpty || addons.isNotEmpty || noteItems.isNotEmpty;
}

class Variation {
  const Variation({
    required this.id,
    required this.name,
    required this.options,
    this.required = false,
    this.multi = false,
    this.min,
    this.max,
  });

  final String id, name;
  final bool required, multi;
  final num? min, max;
  final List<VariationOption> options;
}

class VariationOption {
  const VariationOption({
    required this.id,
    required this.name,
    required this.price,
    this.isDefault = false,
    this.addons = const [],
  });

  final String id, name, price;
  final bool isDefault;
  final List<Addon> addons;
}

class Addon {
  const Addon({required this.id, required this.name, required this.price, this.required = false});

  final String id, name, price;
  final bool required;
}

class NoteItem {
  const NoteItem({required this.id, required this.name});

  final String id, name;
}
