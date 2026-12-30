import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// The note of a held order.
class HoldNote extends StatelessWidget {
  const HoldNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.sticky_note_2_outlined, size: 16, color: mutedColor),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
      ]);
}
