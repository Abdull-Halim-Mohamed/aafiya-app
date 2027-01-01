import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../localization/app_localizations.dart';
import '../../models/workout_model.dart';
import '../../providers/app_provider.dart';
import '../../theme/aafiya_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/progress_ring.dart';

class WorkoutPlayerScreen extends StatefulWidget {
  final WorkoutPlan plan;
  final List<ExerciseModel> exercises;

  const WorkoutPlayerScreen({
    super.key,
    required this.plan,
    required this.exercises,
  });

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  int _index = 0;
  int _secondsLeft = 30;
  bool _running = true;
  bool _completed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.exercises.first.durationSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_running || !mounted) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        _nextExercise();
      }
    });
  }

  void _nextExercise() {
    if (_index < widget.exercises.length - 1) {
      setState(() {
        _index++;
        _secondsLeft = widget.exercises[_index].durationSeconds;
      });
    } else {
      _finishWorkout();
    }
  }

  void _prevExercise() {
    if (_index > 0) {
      setState(() {
        _index--;
        _secondsLeft = widget.exercises[_index].durationSeconds;
      });
    }
  }

  Future<void> _finishWorkout() async {
    _timer?.cancel();
    final app = context.read<AppProvider>();
    await app.logWorkout(
      workoutId: widget.plan.id,
      title: widget.plan.title(app.isArabic),
      durationMinutes: widget.plan.durationMinutes,
      caloriesBurned: widget.plan.calories,
    );
    if (!mounted) return;
    setState(() {
      _running = false;
      _completed = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final isAr = context.watch<AppProvider>().isArabic;

    if (_completed) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const IllustrationView(
                  assetPath: 'assets/illustrations/welcome_success.svg',
                  height: 240,
                ),
                const SizedBox(height: 20),
                Text(
                  l.t('workout_complete'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  l.t('workout_complete_desc'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AafiyaColors.primarySoftGradient(AafiyaColors.isDark(context)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('${widget.plan.durationMinutes}m',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w800, color: AafiyaColors.primaryStart)),
                          Text(l.t('duration'), style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                      Column(
                        children: [
                          Text('${widget.plan.calories}',
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w800, color: AafiyaColors.secondaryStart)),
                          Text(l.t('kcal'), style: Theme.of(context).textTheme.labelSmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                GradientButton(
                  text: l.t('done'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final ex = widget.exercises[_index];
    final progress = 1.0 - (_secondsLeft / ex.durationSeconds.clamp(1, 999));

    return Scaffold(
      appBar: AafiyaAppBar(
        title: '${_index + 1} / ${widget.exercises.length}',
        actions: [
          TextButton(
            onPressed: _finishWorkout,
            child: Text(
              l.t('finish'),
              style: const TextStyle(color: AafiyaColors.secondaryStart, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                gradient: AafiyaColors.primaryVerticalGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Center(
                child: IllustrationView(assetPath: ex.illustration, height: 180),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              ex.name(isAr),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(ex.muscle(isAr), style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            ProgressRing(
              size: 132,
              strokeWidth: 10,
              progress: progress,
              child: Text(
                '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                CircleIconBtn(
                  icon: Icons.skip_previous_rounded,
                  onTap: _prevExercise,
                ),
                GestureDetector(
                  onTap: () => setState(() => _running = !_running),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: AafiyaColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: AafiyaColors.primaryShadow(),
                    ),
                    child: Icon(
                      _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                CircleIconBtn(
                  icon: Icons.skip_next_rounded,
                  onTap: _nextExercise,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
