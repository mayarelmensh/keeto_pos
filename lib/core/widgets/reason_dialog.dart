import 'package:flutter/material.dart';
import '../lang/tr.dart';

/// Asks why, for what the server refuses without a reason. null when dismissed.
Future<String?> askReason(BuildContext context, {required String title, required String action}) {
  var reason = '';
  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(title, textAlign: TextAlign.center),
        content: TextField(
          autofocus: true,
          onChanged: (v) => setState(() => reason = v.trim()),
          decoration: InputDecoration(labelText: '${context.tr('السبب', 'Reason')} *'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(onPressed: reason.isEmpty ? null : () => Navigator.pop(context, reason), child: Text(action)),
        ],
      ),
    ),
  );
}
