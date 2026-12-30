import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../entities/cash_point.dart';
import '../../entities/shift.dart';
import '../../data/repositories/shift_repository.dart';

part 'shift_state.dart';

class ShiftCubit extends Cubit<ShiftState> {
  ShiftCubit(this._repository, {required this.hasOpenShift}) : super(const ShiftState());
  final ShiftRepository _repository;
  /// Corrected when the server says the shift is, or is not, started.
  bool hasOpenShift;
  String _lang = 'ar';

  Future<void> load([String? lang]) async {
    _lang = lang ?? _lang;
    emit(const ShiftState());
    try {
      final setup = await _repository.loadSetup(hasOpenShift: hasOpenShift, lang: _lang);
      emit(ShiftState(
        loading: false,
        opened: setup.alreadyOpen,
        cashPoints: setup.cashPoints,
        shifts: setup.shifts,
        shiftId: setup.shiftId,
      ));
    } on Failure catch (e) {
      emit(ShiftState(loading: false, error: e.message));
    }
  }

  Future<void> open({String? cashPointId, required String cash, String? shiftId}) async {
    final before = state;
    emit(ShiftState(cashPoints: before.cashPoints, shifts: before.shifts, shiftId: before.shiftId));
    try {
      await _repository.openDrawer(
          hasOpenShift: hasOpenShift, cashPointId: cashPointId, cash: cash, shiftId: shiftId);
      emit(const ShiftState(loading: false, opened: true));
    } on Failure catch (e) {
      final reason = e is ServerFailure ? e.reason : null;
      // Another terminal started or closed the shift: show the matching screen.
      if (reason == 'SHIFT_ALREADY_STARTED' || reason == 'SHIFT_NOT_STARTED') {
        hasOpenShift = reason == 'SHIFT_ALREADY_STARTED';
        await load();
        return;
      }
      emit(ShiftState(
        loading: false,
        cashPoints: before.cashPoints,
        shifts: before.shifts,
        shiftId: before.shiftId,
        error: e.message,
      ));
    }
  }
}
