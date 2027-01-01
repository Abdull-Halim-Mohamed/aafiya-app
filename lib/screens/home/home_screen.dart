import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/progress_ring.dart';
import '../progress/bmi_calculator_screen.dart';
import '../sleep/sleep_tracker_screen.dart';
import '../workout/workout_detail_screen.dart';
import 'activity_tracker_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int tabIndex)? onSwitchTab;
  const HomeScreen({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final user = app.user;
    final isDark = AafiyaColors.isDark(context);
    final isAr = app.isArabic;

    final bmi = user?.bmi ?? 22.7;
    final waterL = (app.todayWaterMl / 1000).toStringAsFixed(1);
    final waterGoal = (user?.dailyWaterMlGoal ?? 3000) / 1000.0;
    final kcalGoal = user?.dailyCalorieGoal ?? 1950;
    final kcalConsumed = app.todayCaloriesConsumed;
    final kcalLeft = (kcalGoal - kcalConsumed).clamp(0, kcalGoal);
    final lastSleep = app.lastNightSleep;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AafiyaColors.primaryStart,
          onRefresh: app.refreshAllData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.t('welcome_back'),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.fullName.isNotEmpty == true ? user!.fullName : 'Amina Hassan',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
                          ),
                        ],
                      ),
                    ),
                    CircleIconBtn(
                      icon: Icons.notifications_none_rounded,
                      badge: app.unreadNotificationCount > 0,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // BMI Gradient Hero Card (signature reference element)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AafiyaColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AafiyaColors.primaryShadow(opacity: 0.30),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.t('bmi_title'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l.t(user?.bmiCategoryKey ?? 'bmi_normal'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.90),
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SmallGradientPillButton(
                              text: l.t('view_more'),
                              gradient: AafiyaColors.secondaryGradient,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const BmiCalculatorScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                        child: Center(
                          child: Container(
                            width: 78,
                            height: 78,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AafiyaColors.secondaryGradient,
                            ),
                            child: Center(
                              child: Text(
                                bmi.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Today Target Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AafiyaColors.primarySoftGradient(isDark),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l.t('today_target'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 15),
                      ),
                      SmallGradientPillButton(
                        text: l.t('check'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ActivityTrackerScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Activity Status
                Text(
                  l.t('activity_status'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16.5),
                ),
                const SizedBox(height: 12),

                // Heart Rate Line Chart Card
                AafiyaCard(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  color: isDark ? AafiyaColors.darkSurface : const Color(0xFFEEF3FF),
                  shadow: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.t('heart_rate'),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${app.heartRateAvg} ${l.t('bpm')}',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AafiyaColors.primaryStart,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              gradient: AafiyaColors.secondaryGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '3 ${l.t('mins_ago')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 82,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: false),
                            titlesData: const FlTitlesData(show: false),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: const [
                                  FlSpot(0, 68),
                                  FlSpot(1, 74),
                                  FlSpot(2, 70),
                                  FlSpot(3, 82),
                                  FlSpot(4, 72),
                                  FlSpot(5, 78),
                                  FlSpot(6, 74),
                                  FlSpot(7, 80),
                                ],
                                isCurved: true,
                                gradient: AafiyaColors.primaryGradient,
                                barWidth: 3,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  gradient: LinearGradient(
                                    colors: [
                                      AafiyaColors.primaryStart.withValues(alpha: 0.35),
                                      AafiyaColors.primaryEnd.withValues(alpha: 0.02),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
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
                const SizedBox(height: 14),

                // Two-column grid: Water Intake (tall) | Sleep + Calories
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Water Intake
                    Expanded(
                      child: AafiyaCard(
                        onTap: () => app.addWater(250),
                        child: SizedBox(
                          height: 230,
                          child: Row(
                            children: [
                              // Vertical gradient bar
                              Container(
                                width: 20,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AafiyaColors.darkSurfaceSoft
                                      : AafiyaColors.lightSurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: (app.todayWaterMl /
                                          (user?.dailyWaterMlGoal ?? 3000))
                                      .clamp(0.08, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AafiyaColors.secondaryStart,
                                          AafiyaColors.primaryStart,
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l.t('water_intake'),
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12.5,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$waterL ${l.t('liters')}',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AafiyaColors.primaryStart,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${waterGoal.toStringAsFixed(1)}L ${l.t('daily_goal')}',
                                      style: Theme.of(context).textTheme.labelSmall,
                                    ),
                                    const Spacer(),
                                    _WaterRow(time: '06:00', amount: '500ml'),
                                    _WaterRow(time: '09:30', amount: '500ml'),
                                    _WaterRow(time: '12:00', amount: '750ml'),
                                    _WaterRow(time: '15:00', amount: '500ml'),
                                    const SizedBox(height: 8),
                                    SmallGradientPillButton(
                                      text: '+250ml',
                                      height: 28,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      onPressed: () {
                                        app.addWater(250);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(l.t('add_water')),
                                            duration: const Duration(seconds: 1),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Right column: Sleep + Calories
                    Expanded(
                      child: Column(
                        children: [
                          AafiyaCard(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const SleepTrackerScreen()),
                            ),
                            child: SizedBox(
                              height: 106,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l.t('sleep'),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${(lastSleep?.durationHours ?? 8.3).toStringAsFixed(1)}h',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AafiyaColors.primaryStart,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 36,
                                    child: BarChart(
                                      BarChartData(
                                        gridData: const FlGridData(show: false),
                                        titlesData: const FlTitlesData(show: false),
                                        borderData: FlBorderData(show: false),
                                        barGroups: List.generate(
                                          7,
                                          (i) => BarChartGroupData(
                                            x: i,
                                            barRods: [
                                              BarChartRodData(
                                                toY: [5.5, 7.0, 6.0, 8.0, 7.5, 6.8, 8.3][i],
                                                width: 6,
                                                borderRadius: BorderRadius.circular(4),
                                                gradient: i.isEven
                                                    ? AafiyaColors.primaryGradient
                                                    : AafiyaColors.secondaryGradient,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          AafiyaCard(
                            onTap: () => onSwitchTab?.call(2),
                            child: SizedBox(
                              height: 110,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l.t('calories'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  Center(
                                    child: ProgressRing(
                                      size: 74,
                                      strokeWidth: 7,
                                      progress: (kcalConsumed / kcalGoal).clamp(0, 1),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '$kcalLeft',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            l.t('left'),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(fontSize: 9.5),
                                          ),
                                        ],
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
                  ],
                ),
                const SizedBox(height: 22),

                // Workout Progress Chart
                SectionHeader(
                  title: l.t('workout_progress'),
                  actionLabel: l.t('weekly'),
                  onAction: () => onSwitchTab?.call(1),
                ),
                const SizedBox(height: 10),
                AafiyaCard(
                  padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
                  child: SizedBox(
                    height: 160,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 25,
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
                                    : ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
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
                              FlSpot(0, 35),
                              FlSpot(1, 58),
                              FlSpot(2, 42),
                              FlSpot(3, 75),
                              FlSpot(4, 62),
                              FlSpot(5, 86),
                              FlSpot(6, 72),
                            ],
                            isCurved: true,
                            gradient: AafiyaColors.primaryGradient,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                          ),
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 22),
                              FlSpot(1, 38),
                              FlSpot(2, 30),
                              FlSpot(3, 52),
                              FlSpot(4, 48),
                              FlSpot(5, 64),
                              FlSpot(6, 56),
                            ],
                            isCurved: true,
                            gradient: AafiyaColors.secondaryGradient,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                // Latest Workouts
                SectionHeader(
                  title: l.t('latest_workout'),
                  actionLabel: l.t('see_more'),
                  onAction: () => onSwitchTab?.call(1),
                ),
                const SizedBox(height: 10),
                ...SampleData.workoutPlans.map((plan) {
                  return AafiyaCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkoutDetailScreen(plan: plan),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: AafiyaColors.primarySoftGradient(isDark),
                            shape: BoxShape.circle,
                          ),
                          child: IllustrationView(assetPath: plan.illustration),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.title(isAr),
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontSize: 14.5,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${plan.calories} ${l.t('kcal')} | ${plan.durationMinutes} ${l.t('minutes')}',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: plan.id == 'plan_fullbody'
                                      ? 0.72
                                      : (plan.id == 'plan_lowerbody' ? 0.45 : 0.60),
                                  minHeight: 7,
                                  backgroundColor: AafiyaColors.surface(context),
                                  valueColor: const AlwaysStoppedAnimation(
                                    AafiyaColors.primaryStart,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AafiyaColors.secondaryStart,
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
    );
  }
}

class _WaterRow extends StatelessWidget {
  final String time;
  final String amount;
  const _WaterRow({required this.time, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              gradient: AafiyaColors.secondaryGradient,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$time  •  $amount',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
