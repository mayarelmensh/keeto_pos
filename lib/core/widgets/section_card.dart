import 'package:flutter/material.dart';
import 'status_view.dart';

/// A titled card: the building block of the detail screens.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.children, this.icon});

  final String title;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              if (icon != null) ...[IconBadge(icon!, size: 36), const SizedBox(width: 10)],
              Expanded(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
            ]),
            const SizedBox(height: 12),
            ...children,
          ]),
        ),
      );
}
