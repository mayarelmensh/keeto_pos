import 'package:flutter/material.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../cart/entities/payment.dart';
import '../../../dine_in/presentation/widgets/receipt_dialog.dart';
import '../../../delivery/entities/customer.dart';
import '../../../session/entities/cashier_session.dart';
import '../../../../core/widgets/item_image.dart';
import '../../entities/order.dart';
import '../cubit/orders_cubit.dart';
import 'order_labels.dart';
import 'refund_dialog.dart';

/// Whether the list has to reload, or the cashier wants to serve the table.
typedef OrderDialogResult = ({bool changed, bool openTable});

/// An order with the steps the cashier can take on it.
class OrderDetailsDialog extends StatefulWidget {
  const OrderDetailsDialog({
    super.key,
    required this.id,
    required this.number,
    required this.cubit,
    required this.dependencies,
  });

  final String id, number;
  final OrdersCubit cubit;
  final AppDependencies dependencies;

  @override
  State<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends State<OrderDetailsDialog> {
  OrderDetails? _order;
  String? _error;
  bool _busy = false;

  /// The list behind is refreshed when something changed.
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  /// Does [action], then reads the order again.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Failure catch (e) {
      _error = e.message;
    }
    try {
      _order = await widget.cubit.details(widget.id);
    } on Failure catch (e) {
      _error ??= e.message;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _change(Future<void> Function() action) => _run(() async {
        await action();
        _changed = true;
      });

  Future<void> _assign() async {
    final drivers = widget.dependencies.delivery.drivers();
    final driver = await showDialog<Driver>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('اختار الطيار', 'Choose a driver')),
        content: SizedBox(
          width: 400,
          child: FutureBuilder<List<Driver>>(
            future: drivers,
            builder: (context, snapshot) {
              if (snapshot.hasError) return Text('${snapshot.error}');
              final list = snapshot.data;
              if (list == null) return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
              if (list.isEmpty) return Text(context.tr('مفيش طيارين', 'No drivers'));
              return ListView(shrinkWrap: true, children: [
                for (final d in list)
                  ListTile(
                    leading: Icon(Icons.delivery_dining, color: d.isOnline ? successColor : mutedColor),
                    title: Text(d.name),
                    subtitle: Text('${d.phone} · ${context.tr('أوردرات', 'Orders')}: ${d.activeOrders}'
                        ' · ${context.tr('معاه كاش', 'Cash')}: ${d.cashOnHand}'),
                    onTap: () => Navigator.pop(context, d),
                  ),
              ]);
            },
          ),
        ),
      ),
    );
    if (driver != null) await _change(() => widget.cubit.assignDriver(widget.id, driver.id));
  }

  Future<void> _collect(OrderDetails order) async {
    final sessions = widget.cubit.state.sessions;
    if (sessions.isEmpty) {
      setState(() => _error = context.tr('لازم سيشن مفتوحة', 'Open a session first'));
      return;
    }
    
    final result = await showDialog<(String, String, String)>(
      context: context,
      builder: (_) => _CollectDialog(
        total: order.totalAmount,
        sessions: sessions,
        sessionId: sessions.first.id,
      ),
    );
    if (result == null) return;
    final (amount, note, sessionId) = result;
    await _change(() => widget.cubit.collectCash(widget.id, amount: amount, sessionId: sessionId, note: note));
  }

  Future<void> _cancel() async {
    var reason = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('إلغاء الأوردر؟', 'Cancel this order?')),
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
    if (ok != true) return;
    await _change(() async {
      final refund = await widget.cubit.cancel(widget.id, reason.trim());
      if (toCents(refund) > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${context.tr('لازم يترجع للعميل', 'To give back to the customer')}: $refund')));
      }
    });
  }

  Future<void> _print(String type) => _run(() async {
        final slips = await widget.cubit.slips(widget.id, type);
        if (!mounted) return;
        if (slips.isEmpty) {
          _error = context.tr('مفيش حاجة للطباعة', 'Nothing to print');
          return;
        }
        // Not awaited, so the order is not left busy behind the paper.
        showDialog<void>(context: context, builder: (_) => ReceiptDialog(slips: slips));
      });

  Future<void> _refund(OrderDetails order) async {
    final drawer = widget.dependencies.newCartRepository();
    final List<PaymentAccount> accounts;
    try {
      accounts = (await drawer.setup()).accounts;
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
      return;
    } on StateError {
      if (mounted) setState(() => _error = context.tr('لازم سيشن مفتوحة', 'Open a session first'));
      return;
    }
    if (!mounted) return;
    final request = await showDialog<RefundRequest>(
      context: context,
      builder: (_) => RefundDialog(order: order, accounts: accounts),
    );
    if (request == null) return;
    await _change(() async {
      final amount = await widget.cubit.refund(widget.id,
          items: request.items, accountId: request.accountId, reason: request.reason, sessionId: drawer.sessionId!);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('${context.tr('اترجع', 'Refunded')}: $amount')));
      }
    });
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: bold ? 18 : 14, fontWeight: bold ? FontWeight.w800 : null))),
          Text(value, style: TextStyle(fontSize: bold ? 20 : 14, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  Widget _info(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [Icon(icon, size: 18, color: mutedColor), const SizedBox(width: 8), Expanded(child: Text(text))]),
      );

  List<Widget> _body(BuildContext context, OrderDetails order) => [
        Wrap(spacing: 6, runSpacing: 6, children: [
          OrderBadge(order.orderType),
          OrderBadge(order.status),
          OrderBadge(order.paymentStatus),
        ]),
        const SizedBox(height: 10),
        if (order.source == 'online')
          _info(Icons.public, context.tr('أوردر أونلاين: للعرض بس', 'Online order: view only')),
        if (order.table != null)
          _info(Icons.table_restaurant_outlined,
              '${context.tr('ترابيزة', 'Table')} ${order.table} · ${context.tr('ضيوف', 'Guests')}: ${order.guests}'),
        if (order.captain != null) _info(Icons.badge_outlined, order.captain!),
        if (order.customer != null) _info(Icons.person_outline, order.customer!),
        if (order.address != null) _info(Icons.location_on_outlined, order.address!),
        if (order.driverName != null) _info(Icons.delivery_dining, order.driverName!),
        if (order.cancelReason != null) _info(Icons.info_outline, order.cancelReason!),
        const Divider(),
        for (final line in order.items) ...[
          Row(children: [
            ItemImage(line.image, size: 36),
            const SizedBox(width: 10),
            Expanded(child: _row('${line.quantity} × ${line.name}', line.lineTotal)),
          ]),
          if (line.details.isNotEmpty) Text(line.details, style: TextStyle(color: mutedColor, fontSize: 12)),
          if (line.voided > 0)
            Text('${context.tr('ملغي', 'Voided')}: ${line.voided}', style: const TextStyle(color: dangerColor, fontSize: 12)),
          if (line.refunded > 0)
            Text('${context.tr('مسترجع', 'Refunded')}: ${line.refunded}',
                style: const TextStyle(color: dangerColor, fontSize: 12)),
        ],
        const Divider(height: 24),
        _row(context.tr('المجموع', 'Subtotal'), order.subtotal),
        if (toCents(order.discountAmount) != 0)
          _row(
              order.couponCode == null
                  ? context.tr('الخصم', 'Discount')
                  : '${context.tr('كوبون', 'Coupon')} ${order.couponCode}',
              order.discountAmount),
        if (order.orderType == 'delivery') _row(context.tr('التوصيل', 'Delivery fee'), order.deliveryFee),
        if (toCents(order.taxAmount) != 0) _row(context.tr('الضريبة', 'Tax'), order.taxAmount),
        _row(context.tr('الإجمالي', 'Total'), order.totalAmount, bold: true),
        for (final (account, amount) in order.payments) _row(account, amount),
        if (toCents(order.refundedAmount) > 0) _row(context.tr('المسترجع', 'Refunded'), order.refundedAmount),
        for (final (label, total, paid) in order.checks)
          _row('$label · ${orderLabel(context, paid ? 'paid' : 'unpaid')}', total),
      ];

  /// The main step on its own, the rest under it.
  Widget _steps(BuildContext context, OrderDetails order) {
    final next = order.nextStatus;
    final permissions = widget.cubit.state;
    final mayCancel = order.cancelIsFree || permissions.may('pos.order.cancel');
    final mayRefund = permissions.may('pos.order.refund');
    VoidCallback? idle(VoidCallback action) => _busy ? null : action;
    final big = FilledButton.styleFrom(minimumSize: const Size.fromHeight(52));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 14),
      if (order.onTable)
        FilledButton.icon(
          style: big,
          onPressed: idle(() => Navigator.pop<OrderDialogResult>(context, (changed: _changed, openTable: true))),
          icon: const Icon(Icons.table_restaurant_outlined),
          label: Text(context.tr('افتح الترابيزة', 'Open the table')),
        ),
      if (order.canCollectCash)
        FilledButton(
          style: big,
          onPressed: idle(() => _collect(order)),
          child: Text(context.tr('تحصيل الكاش', 'Collect cash')),
        ),
      if (next != null) ...[
        const SizedBox(height: 8),
        FilledButton(
          style: big,
          onPressed: idle(() => _change(() => widget.cubit.setStatus(widget.id, next))),
          child: Text(switch (next) {
            'preparing' => context.tr('ابدأ التحضير', 'Start preparing'),
            'ready' => context.tr('جاهز', 'Mark ready'),
            'out_for_delivery' => context.tr('خرج للتوصيل', 'Out for delivery'),
            'delivered' => context.tr('اتسلم', 'Mark delivered'),
            _ => context.tr('اتسلم للعميل', 'Complete'),
          }),
        ),
      ],
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
        OutlinedButton.icon(
          onPressed: idle(() => _print('receipt')),
          icon: const Icon(Icons.receipt_outlined, size: 18),
          label: Text(context.tr('الإيصال', 'Receipt')),
        ),
        OutlinedButton.icon(
          onPressed: idle(() => _print('kitchen')),
          icon: const Icon(Icons.soup_kitchen_outlined, size: 18),
          label: Text(context.tr('تذكرة المطبخ', 'Kitchen ticket')),
        ),
        if (order.canAssignDriver)
          OutlinedButton.icon(
            onPressed: idle(_assign),
            icon: const Icon(Icons.delivery_dining, size: 18),
            label: Text(order.driverName == null
                ? context.tr('تعيين طيار', 'Assign driver')
                : context.tr('تغيير الطيار', 'Change driver')),
          ),
        if (order.canRefund)
          OutlinedButton.icon(
            onPressed: mayRefund ? idle(() => _refund(order)) : null,
            icon: const Icon(Icons.currency_exchange, size: 18),
            label: Text(context.tr('استرجاع', 'Refund')),
          ),
        if (order.canCancel)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: dangerColor),
            onPressed: mayCancel ? idle(_cancel) : null,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(context.tr('إلغاء الأوردر', 'Cancel order')),
          ),
      ]),
      if ((order.canCancel && !mayCancel) || (order.canRefund && !mayRefund))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(context.tr('مش معاك صلاحية. اطلب من المدير.', 'You do not have permission. Ask a manager.'),
              textAlign: TextAlign.center, style: TextStyle(color: mutedColor, fontSize: 12)),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => RealtimeListener(
        events: const {'order.updated', 'order.assigned'},
        when: (e) => e.data['id'] == widget.id,
        onChange: () => _run(() async {}),
        child: _dialog(context),
      );

  Widget _dialog(BuildContext context) {
    final order = _order;
    void close() => Navigator.pop<OrderDialogResult>(context, (changed: _changed, openTable: false));
    return PopScope<OrderDialogResult>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close();
      },
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 4),
              child: Row(children: [
                Expanded(
                  child: Text('${context.tr('أوردر', 'Order')} #${widget.number}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                IconButton(onPressed: close, icon: const Icon(Icons.close)),
              ]),
            ),
            SizedBox(height: 3, child: _busy ? const LinearProgressIndicator() : null),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Text(_error!, style: const TextStyle(color: dangerColor)),
              ),
            if (order != null)
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [..._body(context, order), _steps(context, order)]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Returns the amount, the note and the drawer the cash goes into.
class _CollectDialog extends StatefulWidget {
  const _CollectDialog({required this.total, required this.sessions, required this.sessionId});

