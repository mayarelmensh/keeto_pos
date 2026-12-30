import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../auth/presentation/widgets/account_actions.dart';
import '../cubit/shift_cubit.dart';

class OpenShiftScreen extends StatefulWidget {
  const OpenShiftScreen({super.key});

  @override
  State<OpenShiftScreen> createState() => _OpenShiftScreenState();
}

class _OpenShiftScreenState extends State<OpenShiftScreen> {
  final _cash = TextEditingController();
  String? _cashPointId;

  /// null leaves the choice to the server.
  String? _shiftId;

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: BlocConsumer<ShiftCubit, ShiftState>(
            listener: (context, state) {
              if (state.error != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.error!), backgroundColor: dangerColor));
              }
              if (state.opened) {
                Navigator.of(context).pushReplacement(AppRouter.products());
              }
            },
            builder: (context, state) {
              if (state.loading) return const Center(child: CircularProgressIndicator());
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Card(
                      child: Padding(padding: const EdgeInsets.all(24), child: _form(context, state)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

  /// One shift; [onTap] is set when there is more than one to choose from.
  Widget _shiftTile(BuildContext context, String label, {bool selected = true, VoidCallback? onTap}) => Material(
        color: selected ? softColor : surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: onTap != null && selected ? mainColor : lineColor, width: onTap != null && selected ? 2 : 1),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Icon(onTap == null
              ? Icons.schedule
              : selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off),
          title: Text(context.tr('الشيفت', 'Shift'), style: TextStyle(color: mutedColor, fontSize: 12)),
          subtitle: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w700)),
        ),
      );

  Widget _form(BuildContext context, ShiftState state) {
    final cubit = context.read<ShiftCubit>();
    final needsShift = !cubit.hasOpenShift;
    final points = state.cashPoints;
    final pointId = _cashPointId;
    final ready = pointId != null && points.any((c) => c.id == pointId && !c.inUse);
    final shift = state.shifts.where((s) => s.id == (_shiftId ?? state.shiftId)).firstOrNull;
    final startable = [for (final s in state.shifts) if (s.canStart) s];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Center(child: IconBadge(Icons.point_of_sale, size: 64, background: mainColor, color: onMainColor)),
      const SizedBox(height: 12),
      Text(
        needsShift ? context.tr('فتح الشيفت', 'Open Shift') : context.tr('فتح سيشن', 'Open Session'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 20),
      // Two shifts may be startable at once: the cashier picks from the list.
      if (needsShift && startable.length > 1) ...[
        Text(context.tr('اختار الشيفت', 'Select the shift'), style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final s in startable)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _shiftTile(context, s.label, selected: s.id == shift?.id, onTap: () => setState(() => _shiftId = s.id)),
          ),
      ] else
        _shiftTile(context, shift?.label ?? context.tr('مفيش شيفت متاح دلوقتي', 'No shift available now')),
      const SizedBox(height: 18),
      Text(context.tr('اختر الـ POS', 'Select POS'), style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final c in points)
          ChoiceChip(
            avatar: Icon(c.inUse ? Icons.lock_outline : Icons.point_of_sale, size: 18, color: textColor),
            label: Text(c.inUse ? '${c.name} (${context.tr('مستخدم', 'in use')})' : c.name),
            selected: c.id == pointId,
            showCheckmark: false,
            padding: const EdgeInsets.all(10),
            onSelected: c.inUse ? null : (_) => setState(() => _cashPointId = c.id),
          ),
      ]),
      const SizedBox(height: 18),
      TextField(
        controller: _cash,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: context.tr('رصيد الافتتاح', 'Opening cash'),
          prefixIcon: const Icon(Icons.payments_outlined),
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        onPressed:
            ready ? () => cubit.open(cashPointId: pointId, cash: _cash.text.trim(), shiftId: _shiftId) : null,
        child: Text(context.tr('فتح', 'Open'), style: const TextStyle(fontSize: 18)),
      ),
      const SizedBox(height: 4),
      TextButton.icon(
        onPressed: cubit.load,
        icon: const Icon(Icons.refresh, size: 18),
        label: Text(context.tr('تحديث', 'Refresh')),
      ),
      const Divider(height: 24),
      if (cubit.hasOpenShift) ...[
        OutlinedButton.icon(
          onPressed: () => closeShift(context),
          icon: const Icon(Icons.lock_clock),
          label: Text(context.tr('قفل الشيفت', 'Close shift')),
        ),
        const SizedBox(height: 8),
      ],
      TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: dangerColor),
        onPressed: () => logout(context),
        icon: const Icon(Icons.logout),
        label: Text(context.tr('تسجيل الخروج', 'Log out')),
      ),
    ]);
  }
}
