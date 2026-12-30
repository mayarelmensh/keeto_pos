import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';

/// The server's codes in the cashier's language.
String orderLabel(BuildContext context, String value) => switch (value) {
      'takeaway' => context.tr('تيك أواي', 'Takeaway'),
      'delivery' => context.tr('دليفري', 'Delivery'),
      'dine_in' => context.tr('صالة', 'Dine in'),
      'open' => context.tr('مفتوح', 'Open'),
      'billing' => context.tr('بتحاسب', 'Billing'),
      'merged' => context.tr('اتدمج', 'Merged'),
      'accepted' => context.tr('مقبول', 'Accepted'),
      'preparing' => context.tr('بيتحضر', 'Preparing'),
      'ready' => context.tr('جاهز', 'Ready'),
      'out_for_delivery' => context.tr('خرج للتوصيل', 'Out for delivery'),
      'delivered' => context.tr('اتسلم', 'Delivered'),
      'completed' => context.tr('مكتمل', 'Completed'),
      'cancelled' => context.tr('ملغي', 'Cancelled'),
      'paid' => context.tr('مدفوع', 'Paid'),
      'unpaid' => context.tr('غير مدفوع', 'Unpaid'),
      'partial' => context.tr('مدفوع جزئي', 'Part paid'),
      'due' => context.tr('آجل', 'Due'),
      'refunded' => context.tr('مسترجع', 'Refunded'),
      'partially_refunded' => context.tr('مسترجع جزئي', 'Part refunded'),
      _ => value,
    };

/// A status or payment status as a small coloured label.
class OrderBadge extends StatelessWidget {
  const OrderBadge(this.value, {super.key});
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = switch (value) {
      'paid' || 'completed' || 'ready' || 'delivered' => successColor,
      'cancelled' || 'unpaid' => dangerColor,
      _ => mutedColor,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(20)),
      child: Text(orderLabel(context, value), style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
    );
  }
}
