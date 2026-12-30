import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/app_dependencies.dart';
import 'core/lang/app_localizations.dart';
import 'core/lang/tr.dart';
import 'core/notifications/push_notifications.dart';
import 'core/printing/auto_printer.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/auth/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadLocale();
  await loadTheme();
  final push = PushNotifications();
  await push.init();
  runApp(KeetoPosApp(dependencies: AppDependencies.create(push: push)));
}

class KeetoPosApp extends StatelessWidget {
  const KeetoPosApp({super.key, required this.dependencies});
  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) => RepositoryProvider.value(
        value: dependencies,
        child: ListenableBuilder(
          listenable: Listenable.merge([appLocale, appDarkTheme]),
          builder: (context, _) => MaterialApp(
            title: 'Keeto POS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.current,
            locale: appLocale.value,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            scaffoldMessengerKey: printMessenger,
            home: const SplashScreen(),
          ),
        ),
      );
}
