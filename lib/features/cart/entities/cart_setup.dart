import 'payment.dart';
import 'platform.dart';

/// The platforms, and the payment accounts of the POS the session is on.
class CartSetup {
  const CartSetup({this.accounts = const [], this.platforms = const [], this.disabledTypes = const {}});

  /// Order types the admin switched off.
  final Set<String> disabledTypes;

  final List<PaymentAccount> accounts;
  final List<OrderPlatform> platforms;
}
