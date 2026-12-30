import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../delivery/presentation/widgets/drivers_view.dart';
import '../../entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../widgets/order_details_dialog.dart';
import '../widgets/order_filter_bar.dart';
import '../widgets/order_labels.dart';

/// Takeaway, delivery and dine-in orders: cards on a phone, a table on a wider
/// screen. Pops with an order id when the cashier asks to open that table.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _collect(BuildContext context, String driverId) async {
    final cubit = context.read<OrdersCubit>();
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: 600,
          height: MediaQuery.sizeOf(context).height * 0.8,
          child: Column(children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ),
            Expanded(child: DriversView(driverId: driverId)),
          ]),
        ),
      ),
    );
    if (!cubit.isClosed) await cubit.refresh();
  }

  Future<void> _open(BuildContext context, OrderSummary o) async {
    final navigator = Navigator.of(context);
    final cubit = context.read<OrdersCubit>();
    final dependencies = context.read<AppDependencies>();
    final result = await showDialog<OrderDialogResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => OrderDetailsDialog(id: o.id, number: o.dailyNumber, cubit: cubit, dependencies: dependencies),
    );
    if (result?.openTable == true) return navigator.pop(o.id);
    if (result?.changed == true && !cubit.isClosed) await cubit.refresh();
  }

  Widget _card(BuildContext context, OrderSummary o) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => _open(context, o),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Text('#${o.dailyNumber}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    [
                      clockTime(o.createdAt),
                      if (o.tableNumber != null) '${context.tr('ترابيزة', 'Table')} ${o.tableNumber}',
                      if (o.guests != null) '${context.tr('ضيوف', 'Guests')}: ${o.guests}',
                      if (o.customerName != null) o.customerName!,
                      if (o.source == 'online') context.tr('أونلاين', 'Online'),
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: mutedColor, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                Text(o.totalAmount, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    OrderBadge(o.status),
                    OrderBadge(o.paymentStatus),
                  ]),
                ),
                OutlinedButton(onPressed: () => _open(context, o), child: Text(context.tr('التفاصيل', 'Details'))),
              ]),
            ]),
          ),
        ),
      );

  /// One row of the table, or its header when [o] is null.
  Widget _row(BuildContext context, OrderSummary? o) {
    Widget cell(int flex, Widget child) => Expanded(flex: flex, child: child);
    Widget title(String ar, String en) => Text(context.tr(ar, en), style: const TextStyle(fontWeight: FontWeight.w800));
    final customer = o?.customerName ?? (o?.tableNumber == null ? null : '${context.tr('ترابيزة', 'Table')} ${o!.tableNumber}');
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: o == null ? pageColor : surfaceColor,
        border: Border(bottom: BorderSide(color: lineColor)),
      ),
      child: Row(children: [
        cell(
          3,
          o == null
              ? title('الأوردر', 'Order')
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('#${o.dailyNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  if (customer != null)
                    Text(customer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: mutedColor, fontSize: 12)),
                ]),
        ),
        cell(2, o == null ? title('الوقت', 'Time') : Text(clockTime(o.createdAt))),
        cell(3, o == null ? title('الحالة', 'Status') : Align(alignment: AlignmentDirectional.centerStart, child: OrderBadge(o.status))),
        cell(2, o == null ? title('الدفع', 'Payment') : Text(orderLabel(context, o.paymentStatus))),
        cell(2, o == null ? title('الإجمالي', 'Total') : Text(o.totalAmount)),
        SizedBox(
          width: 110,
          child: o == null
              ? null
              : OutlinedButton(onPressed: () => _open(context, o), child: Text(context.tr('التفاصيل', 'Details'))),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(context.tr('الأوردرات', 'Orders')),
          actions: [
            IconButton(
              tooltip: context.tr('تحديث', 'Refresh'),
              onPressed: context.read<OrdersCubit>().refresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: RealtimeListener(
          events: const {'order.created', 'order.updated', 'order.assigned'},
          onChange: () => context.read<OrdersCubit>().reload(),
          child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final cubit = context.read<OrdersCubit>();
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: LayoutBuilder(builder: (context, size) {
                  final table = size.maxWidth >= 600;
                  // The filters scroll with the list, so a phone keeps its room.
                  return RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: ListView(padding: const EdgeInsets.only(bottom: 16), children: [
                      OrderFilterBar(state: state, onCollect: (id) => _collect(context, id)),
                      const SizedBox(height: 10),
                      if (table && state.orders.isNotEmpty) _row(context, null),
                      for (final o in state.orders)
                        if (table)
                          _row(context, o)
                        else
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: _card(context, o)),
                      if (state.orders.isEmpty)
                        SizedBox(
                          height: 260,
                          child: state.loading
                              ? const Center(child: CircularProgressIndicator())
                              : state.error != null
                                  ? StatusView.error(context, state.error!, cubit.refresh)
                                  : StatusView(
                                      icon: Icons.receipt_long_outlined,
                                      message: context.tr('مفيش أوردرات', 'No orders')),
                        )
                      else if (state.error != null)
                        Text(state.error!, style: const TextStyle(color: dangerColor)),
                      if (state.hasMore)
                        Center(
                          child: state.loading
                              ? const CircularProgressIndicator()
                              : OutlinedButton(
                                  onPressed: cubit.loadMore, child: Text(context.tr('المزيد', 'Load more'))),
                        ),
                    ]),
                  );
                }),
              ),
            );
          },
        )),
      );
}
