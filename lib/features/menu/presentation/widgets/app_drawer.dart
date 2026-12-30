import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';

/// The side menu of the selling screen.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.onRefresh, required this.onOrders});

  final VoidCallback onOrders;

  /// Loads the menu and the cart setup again.
  final VoidCallback onRefresh;

  Widget _item(IconData icon, String label, VoidCallback onTap, {bool selected = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          selected: selected,
          selectedTileColor: mainColor,
          selectedColor: onMainColor,
          iconColor: textColor,
          leading: Icon(icon),
          title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
          onTap: onTap,
        ),
      );

  Widget _group(String label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(28, 16, 16, 6),
        child: Text(label, style: TextStyle(color: mutedColor, fontSize: 12, fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    // Closes the drawer first, so going back returns to the selling screen.
    void open(Route<void> Function() route) {
      navigator.pop();
      navigator.push(route());
    }

    return Drawer(
      width: 296,
      child: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Padding(
            padding: EdgeInsetsDirectional.fromSTEB(20, 20, 16, 16),
            child: Row(children: [
              IconBadge(Icons.point_of_sale, size: 48, background: mainColor, color: onMainColor),
              SizedBox(width: 12),
              Text('Keeto POS', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            ]),
          ),
          const Divider(),
          Expanded(
            child: ListView(padding: EdgeInsets.zero, children: [
              _group(context.tr('البيع', 'Sales')),
              _item(Icons.storefront_outlined, context.tr('نقطة البيع', 'Point of sale'), navigator.pop, selected: true),
              // _item(Icons.receipt_long_outlined, context.tr('الأوردرات', 'Orders'), () {
              //   navigator.pop();
              //   onOrders();
              // }),
              _item(Icons.point_of_sale, context.tr('سيشناتي المفتوحة', 'My open sessions'),
                  () => open(AppRouter.sessions)),
              _item(Icons.summarize_outlined, context.tr('تقرير اليوم', 'Day report'), () => open(AppRouter.dayReport)),
              _item(Icons.refresh, context.tr('تحديث', 'Refresh'), () {
                navigator.pop();
                onRefresh();
              }),
              _group(context.tr('الحساب', 'Account')),
              _item(Icons.account_circle_outlined, context.tr('البروفايل', 'Profile'), () => open(AppRouter.profile)),
              _item(Icons.settings_outlined, context.tr('الإعدادات', 'Settings'), () => open(AppRouter.settings)),
            ]),
          ),
        ]),
      ),
    );
  }
}
