import 'package:flutter/material.dart';
import '../lang/tr.dart';
import '../theme/app_colors.dart';
import 'status_view.dart';

/// true when the cashier confirmed. [danger] paints the action red.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String action,
  String? message,
  IconData icon = Icons.help_outline,
  bool danger = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: IconBadge(icon, size: 56, color: danger ? dangerColor : null, background: danger ? dangerColor.withAlpha(28) : null),
        title: Text(title, textAlign: TextAlign.center),
        content: message == null ? null : Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: dangerColor, foregroundColor: onDangerColor) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;
