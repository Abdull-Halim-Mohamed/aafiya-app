import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/sample_data.dart';
import '../../localization/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';

class WorkoutScheduleScreen extends StatefulWidget {
  const WorkoutScheduleScreen({super.key});

  @override
  State<WorkoutScheduleScreen> createState() => _WorkoutScheduleScreenState();
}

class _WorkoutScheduleScreenState extends State<WorkoutScheduleScreen> {
  int _selectedOffset = 0;

  String _dateStr(int offset) {
    final d = DateTime.now().add(Duration(days: offset));
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  void _showAddSheet(BuildContext context, AppProvider app, AppLocalizations l) {
    String selectedPlanId = SampleData.workoutPlans.first.id;
    String selectedTime = '08:00';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AafiyaColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.t('add_schedule'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Text(l.t('choose_workout'), style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: selectedPlanId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AafiyaColors.surface(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: SampleData.workoutPlans
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.title(app.isArabic)),
                        ))
                    .toList(),
                onChanged: (v) => setS(() => selectedPlanId = v ?? selectedPlanId),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: ['07:00', '09:00', '14:00', '17:30', '20:00'].map((t) {
                  final active = selectedTime == t;
                  return ChoiceChip(
                    label: Text(t),
                    selected: active,
                    selectedColor: AafiyaColors.primaryStart,
                    labelStyle: TextStyle(color: active ? Colors.white : null),
                    onSelected: (_) => setS(() => selectedTime = t),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              GradientButton(
                text: l.t('save'),
                onPressed: () {
                  final plan = SampleData.planById(selectedPlanId)!;
                  app.scheduleWorkout(
                    workoutId: plan.id,
                    title: plan.title(app.isArabic),
                    date: _dateStr(_selectedOffset),
                    time: selectedTime,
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
    final activeDate = _dateStr(_selectedOffset);
    final items =
        app.scheduledWorkouts.where((w) => w.date == activeDate).toList();

    return Scaffold(
      appBar: AafiyaAppBar(title: l.t('workout_schedule')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.transparent,
        elevation: 0,
        onPressed: () => _showAddSheet(context, app, l),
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
      body: Column(
        children: [
          // Horizontal date strip
          SizedBox(
            height: 86,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: 7,
              itemBuilder: (_, i) {
                final d = DateTime.now().add(Duration(days: i));
                final active = i == _selectedOffset;
                final names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedOffset = i),
                  child: Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      gradient: active ? AafiyaColors.primaryGradient : null,
                      color: active ? null : AafiyaColors.surface(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          names[d.weekday - 1],
                          style: TextStyle(
                            color: active ? Colors.white : AafiyaColors.textSecondary(context),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            color: active ? Colors.white : AafiyaColors.textPrimary(context),
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.event_available_rounded,
                    message: l.t('no_scheduled_workouts'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final sw = items[i];
                      return AafiyaCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: AafiyaColors.secondaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                sw.time,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                sw.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      decoration: sw.completed
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                              ),
                            ),
                            Checkbox(
                              value: sw.completed,
                              activeColor: AafiyaColors.primaryStart,
                              onChanged: (v) {
                                if (sw.id != null) {
                                  app.toggleWorkoutCompleted(sw.id!, v ?? false);
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                              color: AafiyaColors.textMuted(context),
                              onPressed: () {
                                if (sw.id != null) app.deleteScheduledWorkout(sw.id!);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
