/// Every Keeto endpoint, from POS API contract v1.1.
///
/// Cashier (POS) endpoints only: the admin panel's need the admin token.
class ApiConstants {
  const ApiConstants._();

  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://restbcknd.keeto.org.keeto.org/api/pos/',
  );
  static const String deviceId =
      String.fromEnvironment('DEVICE_ID', defaultValue: 'pos-dev');

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String acceptLanguageHeader = 'Accept-Language';
  static const String deviceIdHeader = 'X-Device-Id';
  static const String sessionIdHeader = 'X-Session-Id';
  static const String idempotencyKeyHeader = 'Idempotency-Key';

  static const String _pos = '/pos';

  // Auth
  static const String login = '$_pos/auth/login'; // POST
  static const String profile = '$_pos/auth/profile'; // GET
  static const String logout = '$_pos/auth/logout'; // POST

  // Bootstrap / Menu
  static const String bootstrap = '$_pos/bootstrap'; // GET
  static const String menu = '$_pos/menu'; // GET

  // Shift
  static const String startShift = '$_pos/shifts/start'; // POST
  static const String continueShift = '$_pos/shifts/continue'; // POST
  static const String closeShift = '$_pos/shifts/close'; // POST

  // Sessions
  static const String currentSessions = '$_pos/sessions/current'; // GET
  static const String openSession = '$_pos/sessions/open'; // POST
  static String sessionCashMovements(String id) =>
      '$_pos/sessions/$id/cash-movements'; // POST
  static String sessionSummary(String id) =>
      '$_pos/sessions/$id/summary'; // GET
  static String closeSession(String id) => '$_pos/sessions/$id/close'; // POST

  // Customers
  static const String customers = '$_pos/customers'; // GET, POST
  static String customerById(String id) => '$_pos/customers/$id'; // GET, PUT
  static String customerAddresses(String id) =>
      '$_pos/customers/$id/addresses'; // GET

  // Delivery
  static const String deliveryZones = '$_pos/delivery/zones'; // GET
  static const String deliveryQuote = '$_pos/delivery/quote'; // POST
  static const String deliveryMen = '$_pos/delivery-men'; // GET

  // Carts
  static const String carts = '$_pos/carts'; // POST
  static const String heldCarts = '$_pos/carts/held'; // GET
  static String cartById(String id) => '$_pos/carts/$id'; // GET, PUT, DELETE
  static String holdCart(String id) => '$_pos/carts/$id/hold'; // POST
  static String printCartCheck(String id) =>
      '$_pos/carts/$id/print-check'; // POST
  static String checkoutCart(String id) => '$_pos/carts/$id/checkout'; // POST

  // Orders
  static const String orders = '$_pos/orders'; // GET, POST (dine-in)
  static String orderById(String id) => '$_pos/orders/$id'; // GET
  static String orderItems(String id) => '$_pos/orders/$id/items'; // POST
  static String orderItem(String id, String itemId) =>
      '$_pos/orders/$id/items/$itemId'; // PATCH
  static String voidOrderItem(String id, String itemId) =>
      '$_pos/orders/$id/items/$itemId/void'; // POST
  static String sendToKitchen(String id) =>
      '$_pos/orders/$id/send-to-kitchen'; // POST
  static String orderStatus(String id) => '$_pos/orders/$id/status'; // PATCH
  /// Manual discount: marked "not built yet" on the server.
  static String orderDiscount(String id) => '$_pos/orders/$id/discount'; // POST
  static String cancelOrder(String id) => '$_pos/orders/$id/cancel'; // POST
  static String refundOrder(String id) => '$_pos/orders/$id/refund'; // POST
  static String orderPayments(String id) => '$_pos/orders/$id/payments'; // POST
  static String splitOrder(String id) => '$_pos/orders/$id/split'; // POST
  static String moveTable(String id) => '$_pos/orders/$id/move-table'; // POST
  static String mergeOrders(String id) => '$_pos/orders/$id/merge'; // POST
  static String printOrderCheck(String id) =>
      '$_pos/orders/$id/print-check'; // POST
  static String assignDriver(String id) => '$_pos/orders/$id/assign'; // POST
  static String collectCash(String id) =>
      '$_pos/orders/$id/collect-cash'; // POST
  static String printOrder(String id) => '$_pos/orders/$id/print'; // GET

  // Tables
  static const String tables = '$_pos/tables'; // GET

  // Reports
  static const String dayReport = '$_pos/reports/day'; // GET
}
