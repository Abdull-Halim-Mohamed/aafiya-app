import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  late double _weight;
  late double _height;
  late int _age;

  @override
  void initState() {
    super.initState();
    final u = context.read<AppProvider>().user;
    _weight = u?.weightKg ?? 64;
    _height = u?.heightCm ?? 168;
    _age = u?.age ?? 26;
  }

  double get _bmi {
    final hm = _height / 100;
    return hm > 0 ? _weight / (hm * hm) : 0;
  }

  String get _catKey {
    final b = _bmi;
    if (b < 18.5) return 'bmi_under';
    if (b < 25) return 'bmi_normal';
    if (b < 30) return 'bmi_over';
    return 'bmi_obese';
  }

  double get _bodyFatEst => (1.20 * _bmi + 0.23 * _age - 5.4).clamp(5, 50);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.read<AppProvider>();

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('bmi_calculator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AafiyaColors.primaryVerticalGradient,
                borderRadius: BorderRadius.circular(26),
                boxShadow: AafiyaColors.primaryShadow(opacity: 0.30),
              ),
              child: Column(
                children: [
                  Text(
                    l.t('bmi_title'),
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _bmi.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    l.t(_catKey),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      l.t('healthy_range'),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${l.t('body_fat_est')}: ${_bodyFatEst.toStringAsFixed(1)}%',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SliderCard(
              label: l.t('weight_kg'),
              valueText: '${_weight.toStringAsFixed(1)} ${l.t('kg')}',
              value: _weight,
              min: 35,
              max: 160,
              onChanged: (v) => setState(() => _weight = v),
            ),
            const SizedBox(height: 14),
            _SliderCard(
              label: l.t('height_cm'),
              valueText: '${_height.toStringAsFixed(0)} ${l.t('cm')}',
              value: _height,
              min: 130,
              max: 215,
              onChanged: (v) => setState(() => _height = v),
            ),
            const SizedBox(height: 14),
            _SliderCard(
              label: l.t('age'),
              valueText: '$_age ${l.t('yo')}',
              value: _age.toDouble(),
              min: 12,
              max: 95,
              onChanged: (v) => setState(() => _age = v.round()),
            ),
            const SizedBox(height: 26),
            GradientButton(
              text: l.t('save'),
              onPressed: () async {
                final u = app.user;
                if (u != null) {
                  await app.updateUserProfile(
                    u.copyWith(weightKg: _weight, heightCm: _height),
                  );
                }
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l.t('profile_updated'))),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderCard extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderCard({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AafiyaCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
              Text(
                valueText,
                style: const TextStyle(
                  color: AafiyaColors.primaryStart,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            activeColor: AafiyaColors.primaryStart,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
