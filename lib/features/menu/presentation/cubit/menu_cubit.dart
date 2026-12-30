import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/food.dart';
import '../../entities/menu.dart';
import '../../data/repositories/menu_repository.dart';

part 'menu_state.dart';

class MenuCubit extends Cubit<MenuState> {
  MenuCubit(this._repository) : super(const MenuState());
  final MenuRepository _repository;

  /// Only the latest load is shown.
  int _request = 0;

  Future<void> loadLayout() async {
    final asCards = await _repository.categoriesAsCards();
    if (!isClosed) emit(state.copyWith(categoriesAsCards: asCards));
  }

  Future<void> setLayout(bool asCards) async {
    emit(MenuState(
      menu: state.menu,
      query: state.query,
      loading: state.loading,
      error: state.error,
      categoriesAsCards: asCards,
    ));
    await _repository.setCategoriesAsCards(asCards);
  }

  Future<void> load(String lang, {String orderType = 'takeaway'}) async {
    final request = ++_request;
    emit(MenuState(loading: true, categoriesAsCards: state.categoriesAsCards));
    try {
      final menu = await _repository.load(lang: lang, orderType: orderType);
      if (request != _request || isClosed) return;
      emit(MenuState(menu: menu, categoriesAsCards: state.categoriesAsCards));
    } on Failure catch (e) {
      if (request != _request || isClosed) return;
      emit(MenuState(error: e.message, categoriesAsCards: state.categoriesAsCards));
    } catch (e) {
      if (request != _request || isClosed) return;
      emit(MenuState(error: e.toString(), categoriesAsCards: state.categoriesAsCards));
    }
  }

  /// Reads the menu again behind the screen, keeping the category and search.
  Future<void> refresh(String lang, {required String orderType}) async {
    if (state.loading) return load(lang, orderType: orderType);
    final request = ++_request;
    try {
      final menu = await _repository.load(lang: lang, orderType: orderType);
      if (request != _request || isClosed) return;
      if (menu.version != null && menu.version == state.menu?.version) return;
      emit(MenuState(
        menu: menu,
        categoryId: menu.categories.any((c) => c.id == state.categoryId) ? state.categoryId : null,
        query: state.query,
        categoriesAsCards: state.categoriesAsCards,
      ));
    } on Failure {
      // The menu on screen stays; the next event tries again.
    }
  }

  void selectCategory(String? id) => emit(
      MenuState(menu: state.menu, categoryId: id, query: state.query, categoriesAsCards: state.categoriesAsCards));

  void search(String query) => emit(state.copyWith(query: query));
}
