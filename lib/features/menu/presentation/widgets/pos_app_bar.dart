import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';

/// The top bar: the menu button, the order type and the orders list.
class PosAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PosAppBar({super.key, this.dineIn = false, required this.onType, required this.onOrders});

  final VoidCallback onOrders;

  final bool dineIn;

  /// takeaway, delivery or dine_in.
  final ValueChanged<String> onType;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  Widget _segment(IconData icon, String label, {bool compact = false, bool selected = false, VoidCallback? onTap}) {
    final color = selected ? onMainColor : (onTap == null ? mutedColor.withAlpha(120) : textColor);
    return Material(
      color: selected ? mainColor : Colors.transparent,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Icon(icon, size: 18, color: color),
            if (!compact || selected) const SizedBox(width: 6),
            if (!compact || selected)
              Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AppBar(
        toolbarHeight: 68,
        // The scaffold adds the button that opens the drawer.
        titleSpacing: 4,
        title: Row(children: [
          if (MediaQuery.sizeOf(context).width >= 1200) ...[
            const Text('Keeto POS'),
            const SizedBox(width: 16),
          ],
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: pageColor, borderRadius: BorderRadius.circular(14)),
                child: BlocBuilder<CartCubit, CartState>(
                  builder: (context, state) {
                    VoidCallback? select(String type) => state.busy ? null : () => onType(type);
                    final compact = MediaQuery.sizeOf(context).width < 600;
                    return Row(children: [
                      if (!state.disabledTypes.contains('takeaway'))
                      _segment(Icons.shopping_bag_outlined, context.tr('تيك أواي', 'Takeaway'),
                          compact: compact, selected: !dineIn && !state.isDelivery, onTap: select('takeaway')),
                      if (!state.disabledTypes.contains('delivery'))
                      _segment(Icons.delivery_dining, context.tr('دليفري', 'Delivery'),
                          compact: compact, selected: !dineIn && state.isDelivery, onTap: select('delivery')),
                      if (!state.disabledTypes.contains('dine_in'))
                      _segment(Icons.table_restaurant_outlined, context.tr('صالة', 'Dine in'),
                          compact: compact, selected: dineIn, onTap: select('dine_in')),
                        _segment(Icons.sports_motorsports_outlined, context.tr('الطيارين', 'Drivers'),
                            compact: compact, onTap: () => Navigator.of(context).push(AppRouter.drivers())),
                      _segment(Icons.receipt_long_outlined, context.tr('الأوردرات', 'Orders'),
                          compact: compact,
                          onTap: onOrders),
                    ]);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ]),
      );
}
