import '../../../core/utils/money.dart';

class Hall {
  const Hall({required this.id, required this.name, required this.tables});

  final String id, name;
  final List<DiningTable> tables;
}

class DiningTable {
  const DiningTable({
    required this.id,
    required this.number,
    required this.capacity,
    required this.state,
    this.orderId,
    this.total,
    this.guests,
    this.mergedWith = const [],
    this.isMain = true,
    this.captain,
  });

  /// state is free, occupied, billing or reserved.
  final String id, number, state;
  final int capacity;

  /// Tables sharing this one's order. [isMain] holds the order.
  final List<LinkedTable> mergedWith;
  final bool isMain;

  /// A table without a capacity takes any number.
  bool fits(int guests) => capacity <= 0 || guests <= capacity;
  final String? orderId, total, captain;
  final int? guests;
}

/// A table merged with another.
class LinkedTable {
  const LinkedTable(this.id, this.number);

  final String id, number;
}

class Captain {
  const Captain({required this.id, required this.name, required this.hallIds});

  final String id, name;
  final List<String> hallIds;
}

/// The open order of a table.
class TableOrder {
  const TableOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.paymentStatus,
    required this.items,
    required this.checks,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.balance,
    this.tableId,
    this.table = '',
    this.hall = '',
    this.guests = 0,
    this.mergedTables = const [],
    this.captain,
  });

  final String id, number, status, paymentStatus;
  final String subtotal, discountAmount, taxAmount, totalAmount, paidAmount, balance;
  final String? tableId, captain;
  final String table, hall;
  final int guests;
  final List<TableItem> items;
  final List<Check> checks;
  final List<LinkedTable> mergedTables;

  /// Open or billing: paid, merged and cancelled orders are closed.
  bool get isActive => status == 'open' || status == 'billing';

  List<TableItem> get unsent => [for (final i in items) if (!i.sent) i];

  /// The check, split and payment are refused while the kitchen misses items.
  bool get readyToBill => isActive && unsent.isEmpty && items.any((i) => i.remaining > 0);

  bool get hasPayments => toCents(paidAmount) > 0;
}

class TableItem {
  const TableItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.lineTotal,
    required this.sent,
    this.voided = 0,
    this.note,
    this.choices = '',
    this.image,
  });

  final String id, name, lineTotal, choices;
  final String? image;
  final String? note;
  final num quantity, voided;

  /// The kitchen has it: it can only be voided.
  final bool sent;

  num get remaining => quantity - voided;
}

class Check {
  const Check({required this.id, required this.label, required this.total, required this.balance});

  final String id, label, total, balance;

  bool get paid => toCents(balance) == 0;
}

/// A printed line, as the server lays it out.
class SlipLine {
  const SlipLine(this.text, {this.bold = false, this.size = 1, this.pdfUrl, this.type = '', this.printerId});

  /// The paper's job type and the printer the server chose for it.
  final String type;
  final String? printerId;

  /// The same paper as a PDF, when the server has one (not for reports).
  final String? pdfUrl;

  final String text;
  final bool bold;
  final int size;
}
