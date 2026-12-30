import '../../entities/dine_in.dart';

abstract final class DineInModel {
  static Hall hall(dynamic h) => Hall(
        id: '${h['id']}',
        name: '${h['name']}',
        tables: [for (final t in (h['tables'] as List?) ?? const []) table(t)],
      );

  static DiningTable table(dynamic t) {
    final order = t['order'];
    return DiningTable(
      id: '${t['id']}',
      number: '${t['number']}',
      capacity: (t['capacity'] as num?)?.toInt() ?? 0,
      state: '${t['state']}',
      orderId: order?['id'],
      total: order?['totalAmount'],
      guests: (order?['guests'] as num?)?.toInt(),
      captain: order?['captainName'],
      mergedWith: linked(t['mergedWith']),
      isMain: t['isMainTable'] != false,
    );
  }

  static List<LinkedTable> linked(dynamic tables) =>
      [for (final t in (tables as List?) ?? const []) LinkedTable('${t['id']}', '${t['number']}')];

  static Captain captain(dynamic c) => Captain(
        id: '${c['id']}',
        name: '${c['name']}',
        hallIds: [for (final h in (c['hallIds'] as List?) ?? const []) '$h'],
      );

  static TableOrder order(dynamic j) {
    final dine = j['dineIn'];
    return TableOrder(
      id: '${j['id']}',
      number: '${j['dailyOrderNumber'] ?? j['orderNumber']}',
      status: '${j['status']}',
      paymentStatus: '${j['paymentStatus']}',
      subtotal: '${j['subtotal'] ?? '0.00'}',
      discountAmount: '${j['discountAmount'] ?? '0.00'}',
      taxAmount: '${j['taxAmount'] ?? '0.00'}',
      totalAmount: '${j['totalAmount'] ?? '0.00'}',
      paidAmount: '${j['paidAmount'] ?? '0.00'}',
      balance: '${j['balance'] ?? '0.00'}',
      tableId: dine?['table']?['id'],
      table: '${dine?['table']?['number'] ?? ''}',
      hall: '${dine?['table']?['hallName'] ?? ''}',
      guests: (dine?['guests'] as num?)?.toInt() ?? 0,
      captain: dine?['captain']?['name'],
      mergedTables: linked(dine?['mergedTables']),
      items: [for (final i in (j['items'] as List?) ?? const []) item(i)],
      checks: [
        for (final c in (dine?['checks'] as List?) ?? const [])
          Check(id: '${c['id']}', label: '${c['label']}', total: '${c['total']}', balance: '${c['balance']}'),
      ],
    );
  }

  static TableItem item(dynamic i) => TableItem(
        id: '${i['id']}',
        name: '${i['name']}',
        image: i['image']?.toString(),
        quantity: (i['quantity'] as num?) ?? 1,
        voided: (i['voidedQuantity'] as num?) ?? 0,
        lineTotal: '${i['lineTotal']}',
        sent: i['sentAt'] != null,
        note: i['note']?.toString(),
        choices: [
          for (final v in (i['variations'] as List?) ?? const []) v['option'],
          for (final a in (i['addons'] as List?) ?? const []) a['name'],
        ].where((s) => s != null).join(' · '),
      );

  /// One list of lines for each paper to print.
  static List<List<SlipLine>> slips(dynamic data) => [
        for (final job in (data['printJobs'] as List?) ?? const [])
          [
            for (final l in (job['lines'] as List?) ?? const [])
              SlipLine('${l['text']}',
                  bold: l['bold'] == true, size: (l['size'] as num?)?.toInt() ?? 1, pdfUrl: job['pdfUrl']?.toString(),
                  type: '${job['type']}', printerId: job['printerId']?.toString()),
          ],
      ];
}
