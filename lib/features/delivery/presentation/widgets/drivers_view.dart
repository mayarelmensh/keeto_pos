import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../orders/presentation/widgets/order_labels.dart';
import '../../entities/customer.dart';

enum DriversTab { give, cash, collected }

/// Gives orders to drivers, takes their cash, and lists what was handed over.
/// Every amount shown comes from the server. [driverId] narrows the cash tabs.
class DriversView extends StatefulWidget {
  const DriversView({super.key, this.driverId});
  final String? driverId;

  @override
  State<DriversView> createState() => _DriversViewState();
}

class _DriversViewState extends State<DriversView> {
  late DriversTab _tab = widget.driverId == null ? DriversTab.give : DriversTab.cash;
  List<DriverCash> _cash = const [], _collected = const [];
  List<DeliveryOrder> _open = const [];
  List<Driver> _drivers = const [];

  /// Ids of the ticked orders of the open tab.
  final _chosen = <String>{};
  String? _driverId, _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Runs [action], then reads the lists again.
  Future<void> _load([Future<void> Function()? action, bool keep = false]) async {
    final repository = context.read<AppDependencies>().delivery;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await action?.call();
    } on Failure catch (e) {
      error = e.message;
    }
    try {
      final cash = await repository.driversCash(driverId: widget.driverId);
      final collected = await repository.driversCash(driverId: widget.driverId, collected: true);
      final drivers = await repository.drivers();
      final open = await repository.beforePickup();
      _cash = cash;
      _collected = collected;
      _drivers = drivers;
      _open = open;
      if (keep) {
        _chosen.retainAll({for (final o in _open) o.id, for (final d in _cash) for (final o in d.orders) o.id});
        if (!_drivers.any((d) => d.id == _driverId)) _driverId = null;
      } else {
        _chosen.clear();
        _driverId = null;
      }
    } on Failure catch (e) {
      error ??= e.message;
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  List<String> _picked(List<DeliveryOrder> orders) => [for (final o in orders) if (_chosen.contains(o.id)) o.id];

  Future<void> _collect(DriverCash driver) async {
    final dependencies = context.read<AppDependencies>();
    final messenger = ScaffoldMessenger.of(context);
    final ids = _picked(driver.orders);
    final ok = await showConfirmDialog(
      context,
      icon: Icons.payments_outlined,
      title: '${context.tr('استلمت كاش من', 'Received cash from')} ${driver.name}؟',
      message: '${context.tr('عدد الأوردرات', 'Orders')}: ${ids.length}',
      action: context.tr('تحصيل', 'Collect'),
    );
    if (!ok || !mounted) return;
    final noSession = context.tr('لازم سيشن مفتوحة', 'Open a session first');
    final collected = context.tr('اتحصّل', 'Collected');
    await _load(() async {
      final sessions = await dependencies.sessions.openSessions();
      if (sessions.isEmpty) throw ServerFailure(noSession);
      final amount = await dependencies.delivery.collectMany(driver.id, ids, sessionId: sessions.first.id);
      messenger.showSnackBar(SnackBar(content: Text('$collected: $amount')));
    });
  }

  Future<void> _assign() {
    final repository = context.read<AppDependencies>().delivery;
    final driverId = _selected!;
    final ids = _picked(_open);
    return _load(() => repository.assignMany(driverId, ids));
  }

  /// The driver all the ticked orders are already with, when it is one.
  String? get _current {
    final ids = {for (final o in _open) if (_chosen.contains(o.id)) o.driverId};
    if (ids.length != 1) return null;
    return _drivers.any((d) => d.id == ids.first) ? ids.first : null;
  }

  /// What the dropdown shows: the cashier's choice, else the current driver.
  String? get _selected => _driverId ?? _current;

  void _tick(String id, bool on) => setState(() {
        on ? _chosen.add(id) : _chosen.remove(id);
        if (_chosen.isEmpty) _driverId = null;
      });

  String _driverName(DeliveryOrder o) {
    if (o.driverId == null) return context.tr('من غير طيار', 'No driver yet');
    final name = _drivers.where((d) => d.id == o.driverId).firstOrNull?.name ?? '';
    return '${context.tr('الطيار', 'Driver')}: $name';
  }

  Widget _order(DeliveryOrder o, {String? subtitle}) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: CheckboxListTile(
          value: _chosen.contains(o.id),
          onChanged: _busy ? null : (on) => _tick(o.id, on!),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text('#${o.number} ${o.customer}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              if (subtitle != null) Text(subtitle),
              OrderBadge(o.status),
              if (o.paymentStatus.isNotEmpty) OrderBadge(o.paymentStatus),
            ]),
          ),
          secondary: Text(o.total, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      );

