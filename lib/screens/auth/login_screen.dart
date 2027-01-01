import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/bottom_nav_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'amina@aafiya.app');
  final _password = TextEditingController(text: '123456');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final ok = await context.read<AppProvider>().login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BottomNavShell()),
      );
    } else {
      setState(() => _error = AppLocalizations.of(context).t('login_failed'));
    }
  }

  Future<void> _demoLogin() async {
    setState(() => _loading = true);
    await context.read<AppProvider>().loginDemo();
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const BottomNavShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text(l.t('hey_there'), style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 6),
                Text(
                  l.t('welcome_back'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 30),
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
                const SizedBox(height: 15),
                AafiyaTextField(
                  controller: _password,
                  hint: l.t('password'),
                  icon: Icons.lock_outline_rounded,
                  obscure: true,
                  validator: (v) =>
                      (v == null || v.length < 6) ? l.t('password_short') : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: AafiyaColors.danger, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).isArabic
                              ? 'استخدم الحساب التجريبي: amina@aafiya.app / 123456'
                              : 'Demo account: amina@aafiya.app / 123456',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    l.t('forgot_password'),
                    style: TextStyle(
                      color: AafiyaColors.textMuted(context),
                      decoration: TextDecoration.underline,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                const SizedBox(height: 44),
                GradientButton(
                  text: l.t('login'),
                  icon: Icons.login_rounded,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 14),
                GradientButton(
                  text: l.t('continue_demo'),
                  outlined: true,
                  loading: _loading,
                  onPressed: _demoLogin,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l.t('or'),
                          style: Theme.of(context).textTheme.bodyMedium),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l.t('dont_have_account'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const RegisterScreen()),
                        );
                      },
                      child: Text(
                        l.t('register'),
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
