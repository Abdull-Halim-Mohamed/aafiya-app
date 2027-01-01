import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../models/meal_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class MealDetailScreen extends StatelessWidget {
  final MealRecipe meal;
  const MealDetailScreen({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isAr = app.isArabic;
    final isFav = app.isFavorite(meal.id);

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
                      onTap: () => app.toggleFavorite(meal.id, 'meal'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 170,
                child: IllustrationView(assetPath: meal.illustration, height: 155),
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
                        padding: const EdgeInsets.fromLTRB(22, 18, 22, 96),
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
                            Text(
                              meal.name(isAr),
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${meal.difficulty} | ${meal.prepMinutes} ${l.t('minutes')}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 18),

                            // Nutrition horizontal chips
                            Text(l.t('nutrition'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _NutriChip(label: '${meal.calories} ${l.t('kcal')}', color: AafiyaColors.primaryStart),
                                  _NutriChip(label: '${meal.proteinG.toInt()}g ${l.t('protein')}', color: AafiyaColors.secondaryStart),
                                  _NutriChip(label: '${meal.carbsG.toInt()}g ${l.t('carbs')}', color: AafiyaColors.info),
                                  _NutriChip(label: '${meal.fatG.toInt()}g ${l.t('fat')}', color: AafiyaColors.warning),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            Text(l.t('descriptions'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(meal.description(isAr), style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.55)),
                            const SizedBox(height: 20),

                            Text(l.t('ingredients'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: meal.ingredients(isAr).map((ing) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AafiyaColors.surface(context),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(ing, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 12.5)),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),

                            Text(l.t('step_by_step'), style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 10),
                            ...List.generate(meal.steps(isAr).length, (i) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        gradient: AafiyaColors.secondaryGradient,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${i + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        meal.steps(isAr)[i],
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                                      ),
                                    ),
                                  ],
                                ),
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
                          text: l.t('add_to_meal'),
                          icon: Icons.add_rounded,
                          onPressed: () async {
                            await app.logMeal(
                              mealId: meal.id,
                              name: meal.name(isAr),
                              category: meal.category,
                              calories: meal.calories,
                              proteinG: meal.proteinG,
                              carbsG: meal.carbsG,
                              fatG: meal.fatG,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l.t('meal_logged'))),
                            );
                            Navigator.pop(context);
                          },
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

class _NutriChip extends StatelessWidget {
  final String label;
  final Color color;
  const _NutriChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AafiyaColors.textPrimary(context),
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
