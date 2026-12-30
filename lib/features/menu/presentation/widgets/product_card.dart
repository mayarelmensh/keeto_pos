import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../entities/food.dart';
import 'food_image.dart';

/// Tapping the card opens the product; the + button adds it quickly.
class ProductCard extends StatelessWidget {
  const ProductCard(this.food, {super.key, required this.onTap, required this.onAdd});
  final Food food;
  final VoidCallback onTap, onAdd;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: food.available ? 1 : 0.45,
        child: Card(
          child: InkWell(
            onTap: food.available ? onTap : null,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: FoodImage(food.image)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                child: SizedBox(
                  height: 40,
                  child: Text(food.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 8),
                child: Row(children: [
                  Expanded(
                    // A long price gets smaller and stays on one line.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(food.available ? food.finalPrice : context.tr('غير متاح', 'Unavailable'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: mainColor,
                      foregroundColor: onMainColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: food.available ? onAdd : null,
                    icon: const Icon(Icons.add),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}
