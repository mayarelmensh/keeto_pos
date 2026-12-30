import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/status_view.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/account_actions.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _info(IconData icon, String label, String? value) => value == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(icon, size: 20, color: mutedColor),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: mutedColor)),
            const SizedBox(width: 12),
            Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
        );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.tr('البروفايل', 'Profile'))),
        body: BlocBuilder<ProfileCubit, ProfileState>(builder: (context, state) {
          if (state.error != null) {
            return StatusView(
              icon: Icons.cloud_off_outlined,
              message: state.error!,
              action: Wrap(spacing: 8, children: [
                FilledButton(onPressed: context.read<ProfileCubit>().load, child: Text(context.tr('حاول تاني', 'Try again'))),
                OutlinedButton(onPressed: () => logout(context), child: Text(context.tr('تسجيل الخروج', 'Log out'))),
              ]),
            );
          }
          final p = state.profile;
          if (p == null) return const Center(child: CircularProgressIndicator());
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(padding: const EdgeInsets.all(16), children: [
                const Center(
                  child: CircleAvatar(radius: 42, backgroundColor: mainColor, child: Icon(Icons.person, size: 46, color: onMainColor)),
                ),
                const SizedBox(height: 10),
                Text(p.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                SectionCard(title: context.tr('بيانات الحساب', 'Account'), icon: Icons.badge_outlined, children: [
                  _info(Icons.person_outline, context.tr('اسم المستخدم', 'Username'), p.userName),
                  _info(Icons.phone_outlined, context.tr('الموبايل', 'Phone'), p.phone),
                  _info(Icons.email_outlined, context.tr('الإيميل', 'Email'), p.email),
                ]),
                SectionCard(title: context.tr('الشغل', 'Work'), icon: Icons.storefront_outlined, children: [
                  _info(Icons.restaurant, context.tr('المطعم', 'Restaurant'), p.restaurant),
                  _info(Icons.store_outlined, context.tr('الفرع', 'Branch'), p.branch),
                  _info(Icons.schedule, context.tr('الشيفت', 'Shift'), p.shiftName),
                  for (final s in p.sessions)
                    _info(Icons.point_of_sale, context.tr('سيشن مفتوحة', 'Open session'), '${s.cashPointName}  ${s.number}'),
                ]),
                if (p.shiftName != null) ...[
                  OutlinedButton.icon(
                    onPressed: () => closeShift(context),
                    icon: const Icon(Icons.lock_clock),
                    label: Text(context.tr('قفل الشيفت', 'Close shift')),
                  ),
                  const SizedBox(height: 8),
                ],
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: dangerColor, foregroundColor: onDangerColor),
                  onPressed: () => logout(context),
                  icon: const Icon(Icons.logout),
                  label: Text(context.tr('تسجيل الخروج', 'Log out')),
                ),
              ]),
            ),
          );
        }),
      );
}
