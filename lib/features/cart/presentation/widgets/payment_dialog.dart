import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../entities/cart.dart';
import '../../entities/payment.dart';
import '../../entities/platform.dart';

IconData _accountIcon(PaymentAccount account) => switch (account.type) {
      'cash' => Icons.payments_outlined,
      'card' => Icons.credit_card,
      'wallet' => Icons.account_balance_wallet_outlined,
      _ => Icons.account_balance_outlined,
    };

/// Returns the payments to send, or null if the cashier closed it. For a
/// platform that pays later the list is empty: nothing is taken now.
///
/// Wide screens show the methods beside the order totals; narrow ones stack them.
class PaymentDialog extends StatefulWidget {
  const PaymentDialog(
      {super.key, required this.cart, required this.accounts, this.duePlatform, this.cashOnDelivery = false,
      this.totalOnly = false,
      this.onPrintCheck,
      this.allowPartial = false});

  /// Shows the bill before it is paid.
  final VoidCallback? onPrintCheck;

  /// A table may pay part of its bill and the rest later.
  final bool allowPartial;

  /// Paying part of an order (a table's balance or one check): only the amount
  /// to pay is shown.
  final bool totalOnly;

  /// A delivery may be paid when it arrives.
  final bool cashOnDelivery;
  final Cart cart;
  final List<PaymentAccount> accounts;
  final OrderPlatform? duePlatform;

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  late final _split = PaymentSplit(widget.cart.totalAmount);
  PaymentAccount? _account;

  bool get _due => widget.duePlatform != null;
  late bool _later = widget.cashOnDelivery;

  /// Nothing is taken now.
  bool get _noPayment => _due || _later;
  int get _entered => toCents(_amount.text);
  int get _remaining => _split.remainingCents;
  bool get _valid => _noPayment || (_account != null && _split.canAdd(_account!, _entered, _reference.text));

