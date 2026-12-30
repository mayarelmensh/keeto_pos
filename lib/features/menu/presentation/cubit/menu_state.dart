part of 'menu_cubit.dart';

class MenuState {
  const MenuState({
    this.menu,
    this.categoryId,
    this.query = '',
    this.loading = false,
    this.error,
    this.categoriesAsCards = false,
  });
  final Menu? menu;
  final String? categoryId, error;
  final String query;
  final bool loading;

  /// false: categories in a side list. true: categories fill the products area.
  final bool categoriesAsCards;

  List<MenuCategory> get categories => menu?.categories ?? const [];

  List<Food> get foods => menu?.search(categoryId: categoryId, query: query) ?? const [];

  MenuState copyWith({String? query, bool? categoriesAsCards}) => MenuState(
        menu: menu,
        categoryId: categoryId,
        query: query ?? this.query,
        loading: loading,
        error: error,
        categoriesAsCards: categoriesAsCards ?? this.categoriesAsCards,
      );
}
