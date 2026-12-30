import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_view.dart';
import '../cubit/session_report_cubit.dart';
import '../widgets/drawer_actions.dart';

/// The summary of an open session, with the cash count and close button.
class SessionReportScreen extends StatefulWidget {
  const SessionReportScreen({super.key});

  @override
  State<SessionReportScreen> createState() => _SessionReportScreenState();
}

class _SessionReportScreenState extends State<SessionReportScreen> {
  final _cash = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _cash.dispose();
    _note.dispose();
    super.dispose();
  }

  void _close({bool leaveOpenOrders = false}) {
    final value = _cash.text.trim();
    final amount = double.tryParse(value);
    if (amount == null || amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('اكتب المبلغ المعدود', 'Enter the counted cash'))),
      );
      return;
    }
    context.read<SessionReportCubit>().closeSession(
          countedCash: value,
          note: _note.text.trim(),
          leaveOpenOrders: leaveOpenOrders,
        );
  }

  Future<void> _handOver(String message) async {
    final ok = await showConfirmDialog(
      context,
      icon: Icons.receipt_long_outlined,
      title: context.tr('فيه أوردرات مفتوحة', 'There are open orders'),
      message: '$message\n${context.tr('تسيبها لسيشن تانية وتقفل؟', 'Hand them over and close?')}',
      action: context.tr('سيبها واقفل', 'Hand over and close'),
    );
    if (ok && mounted) _close(leaveOpenOrders: true);
  }

  @override
  Widget build(BuildContext context) => BlocSelector<SessionReportCubit, SessionReportState, bool>(
        selector: (state) => state.closing,
        // No going back until the server answers the close.
        builder: (context, closing) => PopScope(canPop: !closing, child: _page(context)),
      );

  Widget _page(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('قفل الدرج', 'Close drawer'))),
        body: BlocConsumer<SessionReportCubit, SessionReportState>(
          listener: (context, state) {
            final closed = state.closed;
            if (closed != null) {
              // Nothing is left behind, so there is no going back to selling.
              Navigator.of(context).pushAndRemoveUntil(AppRouter.sessionClosed(closed), (_) => false);
            } else if (state.hasOpenOrders) {
              _handOver(state.error!);
            } else if (state.error != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.error!), backgroundColor: dangerColor));
            }
          },
          builder: (context, state) {
            if (state.loading) return const Center(child: CircularProgressIndicator());
            final report = state.report;
            if (report == null) {
              return StatusView.error(context, state.error ?? '', context.read<SessionReportCubit>().load);
            }
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionCard(title: '${report.cashPointName}  ${report.number}', icon: Icons.point_of_sale, children: [
                      Text('${context.tr('اتفتحت', 'Opened')}: ${dateTimeLabel(report.openedAt)}'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => cashMovement(context, context.read<SessionReportCubit>().sessionId),
                        icon: const Icon(Icons.swap_vert),
                        label: Text(context.tr('سحب أو إيداع كاش', 'Cash in or out')),
                      ),
                    ]),
                    SectionCard(title: context.tr('قفل السيشن', 'Close session'), icon: Icons.lock_outline, children: [
                      TextField(
                        controller: _cash,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: context.tr('المبلغ المعدود', 'Counted cash')),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _note,
                        decoration: InputDecoration(labelText: context.tr('ملاحظة (اختياري)', 'Note (optional)')),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                        onPressed: state.closing ? null : _close,
                        icon: const Icon(Icons.lock),
                        label: Text(context.tr('قفل السيشن', 'Close session')),
                      ),
                    ]),
                  ]),
                ),
              ),
            );
          },
        ),
      );
}
