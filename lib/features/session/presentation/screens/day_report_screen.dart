import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_view.dart';
import '../../entities/day_report.dart';
import '../widgets/session_report_view.dart';

/// The branch's report of one business day (permission pos.reports.view). The
/// expected cash is left out, as on the session report.
class DayReportScreen extends StatefulWidget {
  const DayReportScreen({super.key});

  @override
  State<DayReportScreen> createState() => _DayReportScreenState();
}

class _DayReportScreenState extends State<DayReportScreen> {
  /// null is the current business day.
  DateTime? _date;
  late Future<DayReport> _report = _load();

  Future<DayReport> _load() => context.read<AppDependencies>().sessions.day(_date?.toIso8601String().substring(0, 10));

  void _reload() => setState(() {
        _report = _load();
      });

  Future<void> _pick() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: _date ?? now, firstDate: DateTime(2025), lastDate: now);
    if (date == null || !mounted) return;
    _date = date;
    _reload();
  }

  Widget _cashier(BuildContext context, CashierDay c) {
    final gap = switch (c.differenceType) {
      'shortage' => ' · ${context.tr('عجز', 'Shortage')} ${c.difference}',
      'over' => ' · ${context.tr('زيادة', 'Over')} ${c.difference}',
      _ => '',
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${c.name} · ${c.shiftName}', style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${context.tr('أوردرات', 'Orders')}: ${c.orders}$gap'),
      trailing: Text(c.sales, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(context.tr('تقرير اليوم', 'Day report')),
          actions: [
            IconButton(tooltip: context.tr('التاريخ', 'Date'), onPressed: _pick, icon: const Icon(Icons.calendar_today)),
            IconButton(tooltip: context.tr('تحديث', 'Refresh'), onPressed: _reload, icon: const Icon(Icons.refresh)),
          ],
        ),
        body: FutureBuilder<DayReport>(
          future: _report,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final report = snapshot.data;
            if (report == null) return StatusView.error(context, '${snapshot.error}', _reload);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text(report.date,
                      textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  if (report.openSessions != '0')
                    Text(
                      '${context.tr('مش نهائي، سيشنز لسه مفتوحة', 'Not final, sessions still open')}: ${report.openSessions}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: dangerColor),
                    ),
                  const SizedBox(height: 12),
                  if (report.cashiers.isNotEmpty)
                    SectionCard(title: context.tr('الكاشيرز', 'Cashiers'), icon: Icons.people_outline, children: [
                      for (final c in report.cashiers) _cashier(context, c),
                    ]),
                  SessionReportView(report: report.totals, drawer: false),
                ]),
              ),
            );
          },
        ),
      );
}
