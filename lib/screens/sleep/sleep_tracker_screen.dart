import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class SleepTrackerScreen extends StatelessWidget {
  const SleepTrackerScreen({super.key});

  void _showAddSleepModal(BuildContext context, AppProvider app, AppLocalizations l) {
    double hours = 8.0;
    String quality = 'Great';
    showModalBottomSheet(
      context: context,
      backgroundColor: AafiyaColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.t('add_sleep_log'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  '${hours.toStringAsFixed(1)} ${l.t('hours')}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AafiyaColors.primaryStart,
                  ),
                ),
              ),
              Slider(
                value: hours,
                min: 3,
                max: 12,
                divisions: 18,
                activeColor: AafiyaColors.primaryStart,
                onChanged: (v) => setS(() => hours = v),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Great', 'Good', 'Fair', 'Low'].map((q) {
                  final active = quality == q;
                  return ChoiceChip(
                    label: Text(q),
                    selected: active,
                    selectedColor: AafiyaColors.secondaryStart,
                    labelStyle: TextStyle(color: active ? Colors.white : null),
                    onSelected: (_) => setS(() => quality = q),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              GradientButton(
                text: l.t('save'),
                onPressed: () {
                  app.logSleep(
                    bedtime: '22:30',
                    wakeTime: '06:30',
                    durationHours: hours,
                    quality: quality,
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.t('sleep_saved'))),
                  );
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
    final isDark = AafiyaColors.isDark(context);
    final records = app.sleepRecords;
    final last = app.lastNightSleep;

    return Scaffold(
      appBar: AafiyaAppBar(
        title: l.t('sleep_tracker'),
        actions: [
          CircleIconBtn(
            icon: Icons.add_rounded,
            onTap: () => _showAddSleepModal(context, app, l),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sleep Chart
            AafiyaCard(
              padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
              child: SizedBox(
                height: 165,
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
                          reservedSize: 28,
                          getTitlesWidget: (v, _) => Text(
                            '${v.toInt()}h',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    minY: 4,
                    maxY: 10,
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          records.take(7).length,
                          (i) => FlSpot(i.toDouble(), records[records.take(7).length - 1 - i].durationHours),
                        ),
                        isCurved: true,
                        gradient: AafiyaColors.primaryGradient,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AafiyaColors.primaryStart.withValues(alpha: 0.30),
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
            ),
            const SizedBox(height: 18),

            // Last Night Sleep Gradient Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AafiyaColors.primaryVerticalGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AafiyaColors.primaryShadow(opacity: 0.28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.t('last_night_sleep'),
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${(last?.durationHours ?? 8.3).toStringAsFixed(1)} ${l.t('hours')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${l.t('sleep_quality')}: ${last?.quality ?? 'Great'}',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                        ),
                      ],
                    ),
                  ),
                  const IllustrationView(
                    assetPath: 'assets/illustrations/sleep_moon.svg',
                    width: 96,
                    height: 82,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Ideal Hours of Sleep insight banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AafiyaColors.secondarySoftGradient(isDark),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.t('ideal_hours_sleep'),
                            style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text(
                          l.t('ideal_sleep_val'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AafiyaColors.secondaryStart,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SmallGradientPillButton(
                    text: l.t('add_sleep_log'),
                    gradient: AafiyaColors.secondaryGradient,
                    onPressed: () => _showAddSleepModal(context, app, l),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            SectionHeader(title: l.t('today_schedule')),
            const SizedBox(height: 10),
            ...records.take(4).map((r) => AafiyaCard(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0xFFEAF0FF),
                        child: Icon(Icons.bedtime_rounded, color: AafiyaColors.primaryStart),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l.t('bedtime')}: ${r.bedtime}  •  ${l.t('alarm')}: ${r.wakeTime}',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13.5),
                            ),
                            Text(
                              '${r.date} • ${r.durationHours.toStringAsFixed(1)}h (${r.quality})',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: r.alarmEnabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AafiyaColors.secondaryStart,
                        onChanged: (v) {
                          if (r.id != null) app.toggleSleepAlarm(r.id!, v);
                        },
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
