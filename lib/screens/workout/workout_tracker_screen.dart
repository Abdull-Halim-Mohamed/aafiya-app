import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import 'workout_detail_screen.dart';
import 'workout_schedule_screen.dart';
import 'exercise_library_screen.dart';

class WorkoutTrackerScreen extends StatelessWidget {
  final bool embedded;
  const WorkoutTrackerScreen({super.key, this.embedded = false});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isDark = AafiyaColors.isDark(context);
    final isAr = app.isArabic;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AafiyaColors.primaryVerticalGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    embedded
                        ? const SizedBox(width: 40)
                        : CircleIconBtn(
                            icon: Icons.chevron_left_rounded,
                            bg: Colors.white,
                            iconColor: AafiyaColors.lightTextPrimary,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                    Text(
                      l.t('workout_tracker'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    CircleIconBtn(
                      icon: Icons.search_rounded,
                      bg: Colors.white.withValues(alpha: 0.9),
                      iconColor: AafiyaColors.lightTextPrimary,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ExerciseLibraryScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // White Line Chart on Periwinkle Hero (matches reference)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 20, 16),
                child: SizedBox(
                  height: 145,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 25,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: Colors.white.withValues(alpha: 0.25),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 34,
                            getTitlesWidget: (v, _) => Text(
                              '${v.toInt()}%',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 10,
                              ),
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
                                child: Text(
                                  days[idx],
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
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
                            FlSpot(0, 32),
                            FlSpot(1, 56),
                            FlSpot(2, 44),
                            FlSpot(3, 76),
                            FlSpot(4, 65),
                            FlSpot(5, 88),
                            FlSpot(6, 70),
                          ],
                          isCurved: true,
                          color: Colors.white,
                          barWidth: 2.8,
                          dotData: const FlDotData(show: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Rounded Sheet Body
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AafiyaColors.bg(context),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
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
                        // Daily Workout Schedule Banner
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
                                  l.t('daily_workout_schedule'),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5),
                                ),
                              ),
                              SmallGradientPillButton(
                                text: l.t('check'),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const WorkoutScheduleScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        // Upcoming Workout
                        SectionHeader(
                          title: l.t('upcoming_workout'),
                          actionLabel: l.t('see_more'),
                          onAction: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WorkoutScheduleScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...app.scheduledWorkouts.take(3).map((sw) {
                          return AafiyaCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    gradient: AafiyaColors.primarySoftGradient(isDark),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IllustrationView(
                                    assetPath: SampleData.planById(sw.workoutId)?.illustration ??
                                        'assets/illustrations/workout_fullbody.svg',
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        sw.title,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                                      ),
                                      Text(
                                        '${sw.date} • ${sw.time}',
                                        style: Theme.of(context).textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: sw.reminderEnabled,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: AafiyaColors.secondaryStart,
                                  onChanged: (v) {
                                    if (sw.id != null) app.toggleWorkoutReminder(sw.id!, v);
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 14),

                        // What Do You Want to Train?
                        SectionHeader(
                          title: l.t('what_to_train'),
                          actionLabel: l.t('exercise_library'),
                          onAction: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ExerciseLibraryScreen(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...SampleData.workoutPlans.map((plan) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: AafiyaColors.primarySoftGradient(isDark),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        plan.title(isAr),
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        plan.subtitle(isAr),
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontSize: 12.5,
                                            ),
                                      ),
                                      const SizedBox(height: 14),
                                      ElevatedButton(
                                        onPressed: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => WorkoutDetailScreen(plan: plan),
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AafiyaColors.card(context),
                                          foregroundColor: AafiyaColors.primaryStart,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 8,
                                          ),
                                        ),
                                        child: Text(
                                          l.t('view_more'),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                IllustrationView(
                                  assetPath: plan.illustration,
                                  width: 96,
                                  height: 96,
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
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
