import '../../../../core/utils/money.dart';
import '../../../delivery/data/models/delivery_models.dart';
import '../../../dine_in/data/models/dine_in_models.dart';
import '../../entities/cart.dart';
import '../../entities/cart_item_input.dart';
import '../../entities/checkout_result.dart';
import '../../entities/held_order.dart';
import '../../entities/payment.dart';
import '../../entities/platform.dart';

abstract final class CartModel {
  static Cart fromJson(Map<String, dynamic> j) => Cart(
        id: j['id'],
        version: j['version'],
        subtotal: '${j['subtotal'] ?? '0.00'}',
        discountAmount: '${j['discountAmount'] ?? '0.00'}',
        taxAmount: '${j['taxAmount'] ?? '0.00'}',
        serviceCharge: '${j['serviceCharge'] ?? '0.00'}',
        deliveryFee: '${j['deliveryFee'] ?? '0.00'}',
        totalAmount: '${j['totalAmount'] ?? '0.00'}',
        platformId: j['groupModuleId'],
        couponCode: j['couponCode'],
        holdLabel: j['holdLabel']?.toString(),
        orderType: '${j['orderType'] ?? 'takeaway'}',
        customer: j['customer'] == null ? null : CustomerModel.fromJson(j['customer']),
        address: j['address'] == null ? null : CustomerModel.address(j['address']),
        orderStatus: j['orderStatus']?.toString(),
        dailyOrderNumber: j['dailyOrderNumber']?.toString(),
        slips: DineInModel.slips(j),
        items: [for (final i in (j['items'] as List?) ?? const []) _item(i)],
        warnings: [
          for (final w in (j['warnings'] as List?) ?? const [])
            CartWarning(
              reason: '${w['reason']}',
              message: w['message']?.toString(),
              oldUnitPrice: w['oldUnitPrice']?.toString(),
              newUnitPrice: w['newUnitPrice']?.toString(),
            ),
        ],
      );

  static CartItem _item(dynamic i) => CartItem(
        id: i['id'],
        name: '${i['name']}',
        quantity: i['quantity'],
        unitPrice: '${i['unitPrice']}',
        lineTotal: '${i['lineTotal']}',
        foodId: i['foodId'],
        weight: num.tryParse('${i['weight']}'),
        options: {
          for (final v in (i['variations'] as List?) ?? const [])
            '${v['variationId']}': [for (final o in (v['optionIds'] as List?) ?? const []) '$o'],
        },
        addons: {
          for (final a in (i['addons'] as List?) ?? const []) '${a['addonId']}': (a['quantity'] as num?) ?? 1,
        },
        noteItemIds: [for (final n in (i['noteItemIds'] as List?) ?? const []) '$n'],
        note: i['note']?.toString(),
        available: i['available'] != false,
        sent: i['sentAt'] != null,
        image: i['image']?.toString(),
      );
}

abstract final class CartItemInputModel {
  static Map<String, dynamic> toJson(CartItemInput input) => switch (input) {
        KeptItem() => {'id': input.id, 'quantity': input.quantity},
        // Everything is sent, so a removed choice is removed on the server too.
        ChangedItem() => {
            'id': input.id,
            'quantity': input.quantity,
            'weight': input.weight,
            'variations': [
              for (final e in input.options.entries) {'variationId': e.key, 'optionIds': e.value},
            ],
            'addons': [for (final e in input.addons.entries) {'addonId': e.key, 'quantity': e.value}],
            'noteItemIds': input.noteItemIds,
            'note': input.note,
          },
        NewItem() => {
            'foodId': input.foodId,
            'quantity': input.quantity,
            if (input.weight != null) 'weight': input.weight,
            if (input.options != null)
              'variations': [
                for (final e in input.options!.entries) {'variationId': e.key, 'optionIds': e.value},
              ],
            if (input.addonIds != null)
              'addons': [for (final id in input.addonIds!) {'addonId': id, 'quantity': 1}],
            if (input.noteItemIds != null) 'noteItemIds': input.noteItemIds,
            if (input.note != null) 'note': input.note,
          },
      };
}

abstract final class PaymentModel {
  static PaymentAccount accountFromJson(dynamic a) => PaymentAccount(
        id: a['id'],
        name: '${a['name']}',
        type: '${a['type']}',
        requiresReference: a['requiresReference'] == true,
      );

  static Map<String, dynamic> toJson(Payment p) => {
        'financialAccountId': p.account.id,
        'amount': fromCents(p.amountCents),
        if (p.tenderedCents != null) 'tendered': fromCents(p.tenderedCents!),
        if (p.reference != null) 'reference': p.reference,
      };
}

abstract final class PlatformModel {
  static OrderPlatform fromJson(dynamic p) =>
      OrderPlatform(id: p['id'], name: '${p['groupName']}', icon: p['icon'], due: p['due'] == true);
}

abstract final class HeldOrderModel {
  static String? _text(dynamic v) => v == null || '$v'.isEmpty ? null : '$v';

  static HeldOrder fromJson(dynamic o) => HeldOrder(
        id: o['id'],
        label: '${o['label']}',
        totalAmount: '${o['totalAmount']}',
        itemsCount: '${o['itemsCount']}',
        customer: _text(o['customer']?['name']),
        note: _text(o['holdLabel']),
        isDelivery: o['orderType'] == 'delivery',
        heldAt: o['heldAt']?.toString(),
        heldBy: o['heldBy']?.toString(),
        orderStatus: o['orderStatus']?.toString(),
        dailyOrderNumber: o['dailyOrderNumber']?.toString(),
      );
}

abstract final class CheckoutResultModel {
  static CheckoutResult fromJson(dynamic j) => CheckoutResult(
        orderNumber: '${j['order']['dailyOrderNumber']}',
        change: '${j['change'] ?? '0.00'}',
      );
}
