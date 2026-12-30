import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// A network picture with a placeholder when it is missing or fails.
class FoodImage extends StatelessWidget {
  const FoodImage(this.url, {super.key});
  final String? url;

  @override
  Widget build(BuildContext context) {
    final empty = ColoredBox(color: softColor, child: Center(child: Icon(Icons.fastfood_outlined, color: mutedColor)));
    return url == null
        ? empty
        : Image.network(url!,
            fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => empty);
  }
}
