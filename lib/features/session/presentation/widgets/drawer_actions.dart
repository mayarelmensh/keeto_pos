import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';

/// Money in or out of the drawer (permission pos.drawer.cash_movement).
Future<void> cashMovement(BuildContext context, String sessionId) async {
  final repository = context.read<AppDependencies>().sessions;
  final messenger = ScaffoldMessenger.of(context);
  final done = context.tr('الحركة اتسجلت', 'Saved');
  var type = 'out';
  var amount = '';
  var reason = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(builder: (context, setState) {
      final valid = (double.tryParse(amount.trim()) ?? 0) > 0 && reason.trim().isNotEmpty;
      return AlertDialog(
        title: Text(context.tr('حركة كاش', 'Cash movement')),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'out', label: Text(context.tr('سحب', 'Cash out'))),
                  ButtonSegment(value: 'in', label: Text(context.tr('إيداع', 'Cash in'))),
                ],
                selected: {type},
                onSelectionChanged: (v) => setState(() => type = v.first),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (v) => setState(() => amount = v),
                decoration: InputDecoration(labelText: context.tr('المبلغ', 'Amount')),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => reason = v),
                decoration: InputDecoration(labelText: '${context.tr('السبب', 'Reason')} *'),
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            onPressed: valid ? () => Navigator.pop(context, true) : null,
            child: Text(context.tr('تأكيد', 'Confirm')),
          ),
        ],
      );
    }),
  );
  if (ok != true) return;
  try {
    await repository.cashMovement(sessionId, type: type, amount: amount.trim(), reason: reason.trim());
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } on Failure catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}
