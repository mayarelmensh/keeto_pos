import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../cart/entities/payment.dart';
import '../../entities/order.dart';

/// What to give back. [items] is null for everything that is left.
class RefundRequest {
  const RefundRequest({this.items, required this.accountId, required this.reason});

  final Map<String, num>? items;
  final String accountId, reason;
}

class RefundDialog extends StatefulWidget {
  const RefundDialog({super.key, required this.order, required this.accounts});
  final OrderDetails order;
  final List<PaymentAccount> accounts;

  @override
  State<RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<RefundDialog> {
  late final _lines = [for (final i in widget.order.items) if (i.refundable > 0) i];

  /// Starts with everything.
  late final _quantity = {for (final i in _lines) i.id: i.refundable};
  late String? _accountId = widget.accounts.firstOrNull?.id;
  String _reason = '';

  @override
  Widget build(BuildContext context) {
    final all = _lines.every((i) => _quantity[i.id] == i.refundable);
    final any = _lines.isEmpty || _quantity.values.any((q) => q > 0);
    final valid = any && _accountId != null && _reason.trim().isNotEmpty;
    return AlertDialog(
      title: Text(context.tr('استرجاع فلوس', 'Refund')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final i in _lines)
              Row(children: [
                Expanded(child: Text(i.name)),
                IconButton(
                  onPressed: _quantity[i.id]! > 0
                      ? () => setState(() => _quantity[i.id] = (_quantity[i.id]! - 1).clamp(0, i.refundable))
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('${_quantity[i.id]}/${i.refundable}', style: const TextStyle(fontWeight: FontWeight.w800)),
                IconButton(
                  onPressed: _quantity[i.id]! < i.refundable
                      ? () => setState(() => _quantity[i.id] = (_quantity[i.id]! + 1).clamp(0, i.refundable))
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ]),
            const SizedBox(height: 8),
            if (widget.accounts.isEmpty)
              Text(context.tr('مفيش حسابات دفع على نقطة البيع', 'This POS has no payment accounts'),
                  style: const TextStyle(color: dangerColor))
            else
              DropdownButtonFormField<String>(
                initialValue: _accountId,
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('الفلوس هترجع من', 'Money goes out of')),
                items: [for (final a in widget.accounts) DropdownMenuItem(value: a.id, child: Text(a.name))],
                onChanged: (v) => _accountId = v,
              ),
            const SizedBox(height: 10),
            TextField(
              onChanged: (v) => setState(() => _reason = v),
              decoration: InputDecoration(labelText: '${context.tr('السبب', 'Reason')} *'),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(
                    context,
                    RefundRequest(
                      items: all ? null : {for (final e in _quantity.entries) if (e.value > 0) e.key: e.value},
                      accountId: _accountId!,
                      reason: _reason.trim(),
                    ),
                  )
              : null,
          child: Text(context.tr('استرجاع', 'Refund')),
        ),
      ],
    );
  }
}
