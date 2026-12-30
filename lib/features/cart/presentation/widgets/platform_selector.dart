import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../entities/platform.dart';
import '../cubit/cart_cubit.dart';

/// Where the order comes from, side by side above the cart. Each platform has
/// its own prices; "Normal" is no platform.
class PlatformSelector extends StatelessWidget {
  const PlatformSelector({super.key});

  Widget _icon(OrderPlatform p) => p.icon == null
      ? const Icon(Icons.delivery_dining, size: 20)
      : ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.network(p.icon!,
              width: 22,
              height: 22,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.delivery_dining, size: 20)),
        );

  Widget _option({
    required Widget icon,
    required String label,
    required bool selected,
    required VoidCallback? onTap,
    String? hint,
  }) =>
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Material(
          color: selected ? mainColor : surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: selected ? mainColor : lineColor),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: IconTheme.merge(
                data: IconThemeData(color: selected ? onMainColor : textColor),
                child: Row(children: [
                  icon,
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: TextStyle(color: selected ? onMainColor : textColor, fontWeight: FontWeight.w800)),
                      if (hint != null)
                        Text(hint, style: TextStyle(color: selected ? onMainColor : mutedColor, fontSize: 10)),
                    ],
                  ),
                ]),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.platforms.isEmpty) return const SizedBox.shrink();
          final cubit = context.read<CartCubit>();
          // The platform is fixed once the kitchen has items.
          VoidCallback? select(String? id) =>
              state.busy || (state.cart?.inKitchen ?? false) ? null : () => cubit.selectPlatform(id);
          return SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
              children: [
                _option(
                  icon: const Icon(Icons.storefront, size: 20),
                  label: context.tr('عادي', 'Normal'),
                  selected: state.platformId == null,
                  onTap: select(null),
                ),
                for (final p in state.platforms)
                  _option(
                    icon: _icon(p),
                    label: p.name,
                    hint: p.due ? context.tr('آجل', 'Pays later') : null,
                    selected: state.platformId == p.id,
                    onTap: select(p.id),
                  ),
              ],
            ),
          );
        },
      );
}
