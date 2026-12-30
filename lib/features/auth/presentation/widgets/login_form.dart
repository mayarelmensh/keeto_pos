import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/lang/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/login_cubit.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _snack(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  void _submit() {
    if (_username.text.isEmpty || _password.text.isEmpty) {
      _snack(AppLocalizations.of(context)!.pleaseFillTheFields);
      return;
    }
    context.read<LoginCubit>().login(_username.text.trim(), _password.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginFailure) _snack(state.message);
        if (state is LoginSuccess) {
          Navigator.of(context).pushReplacement(AppRouter.openShift(hasOpenShift: state.session.hasOpenShift));
        }
      },
      builder: (context, state) {
        final loading = state is LoginLoading;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(tr.welcomeBack, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: mutedColor)),
          const SizedBox(height: 28),
          TextField(
            controller: _username,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: tr.username, prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            obscureText: _obscure,
            onSubmitted: (_) => loading ? null : _submit(),
            decoration: InputDecoration(
              labelText: tr.password,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: loading ? null : _submit,
            child: loading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: onMainColor, strokeWidth: 3))
                : Text(tr.login, style: const TextStyle(fontSize: 18)),
          ),
        ]);
      },
    );
  }
}
