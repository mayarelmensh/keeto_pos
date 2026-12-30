import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The small picture of an ordered item; a plate when it has none.
class ItemImage extends StatelessWidget {
  const ItemImage(this.url, {super.key, this.size = 44});

  final String? url;
  final double size;

  Widget _empty() => Container(
        width: size,
        height: size,
        color: pageColor,
        child: Icon(Icons.restaurant, size: size / 2, color: mutedColor),
      );

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: url == null || url!.isEmpty
            ? _empty()
            : Image.network(url!,
                width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _empty()),
      );
}