  @override
  void initState() {
    super.initState();
    if (!_noPayment && widget.accounts.isNotEmpty) {
      _account = widget.accounts.firstWhere((a) => a.isCash, orElse: () => widget.accounts.first);
    }
    _amount.text = fromCents(_remaining);
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  void _fill(int cents) => setState(() => _amount.text = fromCents(cents));

  void _select(PaymentAccount account) {
    _later = false;
    _account = account;
    _reference.clear();
    _fill(_remaining);
  }

  void _payNow() {
    if (widget.accounts.isEmpty) return setState(() => _later = false);
    _select(_account ?? widget.accounts.firstWhere((a) => a.isCash, orElse: () => widget.accounts.first));
  }

  void _submit() {
    if (!_valid) return;
    if (_noPayment) {
      Navigator.pop(context, <Payment>[]);
      return;
    }
    if (_split.add(_account!, _entered, _reference.text)) {
      Navigator.pop(context, _split.payments);
      return;
    }
    _reference.clear();
    _fill(_remaining);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 760;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: wide ? 880 : 480,
        height: wide ? (screen.height - 32).clamp(0.0, 600.0) : null,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _header(context),
          const Divider(),
          if (wide)
            Expanded(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(
                      child: ListView(padding: const EdgeInsets.all(20), children: _methods(context)),
                    ),
                    Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), child: _confirm(context)),
                  ]),
                ),
                SizedBox(
                  width: 360,
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 20, 20, 20),
                    child: _summary(context),
                  ),
                ),
              ]),
            )
          else ...[
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _summary(context),
                  const SizedBox(height: 16),
                  ..._methods(context),
                ]),
              ),
            ),
            Padding(padding: const EdgeInsets.all(16), child: _confirm(context)),
          ],
        ]),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 10, 10),
        child: Row(children: [
          Expanded(
            child: Text(context.tr('إتمام الدفع', 'Process payment'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          ),
          // An icon on a phone, so the title keeps one line.
          if (widget.onPrintCheck != null && MediaQuery.sizeOf(context).width < 480)
            IconButton(
              tooltip: context.tr('الشيك', 'Check'),
              onPressed: widget.onPrintCheck,
              icon: const Icon(Icons.receipt_outlined),
            )
          else if (widget.onPrintCheck != null)
            TextButton.icon(
              onPressed: widget.onPrintCheck,
              icon: const Icon(Icons.receipt_outlined),
              label: Text(context.tr('الشيك', 'Check')),
            ),
          IconButton(
            tooltip: context.tr('إغلاق', 'Close'),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ]),
      );

  // ---- the totals ----

  Widget _row(String label, String value, {Color? color, double size = 14, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: color ?? mutedColor, fontSize: size, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          ),
          Text(value,
              style: TextStyle(color: color, fontSize: size, fontWeight: bold ? FontWeight.w800 : FontWeight.w700)),
        ]),
      );

  Widget _summary(BuildContext context) {
    final cart = widget.cart;
    final payments = _split.payments;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pageColor,
        border: Border.all(color: lineColor),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!widget.totalOnly) ...[
        _row(context.tr('المجموع', 'Subtotal'), cart.subtotal),
        _row(
            cart.couponCode == null
                ? context.tr('الخصم', 'Discount')
                : '${context.tr('كوبون', 'Coupon')} ${cart.couponCode}',
            cart.discountAmount),
        if (toCents(cart.serviceCharge) > 0) _row(context.tr('الخدمة', 'Service'), cart.serviceCharge),
        if (toCents(cart.deliveryFee) > 0) _row(context.tr('التوصيل', 'Delivery fee'), cart.deliveryFee),
        _row(context.tr('الضريبة', 'Tax'), cart.taxAmount),
        ],
        const Divider(height: 24),
        _row(context.tr('الإجمالي', 'Grand total'), cart.totalAmount, color: textColor, size: 24, bold: true),
        if (!_noPayment) ...[
          for (var i = 0; i < payments.length; i++) _paid(context, i, payments[i]),
        ],
      ]),
    );
  }

  Widget _paid(BuildContext context, int index, Payment payment) => Row(children: [
        Icon(_accountIcon(payment.account), size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(payment.account.name)),
        Text(fromCents(payment.amountCents), style: const TextStyle(fontWeight: FontWeight.w800)),
        IconButton(
          tooltip: context.tr('حذف', 'Remove'),
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, size: 18, color: dangerColor),
          onPressed: () {
            _split.removeAt(index);
            _fill(_remaining);
          },
        ),
      ]);

  // ---- how to pay ----

  Widget _tile(IconData icon, String name, {required bool selected, VoidCallback? onTap}) => Material(
        color: selected ? softColor : surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? textColor : lineColor, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            width: 132,
            height: 92,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 30),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(name,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      );

  Widget _choice(IconData icon, String label, {required bool selected, required VoidCallback onTap}) => Material(
        color: selected ? mainColor : surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? mainColor : lineColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(children: [
              Icon(icon, color: selected ? onMainColor : textColor),
              const SizedBox(height: 4),
              Text(label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: selected ? onMainColor : textColor, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );

  List<Widget> _methods(BuildContext context) {
    final account = _account;
    return [
      // A delivery is paid on arrival or now; never partly.
      if (widget.cashOnDelivery && _split.payments.isEmpty) ...[
        Row(children: [
          Expanded(
            child: _choice(Icons.delivery_dining, context.tr('الدفع عند الاستلام', 'Cash on delivery'),
                selected: _later, onTap: () => setState(() => _later = true)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _choice(Icons.bolt, context.tr('ادفع دلوقتي', 'Pay now'), selected: !_later, onTap: _payNow),
          ),
        ]),
        const SizedBox(height: 16),
      ],
      if (!_later)
        Text(context.tr('طريقة الدفع', 'Payment method'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      if (!_later)
        Wrap(spacing: 10, runSpacing: 10, children: [
          if (_due)
            _tile(Icons.schedule, context.tr('آجل', 'Due'), selected: true)
          else
            for (final a in widget.accounts)
              _tile(_accountIcon(a), a.name, selected: a.id == account?.id, onTap: () => _select(a)),
        ]),
      const SizedBox(height: 18),
      if (!_due && widget.accounts.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            context.tr('مفيش حسابات دفع مربوطة بنقطة البيع دي. اربطها من لوحة الأدمن (cashiers).',
                'No payment accounts are linked to this POS. Link them in the admin panel (cashiers).'),
            style: const TextStyle(color: dangerColor),
          ),
        ),
      if (_due)
        Text(
          context.tr('الأوردر هيتسجل آجل على ${widget.duePlatform!.name} من غير دفع.',
              'The order is saved as due on ${widget.duePlatform!.name}. No payment is taken.'),
          style: TextStyle(color: mutedColor),
        )
      else if (_later)
        Text(
          context.tr('الطيار هيحصّل الفلوس من العميل.', 'The driver collects the money from the customer.'),
          style: TextStyle(color: mutedColor),
        )
      else if (account != null) ...[
        TextField(
          controller: _amount,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          // Tapping the field selects it all, so typing replaces the amount.
          onTap: () => _amount.selection = TextSelection(baseOffset: 0, extentOffset: _amount.text.length),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          decoration: InputDecoration(
            labelText: account.isCash ? context.tr('المبلغ المستلم', 'Cash received') : context.tr('المبلغ', 'Amount'),
            prefixIcon: Icon(_accountIcon(account)),
          ),
        ),
        if (account.requiresReference) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _reference,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: context.tr('رقم العملية', 'Transaction number'),
              prefixIcon: const Icon(Icons.tag),
            ),
          ),
        ],
      ],
    ];
  }

  Widget _confirm(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        _confirmButton(context),
        if (widget.allowPartial && _split.payments.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.pop(context, _split.payments),
            child: Text(context.tr('ادفع الجزء ده بس، والباقي بعدين', 'Pay this part now, the rest later')),
          ),
      ]);

  Widget _confirmButton(BuildContext context) {
    final part = !_noPayment && _entered < _remaining;
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: successColor,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(58),
      ),
      onPressed: _valid ? _submit : null,
      icon: Icon(part ? Icons.add : Icons.check_circle_outline),
      label: Text(
        _noPayment
            ? context.tr('تأكيد الأوردر', 'Confirm order')
            : part
                ? context.tr('إضافة جزء من المبلغ', 'Add part payment')
                : context.tr('تأكيد ودفع', 'Confirm & pay'),
        style: const TextStyle(fontSize: 17),
      ),
    );
  }
}
