import 'package:flutter/material.dart';

import '../../../../core/lang/tr.dart';
import '../../../../core/printing/auto_printer.dart';
import '../../../../core/printing/network_printing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_card.dart';
import '../../entities/printer_settings.dart';
import '../../entities/server_printer.dart';

/// The printers the admin added: whether each is connected, and its IP when it
/// changed on the network.
class BranchPrinters extends StatefulWidget {
  const BranchPrinters({super.key, required this.printer});
  final AutoPrinter printer;

  @override
  State<BranchPrinters> createState() => _BranchPrintersState();
}

class _BranchPrintersState extends State<BranchPrinters> {
  bool? _keep;

  AutoPrinter get _auto => widget.printer;

  @override
  void initState() {
    super.initState();
    _auto.settings.loadKeepConnected().then((value) {
      if (mounted) setState(() => _keep = value);
    });
  }

  String _role(String role) => switch (role) {
        'kitchen' => context.tr('مطبخ', 'Kitchen'),
        'receipt' => context.tr('كاشير', 'Receipts'),
        _ => context.tr('كل الورق', 'Everything'),
      };

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  void _result(ServerPrinter p, bool ok) => _snack(ok
      ? '${context.tr('اتوصلت', 'Connected')}: ${p.name}'
      : '${context.tr('مش عارف أوصل للطابعة', 'Cannot reach printer')} ${p.name}');

  Future<void> _connect(ServerPrinter p) async {
    final ok = await _auto.connect(p);
    if (mounted) _result(p, ok);
  }

  Future<void> _editAddress(ServerPrinter p) async {
    var ip = p.ip, port = '${p.port}';
    final address = await showDialog<PrinterSettings>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(p.name, textAlign: TextAlign.center),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(initialValue: ip, onChanged: (v) => ip = v, decoration: const InputDecoration(labelText: 'IP')),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: port,
            onChanged: (v) => port = v,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Port'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(
            onPressed: () {
              final typed = PrinterSettings.tryParse(ip, port);
              if (typed != null) Navigator.pop(context, typed);
            },
            child: Text(context.tr('حفظ واتصال', 'Save and connect')),
          ),
        ],
      ),
    );
    if (address == null) return;
    final ok = await _auto.setAddress(p, address);
    if (mounted) _result(p, ok);
  }

  Widget _tile(ServerPrinter p, Set<String> connected) {
    final on = !p.isUsb && connected.contains(NetworkPrinting.keyOf(p.address));
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(p.isUsb ? Icons.usb : (on ? Icons.check_circle : Icons.circle_outlined),
          color: on ? successColor : mutedColor),
      title: Text('${p.name} · ${_role(p.role)}', style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(p.isUsb ? 'USB' : '${p.ip}:${p.port}${on ? ' · ${context.tr('متوصلة', 'Connected')}' : ''}'),
      trailing: p.isUsb
          ? null
          : Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  tooltip: context.tr('اتصال', 'Connect'), onPressed: () => _connect(p), icon: const Icon(Icons.link)),
              IconButton(
                  tooltip: context.tr('تعديل الـ IP', 'Edit IP'),
                  onPressed: () => _editAddress(p),
                  icon: const Icon(Icons.edit_outlined)),
            ]),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([_auto.printers, _auto.network.connected]),
        builder: (context, _) => _auto.printers.value.isEmpty
            ? const SizedBox.shrink()
            : SectionCard(icon: Icons.lan_outlined, title: context.tr('طابعات الفرع', 'Branch printers'), children: [
                for (final p in _auto.printers.value) _tile(p, _auto.network.connected.value),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('خلي الاتصال مفتوح', 'Keep connected')),
                  subtitle: Text(context.tr('اقفلها لو جهاز تاني مش قادر يطبع على نفس الطابعة',
                      'Turn off if another device cannot print to the same printer')),
                  value: _keep ?? true,
                  onChanged: _keep == null
                      ? null
                      : (value) {
                          setState(() => _keep = value);
                          _auto.setKeepConnected(value);
                        },
                ),
              ]),
      );
}
