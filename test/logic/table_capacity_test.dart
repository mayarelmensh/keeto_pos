import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/dine_in/entities/dine_in.dart';

void main() {
  test('a table takes no more guests than its capacity', () {
    const table = DiningTable(id: 't', number: '1', capacity: 4, state: 'free');
    expect(table.fits(4), isTrue);
    expect(table.fits(5), isFalse);
  });

  test('a table with no capacity has no limit', () {
    const table = DiningTable(id: 't', number: '1', capacity: 0, state: 'free');
    expect(table.fits(20), isTrue);
  });
}
