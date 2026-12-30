import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';
import '../cubit/cart_cubit.dart';

/// Applies or removes the cart's coupon. The server prices the discount.
class CouponButton extends StatelessWidget {
  const CouponButton({super.key, required this.enabled, this.code});

  /// A coupon needs a cart with items.
  final bool enabled;
  final String? code;

  Future<void> _open(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    var typed = code ?? '';
    // An empty answer removes the coupon; null changes nothing.
    final answer = await showDialog<String>(
      context: context,
      builder: (context) {
        void apply() {
          if (typed.trim().isNotEmpty) Navigator.pop(context, typed.trim());
        }

        return AlertDialog(
          icon: const IconBadge(Icons.local_offer_outlined, size: 56),
          title: Text(context.tr('كوبون الخصم', 'Coupon'), textAlign: TextAlign.center),
          content: TextFormField(
            initialValue: typed,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onChanged: (v) => typed = v,
            onFieldSubmitted: (_) => apply(),
            decoration: InputDecoration(labelText: context.tr('كود الكوبون', 'Coupon code')),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            if (code != null)
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: dangerColor),
                onPressed: () => Navigator.pop(context, ''),
                child: Text(context.tr('إزالة الكوبون', 'Remove')),
              ),
            FilledButton(onPressed: apply, child: Text(context.tr('تطبيق', 'Apply'))),
          ],
        );
      },
    );
    if (answer != null) await cubit.setCoupon(answer.isEmpty ? null : answer);
  }

  @override
  Widget build(BuildContext context) => IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: context.tr('كوبون', 'Coupon'),
        style: code == null ? null : IconButton.styleFrom(backgroundColor: mainColor, foregroundColor: onMainColor),
        onPressed: enabled ? () => _open(context) : null,
        icon: const Icon(Icons.local_offer_outlined),
      );
}
