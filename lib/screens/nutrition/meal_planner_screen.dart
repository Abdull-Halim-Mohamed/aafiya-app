import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'meal_detail_screen.dart';
import 'meal_schedule_screen.dart';

class MealPlannerScreen extends StatelessWidget {
  final bool embedded;
  const MealPlannerScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isDark = AafiyaColors.isDark(context);
    final isAr = app.isArabic;

    final categories = [
      ('breakfast', l.t('breakfast'), 'assets/illustrations/meal_pancakes.svg', true),
      ('lunch', l.t('lunch'), 'assets/illustrations/meal_salad.svg', false),
      ('dinner', l.t('dinner'), 'assets/illustrations/meal_salmon.svg', true),
      ('snacks', l.t('snacks'), 'assets/illustrations/meal_smoothie.svg', false),
    ];

    return Scaffold(
      appBar: AafiyaAppBar(
        title: l.t('meal_planner'),
        showBack: !embedded,
        actions: [
          CircleIconBtn(
            icon: Icons.calendar_today_rounded,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MealScheduleScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal Nutritions Line Chart
            SectionHeader(
              title: l.t('meal_nutritions'),
              actionLabel: '${app.todayCaloriesConsumed} / ${app.user?.dailyCalorieGoal ?? 1950} ${l.t('kcal')}',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MealScheduleScreen()),
              ),
            ),
            const SizedBox(height: 10),
            AafiyaCard(
              padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
              child: SizedBox(
                height: 155,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: AafiyaColors.border(context),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 34,
                          getTitlesWidget: (v, _) => Text(
                            '${v.toInt()}%',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) {
                            final days = isAr
                                ? ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']
                                : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
                            final idx = v.toInt();
                            if (idx < 0 || idx >= days.length) return const SizedBox();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(days[idx],
                                  style: Theme.of(context).textTheme.labelSmall),
                            );
                          },
                        ),
                      ),
                    ),
                    minY: 0,
                    maxY: 100,
                    lineBarsData: [
                      LineChartBarData(
                        spots: const [
                          FlSpot(0, 48),
                          FlSpot(1, 62),
                          FlSpot(2, 55),
                          FlSpot(3, 74),
                          FlSpot(4, 68),
                          FlSpot(5, 82),
                          FlSpot(6, 70),
                        ],
                        isCurved: true,
                        gradient: AafiyaColors.primaryGradient,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Daily Meal Schedule banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                gradient: AafiyaColors.primarySoftGradient(isDark),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l.t('daily_meal_schedule'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5),
                    ),
                  ),
                  SmallGradientPillButton(
                    text: l.t('check'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MealScheduleScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Today Meals
            SectionHeader(
              title: l.t('today_meals'),
              actionLabel: l.t('see_more'),
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MealScheduleScreen()),
              ),
            ),
            const SizedBox(height: 10),
            if (app.todayMeals.isEmpty)
              EmptyStateView(icon: Icons.restaurant_outlined, message: l.t('no_meals_logged'))
            else
              ...app.todayMeals.take(3).map((m) => AafiyaCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: AafiyaColors.secondarySoftGradient(isDark),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IllustrationView(
                            assetPath: SampleData.mealById(m.mealId)?.illustration ??
                                'assets/illustrations/meal_salad.svg',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.name,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
                              Text('${m.time} • ${m.calories} ${l.t('kcal')}',
                                  style: Theme.of(context).textTheme.labelSmall),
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
            const SizedBox(height: 16),

            // Find Something to Eat horizontal cards (matches reference)
            Text(
              l.t('find_to_eat'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16.5),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 192,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) {
                  final c = categories[i];
                  final mealsInCat =
                      SampleData.meals.where((m) => m.category == c.$1).toList();
                  return Container(
                    width: 170,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: c.$4
                          ? AafiyaColors.primarySoftGradient(isDark)
                          : AafiyaColors.secondarySoftGradient(isDark),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(60),
                        bottomLeft: Radius.circular(22),
                        bottomRight: Radius.circular(22),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: IllustrationView(assetPath: c.$3, height: 74),
                        ),
                        const Spacer(),
                        Text(
                          c.$2,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                        ),
                        Text(
                          '${mealsInCat.length} ${l.t('foods_count')}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 8),
                        SmallGradientPillButton(
                          text: l.t('view_more'),
                          height: 30,
                          gradient: c.$4
                              ? AafiyaColors.primaryGradient
                              : AafiyaColors.secondaryGradient,
                          onPressed: () {
                            if (mealsInCat.isNotEmpty) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MealDetailScreen(meal: mealsInCat.first),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Popular Healthy Halal Recipes
            SectionHeader(title: l.t('popular')),
            const SizedBox(height: 10),
            ...SampleData.meals.map((meal) {
              return AafiyaCard(
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MealDetailScreen(meal: meal)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: AafiyaColors.primarySoftGradient(isDark),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IllustrationView(assetPath: meal.illustration),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meal.name(isAr),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${meal.difficulty} | ${meal.prepMinutes} ${l.t('minutes')} | ${meal.calories} ${l.t('kcal')}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AafiyaColors.primaryStart),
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
