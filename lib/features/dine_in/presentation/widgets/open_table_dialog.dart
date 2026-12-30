import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../entities/dine_in.dart';

/// Opens a free table. Returns the id of the new order.
class OpenTableDialog extends StatefulWidget {
  const OpenTableDialog({super.key, required this.hall, required this.table});
  final Hall hall;
  final DiningTable table;

  @override
  State<OpenTableDialog> createState() => _OpenTableDialogState();
}

class _OpenTableDialogState extends State<OpenTableDialog> {
  late int _guests = widget.table.fits(2) ? 2 : widget.table.capacity;
  List<Captain> _captains = const [];
  String? _captainId, _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadCaptains();
  }

  /// The captain is optional, so a failure here does not block the table.
  Future<void> _loadCaptains() async {
    try {
      final all = await context.read<AppDependencies>().dineIn.captains();
      if (mounted) setState(() => _captains = [for (final c in all) if (c.hallIds.contains(widget.hall.id)) c]);
    } on Failure {
      return;
    }
  }

  Future<void> _open() async {
    final dependencies = context.read<AppDependencies>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sessions = await dependencies.sessions.openSessions();
      final id = await dependencies.dineIn.open(
        tableId: widget.table.id,
        guests: _guests,
        captainId: _captainId,
        sessionId: sessions.firstOrNull?.id,
      );
      if (mounted) Navigator.pop(context, id);
    } on Failure catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('${context.tr('فتح ترابيزة', 'Open table')} ${widget.table.number}'),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Expanded(child: Text(context.tr('عدد الضيوف', 'Guests'))),
              IconButton.outlined(
                onPressed: _guests > 1 ? () => setState(() => _guests--) : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 44,
                child: Text('$_guests',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              IconButton.outlined(
                onPressed: widget.table.fits(_guests + 1) ? () => setState(() => _guests++) : null,
                icon: const Icon(Icons.add),
              ),
            ]),
            if (widget.table.capacity > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('${context.tr('أقصى عدد للترابيزة', 'Table seats')}: ${widget.table.capacity}',
                    style: TextStyle(color: mutedColor, fontSize: 12)),
              ),
            if (_captains.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                decoration: InputDecoration(labelText: context.tr('الكابتن (اختياري)', 'Captain (optional)')),
                items: [for (final c in _captains) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: (v) => _captainId = v,
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: const TextStyle(color: dangerColor)),
              ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(onPressed: _busy ? null : _open, child: Text(context.tr('فتح', 'Open'))),
        ],
      );
}
