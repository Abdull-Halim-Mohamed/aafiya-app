import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../models/wellness_models.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class ProgressTrackerScreen extends StatelessWidget {
  const ProgressTrackerScreen({super.key});

  void _showAddMeasurement(BuildContext context, AppProvider app, AppLocalizations l) {
    final wCtrl = TextEditingController(text: (app.user?.weightKg ?? 64).toStringAsFixed(1));
    final waistCtrl = TextEditingController(text: '71');
    final chestCtrl = TextEditingController(text: '92');
    final armsCtrl = TextEditingController(text: '28');
    final hipsCtrl = TextEditingController(text: '95');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AafiyaColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          20,
          22,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.t('log_measurement'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 14),
              AafiyaTextField(
                controller: wCtrl,
                hint: l.t('weight_kg'),
                icon: Icons.monitor_weight_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AafiyaTextField(
                      controller: waistCtrl,
                      hint: '${l.t('waist')} (cm)',
                      icon: Icons.straighten_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AafiyaTextField(
                      controller: chestCtrl,
                      hint: '${l.t('chest')} (cm)',
                      icon: Icons.straighten_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AafiyaTextField(
                      controller: armsCtrl,
                      hint: '${l.t('arms')} (cm)',
                      icon: Icons.straighten_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AafiyaTextField(
                      controller: hipsCtrl,
                      hint: '${l.t('hips')} (cm)',
                      icon: Icons.straighten_rounded,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GradientButton(
                text: l.t('save'),
                onPressed: () {
                  app.logMeasurement(
                    MeasurementRecord(
                      date: app.todayKey,
                      weightKg: double.tryParse(wCtrl.text) ?? 64,
                      waistCm: double.tryParse(waistCtrl.text) ?? 0,
                      chestCm: double.tryParse(chestCtrl.text) ?? 0,
                      armsCm: double.tryParse(armsCtrl.text) ?? 0,
                      hipsCm: double.tryParse(hipsCtrl.text) ?? 0,
                    ),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l.t('measurement_saved'))),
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
    final list = app.measurements;
    final latest = list.isNotEmpty ? list.last : null;

    return Scaffold(
      appBar: AafiyaAppBar(
        title: l.t('progress_tracker'),
        actions: [
          CircleIconBtn(
            icon: Icons.add_rounded,
            onTap: () => _showAddMeasurement(context, app, l),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.t('weight_history'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16.5)),
            const SizedBox(height: 10),
            AafiyaCard(
              padding: const EdgeInsets.fromLTRB(12, 18, 16, 12),
              child: SizedBox(
                height: 180,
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
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 38,
                          getTitlesWidget: (v, _) => Text(
                            '${v.toInt()}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
                          ),
                        ),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(
                          list.length,
                          (i) => FlSpot(i.toDouble(), list[i].weightKg),
                        ),
                        isCurved: true,
                        gradient: AafiyaColors.primaryGradient,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AafiyaColors.primaryStart.withValues(alpha: 0.25),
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
            const SizedBox(height: 22),

            SectionHeader(
              title: l.t('body_measurements'),
              actionLabel: l.t('add'),
              onAction: () => _showAddMeasurement(context, app, l),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.7,
              children: [
                _MeasureCard(label: l.t('waist'), value: '${latest?.waistCm.toStringAsFixed(1) ?? "71.0"} cm'),
                _MeasureCard(label: l.t('chest'), value: '${latest?.chestCm.toStringAsFixed(1) ?? "92.0"} cm'),
                _MeasureCard(label: l.t('arms'), value: '${latest?.armsCm.toStringAsFixed(1) ?? "28.5"} cm'),
                _MeasureCard(label: l.t('hips'), value: '${latest?.hipsCm.toStringAsFixed(1) ?? "94.5"} cm'),
              ],
            ),
            const SizedBox(height: 22),
            GradientButton(
              text: l.t('log_measurement'),
              icon: Icons.add_rounded,
              onPressed: () => _showAddMeasurement(context, app, l),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeasureCard extends StatelessWidget {
  final String label;
  final String value;
  const _MeasureCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AafiyaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AafiyaColors.primaryStart,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
