import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/item_image.dart';
import '../../entities/cart.dart';

/// One line of the order with its quantity buttons.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item, required this.onQuantity, required this.onEdit});

  final CartItem item;

  /// null while the cart is being saved.
  final ValueChanged<num>? onQuantity;

  /// Opens the product to change its choices.
  final VoidCallback? onEdit;

  Widget _step(IconData icon, num quantity, {Color? color}) => IconButton(
        visualDensity: VisualDensity.compact,
        color: color,
        onPressed: onQuantity == null ? null : () => onQuantity!(quantity),
        icon: Icon(icon, size: 18),
      );

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: item.available ? lineColor : dangerColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: item.sent ? null : onEdit,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 10, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ItemImage(item.image),
                const SizedBox(width: 10),
                Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                const SizedBox(width: 6),
                Icon(item.sent ? Icons.soup_kitchen_outlined : Icons.edit_outlined, size: 15, color: mutedColor),
                const SizedBox(width: 8),
                Text(item.lineTotal, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ]),
              if (item.note != null && item.note!.isNotEmpty)
                Text(item.note!, style: TextStyle(color: mutedColor, fontSize: 12)),
              if (!item.available)
                Text(context.tr('غير متاح دلوقتي', 'Not available now'),
                    style: const TextStyle(color: dangerColor, fontSize: 12)),
              if (item.sent)
                Text(context.tr('في المطبخ', 'In the kitchen'),
                    style: const TextStyle(color: successColor, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Row(children: [
                Expanded(child: Text(item.unitPrice, style: TextStyle(color: mutedColor, fontSize: 12))),
                Container(
                  decoration: BoxDecoration(color: pageColor, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    item.quantity == 1
                        ? _step(Icons.delete_outline, 0, color: dangerColor)
                        : _step(Icons.remove, item.quantity - 1),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 28),
                      child: Text('${item.quantity}',
                          textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    // More of it is a new line, added from the menu.
                    if (!item.sent) _step(Icons.add, item.quantity + 1),
                  ]),
                ),
              ]),
            ]),
          ),
        ),
      );
}