  Widget _assignCard(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(context.tr('تعيين أو تغيير الطيار', 'Assign or change the driver'), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_selected),
                  initialValue: _selected,
                  isExpanded: true,
                  hint: Text(context.tr('اختار الطيار', 'Choose a driver')),
                  items: [
                    for (final d in _drivers)
                      DropdownMenuItem(
                        value: d.id,
                        child: Text('${d.name} · ${d.activeOrders} ${context.tr('شغال', 'active')}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _driverId = v),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                // Nothing to send while it is the driver they already have.
                onPressed:
                    _busy || _selected == null || _selected == _current || _picked(_open).isEmpty ? null : _assign,
                child: Text('${context.tr('تعيين', 'Assign')} (${_picked(_open).length})'),
              ),
            ]),
          ]),
        ),
      );

  Widget _driver(DriverCash d) {
    final picked = _picked(d.orders);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text('${context.tr('في الطريق', 'On the way')}: ${d.onTheWayCash}',
                    style: TextStyle(color: mutedColor, fontSize: 12)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(context.tr('كاش معاه', 'Cash on hand'), style: TextStyle(color: mutedColor, fontSize: 11)),
              Text(d.cashOnHand, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
          ]),
        ),
        for (final o in d.orders) _order(o),
        FilledButton(
          onPressed: _busy || picked.isEmpty ? null : () => _collect(d),
          child: Text('${context.tr('تحصيل', 'Collect')} (${picked.length})'),
        ),
      ]),
    );
  }

  Widget _done(DriverCash d) => Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: ExpansionTile(
          title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text('${context.tr('أوردرات', 'Orders')}: ${d.orders.length}'),
          trailing: Text(d.collected, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          children: [
            for (final o in d.orders)
              ListTile(dense: true, title: Text('#${o.number} ${o.customer}'), trailing: Text(o.total)),
          ],
        ),
      );

  Widget _empty(String message) => Padding(
        padding: const EdgeInsets.only(top: 60),
        child: StatusView(icon: Icons.sports_motorsports_outlined, message: message),
      );

  Widget _tabButton(DriversTab tab, String label) => ChoiceChip(
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ),
        selected: _tab == tab,
        showCheckmark: false,
        selectedColor: mainColor,
        onSelected: (_) => setState(() {
          _tab = tab;
          _chosen.clear();
        }),
      );

  @override
  Widget build(BuildContext context) {
    final children = switch (_tab) {
      DriversTab.give => [
          for (final o in _open) _order(o, subtitle: _driverName(o)),
          if (_open.isNotEmpty) _assignCard(context),
          if (_open.isEmpty && !_busy) _empty(context.tr('مفيش أوردرات مستنية تخرج', 'No orders waiting to leave')),
        ],
      DriversTab.cash => [
          for (final d in _cash) _driver(d),
          if (_cash.isEmpty && !_busy) _empty(context.tr('مفيش كاش مع الطيارين', 'No cash with drivers')),
        ],
      DriversTab.collected => [
          for (final d in _collected) _done(d),
          if (_collected.isEmpty && !_busy) _empty(context.tr('لسه مفيش تحصيل', 'Nothing collected yet')),
        ],
    };
    return RealtimeListener(
      events: const {'order.created', 'order.updated', 'order.assigned'},
      onChange: () {
        if (!_busy) _load(null, true);
      },
      child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(height: 3, child: _busy ? const LinearProgressIndicator() : null),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(12), children: [
              Wrap(spacing: 8, runSpacing: 8, children: [
                _tabButton(DriversTab.give, context.tr('ادي أوردرات', 'Give orders')),
                _tabButton(DriversTab.cash, context.tr('كاش مع الطيارين', 'Cash with drivers')),
                _tabButton(DriversTab.collected, context.tr('اتحصّل', 'Collected')),
              ]),
              const SizedBox(height: 12),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_error!, style: const TextStyle(color: dangerColor)),
                ),
              ...children,
            ]),
          ),
        ]),
      ),
    ));
  }
}
