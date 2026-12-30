import '../../../../core/network/guard.dart';
import '../../entities/menu.dart';
import '../datasources/menu_local_data_source.dart';
import '../datasources/menu_remote_data_source.dart';
import '../models/menu_models.dart';

class MenuRepository {
  const MenuRepository(this._remote, this._local);
  final MenuRemoteDataSource _remote;
  final MenuLocalDataSource _local;

  Future<Menu> load({String orderType = 'takeaway', required String lang}) => guard(
        () async => MenuModel.fromJson(await _remote.menu(orderType: orderType, lang: lang)),
      );

  Future<bool> categoriesAsCards() => _local.categoriesAsCards();

  Future<void> setCategoriesAsCards(bool value) => _local.setCategoriesAsCards(value);
}
