import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_service.dart';
import '../../../../core/router/app_router.dart';

/// Keeps the socket open while the selling screen is in the app, and handles
/// what ends that screen: a refused token, or the drawer closed elsewhere.
class RealtimeScope extends StatefulWidget {
  const RealtimeScope({super.key, required this.dependencies, required this.child});
  final AppDependencies dependencies;
  final Widget child;

  @override
  State<RealtimeScope> createState() => _RealtimeScopeState();
}

class _RealtimeScopeState extends State<RealtimeScope> {
  StreamSubscription<RealtimeEvent>? _subscription;
  Timer? _retry;
  int? _ticket;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    final realtime = widget.dependencies.realtime;
    if (realtime == null) return;
    _subscription = realtime.events.listen((event) {
      if (event.name == RealtimeService.authFailed) _loginAgain();
      if (event.name == 'session.closed' || event.name == RealtimeService.connected) _checkDrawer();
    });
    _ticket = realtime.connect();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _retry?.cancel();
    if (_ticket != null) widget.dependencies.realtime?.disconnect(_ticket!);
    super.dispose();
  }

  Future<void> _loginAgain() async {
    if (_leaving) return;
    _leaving = true;
    final navigator = Navigator.of(context);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          icon: const Icon(Icons.lock_outline, size: 48),
          title: Text(context.tr('سجل دخول تاني', 'Log in again'), textAlign: TextAlign.center),
          content: Text(context.tr('الجلسة انتهت.', 'Your login has ended.'), textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('تمام', 'OK'))),
          ],
        ),
      ),
    );
    await widget.dependencies.auth.forget();
    navigator.pushAndRemoveUntil(AppRouter.login(), (_) => false);
  }

  /// Sends the cashier to open a drawer when none is left.
  Future<void> _checkDrawer() async {
    _retry?.cancel();
    if (_leaving || !mounted) return;
    // Another screen on top may be closing the drawer itself: look later.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) {
      _retry = Timer(const Duration(seconds: 30), _checkDrawer);
      return;
    }
    try {
      final open = await widget.dependencies.sessions.openSessions();
      if (open.isNotEmpty || !mounted || _leaving) return;
      _leaving = true;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.tr('السيشن اتقفلت من جهاز تاني', 'The drawer was closed on another terminal'))));
      Navigator.of(context).pushAndRemoveUntil(AppRouter.openShift(hasOpenShift: true), (_) => false);
    } on Failure {
      // The next event or reconnect looks again.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
