import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/core/error/exceptions.dart';
import 'package:keeto_poss/core/error/failures.dart';
import 'package:keeto_poss/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:keeto_poss/features/cart/data/repositories/cart_repository.dart';
import 'package:keeto_poss/features/cart/entities/cart.dart';
import 'package:keeto_poss/features/cart/entities/cart_item_input.dart';

class _Remote implements CartRemoteDataSource {
  final keys = <String>[];
  Object? error = ApiException('timeout');
  Map<String, dynamic>? sent;

  @override
  Future<dynamic> currentSessions() async => [
        {'id': 's1', 'cashPointId': 'p1'},
      ];

  @override
  Future<dynamic> bootstrap() async => {
        'cashPoints': [
          {'id': 'p1', 'financialAccountIds': <String>[]},
        ],
        'financialAccounts': <dynamic>[],
      };

  @override
  Future<dynamic> checkout(String id, Map<String, dynamic> body, Map<String, String> headers) async {
    keys.add(headers['Idempotency-Key']!);
    if (error != null) throw error!;
    return {
      'order': {'dailyOrderNumber': 1},
      'change': '0.00',
    };
  }

  @override
  Future<dynamic> update(String id, Map<String, dynamic> body) async {
    sent = body;
    // A cart as the contract shows it.
    return {
      'id': 'a',
      'version': 2,
      'totalAmount': '10.00',
      'items': [
        {
          'id': 'ci1',
          'foodId': 'f',
          'name': 'Shawarma',
          'quantity': 2,
          'weight': null,
          'unitPrice': '5.00',
          'lineTotal': '10.00',
          'variations': [
            {'variationId': 'v1', 'optionIds': ['o3']},
          ],
          'addons': [
            {'addonId': 'ad7', 'quantity': 2},
          ],
          'noteItemIds': ['n4'],
          'note': null,
        },
      ],
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _cart = Cart(
    id: 'a', version: 1, subtotal: '10.00', discountAmount: '0.00', taxAmount: '0.00', totalAmount: '10.00');

void main() {
  test('a retry reuses the idempotency key; a new request gets a new one', () async {
    final remote = _Remote();
    final repository = CartRepository(remote);
    await repository.setup();
    await expectLater(repository.checkout(_cart, const []), throwsA(isA<ServerFailure>()));
    remote.error = null;
    await repository.checkout(_cart, const []);
    await repository.checkout(_cart, const []);
    expect(remote.keys[0], remote.keys[1]);
    expect(remote.keys[2], isNot(remote.keys[1]));
    remote.error = ApiException('conflict', reason: 'IDEMPOTENCY_CONFLICT');
    await expectLater(repository.checkout(_cart, const []), throwsA(isA<ServerFailure>()));
    remote.error = null;
    await repository.checkout(_cart, const []);
    expect(remote.keys[4], isNot(remote.keys[3]));
  });

  test('a changed line keeps its id and sends all its choices in the PUT', () async {
    final remote = _Remote();
    final cart = await CartRepository(remote).update('a', 1, null, const [
      ChangedItem(id: 'ci1', quantity: 2, options: {'v1': ['o3']}, addons: {'ad7': 2}, noteItemIds: ['n4']),
      KeptItem('ci2', 1),
    ]);
    expect(remote.sent, {
      'version': 1,
      'groupModuleId': null,
      'items': [
        {
          'id': 'ci1',
          'quantity': 2,
          'weight': null,
          'variations': [
            {'variationId': 'v1', 'optionIds': ['o3']},
          ],
          'addons': [
            {'addonId': 'ad7', 'quantity': 2},
          ],
          'noteItemIds': ['n4'],
          'note': null,
        },
        {'id': 'ci2', 'quantity': 1},
      ],
    });
    final line = cart.items.single;
    expect(line.options, {'v1': ['o3']});
    expect(line.addons, {'ad7': 2});
    expect(line.foodId, 'f');
  });
}
