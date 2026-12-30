import '../../cart/entities/cart.dart';
import 'menu.dart';

/// The cart only has the ids of a line's choices: the menu has their names.
String describeChoices(Menu? menu, CartItem item) {
  final food = menu?.foods.where((f) => f.id == item.foodId).firstOrNull;
  return [
    if (item.weight != null) '${item.weight} ${food?.weightUnit ?? ''}'.trim(),
    if (food != null) ...[
      for (final v in food.variations)
        for (final o in v.options)
          if (item.options[v.id]?.contains(o.id) ?? false) o.name,
      for (final a in [...food.addons, for (final v in food.variations) for (final o in v.options) ...o.addons])
        if (item.addons.containsKey(a.id)) a.name,
      for (final n in food.noteItems)
        if (item.noteItemIds.contains(n.id)) n.name,
    ],
    if (item.note != null && item.note!.isNotEmpty) item.note!,
  ].join(' · ');
}
