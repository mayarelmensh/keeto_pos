import '../../entities/order.dart';

abstract final class OrderModel {
  static OrderSummary summary(dynamic j) => OrderSummary(
        id: '${j['id']}',
        dailyNumber: '${j['dailyOrderNumber'] ?? j['orderNumber']}',
        orderType: '${j['orderType']}',
        source: '${j['orderSource']}',
        status: '${j['status']}',
        paymentStatus: '${j['paymentStatus']}',
        totalAmount: '${j['totalAmount']}',
        platformId: j['groupModuleId'],
        customerName: j['customerName'],
        tableNumber: j['tableNumber']?.toString(),
        guests: (j['guests'] as num?)?.toInt(),
        createdAt: j['createdAt'],
      );

  static OrderDetails details(dynamic j) => OrderDetails(
        id: '${j['id']}',
        orderType: '${j['orderType']}',
        source: '${j['orderSource']}',
        status: '${j['status']}',
        paymentStatus: '${j['paymentStatus']}',
        deliveryFee: '${j['deliveryFee'] ?? '0.00'}',
        customer: j['customer'] == null ? null : '${j['customer']['name']} · ${j['customer']['phone']}',
        address: j['delivery']?['address'] == null
            ? null
            : [for (final k in const ['title', 'street', 'number']) j['delivery']['address'][k]]
                .where((s) => s != null && '$s'.isNotEmpty)
                .join('، '),
        driverName: j['delivery']?['driver']?['name'],
        cashCollected: j['delivery']?['isCashCollected'] == true,
        table: j['dineIn']?['table'] == null
            ? null
            : [j['dineIn']['table']['number'], j['dineIn']['table']['hallName']].where((s) => s != null).join(' · '),
        guests: (j['dineIn']?['guests'] as num?)?.toInt() ?? 0,
        captain: j['dineIn']?['captain']?['name'],
        paidAmount: '${j['paidAmount'] ?? '0.00'}',
        refundedAmount: '${j['refundedAmount'] ?? '0.00'}',
        cancelReason: j['cancelReason']?.toString(),
        checks: [
          for (final c in (j['dineIn']?['checks'] as List?) ?? const [])
            ('${c['label']}', '${c['total']}', c['status'] == 'paid'),
        ],
        subtotal: '${j['subtotal']}',
        discountAmount: '${j['discountAmount']}',
        taxAmount: '${j['taxAmount']}',
        totalAmount: '${j['totalAmount']}',
        couponCode: j['couponCode'],
        items: [
          for (final i in (j['items'] as List?) ?? const [])
            OrderLine(
              id: '${i['id']}',
              voided: (i['voidedQuantity'] as num?) ?? 0,
              image: i['image']?.toString(),
              refunded: (i['refundedQuantity'] as num?) ?? 0,
              sent: i['sentAt'] != null,
              name: '${i['name']}',
              quantity: (i['quantity'] as num?) ?? 1,
              lineTotal: '${i['lineTotal']}',
              details: [
                for (final v in (i['variations'] as List?) ?? const []) v['option'],
                for (final a in (i['addons'] as List?) ?? const []) a['name'],
                i['note'],
              ].where((s) => s != null && '$s'.isNotEmpty).join(' · '),
            ),
        ],
        payments: [
          for (final p in (j['payments'] as List?) ?? const []) ('${p['accountName']}', '${p['amount']}'),
        ],
      );
}
