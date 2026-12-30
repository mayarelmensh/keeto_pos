class ApiException implements Exception {
  ApiException(this.message, {this.reason});
  final String message;
  final String? reason;
}