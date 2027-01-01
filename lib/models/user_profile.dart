class UserProfile {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String gender; // 'male' | 'female'
  final String dateOfBirth;
  final double heightCm;
  final double weightKg;
  final String goal; // 'shape' | 'lean' | 'lose'
  final int dailyCalorieGoal;
  final int dailyStepGoal;
  final int dailyWaterMlGoal;
  final double dailySleepGoalHrs;
  final String createdAt;

  const UserProfile({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.gender = 'female',
    this.dateOfBirth = '1998-05-15',
    this.heightCm = 170,
    this.weightKg = 68,
    this.goal = 'shape',
    this.dailyCalorieGoal = 2000,
    this.dailyStepGoal = 8000,
    this.dailyWaterMlGoal = 3000,
    this.dailySleepGoalHrs = 8.0,
    this.createdAt = '',
  });

  String get fullName => '$firstName $lastName'.trim();

  int get age {
    try {
      final dob = DateTime.parse(dateOfBirth);
      final now = DateTime.now();
      int a = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        a--;
      }
      return a.clamp(12, 110);
    } catch (_) {
      return 26;
    }
  }

  double get bmi {
    final hMeters = heightCm / 100.0;
    if (hMeters <= 0) return 0;
    return weightKg / (hMeters * hMeters);
  }

  String get bmiCategoryKey {
    final b = bmi;
    if (b < 18.5) return 'bmi_under';
    if (b < 25.0) return 'bmi_normal';
    if (b < 30.0) return 'bmi_over';
    return 'bmi_obese';
  }

  UserProfile copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? gender,
    String? dateOfBirth,
    double? heightCm,
    double? weightKg,
    String? goal,
    int? dailyCalorieGoal,
    int? dailyStepGoal,
    int? dailyWaterMlGoal,
    double? dailySleepGoalHrs,
    String? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goal: goal ?? this.goal,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      dailyWaterMlGoal: dailyWaterMlGoal ?? this.dailyWaterMlGoal,
      dailySleepGoalHrs: dailySleepGoalHrs ?? this.dailySleepGoalHrs,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'gender': gender,
        'date_of_birth': dateOfBirth,
        'height_cm': heightCm,
        'weight_kg': weightKg,
        'goal': goal,
        'daily_calorie_goal': dailyCalorieGoal,
        'daily_step_goal': dailyStepGoal,
        'daily_water_ml_goal': dailyWaterMlGoal,
        'daily_sleep_goal_hrs': dailySleepGoalHrs,
        'created_at': createdAt,
      };

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        id: m['id'] as int?,
        firstName: (m['first_name'] ?? '') as String,
        lastName: (m['last_name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        gender: (m['gender'] ?? 'female') as String,
        dateOfBirth: (m['date_of_birth'] ?? '1998-05-15') as String,
        heightCm: (m['height_cm'] as num?)?.toDouble() ?? 170,
        weightKg: (m['weight_kg'] as num?)?.toDouble() ?? 68,
        goal: (m['goal'] ?? 'shape') as String,
        dailyCalorieGoal: (m['daily_calorie_goal'] as num?)?.toInt() ?? 2000,
        dailyStepGoal: (m['daily_step_goal'] as num?)?.toInt() ?? 8000,
        dailyWaterMlGoal: (m['daily_water_ml_goal'] as num?)?.toInt() ?? 3000,
        dailySleepGoalHrs:
            (m['daily_sleep_goal_hrs'] as num?)?.toDouble() ?? 8.0,
        createdAt: (m['created_at'] ?? '') as String,
      );
}
