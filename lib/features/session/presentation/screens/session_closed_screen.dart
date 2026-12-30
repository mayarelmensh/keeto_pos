import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../entities/session_report.dart';
import '../widgets/session_report_view.dart';

/// What the server answered to closing a session or a shift. "Done" goes on:
/// by default to the open session screen, or back to selling if another
/// session is still open.
class SessionClosedScreen extends StatelessWidget {
  const SessionClosedScreen({super.key, required this.report, this.shift = false, this.next});
  final SessionReport report;
  final bool shift;
  final Route<void> Function()? next;

  void _done(BuildContext context) => Navigator.of(context)
      .pushAndRemoveUntil(next?.call() ?? AppRouter.openShift(hasOpenShift: true), (_) => false);

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Text(shift
                  ? context.tr('الشيفت اتقفل', 'Shift closed')
                  : context.tr('السيشن اتقفلت', 'Session closed'))),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Column(children: [
                Expanded(
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SessionReportView(report: report, drawer: !shift))),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: () => _done(context),
                    child: Text(context.tr('تم', 'Done')),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}
