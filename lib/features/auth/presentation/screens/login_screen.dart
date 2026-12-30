import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_view.dart';
import '../widgets/login_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: const Card(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Center(child: IconBadge(Icons.point_of_sale, size: 76, background: mainColor, color: onMainColor)),
                      SizedBox(height: 14),
                      Text('Keeto POS',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                      SizedBox(height: 4),
                      LoginForm(),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
