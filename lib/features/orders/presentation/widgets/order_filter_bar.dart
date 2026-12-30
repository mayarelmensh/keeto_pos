import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/orders_cubit.dart';
import 'order_labels.dart';

/// The filters above the list: the type, the drivers of a delivery, the status,
/// then search, source, payment, platform and dates.
class OrderFilterBar extends StatelessWidget {
  const OrderFilterBar({super.key, required this.state, required this.onCollect});
  final OrdersState state;

  /// Opens the cash of one driver.
  final ValueChanged<String> onCollect;

  static const _statuses = {
    'takeaway': ['accepted', 'preparing', 'ready', 'completed', 'cancelled'],
    'delivery': ['accepted', 'preparing', 'ready', 'out_for_delivery', 'delivered', 'completed', 'cancelled'],
    'dine_in': ['open', 'billing', 'completed', 'cancelled'],
  };

  static const _payments = ['unpaid', 'partial', 'paid', 'due', 'partially_refunded', 'refunded'];

  Widget _button(String label, bool selected, VoidCallback onTap, {bool large = false}) => Material(
        color: selected ? mainColor : surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? mainColor : lineColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: large ? 18 : 14, vertical: large ? 14 : 10),
            child: Text(label,
                style: TextStyle(
                    color: selected ? onMainColor : textColor,
                    fontSize: large ? 16 : 14,
                    fontWeight: FontWeight.w800)),
          ),
        ),
      );

  Widget _driverCards(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final filters = state.filters;
    return Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final d in state.drivers)
        Material(
          color: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: filters.driverId == d.id ? mainColor : lineColor, width: filters.driverId == d.id ? 2 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            // A second tap shows every driver again.
            onTap: () => cubit.filter(filters.copyWith(driverId: () => filters.driverId == d.id ? null : d.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text('${d.activeOrders} ${context.tr('شغال', 'active')} · ${context.tr('كاش', 'cash')} ${d.cashOnHand}',
                    style: const TextStyle(fontSize: 12)),
              ]),
            ),
          ),
        ),
      if (filters.driverId != null)
        TextButton.icon(
          onPressed: () => onCollect(filters.driverId!),
          icon: const Icon(Icons.payments_outlined),
          label: Text(context.tr('تحصيل الكاش', 'Collect cash')),
        ),
    ]);
  }

  Widget _select(String? value, List<(String?, String)> items, ValueChanged<String?> onChanged) => SizedBox(
        width: 170,
        child: DropdownButtonFormField<String?>(
          key: ValueKey('${state.filters.orderType} $value ${items.length}'),
          initialValue: value,
          isExpanded: true,
          decoration: const InputDecoration(isDense: true),
          items: [
            for (final (v, label) in items)
              DropdownMenuItem(value: v, child: Text(label, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: onChanged,
        ),
      );

  Widget _date(BuildContext context, String label, String? value, ValueChanged<String?> onChanged) => OutlinedButton.icon(
        onPressed: () async {
          final now = DateTime.now();
          final date = await showDatePicker(
              context: context,
              initialDate: DateTime.tryParse(value ?? '') ?? now,
              firstDate: DateTime(2025),
              lastDate: now);
          if (date != null) onChanged(date.toIso8601String().substring(0, 10));
        },
        // A chosen date is cleared by holding it.
        onLongPress: value == null ? null : () => onChanged(null),
        icon: const Icon(Icons.calendar_today, size: 16),
        label: Text('$label ${value ?? ''}'),
      );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final f = state.filters;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 10, runSpacing: 8, children: [
          for (final type in const ['takeaway', 'delivery', 'dine_in'])
            _button(orderLabel(context, type), f.orderType == type, () => cubit.selectType(type), large: true),
        ]),
        if (f.orderType == 'delivery' && state.drivers.isNotEmpty) ...[
          const SizedBox(height: 10),
          _driverCards(context),
        ],
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final s in <String?>[null, ..._statuses[f.orderType]!])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: _button(s == null ? context.tr('الكل', 'All') : orderLabel(context, s), f.status == s,
                    () => cubit.filter(f.copyWith(status: () => s))),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        TextFormField(
          key: ValueKey('search ${f.orderType}'),
          initialValue: f.search,
          textInputAction: TextInputAction.search,
          onFieldSubmitted: (v) => cubit.filter(f.copyWith(search: v.trim())),
          decoration: InputDecoration(
            isDense: true,
            hintText: context.tr('رقم الأوردر أو الموبايل', 'Order number or phone'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          _select(f.source, [
            ('pos', context.tr('الكاشير', 'POS')),
            ('online', context.tr('أونلاين', 'Online')),
            ('all', context.tr('كل المصادر', 'All sources')),
          ], (v) => cubit.filter(f.copyWith(source: v))),
          _select(f.paymentStatus, [
            (null, context.tr('أي دفع', 'Any payment')),
            for (final p in _payments) (p, orderLabel(context, p)),
          ], (v) => cubit.filter(f.copyWith(paymentStatus: () => v))),
          // Platform orders are takeaway only.
          if (f.orderType == 'takeaway' && state.platforms.isNotEmpty)
            _select(f.platformId, [
              (null, context.tr('أي منصة', 'Any platform')),
              for (final p in state.platforms) (p.id, p.name),
            ], (v) => cubit.filter(f.copyWith(platformId: () => v))),
          _date(context, context.tr('من', 'From'), f.from, (v) => cubit.filter(f.copyWith(from: () => v))),
          _date(context, context.tr('إلى', 'To'), f.to, (v) => cubit.filter(f.copyWith(to: () => v))),
          if (f.from != null || f.to != null)
            TextButton(
              onPressed: () => cubit.filter(f.copyWith(from: () => null, to: () => null)),
              child: Text(context.tr('امسح التاريخ', 'Clear dates')),
            ),
        ]),
      ]),
    );
  }
}
