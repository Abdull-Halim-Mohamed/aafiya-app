import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../models/workout_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final ExerciseModel exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  late int _reps;

  @override
  void initState() {
    super.initState();
    _reps = widget.exercise.reps.clamp(5, 30);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isAr = context.watch<AppProvider>().isArabic;
    final ex = widget.exercise;
    final steps = ex.steps(isAr);

    return Scaffold(
      appBar: AafiyaAppBar(title: ex.name(isAr)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modest Exercise Illustration Hero
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                gradient: AafiyaColors.primaryVerticalGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: IllustrationView(assetPath: ex.illustration, height: 175),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              ex.name(isAr),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
            ),
            const SizedBox(height: 6),
            Text(
              '${l.t(ex.difficulty)} | ${ex.calories} ${l.t('kcal')} | ${ex.equipment(isAr)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            // Target Muscles
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AafiyaColors.secondarySoftGradient(AafiyaColors.isDark(context)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.accessibility_new_rounded,
                      color: AafiyaColors.secondaryStart),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('target_muscles'),
                            style: Theme.of(context).textTheme.labelSmall),
                        Text(ex.muscle(isAr),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Step-by-step instructions timeline
            SectionHeader(title: l.t('how_to_do_it'), actionLabel: '${steps.length}'),
            const SizedBox(height: 12),
            ...List.generate(steps.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '0${i + 1}',
                        style: const TextStyle(
                          color: AafiyaColors.secondaryStart,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AafiyaColors.secondaryStart, width: 2),
                          ),
                          child: Center(
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AafiyaColors.secondaryStart,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        if (i < steps.length - 1)
                          Container(
                            width: 1.5,
                            height: 36,
                            color: AafiyaColors.secondaryStart.withValues(alpha: 0.4),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        steps[i],
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),

            // Custom repetitions slider
            Text(
              l.t('custom_repetitions'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            AafiyaCard(
              child: Column(
                children: [
                  Text(
                    '$_reps ${l.t('reps')}  •  ${(_reps * (ex.calories / ex.reps.clamp(1, 30))).round()} ${l.t('kcal')}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AafiyaColors.primaryStart,
                    ),
                  ),
                  Slider(
                    value: _reps.toDouble(),
                    min: 5,
                    max: 30,
                    divisions: 25,
                    activeColor: AafiyaColors.primaryStart,
                    onChanged: (v) => setState(() => _reps = v.round()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GradientButton(
              text: l.t('save'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${ex.name(isAr)}: $_reps ${l.t('reps')}')),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
