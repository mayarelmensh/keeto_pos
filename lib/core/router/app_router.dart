import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/profile_cubit.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/profile_screen.dart';
import '../../features/auth/presentation/widgets/account_actions.dart';
import '../../features/auth/presentation/widgets/realtime_scope.dart';
import '../../features/cart/presentation/cubit/cart_cubit.dart';
import '../../features/delivery/presentation/screens/drivers_screen.dart';
import '../../features/menu/presentation/cubit/menu_cubit.dart';
import '../../features/menu/presentation/screens/products_screen.dart';
import '../../features/orders/presentation/cubit/orders_cubit.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/session/entities/session_report.dart';
import '../../features/session/presentation/screens/day_report_screen.dart';
import '../../features/session/presentation/cubit/session_report_cubit.dart';
import '../../features/session/presentation/cubit/sessions_cubit.dart';
import '../../features/session/presentation/screens/session_closed_screen.dart';
import '../../features/session/presentation/screens/session_report_screen.dart';
import '../../features/session/presentation/screens/sessions_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shift/presentation/cubit/shift_cubit.dart';
import '../../features/shift/presentation/screens/open_shift_screen.dart';
import '../../features/shift/presentation/widgets/shift_watcher.dart';
import '../di/app_dependencies.dart';
import '../realtime/realtime_service.dart';

/// Builds each screen with what its cubit needs.
class AppRouter {
  const AppRouter._();

  static Route<void> login() => MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => LoginCubit(context.read<AppDependencies>().auth),
          child: const LoginScreen(),
        ),
      );

  static Route<void> openShift({required bool hasOpenShift}) => MaterialPageRoute(
        builder: (context) {
          final lang = Localizations.localeOf(context).languageCode;
          return BlocProvider(
            create: (context) {
              final shifts = context.read<AppDependencies>().shifts;
              return ShiftCubit(shifts, hasOpenShift: hasOpenShift)..load(lang);
            },
            child: const OpenShiftScreen(),
          );
        },
      );

  static Route<void> products() => MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) {
              final menu = context.read<AppDependencies>().menu;
              return MenuCubit(menu)..loadLayout();
            }),
            BlocProvider(create: (context) => CartCubit(context.read<AppDependencies>().newCartRepository())..init()),
          ],
          child: Builder(
            builder: (context) => RealtimeScope(
              dependencies: context.read<AppDependencies>(),
              child: ShiftWatcher(
                shifts: context.read<AppDependencies>().shifts,
                nudges: context.read<AppDependencies>().realtime?.events.where(
                    (e) => e.name == 'shift.ended' || e.name == RealtimeService.connected),
                onClose: (context) => closeShift(context, confirm: false),
                child: const ProductsScreen(),
              ),
            ),
          ),
        ),
      );

  static Route<void> drivers() => MaterialPageRoute(builder: (_) => const DriversScreen());

  static Route<void> profile() => MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => ProfileCubit(context.read<AppDependencies>().auth)..load(),
          child: const ProfileScreen(),
        ),
      );

  static Route<String> orders() => MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) {
            final dependencies = context.read<AppDependencies>();
            return OrdersCubit(dependencies.orders, dependencies.sessions, dependencies.auth, dependencies.delivery)..init();
          },
          child: const OrdersScreen(),
        ),
      );

  static Route<void> dayReport() => MaterialPageRoute(builder: (_) => const DayReportScreen());

  static Route<void> sessions() => MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => SessionsCubit(context.read<AppDependencies>().sessions)..load(),
          child: const SessionsScreen(),
        ),
      );

  static Route<void> sessionReport(String id) => MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) {
            final sessions = context.read<AppDependencies>().sessions;
            return SessionReportCubit(sessions, id)..load();
          },
          child: const SessionReportScreen(),
        ),
      );

  static Route<void> shiftClosed(SessionReport report, {required Route<void> Function() next}) =>
      MaterialPageRoute(builder: (_) => SessionClosedScreen(report: report, shift: true, next: next));

  static Route<void> sessionClosed(SessionReport report) =>
      MaterialPageRoute(builder: (_) => SessionClosedScreen(report: report));

  static Route<void> settings() => MaterialPageRoute(
        builder: (context) {
          final printer = context.read<AppDependencies>().printer;
          return SettingsScreen(printer: printer);
        },
      );
}
