import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../entities/dine_in.dart';

/// Changes or removes an item the kitchen did not get. Returns the quantity
/// (0 removes) and the note.
Future<(num, String)?> editItemDialog(BuildContext context, TableItem item) {
  var quantity = item.quantity;
  var note = item.note ?? '';
  return showDialog<(num, String)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(item.name),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _Stepper(value: quantity, min: 1, onChanged: (v) => setState(() => quantity = v)),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: note,
              onChanged: (v) => note = v,
              decoration: InputDecoration(labelText: context.tr('ملاحظة', 'Note')),
            ),
          ]),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: dangerColor),
            onPressed: () => Navigator.pop(context, (0, note)),
            child: Text(context.tr('حذف', 'Remove')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (quantity, note.trim())),
            child: Text(context.tr('حفظ', 'Save')),
          ),
        ],
      ),
    ),
  );
}

/// Takes a sent item off. Returns the quantity and the reason.
Future<(num, String)?> voidItemDialog(BuildContext context, TableItem item) {
  var quantity = item.remaining;
  var reason = '';
  return showDialog<(num, String)>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('${context.tr('إلغاء صنف (void)', 'Void')}: ${item.name}'),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _Stepper(value: quantity, min: 1, max: item.remaining, onChanged: (v) => setState(() => quantity = v)),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => reason = v),
              decoration: InputDecoration(labelText: '${context.tr('السبب', 'Reason')} *'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: dangerColor, foregroundColor: onDangerColor),
            onPressed: reason.trim().isEmpty ? null : () => Navigator.pop(context, (quantity, reason.trim())),
            child: Text(context.tr('تأكيد', 'Confirm')),
          ),
        ],
      ),
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.min, required this.onChanged, this.max});
  final num value, min;
  final num? max;
  final ValueChanged<num> onChanged;

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton.outlined(
          onPressed: value - 1 >= min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 60,
          child: Text('$value',
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        IconButton.outlined(
          onPressed: max == null || value + 1 <= max! ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ]);
}

/// How to split: into equal parts, or item by item.
class SplitResult {
  const SplitResult({this.parts, this.checks});
  final int? parts;
  final List<Map<String, int>>? checks;
}

class SplitDialog extends StatefulWidget {
  const SplitDialog({super.key, required this.order});
  final TableOrder order;

  @override
  State<SplitDialog> createState() => _SplitDialogState();
}

class _SplitDialogState extends State<SplitDialog> {
  int _count = 2;

  /// After a payment only equal parts are offered.
  bool _byItems = false;

  /// One entry for each unit of each item, so two of a kind can go apart.
  late final _units = [
    for (final item in widget.order.items)
      for (var i = 0; i < item.remaining; i++) item,
  ];
  late final _check = List.filled(_units.length, 0);

  List<Map<String, int>> get _checks {
    final checks = List.generate(_count, (_) => <String, int>{});
    for (var i = 0; i < _units.length; i++) {
      checks[_check[i]].update(_units[i].id, (q) => q + 1, ifAbsent: () => 1);
    }
    return checks;
  }

  @override
  Widget build(BuildContext context) {
    final valid = !_byItems || _checks.every((c) => c.isNotEmpty);
    return AlertDialog(
      title: Text(context.tr('تقسيم الحساب', 'Split the bill')),
      content: SizedBox(
        width: 440,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!widget.order.hasPayments)
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(context.tr('بالتساوي', 'Equally'))),
                ButtonSegment(value: true, label: Text(context.tr('بالأصناف', 'By items'))),
              ],
              selected: {_byItems},
              onSelectionChanged: (v) => setState(() => _byItems = v.first),
            ),
          const SizedBox(height: 12),
          Text(context.tr('عدد الشيكات', 'Number of checks'), textAlign: TextAlign.center),
          _Stepper(
            value: _count,
            min: 2,
            max: _byItems ? _units.length : null,
            onChanged: (v) => setState(() {
              _count = v.toInt();
              for (var i = 0; i < _check.length; i++) {
                if (_check[i] >= _count) _check[i] = 0;
              }
            }),
          ),
          if (_byItems)
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (var i = 0; i < _units.length; i++)
                  Row(children: [
                    Expanded(child: Text(_units[i].name)),
                    DropdownButton<int>(
                      value: _check[i],
                      items: [
                        for (var c = 0; c < _count; c++)
                          DropdownMenuItem(value: c, child: Text('${context.tr('شيك', 'Check')} ${c + 1}')),
                      ],
                      onChanged: (v) => setState(() => _check[i] = v!),
                    ),
                  ]),
              ]),
            ),
          if (!valid)
            Text(context.tr('كل شيك لازم يبقى فيه صنف', 'Every check needs an item'),
                style: const TextStyle(color: dangerColor)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(context, _byItems ? SplitResult(checks: _checks) : SplitResult(parts: _count))
              : null,
          child: Text(context.tr('تقسيم', 'Split')),
        ),
      ],
    );
  }
}

/// Picks tables: one to move to, or busy ones to merge into this one.
class PickTablesDialog extends StatefulWidget {
  const PickTablesDialog({super.key, required this.title, required this.tables, this.many = false});
  final String title;
  final List<DiningTable> tables;
  final bool many;

  @override
  State<PickTablesDialog> createState() => _PickTablesDialogState();
}

class _PickTablesDialogState extends State<PickTablesDialog> {
  final _chosen = <DiningTable>{};

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: SizedBox(
          width: 420,
          child: widget.tables.isEmpty
              ? Text(context.tr('مفيش ترابيزات مناسبة', 'No suitable tables'))
              : SingleChildScrollView(
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final t in widget.tables)
                      ChoiceChip(
                        label: Text(t.total == null ? t.number : '${t.number} · ${t.total}'),
                        selected: _chosen.contains(t),
                        onSelected: (on) => setState(() {
                          if (!widget.many) _chosen.clear();
                          on ? _chosen.add(t) : _chosen.remove(t);
                        }),
                      ),
                  ]),
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            onPressed: _chosen.isEmpty ? null : () => Navigator.pop(context, _chosen.toList()),
            child: Text(context.tr('تأكيد', 'Confirm')),
          ),
        ],
      );
}
