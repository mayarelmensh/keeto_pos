import 'package:flutter/material.dart';
import '../lang/tr.dart';
import '../theme/app_colors.dart';

/// A centred icon and message, for empty and failed screens.
class StatusView extends StatelessWidget {
  const StatusView({super.key, required this.icon, required this.message, this.action});

  /// A failed load with a retry button.
  static Widget error(BuildContext context, String message, VoidCallback retry) => StatusView(
        icon: Icons.cloud_off_outlined,
        message: message,
        action: FilledButton.icon(
          onPressed: retry,
          icon: const Icon(Icons.refresh),
          label: Text(context.tr('حاول تاني', 'Try again')),
        ),
      );

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            IconBadge(icon, size: 72),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: mutedColor, fontSize: 15)),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}

/// An icon on a soft rounded square.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 40, this.color, this.background});

  final IconData icon;
  final double size;
  final Color? color, background;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background ?? softColor, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(icon, size: size * 0.52, color: color ?? textColor),
      );
}