  final String total, sessionId;
  final List<CashierSession> sessions;

  @override
  State<_CollectDialog> createState() => _CollectDialogState();
}

class _CollectDialogState extends State<_CollectDialog> {
  late final _amount = TextEditingController(text: widget.total);
  final _note = TextEditingController();
  late String _sessionId = widget.sessionId;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cents = toCents(_amount.text);
    final short = cents < toCents(widget.total);
    final valid = cents > 0 && cents <= toCents(widget.total) && (!short || _note.text.trim().isNotEmpty);
    return AlertDialog(
      title: Text(context.tr('تحصيل الكاش من الطيار', 'Collect cash from the driver')),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(height: 4),
            TextField(
              controller: _amount,
              onChanged: (_) => setState(() {}),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: context.tr('المبلغ', 'Amount')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _note,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                  labelText: short
                      ? context.tr('سبب النقص *', 'Why it is short *')
                      : context.tr('ملاحظة', 'Note')),
            ),
            if (widget.sessions.length > 1) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _sessionId,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('الدرج', 'Drawer')),
                items: [
                  for (final s in widget.sessions)
                    DropdownMenuItem(value: s.id, child: Text('${s.cashPointName} · ${s.number}')),
                ],
                onChanged: (v) => _sessionId = v!,
              ),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
        FilledButton(
          onPressed: valid ? () => Navigator.pop(context, (fromCents(cents), _note.text.trim(), _sessionId)) : null,
          child: Text(context.tr('تأكيد', 'Confirm')),
        ),
      ],
    );
  }
}
