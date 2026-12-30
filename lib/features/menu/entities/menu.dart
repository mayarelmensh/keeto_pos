import 'food.dart';

class MenuCategory {
  const MenuCategory({required this.id, required this.name, this.image});

  final String id, name;
  final String? image;
}

class Menu {
  const Menu({this.categories = const [], this.foods = const [], this.version});

  /// Changes only when something in the menu does.
  final String? version;

  final List<MenuCategory> categories;
  final List<Food> foods;

  /// A null category means every category.
  List<Food> search({String? categoryId, String query = ''}) => [
        for (final f in foods)
          if ((categoryId == null || f.categoryId == categoryId) && f.name.toLowerCase().contains(query.toLowerCase())) f,
      ];
}
