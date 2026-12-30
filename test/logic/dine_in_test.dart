import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/error/exceptions.dart';
import 'package:keeto_poss/core/error/failures.dart';
import 'package:keeto_poss/features/dine_in/data/datasources/dine_in_remote_data_source.dart';
import 'package:keeto_poss/features/dine_in/data/models/dine_in_models.dart';
import 'package:keeto_poss/features/dine_in/data/repositories/dine_in_repository.dart';

class _Remote implements DineInRemoteDataSource {
  final keys = <String>[];
  Object? error = ApiException('timeout');
  Map<String, dynamic>? split_;

  @override
  Future<dynamic> open(Map<String, dynamic> body, Map<String, String> headers) async {
    keys.add(headers['Idempotency-Key']!);
    if (error != null) throw error!;
    return {'id': 'o1'};
  }

  @override
  Future<dynamic> split(String id, Map<String, dynamic> body) async => split_ = body;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('opening a table is retried with the same key', () async {
    final remote = _Remote();
    final repository = DineInRepository(remote);
    Future<String> open() => repository.open(tableId: 't5', guests: 3);
    await expectLater(open(), throwsA(isA<ServerFailure>()));
    remote.error = null;
    expect(await open(), 'o1');
    await open();
    expect(remote.keys[0], remote.keys[1]);
    expect(remote.keys[2], isNot(remote.keys[1]));
  });

  test('a split by items sends each check', () async {
    final remote = _Remote();
    await DineInRepository(remote).splitByItems('o1', [
      {'oi1': 1},
      {'oi1': 1, 'oi9': 2},
    ]);
    expect(remote.split_, {
      'mode': 'items',
      'checks': [
        {
          'items': [
            {'orderItemId': 'oi1', 'quantity': 1},
          ],
        },
        {
          'items': [
            {'orderItemId': 'oi1', 'quantity': 1},
            {'orderItemId': 'oi9', 'quantity': 2},
          ],
        },
      ],
    });
  });

  test('unsent items block the check and the payment', () {
    Map<String, dynamic> order(String? sentAt) => {
          'id': 'o1',
          'status': 'open',
          'balance': '10.00',
          'dineIn': {
            'table': {'id': 't5', 'number': 'T5'},
            'guests': 2,
          },
          'items': [
            {'id': 'i', 'name': 'Grill', 'quantity': 2, 'voidedQuantity': 1, 'lineTotal': '10.00', 'sentAt': sentAt},
          ],
        };
    expect(DineInModel.order(order(null)).readyToBill, isFalse);
    final sent = DineInModel.order(order('2026-12-14T13:20:00Z'));
    expect(sent.readyToBill, isTrue);
    expect(sent.items.single.remaining, 1);
    expect(sent.table, 'T5');
  });
}
