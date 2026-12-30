import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/realtime/realtime_listener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';
import '../../entities/dine_in.dart';
import 'open_table_dialog.dart';

/// The table map, hall by hall. [onOpen] gets the order of the chosen table.
class TablesView extends StatefulWidget {
  const TablesView({super.key, required this.onOpen});
  final ValueChanged<String> onOpen;

  @override
  State<TablesView> createState() => _TablesViewState();
}

class _TablesViewState extends State<TablesView> {
  List<Hall>? _halls;
  String? _hallId, _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository = context.read<AppDependencies>().dineIn;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final halls = await repository.halls();
      if (mounted) setState(() => _halls = halls);
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _tap(Hall hall, DiningTable table) async {
    var orderId = table.orderId;
    orderId ??= await showDialog<String>(
      context: context,
      builder: (_) => OpenTableDialog(hall: hall, table: table),
    );
    if (orderId != null && mounted) widget.onOpen(orderId);
  }

  static Color _color(String state) => switch (state) {
        'occupied' => mainColor,
        'billing' => successColor,
        'reserved' => mutedColor,
        _ => surfaceColor,
      };

  String _state(String state) => switch (state) {
        'occupied' => context.tr('مشغولة', 'Occupied'),
        'billing' => context.tr('بتحاسب', 'Billing'),
        'reserved' => context.tr('محجوزة', 'Reserved'),
        _ => context.tr('فاضية', 'Free'),
      };

  Widget _table(Hall hall, DiningTable table) {
    final color = _color(table.state);
    final onColor = switch (table.state) {
      'occupied' => onMainColor,
      'billing' || 'reserved' => Colors.white,
      _ => textColor,
    };
    return Material(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: lineColor)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _busy ? null : () => _tap(hall, table),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: onColor),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(table.number, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            Text(_state(table.state), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (table.orderId == null)
              Text('${context.tr('كراسي', 'Seats')}: ${table.capacity}', style: const TextStyle(fontSize: 12))
            else ...[
              Text('${context.tr('ضيوف', 'Guests')}: ${table.guests ?? '-'}', style: const TextStyle(fontSize: 12)),
              // Merged tables share one order: its total is shown once.
              if (table.isMain) Text(table.total ?? '', style: const TextStyle(fontWeight: FontWeight.w800)),
              if (table.mergedWith.isNotEmpty)
                Text('${context.tr('مع', 'With')} ${table.mergedWith.map((t) => t.number).join('، ')}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
            ],
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RealtimeListener(
        events: const {'table.updated', 'order.updated', 'bootstrap.updated'},
        onChange: () {
          if (!_busy) _load();
        },
        child: _map(context),
      );

  Widget _map(BuildContext context) {
    final halls = _halls;
    if (halls == null) {
      return _error != null
          ? StatusView.error(context, _error!, _load)
          : const Center(child: CircularProgressIndicator());
    }
    if (halls.isEmpty) {
      return StatusView(icon: Icons.table_restaurant_outlined, message: context.tr('مفيش ترابيزات', 'No tables'));
    }
    final hall = halls.firstWhere((h) => h.id == _hallId, orElse: () => halls.first);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: 3, child: _busy ? const LinearProgressIndicator() : null),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 0),
        child: Row(children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final h in halls)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(h.name),
                      selected: h.id == hall.id,
                      onSelected: (_) => setState(() => _hallId = h.id),
                    ),
                  ),
              ]),
            ),
          ),
          IconButton(
            tooltip: context.tr('تحديث', 'Refresh'),
            onPressed: _busy ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ]),
      ),
      if (_error != null)
        Padding(padding: const EdgeInsets.all(12), child: Text(_error!, style: const TextStyle(color: dangerColor))),
      Expanded(
        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170, mainAxisExtent: 150, mainAxisSpacing: 12, crossAxisSpacing: 12),
          itemCount: hall.tables.length,
          itemBuilder: (context, i) => _table(hall, hall.tables[i]),
        ),
      ),
    ]);
  }
}
