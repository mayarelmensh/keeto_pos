import 'package:shared_preferences/shared_preferences.dart';

class MenuLocalDataSource {
  const MenuLocalDataSource();
  static const _layoutKey = 'category_grid';

  Future<bool> categoriesAsCards() async => (await SharedPreferences.getInstance()).getBool(_layoutKey) ?? false;

  Future<void> setCategoriesAsCards(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_layoutKey, value);
}
