class ExerciseModel {
  final String id;
  final String nameEn;
  final String nameAr;
  final String muscleEn;
  final String muscleAr;
  final String category; // fullbody | lowerbody | core | upper | stretch
  final String difficulty; // beginner | intermediate | advanced
  final int sets;
  final int reps;
  final int durationSeconds;
  final int calories;
  final int restSeconds;
  final String illustration;
  final String equipmentEn;
  final String equipmentAr;
  final List<String> stepsEn;
  final List<String> stepsAr;

  const ExerciseModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.muscleEn,
    required this.muscleAr,
    required this.category,
    required this.difficulty,
    required this.sets,
    required this.reps,
    required this.durationSeconds,
    required this.calories,
    required this.restSeconds,
    required this.illustration,
    required this.equipmentEn,
    required this.equipmentAr,
    required this.stepsEn,
    required this.stepsAr,
  });

  String name(bool isAr) => isAr ? nameAr : nameEn;
  String muscle(bool isAr) => isAr ? muscleAr : muscleEn;
  String equipment(bool isAr) => isAr ? equipmentAr : equipmentEn;
  List<String> steps(bool isAr) => isAr ? stepsAr : stepsEn;
}

class WorkoutPlan {
  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final String category; // fullbody | lowerbody | core
  final String difficulty;
  final int durationMinutes;
  final int calories;
  final String illustration;
  final List<String> equipmentEn;
  final List<String> equipmentAr;
  final List<String> exerciseIds;

  const WorkoutPlan({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.calories,
    required this.illustration,
    required this.equipmentEn,
    required this.equipmentAr,
    required this.exerciseIds,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String subtitle(bool isAr) => isAr ? subtitleAr : subtitleEn;
  List<String> equipment(bool isAr) => isAr ? equipmentAr : equipmentEn;
}

class ScheduledWorkout {
  final int? id;
  final String workoutId;
  final String title;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm
  final bool completed;
  final bool reminderEnabled;

  const ScheduledWorkout({
    this.id,
    required this.workoutId,
    required this.title,
    required this.date,
    required this.time,
    this.completed = false,
    this.reminderEnabled = true,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'workout_id': workoutId,
        'title': title,
        'date': date,
        'time': time,
        'completed': completed ? 1 : 0,
        'reminder_enabled': reminderEnabled ? 1 : 0,
      };

  factory ScheduledWorkout.fromMap(Map<String, dynamic> m) => ScheduledWorkout(
        id: m['id'] as int?,
        workoutId: m['workout_id'] as String,
        title: m['title'] as String,
        date: m['date'] as String,
        time: m['time'] as String,
        completed: (m['completed'] as int? ?? 0) == 1,
        reminderEnabled: (m['reminder_enabled'] as int? ?? 1) == 1,
      );
}

class WorkoutLog {
  final int? id;
  final String workoutId;
  final String title;
  final int durationMinutes;
  final int caloriesBurned;
  final String completedAt;

  const WorkoutLog({
    this.id,
    required this.workoutId,
    required this.title,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'workout_id': workoutId,
        'title': title,
        'duration_minutes': durationMinutes,
        'calories_burned': caloriesBurned,
        'completed_at': completedAt,
      };

  factory WorkoutLog.fromMap(Map<String, dynamic> m) => WorkoutLog(
        id: m['id'] as int?,
        workoutId: m['workout_id'] as String,
        title: m['title'] as String,
        durationMinutes: (m['duration_minutes'] as num).toInt(),
        caloriesBurned: (m['calories_burned'] as num).toInt(),
        completedAt: m['completed_at'] as String,
      );
}
