import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../entities/menu.dart';
import '../cubit/menu_cubit.dart';
import 'food_image.dart';

/// Categories in a narrow list beside the products.
class CategoryRail extends StatelessWidget {
  const CategoryRail({super.key, required this.state});
  final MenuState state;

  @override
  Widget build(BuildContext context) {
    Widget tile(String? id, String name, Widget icon) {
      final selected = state.categoryId == id;
      final color = selected ? onMainColor : textColor;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: selected ? mainColor : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.read<MenuCubit>().selectCategory(id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(children: [
                SizedBox(width: 44, height: 44, child: IconTheme.merge(data: IconThemeData(color: color), child: icon)),
                const SizedBox(height: 4),
                Text(name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 12, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 104,
      decoration: BoxDecoration(
        color: surfaceColor,
        border: BorderDirectional(end: BorderSide(color: lineColor)),
      ),
      child: ListView(padding: const EdgeInsets.all(8), children: [
        tile(null, context.tr('الكل', 'All'), const Icon(Icons.grid_view_rounded)),
        for (final c in state.categories) tile(c.id, c.name, ClipOval(child: FoodImage(c.image))),
      ]),
    );
  }
}

/// Categories as big cards filling the products area.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.categories});
  final List<MenuCategory> categories;

  @override
  Widget build(BuildContext context) => GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220, mainAxisExtent: 220, mainAxisSpacing: 12, crossAxisSpacing: 12),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          void open() => context.read<MenuCubit>().selectCategory(c.id);
          return Card(
            child: InkWell(
              onTap: open,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: FoodImage(c.image)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: Text(c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(40)),
                    onPressed: open,
                    child: Text(context.tr('عرض المنتجات', 'View products')),
                  ),
                ),
              ]),
            ),
          );
        },
      );
}

/// The rail's place on a phone: a row, so the products get the width.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.state});
  final MenuState state;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          for (final (id, name) in [
            (null, context.tr('الكل', 'All')),
            for (final c in state.categories) (c.id, c.name),
          ])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(name),
                selected: state.categoryId == id,
                onSelected: (_) => context.read<MenuCubit>().selectCategory(id),
              ),
            ),
        ]),
      );
}
