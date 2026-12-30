import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/status_view.dart';
import '../../entities/payment.dart';
import '../cubit/cart_cubit.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../delivery/entities/customer.dart';
import '../../../delivery/presentation/widgets/customer_picker_dialog.dart';
import 'cart_item_tile.dart';
import 'customer_button.dart';
import 'coupon_button.dart';
import 'held_orders_dialog.dart';
import '../../../menu/entities/choice_names.dart';
import '../../../menu/presentation/cubit/menu_cubit.dart';
import '../../../menu/presentation/widgets/product_dialog.dart';
import '../../entities/cart.dart';
import '../../../../core/widgets/reason_dialog.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import 'payment_dialog.dart';
import 'platform_selector.dart';
import '../../../dine_in/presentation/widgets/receipt_dialog.dart';

class CartPanel extends StatelessWidget {
  const CartPanel({super.key});

  Future<void> _pay(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    // No accounts: ask again, the admin may have linked them since.
    if (cubit.state.accounts.isEmpty && !cubit.state.paysLater) await cubit.init();
    if (!context.mounted) return;
    final state = cubit.state;
    final payments = await showDialog<List<Payment>>(
      context: context,
      builder: (_) => PaymentDialog(
        cart: state.cart!,
        accounts: state.accounts,
        duePlatform: state.paysLater ? state.platform : null,
        cashOnDelivery: state.isDelivery,
        onPrintCheck: () => _printCheck(context),
      ),
    );
    if (payments != null) await cubit.checkout(payments);
  }

  Future<void> _printCheck(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final slips = await context.read<CartCubit>().printCheck();
      if (context.mounted) await showDialog<void>(context: context, builder: (_) => ReceiptDialog(slips: slips));
    } on Failure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _customer(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    final target = await showDialog<DeliveryTarget>(
      context: context,
      builder: (_) => CustomerPickerDialog(repository: context.read<AppDependencies>().delivery),
    );
    if (target != null) await cubit.setTarget(target);
  }

  Future<void> _takeawayCustomer(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    final target = await showDialog<DeliveryTarget>(
      context: context,
      builder: (_) => CustomerPickerDialog(repository: context.read<AppDependencies>().delivery, takeaway: true),
    );
    if (target != null) await cubit.setCustomer(target.customer);
  }

  /// Reducing what the kitchen has needs a reason.
  Future<void> _quantity(BuildContext context, CartItem item, num quantity) async {
    final cubit = context.read<CartCubit>();
    if (!item.sent) return cubit.setQuantity(item.id, quantity);
    final reason = await askReason(context,
        title: '${context.tr('إلغاء من المطبخ', 'Take off the kitchen order')}: ${item.name}',
        action: context.tr('تأكيد', 'Confirm'));
    if (reason != null) await cubit.setQuantity(item.id, quantity, voidReason: reason);
  }

