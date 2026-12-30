import 'dart:typed_data';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/cart/data/datasources/cart_remote_data_source.dart';
import '../../features/cart/data/repositories/cart_repository.dart';
import '../../features/delivery/data/datasources/delivery_remote_data_source.dart';
import '../../features/delivery/data/repositories/delivery_repository.dart';
import '../../features/dine_in/data/datasources/dine_in_remote_data_source.dart';
import '../../features/dine_in/data/repositories/dine_in_repository.dart';
import '../../features/menu/data/datasources/menu_local_data_source.dart';
import '../../features/menu/data/datasources/menu_remote_data_source.dart';
import '../../features/menu/data/repositories/menu_repository.dart';
import '../../features/orders/data/datasources/orders_remote_data_source.dart';
import '../../features/orders/data/repositories/orders_repository.dart';
import '../../features/session/data/datasources/session_remote_data_source.dart';
import '../../features/session/data/repositories/session_repository.dart';
import '../../features/settings/data/datasources/printer_local_data_source.dart';
import '../../features/settings/data/repositories/printer_repository.dart';
import '../../features/shift/data/datasources/shift_remote_data_source.dart';
import '../../features/shift/data/repositories/shift_repository.dart';
import '../lang/tr.dart';
import '../network/api_client.dart';
import '../notifications/push_notifications.dart';
import '../printing/auto_printer.dart';
import '../realtime/realtime_service.dart';
import '../storage/token_storage.dart';

/// The only place that knows which implementation is behind each repository.
class AppDependencies {
  const AppDependencies({
    required this.auth,
    required this.shifts,
    required this.menu,
    required this.sessions,
    required this.orders,
    required this.delivery,
    required this.dineIn,
    required this.printer,
    required this.newCartRepository,
    this.realtime,
    this.download,
    this.autoPrinter,
  });

  factory AppDependencies.create({PushNotifications? push}) {
    final tokens = TokenStorage();
    final api = ApiClient(tokens);
    const printer = PrinterRepository(PrinterLocalDataSource());
    // Receipts print in the app's language; the server's default is Arabic.
    Future<Uint8List> download(String path, String lang) =>
        api.bytes(path, queryParameters: {if (lang == 'en') 'lang': 'en'});
    final autoPrinter = AutoPrinter(
      settings: printer,
      download: (url) => download(url, appLocale.value?.languageCode ?? 'ar'),
    );
    api.onPrintJobs = autoPrinter.printJobs;
    api.onPrinters = autoPrinter.updatePrinters;
    return AppDependencies(
      auth: AuthRepository(AuthRemoteDataSource(api), tokens, fcmToken: push?.token),
      shifts: ShiftRepository(ShiftRemoteDataSource(api)),
      menu: MenuRepository(MenuRemoteDataSource(api), const MenuLocalDataSource()),
      sessions: SessionRepository(SessionRemoteDataSource(api)),
      orders: OrdersRepository(OrdersRemoteDataSource(api)),
      delivery: DeliveryRepository(DeliveryRemoteDataSource(api)),
      dineIn: DineInRepository(DineInRemoteDataSource(api)),
      printer: printer,
      newCartRepository: () => CartRepository(CartRemoteDataSource(api)),
      realtime: RealtimeService(tokens),
      download: download,
      autoPrinter: autoPrinter,
    );
  }

  final AuthRepository auth;
  final ShiftRepository shifts;
  final MenuRepository menu;
  final SessionRepository sessions;
  final OrdersRepository orders;
  final DeliveryRepository delivery;
  final DineInRepository dineIn;
  final PrinterRepository printer;

  /// A new one for each selling screen: it remembers that screen's session.
  final CartRepository Function() newCartRepository;

  /// Null where there is no server to listen to.
  final RealtimeService? realtime;

  /// A receipt PDF from the server, in [lang].
  final Future<Uint8List> Function(String path, String lang)? download;

  final AutoPrinter? autoPrinter;
}
