import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../../cart/entities/cart_item_input.dart';
import '../../../cart/entities/payment.dart';
import '../../data/repositories/dine_in_repository.dart';
import '../../entities/dine_in.dart';

class TableOrderState {
  const TableOrderState({this.order, this.busy = false, this.error});

  final TableOrder? order;
  final bool busy;
  final String? error;
}

/// One table's order. Every step is followed by reading the order again.
class TableOrderCubit extends Cubit<TableOrderState> {
  TableOrderCubit(this.repository, this.orderId) : super(const TableOrderState(busy: true));
  final DineInRepository repository;
  final String orderId;

  Future<void> load() => _run(() async {});

  Future<bool> add(NewItem item) => _run(() => repository.addItem(orderId, item));

  Future<bool> changeItem(TableItem item, num quantity, String note) =>
      _run(() => repository.changeItem(orderId, item.id, quantity: quantity, note: note));

  Future<bool> voidItem(TableItem item, num quantity, String reason) =>
      _run(() => repository.voidItem(orderId, item.id, quantity: quantity, reason: reason));

  Future<bool> send() => _run(() => repository.send(orderId));

  Future<bool> splitEqual(int parts) => _run(() => repository.splitEqual(orderId, parts));

  Future<bool> splitByItems(List<Map<String, int>> checks) => _run(() => repository.splitByItems(orderId, checks));

  Future<bool> removeSplit() => _run(() => repository.removeSplit(orderId));

  Future<bool> move(String tableId) => _run(() => repository.move(orderId, tableId));

  Future<bool> release(String tableId) => _run(() => repository.release(orderId, tableId));

  Future<bool> merge(List<String> sources) => _run(() => repository.merge(orderId, sources));

  Future<bool> cancel(String reason) => _run(() => repository.cancel(orderId, reason));

  /// The change to give back, or null when it failed.
  Future<String?> pay(List<Payment> payments, {String? checkId, required String sessionId}) async {
    String? change;
    await _run(() async => change = await repository.pay(orderId, payments, checkId: checkId, sessionId: sessionId));
    return change;
  }

  /// The papers of the check, or null when it failed. The table moves to billing.
  Future<List<List<SlipLine>>?> printCheck() async {
    List<List<SlipLine>>? slips;
    await _run(() async => slips = await repository.printCheck(orderId));
    return slips;
  }

  /// Ignored while another step is running. false when the step failed.
  Future<bool> _run(Future<void> Function() action) async {
    if (state.busy && state.order != null) return false;
    emit(TableOrderState(order: state.order, busy: true));
    String? error;
    try {
      await action();
    } on Failure catch (e) {
      error = e.message;
    }
    final done = error == null;
    var order = state.order;
    try {
      order = await repository.order(orderId);
    } on Failure catch (e) {
      error ??= e.message;
    }
    if (!isClosed) emit(TableOrderState(order: order, error: error));
    return done;
  }
}
