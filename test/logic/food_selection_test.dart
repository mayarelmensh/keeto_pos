import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/cart/data/models/cart_models.dart';
import 'package:keeto_poss/features/cart/entities/cart_item_input.dart';
import 'package:keeto_poss/features/menu/data/models/menu_models.dart';
import 'package:keeto_poss/features/menu/entities/food_selection.dart';

final food = FoodModel.fromJson({
  'id': 'f',
  'categoryId': 'c',
  'name': 'Burger',
  'price': '50.00',
  'finalPrice': '45.00',
  'variations': [
    {
      'id': 'size',
      'name': 'Size',
      'required': true,
      'options': [
        {'id': 's', 'name': 'S', 'price': '0.00', 'isDefault': true},
        {
          'id': 'l',
          'name': 'L',
          'price': '10.00',
          'addons': [
            {'id': 'bacon', 'name': 'Bacon', 'price': '5.00'},
          ],
        },
      ],
    },
  ],
});

void main() {
  test('add-ons follow the chosen options', () {
    final selection = FoodSelection(food);
    final size = food.variations.single;
    selection.toggleOption(size, size.options[1]);
    selection.toggleAddon(selection.extras.single);
    selection.quantity = 2;
    // The add-on of an unselected option is not sent.
    selection.toggleOption(size, size.options[0]);
    expect(selection.chosenAddonIds, isEmpty);
    selection.toggleOption(size, size.options[0]);
    expect(selection.isValid, isFalse);
  });

  test('the request matches what the server expects', () {
    expect(CartItemInputModel.toJson(const NewItem(foodId: 'f')), {'foodId': 'f', 'quantity': 1});
    expect(
      CartItemInputModel.toJson(const NewItem(
          foodId: 'f', quantity: 2, options: {'size': ['l']}, addonIds: ['bacon'], noteItemIds: [])),
      {
        'foodId': 'f',
        'quantity': 2,
        'variations': [
          {'variationId': 'size', 'optionIds': ['l']},
        ],
        'addons': [
          {'addonId': 'bacon', 'quantity': 1},
        ],
        'noteItemIds': <String>[],
      },
    );
  });
}
