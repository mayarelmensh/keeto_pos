import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/status_view.dart';
import '../../entities/cart.dart';
import '../../entities/held_order.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import 'hold_note.dart';
import 'held_order_items_dialog.dart';

/// Returns the id of the held cart to open.
class HeldOrdersDialog extends StatefulWidget {
  const HeldOrdersDialog({
    super.key,
    required this.orders,
    required this.hasCurrentOrder,
    required this.load,
    required this.describe,
    this.reload,
    this.onReady,
  });
  final List<HeldOrder> orders;
  final bool hasCurrentOrder;
  final Future<Cart> Function(String id) load;
  final String Function(CartItem item) describe;

  /// Reads the list again when another terminal changes it.
  final Future<List<HeldOrder>> Function()? reload;

  /// Marks a cart the kitchen finished.
  final Future<void> Function(String id)? onReady;

  @override
  State<HeldOrdersDialog> createState() => _HeldOrdersDialogState();
}

class _HeldOrdersDialogState extends State<HeldOrdersDialog> {
  late List<HeldOrder> _orders = widget.orders;

  Future<void> _reload() async {
    try {
      final orders = await widget.reload?.call();
      if (orders != null && mounted) setState(() => _orders = orders);
    } catch (_) {
      // The list on screen stays.
    }
  }

  Future<void> _view(BuildContext context, HeldOrder o) async {
    final resume = await showDialog<bool>(
      context: context,
      builder: (_) => HeldOrderItemsDialog(order: o, cart: widget.load(o.id), describe: widget.describe),
    );
    if (resume == true && context.mounted) Navigator.pop(context, o.id);
  }

  Widget _detail(IconData icon, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: mutedColor),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(color: mutedColor, fontSize: 13)),
      ]);

  Future<void> _ready(BuildContext context, HeldOrder o) async {
    try {
      await widget.onReady!(o.id);
      await _reload();
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _order(BuildContext context, HeldOrder o) {
    final name = o.name;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(border: Border.all(color: lineColor), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: mainColor, borderRadius: BorderRadius.circular(8)),
            constraints: const BoxConstraints(maxWidth: 90),
            child: Text(o.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: onMainColor, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name ?? context.tr('بدون اسم', 'No name'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          Text(o.totalAmount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 10),
        // The note is the title already when there is no customer.
        if (o.note != null && o.customer != null) ...[
          HoldNote(o.note!),
          const SizedBox(height: 8),
        ],
        Wrap(spacing: 16, runSpacing: 4, children: [
          if (o.isDelivery) _detail(Icons.delivery_dining, context.tr('دليفري', 'Delivery')),
          if (o.orderStatus != null)
            _detail(Icons.soup_kitchen_outlined,
                '#${o.dailyOrderNumber ?? ''} ${orderLabel(context, o.orderStatus!)}'),
          _detail(Icons.shopping_basket_outlined, '${context.tr('عدد الأصناف', 'Items')}: ${o.itemsCount}'),
          if (o.heldAt != null) _detail(Icons.schedule, '${context.tr('اتعلق', 'Held at')} ${clockTime(o.heldAt)}'),
          if (o.heldBy != null) _detail(Icons.person_outline, o.heldBy!),
        ]),
        const SizedBox(height: 12),
        // The buttons drop to a second line on a phone.
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.end, children: [
          if (o.orderStatus == 'preparing' && widget.onReady != null)
            OutlinedButton.icon(
              onPressed: () => _ready(context, o),
              icon: const Icon(Icons.done_all),
              label: Text(context.tr('جاهز', 'Ready')),
            ),
          OutlinedButton.icon(
            onPressed: () => _view(context, o),
            icon: const Icon(Icons.visibility_outlined),
            label: Text(context.tr('عرض', 'View')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, o.id),
            icon: const Icon(Icons.play_arrow),
            label: Text(context.tr('كمل الأوردر ده', 'Resume this order')),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => RealtimeListener(
        events: const {'cart.updated'},
        onChange: _reload,
        child: _dialog(context),
      );

  Widget _dialog(BuildContext context) => Dialog(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 480, maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text('${context.tr('الأوردرات المعلقة', 'Held orders')} (${_orders.length})',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ]),
              if (widget.hasCurrentOrder && _orders.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: softColor, borderRadius: BorderRadius.circular(12)),
                  child: Text(context.tr('علّق الأوردر الحالي الأول عشان مايضيعش من الشاشة.',
                      'Hold the current order first, or it will leave the screen.')),
                ),
              const SizedBox(height: 12),
              if (_orders.isEmpty)
                SizedBox(
                  height: 180,
                  child: StatusView(icon: Icons.pending_actions, message: context.tr('مفيش أوردرات معلقة', 'No held orders')),
                )
              else
                Flexible(child: ListView(shrinkWrap: true, children: [for (final o in _orders) _order(context, o)])),
            ]),
          ),
        ),
      );
}
