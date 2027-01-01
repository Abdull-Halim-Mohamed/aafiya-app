import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class ActivityTrackerScreen extends StatelessWidget {
  const ActivityTrackerScreen({super.key});

  void _showAddStepsDialog(BuildContext context, AppProvider app, AppLocalizations l) {
    final ctrl = TextEditingController(text: '1000');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.t('add_steps')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: l.t('steps_count'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              final s = int.tryParse(ctrl.text) ?? 0;
              if (s > 0) app.addSteps(s);
              Navigator.pop(context);
            },
            child: Text(l.t('add')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final app = context.watch<AppProvider>();
    final isDark = AafiyaColors.isDark(context);
    final isAr = app.isArabic;
    final stats = app.weeklyStats;

    return Scaffold(
      appBar: AafiyaAppBar(
        title: l.t('activity_tracker'),
        actions: [
          CircleIconBtn(
            icon: Icons.add_rounded,
            onTap: () => _showAddStepsDialog(context, app, l),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today Target Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AafiyaColors.primarySoftGradient(isDark),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l.t('today_target'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      GestureDetector(
                        onTap: () => _showAddStepsDialog(context, app, l),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: AafiyaColors.primaryGradient,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(Icons.add, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _TargetBox(
                          icon: Icons.water_drop_rounded,
                          iconColor: AafiyaColors.primaryStart,
                          value: '${(app.todayWaterMl / 1000).toStringAsFixed(1)}L',
                          label: l.t('water_intake_lbl'),
                          onTap: () => app.addWater(250),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TargetBox(
                          icon: Icons.directions_walk_rounded,
                          iconColor: AafiyaColors.secondaryStart,
                          value: '${app.todaySteps}',
                          label: l.t('foot_steps'),
                          onTap: () => _showAddStepsDialog(context, app, l),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Transparent sensor status note
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AafiyaColors.surface(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 18, color: AafiyaColors.primaryStart),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.t('sensor_manual_note'),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Activity Progress Bar Chart
            SectionHeader(
              title: l.t('activity_progress'),
              actionLabel: l.t('weekly'),
              onAction: () {},
            ),
            const SizedBox(height: 12),
            AafiyaCard(
              padding: const EdgeInsets.fromLTRB(14, 22, 14, 14),
              child: SizedBox(
                height: 190,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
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
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                days[idx],
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    maxY: 10000,
                    barGroups: List.generate(7, (i) {
                      final steps = i < stats.length
                          ? (stats[i]['steps'] as num?)?.toDouble() ?? 3000
                          : 3500.0;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: steps.clamp(400, 10000),
                            width: 22,
                            borderRadius: BorderRadius.circular(12),
                            gradient: i.isEven
                                ? AafiyaColors.primaryGradient
                                : AafiyaColors.secondaryGradient,
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: 10000,
                              color: isDark
                                  ? AafiyaColors.darkSurfaceSoft
                                  : AafiyaColors.lightSurface,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick log buttons
            Row(
              children: [
                Expanded(
                  child: GradientButton(
                    height: 48,
                    text: l.t('add_water'),
                    icon: Icons.water_drop_outlined,
                    onPressed: () => app.addWater(250),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GradientButton(
                    height: 48,
                    gradient: AafiyaColors.secondaryGradient,
                    text: l.t('add_steps'),
                    icon: Icons.directions_walk_rounded,
                    onPressed: () => _showAddStepsDialog(context, app, l),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Latest Activity
            SectionHeader(title: l.t('latest_activity')),
            const SizedBox(height: 10),
            AafiyaCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFEAF0FF),
                    child: Icon(Icons.water_drop_rounded, color: AafiyaColors.primaryStart),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('water_intake'),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
                        Text('${app.todayWaterMl} ${l.t('ml')} • ${l.t('today')}',
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            AafiyaCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFF6EAFF),
                    child: Icon(Icons.local_fire_department_rounded,
                        color: AafiyaColors.secondaryStart),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('calories_burned'),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14.5)),
                        Text('${app.todayCaloriesBurned} ${l.t('kcal')} • ${l.t('today')}',
                            style: Theme.of(context).textTheme.labelSmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _TargetBox({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AafiyaColors.card(context),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: iconColor,
                    ),
                  ),
                  Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
