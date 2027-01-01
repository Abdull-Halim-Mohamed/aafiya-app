import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'complete_profile_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _accepted = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.t('terms_accept'))),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await context.read<AppProvider>().register(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CompleteProfileScreen()),
      );
    } else {
      setState(() => _error = l.t('email_exists'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text(l.t('hey_there'), style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 6),
                Text(
                  l.t('create_account'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 26),
                AafiyaTextField(
                  controller: _firstName,
                  hint: l.t('first_name'),
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l.t('field_required') : null,
                ),
                const SizedBox(height: 14),
                AafiyaTextField(
                  controller: _lastName,
                  hint: l.t('last_name'),
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l.t('field_required') : null,
                ),
                const SizedBox(height: 14),
                AafiyaTextField(
                  controller: _email,
                  hint: l.t('email'),
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return l.t('field_required');
                    if (!v.contains('@')) return l.t('invalid_email');
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                AafiyaTextField(
                  controller: _password,
                  hint: l.t('password'),
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: (v) =>
                      (v == null || v.length < 6) ? l.t('password_short') : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: _accepted,
                      activeColor: AafiyaColors.primaryStart,
                      onChanged: (v) => setState(() => _accepted = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        l.t('terms_accept'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: AafiyaColors.danger)),
                ],
                const SizedBox(height: 28),
                GradientButton(
                  text: l.t('register'),
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l.t('already_have_account'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: Text(
                        l.t('login'),
                        style: const TextStyle(
                          color: AafiyaColors.secondaryStart,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
