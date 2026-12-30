/// Money is text with 2 decimals in the API. Sums are done in whole piasters.
int toCents(dynamic value) => ((double.tryParse('$value') ?? 0) * 100).round();
String fromCents(int cents) => (cents / 100).toStringAsFixed(2);
