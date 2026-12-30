import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeto_poss/features/shift/data/repositories/shift_repository.dart';
import 'package:keeto_poss/features/shift/entities/shift_status.dart';
import 'package:keeto_poss/features/shift/presentation/widgets/shift_watcher.dart';

class _Shifts implements ShiftRepository {
  ShiftStatus? now = ShiftStatus(expectedEndAt: DateTime.now().add(const Duration(minutes: 1)));
  int continued = 0;

  @override
  Future<ShiftStatus?> status() async => now;

  @override
  Future<void> continueShift() async {
    continued++;
    now = const ShiftStatus(timeEnded: true, continued: true);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Shifts shifts;
  late int closed;

  Future<void> start(WidgetTester t) async {
    shifts = _Shifts();
    closed = 0;
    await t.pumpWidget(MaterialApp(
      home: ShiftWatcher(shifts: shifts, onClose: (_) async => closed++, child: const Scaffold()),
    ));
  }

  Future<void> endShift(WidgetTester t) async {
    shifts.now = const ShiftStatus(timeEnded: true);
    await t.pump(const Duration(minutes: 1));
    await t.pumpAndSettle();
  }

  testWidgets('asks when the time ends, and not again after Continue', (t) async {
    await start(t);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await endShift(t);
    await t.tap(find.text('Continue'));
    await t.pumpAndSettle();
    expect(shifts.continued, 1);
    await t.pump(const Duration(hours: 1));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Close shift runs the closing steps', (t) async {
    await start(t);
    await endShift(t);
    await t.tap(find.text('Close shift'));
    await t.pumpAndSettle();
    expect(closed, 1);
    expect(shifts.continued, 0);
  });
}
