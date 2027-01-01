import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import '../nutrition/meal_detail_screen.dart';
import '../workout/workout_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isAr = app.isArabic;
    final favWorkouts =
        SampleData.workoutPlans.where((p) => app.isFavorite(p.id)).toList();
    final favMeals =
        SampleData.meals.where((m) => app.isFavorite(m.id)).toList();

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('favorites')),
      body: favWorkouts.isEmpty && favMeals.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border_rounded,
              message: l.t('no_favorites'),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ...favWorkouts.map((p) => AafiyaCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => WorkoutDetailScreen(plan: p)),
                      ),
                      child: Row(
                        children: [
                          IllustrationView(assetPath: p.illustration, width: 52, height: 52),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.title(isAr), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
                                Text(p.subtitle(isAr), style: Theme.of(context).textTheme.labelSmall),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.favorite_rounded, color: AafiyaColors.danger),
                            onPressed: () => app.toggleFavorite(p.id, 'workout'),
                          ),
                        ],
                      ),
                    )),
                ...favMeals.map((m) => AafiyaCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => MealDetailScreen(meal: m)),
                      ),
                      child: Row(
                        children: [
                          IllustrationView(assetPath: m.illustration, width: 52, height: 52),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name(isAr), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
                                Text('${m.calories} ${l.t('kcal')}', style: Theme.of(context).textTheme.labelSmall),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.favorite_rounded, color: AafiyaColors.danger),
                            onPressed: () => app.toggleFavorite(m.id, 'meal'),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
    );
  }
}