  Future<void> _hold(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    // A resumed order starts with the note it was held with.
    var label = cubit.state.cart?.holdLabel ?? '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const IconBadge(Icons.pause, size: 56),
        title: Text(context.tr('تعليق الأوردر', 'Hold order'), textAlign: TextAlign.center),
        content: TextFormField(
          initialValue: label,
          autofocus: true,
          onChanged: (v) => label = v,
          decoration: InputDecoration(labelText: context.tr('ملاحظة أو سبب التعليق', 'Note or reason for holding')),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(context.tr('تعليق', 'Hold')))],
      ),
    );
    if (ok == true) await cubit.hold(label.trim());
  }

  Future<void> _cancel(BuildContext context) async {
    if (context.read<CartCubit>().state.cart!.inKitchen) {
      final cubit = context.read<CartCubit>();
      final reason = await askReason(context,
          title: context.tr('إلغاء أوردر في المطبخ', 'Cancel an order the kitchen has'),
          action: context.tr('إلغاء الأوردر', 'Cancel order'));
      if (reason != null) await cubit.clear(reason: reason);
      return;
    }
    final cubit = context.read<CartCubit>();
    final ok = await showConfirmDialog(
      context,
      icon: Icons.delete_outline,
      danger: true,
      title: context.tr('إلغاء الأوردر؟', 'Cancel this order?'),
      action: context.tr('إلغاء الأوردر', 'Cancel order'),
    );
    if (ok) await cubit.clear();
  }

  Future<void> _held(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    try {
      final menu = context.read<MenuCubit>().state.menu;
      final carts = await cubit.held();
      if (!context.mounted) return;
      final id = await showDialog<String>(
        context: context,
        builder: (_) => HeldOrdersDialog(
          orders: carts,
          // A cart in the kitchen stays in the list, so leaving it loses nothing.
          hasCurrentOrder: cubit.state.cart != null && !cubit.state.cart!.inKitchen,
          onReady: cubit.markReady,
          load: cubit.peek,
          reload: cubit.held,
          describe: (item) => describeChoices(menu, item),
        ),
      );
      if (id != null) await cubit.open(id);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: TextStyle(color: mutedColor)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );

  @override
  Widget build(BuildContext context) => BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          final cubit = context.read<CartCubit>();
          final cart = state.cart;
          final idle = !state.busy;
          // A phone on its side: the totals scroll with the items.
          final short = MediaQuery.sizeOf(context).height < 500;
          final totals = [
            _row(context.tr('المجموع', 'Subtotal'), cart?.subtotal ?? '0.00'),
            _row(
                cart?.couponCode == null
                    ? context.tr('الخصم', 'Discount')
                    : '${context.tr('الخصم', 'Discount')} (${cart!.couponCode})',
                cart?.discountAmount ?? '0.00'),
            if (state.isDelivery) _row(context.tr('التوصيل', 'Delivery fee'), cart?.deliveryFee ?? '0.00'),
            _row(context.tr('الضريبة', 'Tax'), cart?.taxAmount ?? '0.00'),
          ];
          return Material(
            color: surfaceColor,
            child: Column(children: [
              // As tall as the top bar, so no room is lost to a title.
              SizedBox(
                height: 68,
                child: Row(children: [
                  Expanded(
                    child: state.isDelivery
                        ? CustomerButton(target: state.target, onTap: idle ? () => _customer(context) : null)
                        : const PlatformSelector(),
                  ),
                  if (!state.isDelivery)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: context.tr('العملاء', 'Customers'),
                      onPressed: idle ? () => _takeawayCustomer(context) : null,
                      icon: Icon(state.target == null ? Icons.person_add_alt : Icons.person),
                    ),
                  CouponButton(enabled: idle && cart != null, code: cart?.couponCode),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: context.tr('المعلقة', 'Held orders'),
                    onPressed: idle ? () => _held(context) : null,
                    icon: const Icon(Icons.pending_actions),
                  ),
                  const SizedBox(width: 4),
                ]),
              ),
              SizedBox(
                height: 3,
                child: state.busy ? const LinearProgressIndicator() : ColoredBox(color: lineColor, child: const SizedBox.expand()),
              ),
              if (cart?.orderStatus != null)
                Container(
                  color: successColor.withAlpha(30),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Text(
                    '${context.tr('في المطبخ', 'In the kitchen')} · #${cart!.dailyOrderNumber ?? ''} · ${orderLabel(context, cart.orderStatus!)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              if (!state.isDelivery && state.target != null)
                ListTile(
                  dense: true,
                  tileColor: softColor,
                  leading: const Icon(Icons.person, size: 20),
                  title: Text('${state.target!.customer.name} · ${state.target!.customer.phone}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: IconButton(
                    tooltip: context.tr('شيل العميل', 'Remove customer'),
                    onPressed: idle ? () => cubit.setCustomer(null) : null,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ),
              Expanded(
                child: state.items.isEmpty
                    ? StatusView(
                        icon: Icons.shopping_basket_outlined,
                        message: context.tr('اضغط على منتج لإضافته', 'Tap a product to add it'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(10),
                        itemCount: state.items.length + (short ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          if (index == state.items.length) return Column(children: totals);
                          final item = state.items[index];
                          return CartItemTile(
                            item: item,
                            onEdit: idle ? () => editCartItem(context, item) : null,
                            onQuantity: idle ? (quantity) => _quantity(context, item, quantity) : null,
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: lineColor))),
                child: Column(children: [
                  if (!short) ...totals,
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: idle && cart != null ? () => _hold(context) : null,
                        icon: const Icon(Icons.pause),
                        label: Text(context.tr('تعليق', 'Hold')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: dangerColor),
                        onPressed: idle && cart != null ? () => _cancel(context) : null,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(context.tr('إلغاء', 'Cancel')),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  // The kitchen button sits beside Pay.
                  Row(children: [
                    Expanded(
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(62),
                            padding: const EdgeInsets.symmetric(horizontal: 8)),
                        onPressed: idle && state.items.any((i) => !i.sent) ? cubit.sendToKitchen : null,
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Icon(Icons.soup_kitchen_outlined, size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(context.tr('ابعت للمطبخ', 'Send to kitchen'),
                                maxLines: 2, textAlign: TextAlign.center),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(62),
                            padding: const EdgeInsets.symmetric(horizontal: 10)),
                        onPressed: idle && cart != null && state.readyToPay ? () => _pay(context) : null,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(state.readyToPay ? context.tr('الدفع', 'Pay') : context.tr('اختار العميل', 'Choose customer'),
                                style: const TextStyle(fontSize: 17)),
                            Text(cart?.totalAmount ?? '0.00',
                                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ]),
                ]),
              ),
            ]),
          );
        },
      );
}
