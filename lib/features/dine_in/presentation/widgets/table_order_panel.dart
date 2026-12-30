import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../cart/entities/cart.dart';
import '../../../cart/entities/payment.dart';
import '../../../cart/presentation/widgets/payment_dialog.dart';
import '../../../../core/widgets/item_image.dart';
import '../../entities/dine_in.dart';
import '../cubit/table_order_cubit.dart';
import 'receipt_dialog.dart';
import 'table_dialogs.dart';

/// The bill of a table with everything that can be done to it.
class TableOrderPanel extends StatelessWidget {
  const TableOrderPanel({super.key, required this.onClose});

  /// Goes back to the tables.
  final VoidCallback onClose;

  void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _item(BuildContext context, TableItem item) async {
    final cubit = context.read<TableOrderCubit>();
    if (!item.sent) {
      final result = await editItemDialog(context, item);
      if (result != null) await cubit.changeItem(item, result.$1, result.$2);
    } else if (item.remaining > 0) {
      final result = await voidItemDialog(context, item);
      if (result != null) await cubit.voidItem(item, result.$1, result.$2);
    }
  }

  Future<void> _pay(BuildContext context, TableOrder order, {Check? check}) async {
    final cubit = context.read<TableOrderCubit>();
    final drawer = context.read<AppDependencies>().newCartRepository();
    final List<PaymentAccount> accounts;
    try {
      accounts = (await drawer.setup()).accounts;
    } on Failure catch (e) {
      if (context.mounted) _say(context, e.message);
      return;
    } on StateError {
      if (context.mounted) _say(context, context.tr('لازم سيشن مفتوحة', 'Open a session first'));
      return;
    }
    if (!context.mounted) return;
    final amount = check?.balance ?? order.balance;
    final payments = await showDialog<List<Payment>>(
      context: context,
      builder: (_) => PaymentDialog(
        totalOnly: true,
        allowPartial: check == null && order.checks.isEmpty,
        accounts: accounts,
        cart: Cart(
            id: order.id, version: 0, subtotal: amount, discountAmount: '0.00', taxAmount: '0.00', totalAmount: amount),
      ),
    );
    if (payments == null) return;
    final change = await cubit.pay(payments, checkId: check?.id, sessionId: drawer.sessionId!);
    if (change != null && toCents(change) > 0 && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.tr('الباقي للعميل', 'Change'), textAlign: TextAlign.center),
          content: Text(change,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('تمام', 'OK')))],
        ),
      );
    }
  }

  Future<void> _check(BuildContext context) async {
    final slips = await context.read<TableOrderCubit>().printCheck();
    if (slips == null || !context.mounted) return;
    await showDialog<void>(context: context, builder: (_) => ReceiptDialog(slips: slips));
  }

  Future<void> _split(BuildContext context, TableOrder order) async {
    final cubit = context.read<TableOrderCubit>();
    final result = await showDialog<SplitResult>(context: context, builder: (_) => SplitDialog(order: order));
    if (result == null) return;
    if (result.parts != null) {
      await cubit.splitEqual(result.parts!);
    } else {
      await cubit.splitByItems(result.checks!);
    }
  }

  /// [merge] brings busy tables into this one; otherwise this one moves.
  Future<void> _tables(BuildContext context, TableOrder order, {required bool merge}) async {
    final cubit = context.read<TableOrderCubit>();
    final List<DiningTable> tables;
    try {
      tables = [for (final h in await cubit.repository.halls()) ...h.tables];
    } on Failure catch (e) {
      if (context.mounted) _say(context, e.message);
      return;
    }
    if (!context.mounted) return;
    // Tables merged with this order keep their chairs after a move.
    bool fitsAfterMove(DiningTable target) {
      final chairs = tables
          .where((t) => t.orderId == order.id && t.id != order.tableId && t.id != target.id)
          .fold(0, (sum, t) => sum + t.capacity);
      return target.capacity <= 0 || order.guests <= target.capacity + chairs;
    }

    final chosen = await showDialog<List<DiningTable>>(
      context: context,
      builder: (_) => PickTablesDialog(
        title: merge ? context.tr('دمج مع الترابيزة دي', 'Merge into this table') : context.tr('نقل إلى', 'Move to'),
        many: merge,
        tables: [
          for (final t in tables)
            if (merge
                // One entry for each other order.
                ? t.orderId != null && t.orderId != order.id && t.isMain
                // Free, or already merged with this order, and big enough.
                : (t.orderId == null || t.orderId == order.id) && t.id != order.tableId && fitsAfterMove(t))
              t,
        ],
      ),
    );
    if (chosen == null) return;
    if (merge) {
      await cubit.merge([for (final t in chosen) t.orderId!]);
    } else {
      await cubit.move(chosen.single.id);
    }
  }

  /// The guests left one of the merged tables before paying.
  Future<void> _release(BuildContext context, LinkedTable table) async {
    final cubit = context.read<TableOrderCubit>();
    final ok = await showConfirmDialog(
      context,
      icon: Icons.event_seat_outlined,
      title: '${context.tr('تفضّي ترابيزة', 'Free table')} ${table.number}؟',
      action: context.tr('فضّيها', 'Free it'),
    );
    if (ok) await cubit.release(table.id);
  }

  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<TableOrderCubit>();
    var reason = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('إلغاء أوردر الترابيزة؟', 'Cancel this table order?')),
        content: TextField(
          autofocus: true,
          onChanged: (v) => reason = v,
          decoration: InputDecoration(labelText: context.tr('السبب', 'Reason')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: dangerColor, foregroundColor: onDangerColor),
            onPressed: () {
              if (reason.trim().isNotEmpty) Navigator.pop(context, true);
            },
            child: Text(context.tr('إلغاء الأوردر', 'Cancel order')),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.cancel(reason.trim());
  }

  Widget _itemTile(BuildContext context, TableItem item, bool enabled) => Material(
        color: item.sent ? Colors.transparent : softColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: lineColor)),
        child: ListTile(
          onTap: enabled && (!item.sent || item.remaining > 0) ? () => _item(context, item) : null,
          leading: ItemImage(item.image),
          title: Text('${item.remaining} × ${item.name}',
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: item.remaining == 0 ? TextDecoration.lineThrough : null)),
          subtitle: Text(
            [
              if (item.choices.isNotEmpty) item.choices,
              if (item.note != null && item.note!.isNotEmpty) item.note!,
              if (!item.sent) context.tr('لسه متبعتش للمطبخ', 'Not sent yet'),
              if (item.voided > 0) '${context.tr('ملغي', 'Voided')}: ${item.voided}',
            ].join(' · '),
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
          trailing: Text(item.lineTotal, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      );

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(color: bold ? textColor : mutedColor))),
          Text(value, style: TextStyle(fontWeight: FontWeight.w800, fontSize: bold ? 20 : 14)),
        ]),
      );

  Widget _action(IconData icon, String label, VoidCallback? onPressed, {Color? color}) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: color),
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label),
        ),
      );

  /// Back to the tables, which table this is, and reload.
  Widget _header(BuildContext context, TableOrderState state) {
    final order = state.order;
    return SizedBox(
      height: 68,
      child: Row(children: [
        IconButton(
          tooltip: context.tr('الترابيزات', 'Tables'),
          onPressed: onClose,
          icon: const BackButtonIcon(),
        ),
        Expanded(
          child: order == null
              ? Text(context.tr('الترابيزة', 'Table'))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${context.tr('ترابيزة', 'Table')} ${order.table} · #${order.number}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    Text(
                      [
                        if (order.hall.isNotEmpty) order.hall,
                        '${context.tr('ضيوف', 'Guests')}: ${order.guests}',
                        if (order.captain != null) order.captain!,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: mutedColor, fontSize: 12),
                    ),
                  ],
                ),
        ),
        IconButton(
          tooltip: context.tr('تحديث', 'Refresh'),
          onPressed: state.busy ? null : context.read<TableOrderCubit>().load,
          icon: const Icon(Icons.refresh),
        ),
      ]),
    );
  }

  List<Widget> _items(BuildContext context, TableOrder order, {required bool idle, required bool billable}) => [
        if (order.mergedTables.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(context.tr('مدموجة مع', 'Merged with'), style: TextStyle(color: mutedColor)),
              for (final t in order.mergedTables)
                InputChip(
                  label: Text(t.number),
                  deleteButtonTooltipMessage: context.tr('فضّي الترابيزة', 'Free the table'),
                  onDeleted: idle && order.isActive ? () => _release(context, t) : null,
                ),
            ]),
          ),
        for (final item in order.items) ...[
          _itemTile(context, item, idle && order.isActive),
          const SizedBox(height: 8),
        ],
        for (final check in order.checks)
          Card(
            child: ListTile(
              title: Text(check.label, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(check.total),
              trailing: check.paid
                  ? const Icon(Icons.check_circle, color: successColor)
                  : FilledButton(
                      onPressed: billable ? () => _pay(context, order, check: check) : null,
                      child: Text(context.tr('ادفع', 'Pay')),
                    ),
            ),
          ),
      ];

  Widget _footer(BuildContext context, TableOrder order, {required bool idle, required bool billable}) {
    final cubit = context.read<TableOrderCubit>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: lineColor))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _row(context.tr('المجموع', 'Subtotal'), order.subtotal),
        if (toCents(order.discountAmount) != 0) _row(context.tr('الخصم', 'Discount'), order.discountAmount),
        if (toCents(order.taxAmount) != 0) _row(context.tr('الضريبة', 'Tax'), order.taxAmount),
        _row(context.tr('الإجمالي', 'Total'), order.totalAmount, bold: true),
        if (order.hasPayments) _row(context.tr('المتبقي', 'Balance'), order.balance, bold: true),
        const SizedBox(height: 8),
        if (!order.isActive)
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: onClose,
            icon: const Icon(Icons.table_restaurant_outlined),
            label: Text(order.status == 'completed'
                ? context.tr('اتدفع. رجوع للترابيزات', 'Paid. Back to tables')
                : context.tr('الأوردر اتقفل. رجوع للترابيزات', 'Order closed. Back to tables')),
          )
        else ...[
          Wrap(runSpacing: 8, alignment: WrapAlignment.center, children: [
            _action(Icons.receipt_outlined, context.tr('الشيك', 'Check'), billable ? () => _check(context) : null),
            _action(Icons.call_split, context.tr('تقسيم', 'Split'), billable ? () => _split(context, order) : null),
            if (order.checks.isNotEmpty)
              _action(Icons.merge_type, context.tr('حساب واحد', 'One bill'), idle ? cubit.removeSplit : null),
            _action(
                Icons.swap_horiz, context.tr('نقل', 'Move'), idle ? () => _tables(context, order, merge: false) : null),
            _action(
                Icons.call_merge, context.tr('دمج', 'Merge'), idle ? () => _tables(context, order, merge: true) : null),
            _action(Icons.delete_outline, context.tr('إلغاء', 'Cancel'), idle ? () => _cancel(context) : null,
                color: dangerColor),
          ]),
          const SizedBox(height: 8),
          if (order.unsent.isNotEmpty)
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              onPressed: idle ? cubit.send : null,
              icon: const Icon(Icons.soup_kitchen_outlined),
              label: Text('${context.tr('ابعت للمطبخ', 'Send to kitchen')} (${order.unsent.length})'),
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: successColor,
                foregroundColor: Colors.white,
              ),
              // A split bill is paid check by check.
              onPressed: billable && order.checks.isEmpty ? () => _pay(context, order) : null,
              icon: const Icon(Icons.payments_outlined),
              label: Text('${context.tr('دفع', 'Pay')}  ${order.balance}'),
            ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TableOrderCubit>();
    return RealtimeListener(
      events: const {'table.updated', 'order.updated'},
      // A table event names the order as orderId, an order event as id.
      when: (e) => e.data['orderId'] == cubit.orderId || e.data['id'] == cubit.orderId,
      onChange: () {
        if (!cubit.isClosed) cubit.load();
      },
      child: _panel(context),
    );
  }

  Widget _panel(BuildContext context) => BlocBuilder<TableOrderCubit, TableOrderState>(
        builder: (context, state) {
          final order = state.order;
          final idle = !state.busy;
          final billable = idle && (order?.readyToBill ?? false);
          return Material(
            color: surfaceColor,
            child: Column(children: [
              _header(context, state),
              SizedBox(
                height: 3,
                child: state.busy ? const LinearProgressIndicator() : ColoredBox(color: lineColor, child: const SizedBox.expand()),
              ),
              // Shown here, so it is seen on the phone's sheet too.
              if (state.error != null)
                Container(
                  width: double.infinity,
                  color: dangerColor.withAlpha(28),
                  padding: const EdgeInsets.all(10),
                  child: Text(state.error!, style: const TextStyle(color: dangerColor, fontWeight: FontWeight.w700)),
                ),
              if (order == null)
                Expanded(
                  child: state.busy
                      ? const Center(child: CircularProgressIndicator())
                      : StatusView.error(context, state.error ?? '', context.read<TableOrderCubit>().load),
                )
              else
                Expanded(
                  child: LayoutBuilder(builder: (context, size) {
                    final items = _items(context, order, idle: idle, billable: billable);
                    final footer = _footer(context, order, idle: idle, billable: billable);
                    // A short screen scrolls the totals with the items.
                    if (size.maxHeight < 420) {
                      return ListView(children: [
                        Padding(padding: const EdgeInsets.all(10), child: Column(children: items)),
                        footer,
                      ]);
                    }
                    return Column(children: [
                      Expanded(child: ListView(padding: const EdgeInsets.all(10), children: items)),
                      footer,
                    ]);
                  }),
                ),
            ]),
          );
        },
      );
}
