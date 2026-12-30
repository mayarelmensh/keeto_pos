import '../../entities/food.dart';
import '../../entities/menu.dart';

abstract final class MenuModel {
  static Menu fromJson(Map<String, dynamic> j) => Menu(
        categories: [
          // In the order the admin sorted them.
          for (final c in [...j['categories'] as List]..sort((a, b) => ((a['sort'] ?? 0) as num).compareTo(b['sort'] ?? 0)))
            MenuCategory(id: c['id'], name: c['name'], image: c['image']),
        ],
        foods: [for (final f in j['foods']) FoodModel.fromJson(f)],
        version: j['version']?.toString(),
      );
}

abstract final class FoodModel {
  static Food fromJson(Map<String, dynamic> j) => Food(
        id: j['id'],
        categoryId: j['categoryId'],
        name: j['name'],
        image: j['image'],
        price: j['price'],
        finalPrice: j['finalPrice'],
        available: j['available'] ?? true,
        soldBy: j['soldBy'] ?? 'unit',
        weightUnit: j['weightUnit'],
        maxQuantity: j['maxQuantity'],
        noteItems: [
          for (final n in (j['noteItems'] as List?) ?? const []) NoteItem(id: n['id'], name: '${n['name']}'),
        ],
        variations: [for (final v in (j['variations'] as List?) ?? const []) _variation(v)],
        addons: _addons(j['addons']),
      );

  static Variation _variation(dynamic v) => Variation(
        id: v['id'],
        name: '${v['name']}',
        required: v['required'] == true,
        multi: v['multi'] == true,
        min: v['min'],
        max: v['max'],
        options: [
          for (final o in v['options'])
            VariationOption(
              id: o['id'],
              name: '${o['name']}',
              price: '${o['price'] ?? '0.00'}',
              isDefault: o['isDefault'] == true,
              addons: _addons(o['addons']),
            ),
        ],
      );

  static List<Addon> _addons(dynamic list) => [
        for (final a in (list as List?) ?? const [])
          Addon(
            id: a['id'],
            name: '${a['name']}',
            price: '${a['price'] ?? '0.00'}',
            required: a['required'] == true,
          ),
      ];
}
