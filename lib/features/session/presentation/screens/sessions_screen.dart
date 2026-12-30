import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/status_view.dart';
import '../../entities/cashier_session.dart';
import '../cubit/sessions_cubit.dart';

/// My open sessions. Tapping one shows its summary, where it can be closed.
class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  Future<void> _open(BuildContext context, CashierSession session) async {
    final cubit = context.read<SessionsCubit>();
    await Navigator.of(context).push(AppRouter.sessionReport(session.id));
    if (!cubit.isClosed) cubit.load();
  }

  Widget _session(BuildContext context, CashierSession s) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => _open(context, s),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const IconBadge(Icons.point_of_sale, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${s.cashPointName}  ${s.number}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    Text(dateTimeLabel(s.openedAt), style: TextStyle(color: mutedColor, fontSize: 13)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(context.tr('رصيد الافتتاح', 'Opening cash'), style: TextStyle(color: mutedColor, fontSize: 12)),
                  Text(s.openingCash, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ]),
              ]),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => _open(context, s), child: Text(context.tr('التقرير / قفل', 'Report / Close'))),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(context.tr('السيشنز المفتوحة', 'My open sessions')),
          actions: [
            IconButton(
              tooltip: context.tr('تحديث', 'Refresh'),
              onPressed: context.read<SessionsCubit>().load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: BlocBuilder<SessionsCubit, SessionsState>(builder: (context, state) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          if (state.error != null) {
            return StatusView.error(context, state.error!, context.read<SessionsCubit>().load);
          }
          if (state.sessions.isEmpty) {
            return StatusView(
              icon: Icons.point_of_sale,
              message: context.tr('مفيش سيشن مفتوحة', 'No open sessions'),
              action: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pushAndRemoveUntil(AppRouter.openShift(hasOpenShift: true), (_) => false),
                child: Text(context.tr('فتح سيشن', 'Open session')),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [for (final s in state.sessions) _session(context, s)],
              ),
            ),
          );
        }),
      );
}
