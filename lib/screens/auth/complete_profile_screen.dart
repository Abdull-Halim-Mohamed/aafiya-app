import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'choose_goal_screen.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  String _gender = 'female';
  final _dob = TextEditingController(text: '1999-04-12');
  final _weight = TextEditingController(text: '64');
  final _height = TextEditingController(text: '168');

  @override
  void dispose() {
    _dob.dispose();
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final app = context.read<AppProvider>();
    final u = app.user;
    if (u != null) {
      await app.updateUserProfile(
        u.copyWith(
          gender: _gender,
          dateOfBirth: _dob.text.trim(),
          weightKg: double.tryParse(_weight.text) ?? 64,
          heightCm: double.tryParse(_height.text) ?? 168,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ChooseGoalScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isDark = AafiyaColors.isDark(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              const IllustrationView(
                assetPath: 'assets/illustrations/complete_profile.svg',
                height: 210,
              ),
              const SizedBox(height: 12),
              Text(
                l.t('complete_profile'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l.t('complete_profile_sub'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              // Gender selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isDark ? AafiyaColors.darkSurface : AafiyaColors.lightSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _gender,
                    isExpanded: true,
                    dropdownColor: AafiyaColors.card(context),
                    items: [
                      DropdownMenuItem(value: 'female', child: Text(l.t('female'))),
                      DropdownMenuItem(value: 'male', child: Text(l.t('male'))),
                    ],
                    onChanged: (v) => setState(() => _gender = v ?? 'female'),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AafiyaTextField(
                controller: _dob,
                hint: '${l.t('date_of_birth')} (YYYY-MM-DD)',
                icon: Icons.calendar_today_outlined,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AafiyaTextField(
                      controller: _weight,
                      hint: l.t('your_weight'),
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _UnitBadge(label: l.t('kg').toUpperCase()),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AafiyaTextField(
                      controller: _height,
                      hint: l.t('your_height'),
                      icon: Icons.height_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _UnitBadge(label: l.t('cm').toUpperCase()),
                ],
              ),
              const SizedBox(height: 30),
              GradientButton(
                text: l.t('next'),
                icon: Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitBadge extends StatelessWidget {
  final String label;
  const _UnitBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        gradient: AafiyaColors.secondaryGradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
