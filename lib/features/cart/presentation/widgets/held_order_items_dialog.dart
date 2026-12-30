import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/item_image.dart';
import '../../entities/cart.dart';
import '../../entities/held_order.dart';
import 'hold_note.dart';

/// The products inside a held order. Opening it changes nothing on the server.
/// Returns true to resume the order.
class HeldOrderItemsDialog extends StatelessWidget {
  const HeldOrderItemsDialog({super.key, required this.order, required this.cart, required this.describe});

  final HeldOrder order;
  final Future<Cart> cart;

  /// The names of a line's choices.
  final String Function(CartItem item) describe;

  Widget _item(BuildContext context, CartItem item) {
    final details = describe(item);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ItemImage(item.image),
        const SizedBox(width: 10),
        Text('${item.quantity}×', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (details.isNotEmpty) Text(details, style: TextStyle(color: mutedColor, fontSize: 12)),
            if (!item.available)
              Text(context.tr('غير متاح دلوقتي', 'Not available now'),
                  style: const TextStyle(color: dangerColor, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 10),
        Text(item.lineTotal, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(order.name == null || order.name!.isEmpty ? order.label : '${order.label} · ${order.name}'),
        content: SizedBox(
          width: 420,
          child: FutureBuilder<Cart>(
            future: cart,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text('${snapshot.error}');
              final cart = snapshot.data;
              if (cart == null) {
                return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
              }
              return SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (order.note != null && order.customer != null) HoldNote(order.note!),
                  for (final item in cart.items) _item(context, item),
                  const Divider(),
                  Row(children: [
                    Expanded(child: Text(context.tr('الإجمالي', 'Total'))),
                    Text(cart.totalAmount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
                ]),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('كمل الأوردر ده', 'Resume this order')),
          ),
        ],
      );
}
