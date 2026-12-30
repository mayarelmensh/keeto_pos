import '../../../../core/utils/money.dart';

class PaymentAccount {
  const PaymentAccount({required this.id, required this.name, required this.type, this.requiresReference = false});

  final String id, name, type;
  final bool requiresReference;

  bool get isCash => type == 'cash';
}

/// One payment of an order.
class Payment {
  const Payment({required this.account, required this.amountCents, this.tenderedCents, this.reference});

  final PaymentAccount account;
  final int amountCents;

  /// Cash handed over, which may be more than [amountCents].
  final int? tenderedCents;
  final String? reference;
}

/// The rules for paying one total with one or more payments.
class PaymentSplit {
  PaymentSplit(String total) : totalCents = toCents(total);

  final int totalCents;
  final List<Payment> _payments = [];

  List<Payment> get payments => List.unmodifiable(_payments);
  int get paidCents => _payments.fold(0, (sum, p) => sum + p.amountCents);
  int get remainingCents => totalCents - paidCents;

  /// Only cash may be more than what is left, because change is given.
  bool canAdd(PaymentAccount account, int enteredCents, String reference) =>
      enteredCents > 0 &&
      (account.isCash || enteredCents <= remainingCents) &&
      (!account.requiresReference || reference.trim().isNotEmpty);

  /// Returns true when nothing is left to pay.
  bool add(PaymentAccount account, int enteredCents, String reference) {
    final full = enteredCents >= remainingCents;
    _payments.add(Payment(
      account: account,
      amountCents: full ? remainingCents : enteredCents,
      tenderedCents: account.isCash ? enteredCents : null,
      reference: account.requiresReference ? reference.trim() : null,
    ));
    return full;
  }

  void removeAt(int index) => _payments.removeAt(index);
}
