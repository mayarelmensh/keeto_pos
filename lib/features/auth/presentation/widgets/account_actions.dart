import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../session/data/models/session_models.dart';

/// Logout and close shift are refused while a drawer is open, so the cashier
/// is sent to the open sessions to count it first.
Future<void> _handleFailure(BuildContext context, Failure failure) async {
  final messenger = ScaffoldMessenger.of(context);
  if (failure is ServerFailure && failure.reason == 'SESSION_STILL_OPEN') {
    messenger.showSnackBar(SnackBar(content: Text(context.tr('اقفل السيشن الأول', 'Close the session first'))));
    await Navigator.of(context).push(AppRouter.sessions());
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(failure.message)));
}

/// Logs out (the server closes the shift too) and goes to the login screen.
Future<void> logout(BuildContext context) async {
  final auth = context.read<AppDependencies>().auth;
  final navigator = Navigator.of(context);
  final ok = await showConfirmDialog(
    context,
    icon: Icons.logout,
    danger: true,
    title: context.tr('تسجيل الخروج؟', 'Log out?'),
    message: context.tr('الخروج بيقفل الشيفت كمان.', 'Logging out also closes your shift.'),
    action: context.tr('خروج', 'Log out'),
  );
  if (!ok) return;
  try {
    final shift = await auth.logout();
    navigator.pushAndRemoveUntil(
        shift == null
            ? AppRouter.login()
            : AppRouter.shiftClosed(SessionReportModel.shift(shift), next: AppRouter.login),
        (_) => false);
  } on Failure catch (e) {
    if (context.mounted) await _handleFailure(context, e);
    return;
  }
}

/// Closes the shift, stays logged in and goes to the start shift screen.
/// [confirm] is false when the cashier has just chosen to close it.
Future<void> closeShift(BuildContext context, {bool confirm = true}) async {
  final sessions = context.read<AppDependencies>().sessions;
  final navigator = Navigator.of(context);
  final ok = !confirm ||
      await showConfirmDialog(
    context,
    icon: Icons.lock_clock,
    title: context.tr('قفل الشيفت؟', 'Close shift?'),
    message: context.tr('هتفضل عامل لوجين وتقدر تبدأ شيفت جديد.', 'You stay logged in and can start another shift.'),
    action: context.tr('قفل الشيفت', 'Close shift'),
  );
  if (!ok) return;
  try {
    final report = await sessions.closeShift();
    navigator.pushAndRemoveUntil(
        AppRouter.shiftClosed(report, next: () => AppRouter.openShift(hasOpenShift: false)), (_) => false);
  } on Failure catch (e) {
    if (context.mounted) await _handleFailure(context, e);
    return;
  }
}
