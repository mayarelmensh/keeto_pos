import 'package:flutter/material.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../delivery/entities/customer.dart';

/// Shows who a delivery goes to; tapping chooses them.
class CustomerButton extends StatelessWidget {
  const CustomerButton({super.key, required this.target, required this.onTap});

  final DeliveryTarget? target;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final target = this.target;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
      child: SizedBox(
        height: 48,
        child: Material(
        color: target?.address == null ? softColor : surfaceColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), side: BorderSide(color: lineColor)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              Icon(target == null ? Icons.person_add_alt : Icons.person, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: target == null
                    ? Text(context.tr('اختار العميل والعنوان', 'Choose customer and address'),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800))
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${target.customer.name} · ${target.customer.phone}',
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          Text(target.address?.line ?? context.tr('اختار العنوان', 'Choose an address'),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: mutedColor, fontSize: 11)),
                        ],
                      ),
              ),
            ]),
          ),
        ),
      ),
      ),
    );
  }
}
