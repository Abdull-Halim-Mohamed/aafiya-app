import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class MealScheduleScreen extends StatelessWidget {
  const MealScheduleScreen({super.key});

  void _showAddCustomMeal(BuildContext context, AppProvider app, AppLocalizations l) {
    final nameCtrl = TextEditingController();
    final calCtrl = TextEditingController(text: '250');
    String cat = 'lunch';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AafiyaColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            20,
            22,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.t('custom_food'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              AafiyaTextField(
                controller: nameCtrl,
                hint: l.t('food_name'),
                icon: Icons.fastfood_outlined,
              ),
              const SizedBox(height: 12),
              AafiyaTextField(
                controller: calCtrl,
                hint: l.t('kcal'),
                icon: Icons.local_fire_department_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['breakfast', 'lunch', 'dinner', 'snacks'].map((c) {
                  final active = cat == c;
                  return ChoiceChip(
                    label: Text(l.t(c)),
                    selected: active,
                    selectedColor: AafiyaColors.primaryStart,
                    labelStyle: TextStyle(color: active ? Colors.white : null),
                    onSelected: (_) => setS(() => cat = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              GradientButton(
                text: l.t('save'),
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final kcal = int.tryParse(calCtrl.text) ?? 200;
                  app.logMeal(
                    mealId: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    category: cat,
                    calories: kcal,
                    proteinG: (kcal * 0.25 / 4).roundToDouble(),
                    carbsG: (kcal * 0.45 / 4).roundToDouble(),
                    fatG: (kcal * 0.30 / 9).roundToDouble(),
                  );
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final calGoal = app.user?.dailyCalorieGoal ?? 1950;

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('meal_schedule')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () => _showAddCustomMeal(context, app, l),
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            gradient: AafiyaColors.secondaryGradient,
            shape: BoxShape.circle,
            boxShadow: AafiyaColors.primaryShadow(opacity: 0.30),
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Daily Macro Progress Bars
            AafiyaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('nutrition'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 14),
                  _MacroBar(
                    label: l.t('calories'),
                    value: '${app.todayCaloriesConsumed} / $calGoal ${l.t('kcal')}',
                    progress: app.todayCaloriesConsumed / calGoal,
                    color: AafiyaColors.primaryStart,
                  ),
                  _MacroBar(
                    label: l.t('protein'),
                    value: '${app.todayProteinG.toInt()}g / 120g',
                    progress: app.todayProteinG / 120,
                    color: AafiyaColors.secondaryStart,
                  ),
                  _MacroBar(
                    label: l.t('carbs'),
                    value: '${app.todayCarbsG.toInt()}g / 220g',
                    progress: app.todayCarbsG / 220,
                    color: AafiyaColors.info,
                  ),
                  _MacroBar(
                    label: l.t('fat'),
                    value: '${app.todayFatG.toInt()}g / 65g',
                    progress: app.todayFatG / 65,
                    color: AafiyaColors.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Categorized Meals
            ...['breakfast', 'lunch', 'dinner', 'snacks'].map((cat) {
              final list = app.todayMeals.where((m) => m.category == cat).toList();
              final catCals = list.fold(0, (s, e) => s + e.calories);
              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: l.t(cat),
                      actionLabel: '$catCals ${l.t('kcal')}',
                      onAction: () => _showAddCustomMeal(context, app, l),
                    ),
                    const SizedBox(height: 8),
                    if (list.isEmpty)
                      Text(l.t('no_meals_logged'),
                          style: Theme.of(context).textTheme.labelSmall)
                    else
                      ...list.map((m) => AafiyaCard(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.name,
                                          style: Theme.of(context).textTheme.bodyLarge),
                                      Text(
                                        '${m.time} • ${m.calories} ${l.t('kcal')}',
                                        style: Theme.of(context).textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 19),
                                  color: AafiyaColors.textMuted(context),
                                  onPressed: () {
                                    if (m.id != null) app.deleteMealLog(m.id!);
                                  },
                                ),
                              ],
                            ),
                          )),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const _MacroBar({
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13)),
              Text(value, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AafiyaColors.surface(context),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}
