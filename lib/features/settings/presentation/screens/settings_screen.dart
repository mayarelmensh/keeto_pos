import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/section_card.dart';
import '../../entities/printer_settings.dart';
import '../../data/repositories/printer_repository.dart';
import '../widgets/branch_printers.dart';

/// Printer, theme and language. They are saved on this device only.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.printer});
  final PrinterRepository printer;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ip = TextEditingController();
  final _port = TextEditingController(text: '9100');
  final _kitchenIp = TextEditingController();
  final _kitchenPort = TextEditingController(text: '9100');
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    widget.printer.loadKitchen().then((printer) {
      if (!mounted) return;
      _kitchenIp.text = printer.ip;
      _kitchenPort.text = '${printer.port}';
    });
    widget.printer.load().then((printer) {
      if (!mounted) return;
      _ip.text = printer.ip;
      _port.text = '${printer.port}';
    });
  }

  @override
  void dispose() {
    _ip.dispose();
    _port.dispose();
    _kitchenIp.dispose();
    _kitchenPort.dispose();
    super.dispose();
  }

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  /// The values in the fields, or null if they are not valid.
  PrinterSettings? _values([TextEditingController? ip, TextEditingController? port]) {
    final printer = PrinterSettings.tryParse((ip ?? _ip).text, (port ?? _port).text);
    if (printer == null) _snack(context.tr('اكتب IP و Port صح', 'Enter a valid IP and port'));
    return printer;
  }

  Future<void> _save() async {
    final printer = _values();
    if (printer == null) return;
    // An empty kitchen IP means one printer does everything.
    final kitchen = _kitchenIp.text.trim().isEmpty ? const PrinterSettings() : _values(_kitchenIp, _kitchenPort);
    if (kitchen == null) return;
    await widget.printer.save(printer);
    await widget.printer.saveKitchen(kitchen);
    if (mounted) _snack(context.tr('اتحفظ', 'Saved'));
  }

  Future<void> _test([TextEditingController? ip, TextEditingController? port]) async {
    final printer = _values(ip, port);
    if (printer == null) return;
    setState(() => _testing = true);
    final ok = await widget.printer.isReachable(printer);
    if (!mounted) return;
    setState(() => _testing = false);
    _snack(ok ? context.tr('الطابعة متوصلة', 'Printer is reachable') : context.tr('مش عارف أوصل للطابعة', 'Cannot reach the printer'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('الإعدادات', 'Settings'))),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (context.read<AppDependencies>().autoPrinter case final auto?) BranchPrinters(printer: auto),
              SectionCard(icon: Icons.print_outlined, title: context.tr('طابعة الكاشير', 'Cashier printer'), children: [
                Text(context.tr('للاستخدام لو الأدمن مضافش طابعة مناسبة', 'Used when the admin added no printer for it'),
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                TextField(controller: _ip, decoration: const InputDecoration(labelText: 'IP', hintText: '192.168.1.50')),
                const SizedBox(height: 10),
                TextField(controller: _port, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Port')),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _testing ? null : () => _test(),
                      child: Text(context.tr('اختبار الاتصال', 'Test connection')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: FilledButton(onPressed: _save, child: Text(context.tr('حفظ', 'Save')))),
                ]),
              ]),
              SectionCard(icon: Icons.soup_kitchen_outlined, title: context.tr('طابعة المطبخ', 'Kitchen printer'), children: [
                Text(context.tr('سيبها فاضية لو طابعة واحدة', 'Leave empty to use one printer'),
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                TextField(controller: _kitchenIp, decoration: const InputDecoration(labelText: 'IP', hintText: '192.168.1.51')),
                const SizedBox(height: 10),
                TextField(controller: _kitchenPort, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Port')),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _testing ? null : () => _test(_kitchenIp, _kitchenPort),
                  child: Text(context.tr('اختبار الاتصال', 'Test connection')),
                ),
                const SizedBox(height: 8),
                FilledButton(onPressed: _save, child: Text(context.tr('حفظ', 'Save'))),
              ]),
              SectionCard(icon: Icons.palette_outlined, title: context.tr('الثيم', 'Theme'), children: [
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, icon: const Icon(Icons.light_mode_outlined), label: Text(context.tr('فاتح', 'Light'))),
                    ButtonSegment(value: true, icon: const Icon(Icons.dark_mode_outlined), label: Text(context.tr('غامق', 'Dark'))),
                  ],
                  selected: {appDarkTheme.value},
                  onSelectionChanged: (v) => setDarkTheme(v.first),
                ),
              ]),
              SectionCard(icon: Icons.language, title: context.tr('اللغة', 'Language'), children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {context.lang},
                  onSelectionChanged: (v) => setLocale(v.first),
                ),
              ]),
            ]),
          ),
        ),
      );
}
