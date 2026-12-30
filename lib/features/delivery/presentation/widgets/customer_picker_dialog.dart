import 'dart:async';

import 'package:flutter/material.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/delivery_repository.dart';
import '../../entities/customer.dart';
import 'customer_form_dialog.dart';

/// Finds a customer by phone or name, then one of their addresses. Returns a
/// [DeliveryTarget], or null if closed.
class CustomerPickerDialog extends StatefulWidget {
  const CustomerPickerDialog({super.key, required this.repository, this.takeaway = false});

  /// A takeaway order only needs the customer, not where they live.
  final bool takeaway;
  final DeliveryRepository repository;

  @override
  State<CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<CustomerPickerDialog> {
  Timer? _debounce;
  String _query = '';
  List<Customer> _found = const [];

  /// The chosen customer, with their addresses.
  Customer? _customer;
  String? _error;
  bool _busy = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _list();
  }

  /// Customers matching what is typed; all of them when nothing is.
  void _list() => _run(() async {
        final found = await widget.repository.search(_query);
        return () => _found = found;
      });

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Only the answer to the latest request is shown.
  Future<void> _run(Future<void Function()> Function() action) async {
    final request = ++_request;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final apply = await action();
      if (mounted && request == _request) setState(apply);
    } on Failure catch (e) {
      if (mounted && request == _request) {
        setState(() => _error = e is ServerFailure && e.reason == 'OUT_OF_ZONE'
            ? context.tr('العنوان ده بره مناطق التوصيل', 'This address is outside the delivery zones')
            : e.message);
      }
    }
    if (mounted && request == _request) setState(() => _busy = false);
  }

  void _search(String text) {
    _query = text.trim();
    _debounce?.cancel();
    if (_query.length == 1) return;
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _run(() async {
        final found = await widget.repository.search(_query);
        return () => _found = found;
      });
    });
  }

  void _open(String id) => _run(() async {
        final customer = await widget.repository.customer(id);
        return () => _customer = customer;
      });

  void _choose(Customer customer, Address address) => _run(() async {
        await widget.repository.checkAddress(address.id!);
        return () => Navigator.pop(context, DeliveryTarget(customer, address));
      });

  Future<void> _form({Customer? customer, Address? address}) async {
    final saved = await showDialog<(Customer, String?)>(
      context: context,
      builder: (_) => CustomerFormDialog(
        repository: widget.repository,
        customer: customer,
        address: address,
        phone: customer == null && RegExp(r'^\+?[0-9 ]+$').hasMatch(_query) ? _query : null,
        withAddress: !widget.takeaway,
      ),
    );
    if (saved == null || !mounted) return;
    final (result, addressId) = saved;
    if (widget.takeaway) return Navigator.pop(context, DeliveryTarget(result, null));
    setState(() => _customer = result);
    // A just written address is the one the order goes to.
    final written = result.addresses.where((a) => a.id == addressId).firstOrNull;
    if (written != null) _choose(result, written);
  }

  List<Widget> _searchView(BuildContext context) => [
        TextField(
          autofocus: true,
          onChanged: _search,
          decoration: InputDecoration(
            hintText: context.tr('رقم الموبايل أو الاسم', 'Phone or name'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        Flexible(
          child: ListView(shrinkWrap: true, children: [
            for (final c in _found)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(c.phone),
                onTap: () => widget.takeaway ? Navigator.pop(context, DeliveryTarget(c, null)) : _open(c.id),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _form(),
          icon: const Icon(Icons.person_add_alt),
          label: Text(context.tr('عميل جديد', 'New customer')),
        ),
      ];

  List<Widget> _addressView(BuildContext context, Customer customer) => [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconButton(
            tooltip: context.tr('رجوع', 'Back'),
            onPressed: () => setState(() => _customer = null),
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(customer.phone),
        ),
        Flexible(
          child: ListView(shrinkWrap: true, children: [
            if (customer.addresses.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(context.tr('مفيش عناوين', 'No addresses'), textAlign: TextAlign.center),
              ),
            for (final a in customer.addresses)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(a.line),
                  subtitle: a.landmark.isEmpty ? null : Text(a.landmark),
                  trailing: IconButton(
                    tooltip: context.tr('تعديل', 'Edit'),
                    onPressed: () => _form(customer: customer, address: a),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  ),
                  onTap: _busy ? null : () => _choose(customer, a),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _form(customer: customer),
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text(context.tr('عنوان جديد', 'New address')),
        ),
      ];

  @override
  Widget build(BuildContext context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 600),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text(widget.takeaway ? context.tr('العملاء', 'Customers') : context.tr('عميل الدليفري', 'Delivery customer'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ]),
              SizedBox(height: 4, child: _busy ? const LinearProgressIndicator() : null),
              if (_error != null) Text(_error!, style: const TextStyle(color: dangerColor)),
              const SizedBox(height: 8),
              if (_customer == null) ..._searchView(context) else ..._addressView(context, _customer!),
            ]),
          ),
        ),
      );
}
