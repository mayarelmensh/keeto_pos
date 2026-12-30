import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/section_card.dart';
import '../../entities/session_report.dart';

/// The session summary (X report) or the close answer (Z report).
class SessionReportView extends StatelessWidget {
  const SessionReportView({super.key, required this.report, this.showExpected = true, this.drawer = true});

  /// Off while the drawer is still to be counted, so the count is blind.
  final bool showExpected;

  /// A shift or a day has no single drawer.
  final bool drawer;
  final SessionReport report;

  Widget _row(String label, String? value, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(color: mutedColor, fontWeight: bold ? FontWeight.w800 : null))),
          Text(value ?? '-', style: TextStyle(color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  String _orderType(BuildContext context, String type) => switch (type) {
        'takeaway' => context.tr('تيك أواي', 'Takeaway'),
        'delivery' => context.tr('دليفري', 'Delivery'),
        'dine_in' => context.tr('صالة', 'Dine in'),
        _ => type,
      };

  /// The server sends the gap without a sign: the type says which way it went.
  Widget _gap(BuildContext context, String label, String? value, String? type, {bool bold = false}) {
    final (suffix, color) = switch (type) {
      'shortage' => (context.tr('عجز', 'Shortage'), dangerColor),
      'over' => (context.tr('زيادة', 'Over'), successColor),
      'balanced' => (context.tr('مظبوط', 'Balanced'), successColor),
      _ => (null, null),
    };
    return _row(label, suffix == null || value == null ? value : '$value  ($suffix)', bold: bold, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final cash = report.cash;
    final sales = report.sales;
    final difference = report.difference;

    Widget counted(String label, CountedAmount value) => _row('$label (${value.count})', value.amount);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (report.cashPointName.isNotEmpty)
      SectionCard(title: '${report.cashPointName}  ${report.number}', icon: Icons.point_of_sale, children: [
        _row(context.tr('اتفتحت', 'Opened'), dateTimeLabel(report.openedAt)),
        if (report.closedAt != null) _row(context.tr('اتقفلت', 'Closed'), dateTimeLabel(report.closedAt)),
      ]),
      if (!drawer && difference != null)
        SectionCard(title: context.tr('الكاش', 'Cash'), icon: Icons.payments_outlined, children: [
          _gap(context, context.tr('الفرق', 'Difference'), difference, report.differenceType, bold: true),
        ]),
      if (drawer)
      SectionCard(title: context.tr('الكاش في الدرج', 'Drawer cash'), icon: Icons.payments_outlined, children: [
        _row(context.tr('رصيد الافتتاح', 'Opening cash'), cash.opening),
        _gap(context, context.tr('فرق الافتتاح', 'Opening difference'), cash.openingDifference,
            cash.openingDifferenceType),
        _row(context.tr('مبيعات كاش', 'Cash sales'), cash.cashSales),
        _row(context.tr('تحصيل الدليفري', 'Delivery cash collected'), cash.deliveryCashCollected),
        _row(context.tr('إيداع', 'Cash in'), cash.cashIn),
        _row(context.tr('سحب', 'Cash out'), cash.cashOut),
        _row(context.tr('مرتجعات', 'Refunds'), cash.refunds),
        _row(context.tr('حركات الأدمن', 'Other'), cash.other),
        const Divider(height: 20),
        if (showExpected) _row(context.tr('المفروض في الدرج', 'Expected in drawer'), cash.expected, bold: true),
        if (report.countedCash != null) _row(context.tr('المعدود', 'Counted'), report.countedCash, bold: true),
        if (difference != null)
          _gap(context, context.tr('الفرق', 'Difference'), difference, report.differenceType, bold: true),
        if (report.note != null) _row(context.tr('ملاحظة', 'Note'), report.note),
      ]),
      SectionCard(title: context.tr('المبيعات', 'Sales'), icon: Icons.bar_chart, children: [
        _row(context.tr('عدد الأوردرات', 'Orders'), sales.count),
        _row(context.tr('الإجمالي', 'Gross'), sales.gross),
        _row(context.tr('المرتجع', 'Refunded'), sales.refunded),
        _row(context.tr('الخصومات', 'Discounts'), sales.discounts),
        _row(context.tr('الضريبة', 'Tax'), sales.tax),
        _row(context.tr('ضريبة ضمن السعر', 'Included tax'), sales.includedTax),
        _row(context.tr('رسوم التوصيل', 'Delivery fees'), sales.deliveryFees),
        _row(context.tr('آجل على المنصات', 'Platform due'), sales.platformDue),
        const Divider(height: 20),
        _row(context.tr('الصافي', 'Net'), sales.net, bold: true),
      ]),
      if (report.byOrderType.isNotEmpty)
        SectionCard(title: context.tr('حسب نوع الأوردر', 'By order type'), children: [
          for (final t in report.byOrderType) _row('${_orderType(context, t.name)} (${t.count})', t.net),
        ]),
      if (report.byPlatform.isNotEmpty)
        SectionCard(title: context.tr('حسب المنصة', 'By platform'), children: [
          for (final p in report.byPlatform) _row('${p.name} (${p.count})', p.net),
        ]),
      if (report.byAccount.isNotEmpty)
        SectionCard(title: context.tr('حسب طريقة الدفع', 'By payment account'), children: [
          for (final a in report.byAccount) _row('${a.name} (${a.count})', a.net),
        ]),
      SectionCard(title: context.tr('تانيين', 'Others'), children: [
        counted(context.tr('المرتجعات', 'Refunds'), report.refunds),
        counted(context.tr('الأصناف الملغية', 'Voids'), report.voids),
        counted(context.tr('أوردرات ملغية', 'Cancelled'), report.cancelled),
        counted(context.tr('ترابيزات مفتوحة', 'Open tables'), report.openTables),
        counted(context.tr('دليفري لسه متحصلش', 'Uncollected delivery'), report.uncollectedDelivery),
      ]),
      if (report.openOrders.isNotEmpty)
        SectionCard(title: context.tr('أوردرات لسه مفتوحة', 'Open orders'), children: [
          for (final o in report.openOrders) _row('#${o.number}  ${o.tableNumber}', o.totalAmount),
        ]),
    ]);
  }
}
