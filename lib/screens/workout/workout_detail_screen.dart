import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../models/workout_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'exercise_detail_screen.dart';
import 'workout_player_screen.dart';
import 'workout_schedule_screen.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final WorkoutPlan plan;
  const WorkoutDetailScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isAr = app.isArabic;
    final isDark = AafiyaColors.isDark(context);
    final isFav = app.isFavorite(plan.id);
    final exercises = plan.exerciseIds
        .map((id) => SampleData.exerciseById(id))
        .whereType<ExerciseModel>()
        .toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AafiyaColors.primaryVerticalGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleIconBtn(
                      icon: Icons.chevron_left_rounded,
                      bg: Colors.white,
                      iconColor: AafiyaColors.lightTextPrimary,
                      onTap: () => Navigator.pop(context),
                    ),
                    CircleIconBtn(
                      icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      bg: Colors.white,
                      iconColor: isFav ? AafiyaColors.danger : AafiyaColors.lightTextPrimary,
                      onTap: () => app.toggleFavorite(plan.id, 'workout'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 175,
                child: IllustrationView(assetPath: plan.illustration, height: 175),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AafiyaColors.bg(context),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 16, 22, 96),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 48,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AafiyaColors.border(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.title(isAr),
                                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 20),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${plan.subtitle(isAr)} | ${plan.calories} ${l.t('kcal')}',
                                        style: Theme.of(context).textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => app.toggleFavorite(plan.id, 'workout'),
                                  icon: Icon(
                                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                    color: AafiyaColors.danger,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Schedule Shortcut
                            InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const WorkoutScheduleScreen()),
                              ),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: AafiyaColors.primarySoftGradient(isDark),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today_rounded,
                                        size: 18, color: AafiyaColors.primaryStart),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(l.t('schedule_workout'),
                                          style: Theme.of(context).textTheme.bodyLarge),
                                    ),
                                    const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Equipment
                            SectionHeader(
                              title: l.t('you_will_need'),
                              actionLabel: '${plan.equipment(isAr).length}',
                              onAction: () {},
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 46,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: plan.equipment(isAr).length,
                                separatorBuilder: (_, __) => const SizedBox(width: 10),
                                itemBuilder: (_, i) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AafiyaColors.surface(context),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_outline_rounded,
                                          size: 16, color: AafiyaColors.primaryStart),
                                      const SizedBox(width: 6),
                                      Text(plan.equipment(isAr)[i],
                                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),

                            // Exercises List
                            SectionHeader(
                              title: l.t('exercises'),
                              actionLabel: '${exercises.length}',
                              onAction: () {},
                            ),
                            const SizedBox(height: 10),
                            ...exercises.map((ex) {
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ExerciseDetailScreen(exercise: ex),
                                  ),
                                ),
                                leading: Container(
                                  width: 56,
                                  height: 56,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    gradient: AafiyaColors.primarySoftGradient(isDark),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: IllustrationView(assetPath: ex.illustration),
                                ),
                                title: Text(
                                  ex.name(isAr),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5),
                                ),
                                subtitle: Text(
                                  '${ex.sets} ${l.t('sets')} × ${ex.reps > 1 ? '${ex.reps} ${l.t('reps')}' : '${ex.durationSeconds}s'}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                              );
                            }),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 22,
                        right: 22,
                        bottom: 20,
                        child: GradientButton(
                          text: l.t('start_workout'),
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => WorkoutPlayerScreen(
                                plan: plan,
                                exercises: exercises,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
