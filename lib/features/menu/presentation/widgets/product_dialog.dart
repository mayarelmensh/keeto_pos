import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../cart/entities/cart.dart';
import '../../../cart/entities/cart_item_input.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../entities/food.dart';
import '../../entities/food_selection.dart';
import '../cubit/menu_cubit.dart';
import 'food_image.dart';

/// Asks for the choices of [food]; null if closed. [quick] (the + button)
/// skips the dialog when there is nothing to choose.
Future<NewItem?> pickFood(BuildContext context, Food food, {bool quick = false}) async {
  if (quick && !food.hasChoices) return NewItem(foodId: food.id);
  final selection = await showDialog<FoodSelection>(
      context: context, builder: (_) => ProductDialog(food: food, selection: FoodSelection(food)));
  if (selection == null) return null;
  return NewItem(
    foodId: food.id,
    quantity: selection.quantity,
    weight: selection.weightValue,
    options: selection.chosenOptions,
    addonIds: selection.chosenAddonIds,
    noteItemIds: selection.noteItemIds,
    note: selection.trimmedNote,
  );
}

Future<void> addFood(BuildContext context, Food food, {bool quick = false}) async {
  final cubit = context.read<CartCubit>();
  final item = await pickFood(context, food, quick: quick);
  if (item != null) await cubit.add(item);
}

/// Opens a cart line with its choices, and saves the changes.
Future<void> editCartItem(BuildContext context, CartItem item) async {
  final cubit = context.read<CartCubit>();
  final food = context.read<MenuCubit>().state.menu?.foods.where((f) => f.id == item.foodId).firstOrNull;
  if (food == null) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.tr('المنتج ده مش موجود في المنيو دلوقتي', 'This product is not in the menu now'))));
    return;
  }
  final selection = await showDialog<FoodSelection>(
    context: context,
    builder: (_) => ProductDialog(food: food, selection: FoodSelection.of(food, item), editing: true),
  );
  if (selection == null) return;
  await cubit.change(ChangedItem(
    id: item.id,
    quantity: selection.quantity,
    weight: selection.weightValue,
    options: selection.chosenOptions,
    addons: selection.chosenAddons,
    noteItemIds: selection.noteItemIds,
    note: selection.trimmedNote,
  ));
}

/// Returns the choices made, or null if it was closed.
class ProductDialog extends StatefulWidget {
  const ProductDialog({super.key, required this.food, required this.selection, this.editing = false});
  final FoodSelection selection;
  final bool editing;
  final Food food;

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  FoodSelection get _selection => widget.selection;
  Food get _food => widget.food;

  Widget _title(String text, [String? hint]) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
          if (hint != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(color: softColor, borderRadius: BorderRadius.circular(20)),
              child: Text(hint, style: const TextStyle(fontSize: 12)),
            ),
        ]),
      );

  /// A selectable row; [round] looks like a radio button for single choice.
  Widget _choice(String name, String price, bool selected, VoidCallback tap, {bool round = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: selected ? softColor : surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? textColor : lineColor, width: selected ? 1.5 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(tap),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Icon(round
                    ? (selected ? Icons.radio_button_checked : Icons.radio_button_off)
                    : (selected ? Icons.check_box : Icons.check_box_outline_blank)),
                const SizedBox(width: 12),
                Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700))),
                if (toCents(price) > 0) Text('+ $price', style: TextStyle(color: mutedColor)),
              ]),
            ),
          ),
        ),
      );

  Widget _details(BuildContext context) {
    final extras = _selection.extras;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(_food.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1.3)),
      Row(children: [
        Text(_food.finalPrice, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        if (toCents(_food.price) > toCents(_food.finalPrice)) ...[
          const SizedBox(width: 10),
          Text(_food.price, style: TextStyle(color: mutedColor, decoration: TextDecoration.lineThrough)),
        ],
      ]),
      if (_food.isWeighed) ...[
        _title('${context.tr('الوزن', 'Weight')} ${_food.weightUnit ?? ''}'),
        TextFormField(
          initialValue: _selection.weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (v) => setState(() => _selection.weight = v),
        ),
      ],
      for (final v in _food.variations) ...[
        _title(v.name, v.required ? context.tr('مطلوب', 'Required') : null),
        for (final o in v.options)
          _choice(o.name, o.price, _selection.isOptionSelected(v, o), () => _selection.toggleOption(v, o),
              round: !v.multi),
      ],
      if (extras.isNotEmpty) ...[
        _title(context.tr('الإضافات', 'Add-ons')),
        for (final a in extras)
          _choice(a.required ? '${a.name} *' : a.name, a.price, _selection.isAddonSelected(a),
              () => _selection.toggleAddon(a)),
      ],
      _title(context.tr('ملاحظات', 'Notes')),
      if (_food.noteItems.isNotEmpty) ...[
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final n in _food.noteItems)
            FilterChip(
              label: Text(n.name),
              selected: _selection.isNoteSelected(n),
              selectedColor: mainColor,
              checkmarkColor: onMainColor,
              labelStyle: TextStyle(color: _selection.isNoteSelected(n) ? onMainColor : textColor),
              onSelected: (_) => setState(() => _selection.toggleNote(n)),
            ),
        ]),
        const SizedBox(height: 10),
      ],
      // initialValue keeps the text if the layout changes (rotation, resize).
      TextFormField(
        initialValue: _selection.note,
        onChanged: (v) => _selection.note = v,
        maxLines: 2,
        decoration: InputDecoration(hintText: context.tr('ملاحظة للمطبخ', 'Note for the kitchen')),
      ),
    ]);
  }

  Widget _footer(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: lineColor))),
        child: Row(children: [
          Container(
            decoration: BoxDecoration(color: pageColor, borderRadius: BorderRadius.circular(14)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                onPressed: _selection.quantity > 1 ? () => setState(() => _selection.quantity--) : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 32,
                child: Text('${_selection.quantity}',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                onPressed: _selection.canAddMore ? () => setState(() => _selection.quantity++) : null,
                icon: const Icon(Icons.add),
              ),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              onPressed: _selection.isValid ? () => Navigator.pop(context, _selection) : null,
              child: Text(widget.editing
                  ? context.tr('حفظ التعديل', 'Save changes')
                  : _food.isWeighed
                  ? context.tr('إضافة للأوردر', 'Add to order')
                  : context.tr('إضافة', 'Add')),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 760;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: wide ? 920 : 520,
        height: wide ? (screen.height * 0.85).clamp(0.0, 640.0) : screen.height * 0.9,
        child: Stack(children: [
          Positioned.fill(
            child: wide
                // Big picture on one side, choices on the other.
                ? Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(child: FoodImage(_food.image)),
                    Expanded(
                      child: Column(children: [
                        Expanded(
                          child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(20, 56, 20, 20), child: _details(context)),
                        ),
                        _footer(context),
                      ]),
                    ),
                  ])
                : Column(children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          SizedBox(height: 280, child: FoodImage(_food.image)),
                          Padding(padding: const EdgeInsets.all(20), child: _details(context)),
                        ]),
                      ),
                    ),
                    _footer(context),
                  ]),
          ),
          PositionedDirectional(
            top: 12,
            end: 12,
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: surfaceColor, foregroundColor: textColor),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
        ]),
      ),
    );
  }
}
