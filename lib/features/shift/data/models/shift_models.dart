import '../../entities/cash_point.dart';
import '../../entities/shift.dart';

abstract final class CashPointModel {
  static CashPoint fromJson(Map<String, dynamic> j, String lang) =>
      CashPoint(id: j['id'], name: (lang == 'ar' ? j['nameAr'] : null) ?? j['name'], inUse: j['inUse'] ?? false);
}

abstract final class ShiftModel {
  static Shift fromJson(Map<String, dynamic> j, String lang) => Shift(
        id: j['id'],
        name: (lang == 'ar' ? j['nameAr'] : null) ?? j['name'],
        startTime: j['startTime'],
        endTime: j['endTime'],
        canStart: j['canStart'] ?? false,
        isDefault: j['isDefault'] ?? false,
      );
}
