import 'package:flutter/material.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/delivery_repository.dart';
import '../../entities/customer.dart';

/// Adds a customer, adds an address to one, or edits them. Returns the saved
/// customer and the id of the address that was written.
///
/// There is no map, so the address is saved with a zone.
class CustomerFormDialog extends StatefulWidget {
  const CustomerFormDialog(
      {super.key, required this.repository, this.customer, this.address, this.phone, this.withAddress = true});

  /// false saves only the name and phone: a takeaway customer needs no address.
  final bool withAddress;

  final DeliveryRepository repository;
  final Customer? customer;

  /// The address to change; null adds one.
  final Address? address;

  /// Typed in the search box.
  final String? phone;

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.name);
  late final _phone = TextEditingController(text: widget.customer?.phone ?? widget.phone);
  late final _title = TextEditingController(text: widget.address?.title);
  late final _street = TextEditingController(text: widget.address?.street);
  late final _number = TextEditingController(text: widget.address?.number);
  late final _floor = TextEditingController(text: widget.address?.floor);
  late final _apartment = TextEditingController(text: widget.address?.apartment);
  late final _landmark = TextEditingController(text: widget.address?.landmark);
  late String? _zoneId = widget.address?.zoneId;
  List<Zone>? _zones;
  String? _error;
  bool _saving = false;

  /// An online customer's own details are theirs to change.
  bool get _locked => widget.customer?.hasAccount == true;

  @override
  void initState() {
    super.initState();
    if (widget.withAddress) _loadZones();
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _title, _street, _number, _floor, _apartment, _landmark]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadZones() async {
    setState(() => _error = null);
    try {
      final zones = await widget.repository.zones();
      if (mounted) setState(() => _zones = zones);
    } on Failure catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final address = Address(
      id: widget.address?.id,
      title: _title.text.trim(),
      street: _street.text.trim(),
      number: _number.text.trim(),
      floor: _floor.text.trim(),
      apartment: _apartment.text.trim(),
      landmark: _landmark.text.trim(),
      zoneId: _zoneId,
    );
    try {
      final old = widget.customer;
      final saved = old == null
          ? await widget.repository
              .create(_name.text.trim(), _phone.text.trim(), widget.withAddress ? address : null)
          : await widget.repository.update(
              old.id,
              name: _locked || _name.text.trim() == old.name ? null : _name.text.trim(),
              phone: _locked || _phone.text.trim() == old.phone ? null : _phone.text.trim(),
              address: address,
            );
      // A new address is the one that was not there before.
      final known = {for (final a in old?.addresses ?? const <Address>[]) a.id};
      final written = !widget.withAddress ? null : address.id ?? saved.addresses.where((a) => !known.contains(a.id)).lastOrNull?.id;
      if (mounted) Navigator.pop(context, (saved, written));
    } on Failure catch (e) {
      if (!mounted) return;
      final exists = e is ServerFailure && e.reason == 'PHONE_EXISTS';
      setState(() {
        _saving = false;
        _error = exists
            ? context.tr('الرقم ده مسجل لعميل تاني. ارجع ودور عليه بالرقم.',
                'This phone belongs to another customer. Go back and search for it.')
            : e.message;
      });
    }
  }

  Widget _field(TextEditingController controller, String label,
          {bool required = false, bool enabled = true, TextInputType? keyboard}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboard,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: required ? '$label *' : label),
          validator: required
              ? (v) => (v ?? '').trim().isEmpty ? context.tr('مطلوب', 'Required') : null
              : null,
        ),
      );

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.customer == null
            ? context.tr('عميل جديد', 'New customer')
            : widget.address == null
                ? context.tr('عنوان جديد', 'New address')
                : context.tr('تعديل العميل', 'Edit customer')),
        content: SizedBox(
          width: 460,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const SizedBox(height: 4),
                _field(_name, context.tr('الاسم', 'Name'), required: true, enabled: !_locked),
                _field(_phone, context.tr('الموبايل', 'Phone'),
                    required: true, enabled: !_locked, keyboard: TextInputType.phone),
                if (widget.withAddress) ...[
                _field(_title, context.tr('اسم العنوان (البيت، الشغل)', 'Address name (Home, Work)'), required: true),
                _field(_street, context.tr('الشارع', 'Street'), required: true),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _field(_number, context.tr('رقم العقار', 'Building'))),
                  const SizedBox(width: 8),
                  Expanded(child: _field(_floor, context.tr('الدور', 'Floor'))),
                  const SizedBox(width: 8),
                  Expanded(child: _field(_apartment, context.tr('الشقة', 'Flat'))),
                ]),
                _field(_landmark, context.tr('علامة مميزة', 'Landmark')),
                if (_zones == null)
                  _error == null
                      ? const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator())
                      : OutlinedButton(onPressed: _loadZones, child: Text(context.tr('حمّل المناطق', 'Load zones')))
                else
                  DropdownButtonFormField<String>(
                    initialValue: _zones!.any((z) => z.id == _zoneId) ? _zoneId : null,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: '${context.tr('المنطقة', 'Zone')} *'),
                    items: [
                      for (final z in _zones!)
                        DropdownMenuItem(value: z.id, child: Text('${z.name}  (${z.fee})')),
                    ],
                    onChanged: (v) => _zoneId = v,
                    validator: (v) => v == null ? context.tr('مطلوب', 'Required') : null,
                  ),
                ],
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(_error!, style: const TextStyle(color: dangerColor)),
                  ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('رجوع', 'Back'))),
          FilledButton(onPressed: _saving ? null : _save, child: Text(context.tr('حفظ', 'Save'))),
        ],
      );
}
