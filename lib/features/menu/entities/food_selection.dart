import '../../cart/entities/cart.dart';
import 'food.dart';

/// What the cashier picked for one food, with its price and validation rules.
class FoodSelection {
  FoodSelection(this.food)
      : _options = {
          for (final v in food.variations)
            v.id: {for (final o in v.options) if (o.isDefault) o.id},
        };

  /// The choices of a line that is already in the cart, to change them.
  FoodSelection.of(this.food, CartItem item)
      : _options = {
          for (final v in food.variations)
            v.id: {for (final o in v.options) if (item.options[v.id]?.contains(o.id) ?? false) o.id},
        } {
    _addons.addAll(item.addons.keys);
    _addonQuantities.addAll(item.addons);
    _notes.addAll(item.noteItemIds.where((id) => food.noteItems.any((n) => n.id == id)));
    note = item.note ?? '';
    weight = item.weight?.toString() ?? '';
    quantity = item.quantity.toInt();
  }

  final Food food;
  final Map<String, Set<String>> _options;
  final Set<String> _addons = {};
  final Map<String, num> _addonQuantities = {};
  final Set<String> _notes = {};
  String note = '';
  String weight = '';
  int quantity = 1;

  bool isOptionSelected(Variation v, VariationOption o) => _options[v.id]!.contains(o.id);
  bool isAddonSelected(Addon a) => _addons.contains(a.id);
  bool isNoteSelected(NoteItem n) => _notes.contains(n.id);

  void toggleOption(Variation v, VariationOption o) {
    final set = _options[v.id]!;
    if (set.remove(o.id)) return;
    if (!v.multi) set.clear();
    set.add(o.id);
  }

  void toggleAddon(Addon a) {
    if (!_addons.remove(a.id)) _addons.add(a.id);
  }

  void toggleNote(NoteItem n) {
    if (!_notes.remove(n.id)) _notes.add(n.id);
  }

  bool get canAddMore => food.maxQuantity == null || quantity < food.maxQuantity!;

  /// Add-ons of the product, plus those of the chosen options.
  List<Addon> get extras => [
        ...food.addons,
        for (final v in food.variations)
          for (final o in v.options)
            if (isOptionSelected(v, o)) ...o.addons,
      ];

  bool get isValid {
    if (food.isWeighed && (double.tryParse(weight) ?? 0) <= 0) return false;
    for (final v in food.variations) {
      final chosen = _options[v.id]!.length;
      if (v.required && chosen == 0) return false;
      if (v.min != null && chosen > 0 && chosen < v.min!) return false;
      if (v.max != null && chosen > v.max!) return false;
    }
    return extras.every((a) => !a.required || isAddonSelected(a));
  }

  double? get weightValue => food.isWeighed ? double.parse(weight) : null;

  Map<String, List<String>> get chosenOptions => {
        for (final e in _options.entries)
          if (e.value.isNotEmpty) e.key: e.value.toList(),
      };

  /// Add-ons of an option that was unselected afterwards are left out.
  List<String> get chosenAddonIds {
    final allowed = {for (final a in extras) a.id};
    return _addons.where(allowed.contains).toList();
  }

  Map<String, num> get chosenAddons => {for (final id in chosenAddonIds) id: _addonQuantities[id] ?? 1};

  List<String> get noteItemIds => _notes.toList();

  String? get trimmedNote => note.trim().isEmpty ? null : note.trim();
}
