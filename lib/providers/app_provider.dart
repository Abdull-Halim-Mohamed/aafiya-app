import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/sample_data.dart';
import '../models/user_profile.dart';
import '../models/workout_model.dart';
import '../models/meal_model.dart';
import '../models/wellness_models.dart';
import '../services/database_service.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  bool _initialized = false;
  bool get initialized => _initialized;

  bool _seenOnboarding = false;
  bool get seenOnboarding => _seenOnboarding;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Locale _locale = const Locale('en');
  Locale get locale => _locale;
  bool get isArabic => _locale.languageCode == 'ar';

  UserProfile? _user;
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;

  bool _popupNotifications = true;
  bool get popupNotifications => _popupNotifications;

  bool _waterReminder = true;
  bool get waterReminder => _waterReminder;

  bool _workoutReminder = true;
  bool get workoutReminder => _workoutReminder;

  bool _sleepReminder = true;
  bool get sleepReminder => _sleepReminder;

  // Dynamic data
  int _todaySteps = 0;
  int get todaySteps => _todaySteps;

  int _todayWaterMl = 0;
  int get todayWaterMl => _todayWaterMl;

  int _todayCaloriesBurned = 0;
  int get todayCaloriesBurned => _todayCaloriesBurned;

  int _heartRateAvg = 74;
  int get heartRateAvg => _heartRateAvg;

  List<Map<String, dynamic>> _weeklyStats = [];
  List<Map<String, dynamic>> get weeklyStats => _weeklyStats;

  List<WorkoutLog> _workoutLogs = [];
  List<WorkoutLog> get workoutLogs => _workoutLogs;

  List<ScheduledWorkout> _scheduledWorkouts = [];
  List<ScheduledWorkout> get scheduledWorkouts => _scheduledWorkouts;

  List<MealLog> _todayMeals = [];
  List<MealLog> get todayMeals => _todayMeals;

  List<SleepRecord> _sleepRecords = [];
  List<SleepRecord> get sleepRecords => _sleepRecords;

  List<MeasurementRecord> _measurements = [];
  List<MeasurementRecord> get measurements => _measurements;

  List<NotificationItem> _notifications = [];
  List<NotificationItem> get notifications => _notifications;

  Set<String> _favorites = {};
  Set<String> get favorites => _favorites;

  final Set<String> _joinedChallenges = {'ch_walk_7'};
  Set<String> get joinedChallenges => _joinedChallenges;

  String get todayKey {
    final d = DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get todayCaloriesConsumed =>
      _todayMeals.fold(0, (sum, m) => sum + m.calories);

  double get todayProteinG =>
      _todayMeals.fold(0.0, (sum, m) => sum + m.proteinG);

  double get todayCarbsG =>
      _todayMeals.fold(0.0, (sum, m) => sum + m.carbsG);

  double get todayFatG => _todayMeals.fold(0.0, (sum, m) => sum + m.fatG);

  SleepRecord? get lastNightSleep =>
      _sleepRecords.isNotEmpty ? _sleepRecords.first : null;

  List<AchievementItem> get achievements => SampleData.defaultAchievements(
        workoutsDone: _workoutLogs.length,
        waterMl: _todayWaterMl,
        steps: _todaySteps,
        mealsLogged: _todayMeals.length,
        sleepLogs: _sleepRecords.length,
      );

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
    final dark = prefs.getBool('dark_mode') ?? false;
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    final lang = prefs.getString('lang') ?? 'en';
    _locale = Locale(lang);
    _popupNotifications = prefs.getBool('popup_notif') ?? true;
    _waterReminder = prefs.getBool('water_rem') ?? true;
    _workoutReminder = prefs.getBool('workout_rem') ?? true;
    _sleepReminder = prefs.getBool('sleep_rem') ?? true;

    final userId = prefs.getInt('session_user_id');
    await _db.database; // ensure initialized & seeded
    if (userId != null) {
      _user = await _db.getUserById(userId);
    }

    await refreshAllData();
    _initialized = true;
    notifyListeners();
  }

  Future<void> refreshAllData() async {
    final stat = await _db.getDailyStat(todayKey);
    _todaySteps = (stat['steps'] as num?)?.toInt() ?? 0;
    _todayWaterMl = (stat['water_ml'] as num?)?.toInt() ?? 0;
    _todayCaloriesBurned = (stat['calories_burned'] as num?)?.toInt() ?? 0;
    _heartRateAvg = (stat['heart_rate_avg'] as num?)?.toInt() ?? 74;

    _weeklyStats = await _db.getWeeklyStats();
    _workoutLogs = await _db.getWorkoutLogs();
    _scheduledWorkouts = await _db.getScheduledWorkouts();
    _todayMeals = await _db.getMealLogsByDate(todayKey);
    _sleepRecords = await _db.getSleepRecords();
    _measurements = await _db.getMeasurements();
    _notifications = await _db.getNotifications();
    _favorites = await _db.getFavorites();
    notifyListeners();
  }

  // --- Preferences ---
  Future<void> completeOnboarding() async {
    _seenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    notifyListeners();
  }

  Future<void> setLocale(String languageCode) async {
    _locale = Locale(languageCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', languageCode);
    notifyListeners();
  }

  Future<void> setPopupNotifications(bool value) async {
    _popupNotifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('popup_notif', value);
    notifyListeners();
  }

  Future<void> setReminder(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (key == 'water') {
      _waterReminder = value;
      await prefs.setBool('water_rem', value);
    } else if (key == 'workout') {
      _workoutReminder = value;
      await prefs.setBool('workout_rem', value);
    } else if (key == 'sleep') {
      _sleepReminder = value;
      await prefs.setBool('sleep_rem', value);
    }
    notifyListeners();
  }

  // --- Auth ---
  Future<bool> login(String email, String password) async {
    final u = await _db.login(email, password);
    if (u == null) return false;
    _user = u;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_user_id', u.id!);
    await refreshAllData();
    return true;
  }

  Future<bool> loginDemo() async {
    final u = await _db.getFirstUser();
    if (u == null) return false;
    _user = u;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_user_id', u.id!);
    await refreshAllData();
    return true;
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final profile = UserProfile(
      firstName: firstName,
      lastName: lastName,
      email: email,
    );
    final created = await _db.register(profile, password);
    if (created == null) return false;
    _user = created;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('session_user_id', created.id!);
    await refreshAllData();
    return true;
  }

  Future<void> updateUserProfile(UserProfile updated) async {
    await _db.updateUser(updated);
    _user = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('session_user_id');
    notifyListeners();
  }

  // --- Activity ---
  Future<void> addWater(int ml) async {
    _todayWaterMl = (_todayWaterMl + ml).clamp(0, 10000);
    await _db.upsertDailyStat({
      'date': todayKey,
      'steps': _todaySteps,
      'water_ml': _todayWaterMl,
      'calories_burned': _todayCaloriesBurned,
      'heart_rate_avg': _heartRateAvg,
    });
    _weeklyStats = await _db.getWeeklyStats();
    notifyListeners();
  }

  Future<void> addSteps(int steps) async {
    _todaySteps = (_todaySteps + steps).clamp(0, 100000);
    final extraKcal = (steps * 0.04).round();
    _todayCaloriesBurned += extraKcal;
    await _db.upsertDailyStat({
      'date': todayKey,
      'steps': _todaySteps,
      'water_ml': _todayWaterMl,
      'calories_burned': _todayCaloriesBurned,
      'heart_rate_avg': _heartRateAvg,
    });
    _weeklyStats = await _db.getWeeklyStats();
    notifyListeners();
  }

  // --- Workouts ---
  Future<void> logWorkout({
    required String workoutId,
    required String title,
    required int durationMinutes,
    required int caloriesBurned,
  }) async {
    final now = DateTime.now();
    final stamp =
        '$todayKey ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    await _db.insertWorkoutLog(WorkoutLog(
      workoutId: workoutId,
      title: title,
      durationMinutes: durationMinutes,
      caloriesBurned: caloriesBurned,
      completedAt: stamp,
    ));
    _todayCaloriesBurned += caloriesBurned;
    await _db.upsertDailyStat({
      'date': todayKey,
      'steps': _todaySteps,
      'water_ml': _todayWaterMl,
      'calories_burned': _todayCaloriesBurned,
      'heart_rate_avg': _heartRateAvg,
    });
    await _db.insertNotification(NotificationItem(
      titleEn: 'Workout completed: $title (+$caloriesBurned kcal)',
      titleAr: 'اكتمل التمرين: $title (+$caloriesBurned سعرة)',
      timeLabel: 'Just now',
      iconType: 'workout',
    ));
    await refreshAllData();
  }

  Future<void> scheduleWorkout({
    required String workoutId,
    required String title,
    required String date,
    required String time,
  }) async {
    await _db.insertScheduledWorkout(ScheduledWorkout(
      workoutId: workoutId,
      title: title,
      date: date,
      time: time,
    ));
    _scheduledWorkouts = await _db.getScheduledWorkouts();
    notifyListeners();
  }

  Future<void> toggleWorkoutReminder(int id, bool val) async {
    await _db.toggleScheduledWorkoutReminder(id, val);
    _scheduledWorkouts = await _db.getScheduledWorkouts();
    notifyListeners();
  }

  Future<void> toggleWorkoutCompleted(int id, bool val) async {
    await _db.toggleScheduledWorkoutCompleted(id, val);
    _scheduledWorkouts = await _db.getScheduledWorkouts();
    notifyListeners();
  }

  Future<void> deleteScheduledWorkout(int id) async {
    await _db.deleteScheduledWorkout(id);
    _scheduledWorkouts = await _db.getScheduledWorkouts();
    notifyListeners();
  }

  // --- Meals ---
  Future<void> logMeal({
    required String mealId,
    required String name,
    required String category,
    required int calories,
    required double proteinG,
    required double carbsG,
    required double fatG,
  }) async {
    final now = DateTime.now();
    await _db.insertMealLog(MealLog(
      mealId: mealId,
      name: name,
      category: category,
      calories: calories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      date: todayKey,
      time:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
    ));
    _todayMeals = await _db.getMealLogsByDate(todayKey);
    notifyListeners();
  }

  Future<void> deleteMealLog(int id) async {
    await _db.deleteMealLog(id);
    _todayMeals = await _db.getMealLogsByDate(todayKey);
    notifyListeners();
  }

  // --- Sleep ---
  Future<void> logSleep({
    required String bedtime,
    required String wakeTime,
    required double durationHours,
    required String quality,
  }) async {
    await _db.insertSleepRecord(SleepRecord(
      date: todayKey,
      bedtime: bedtime,
      wakeTime: wakeTime,
      durationHours: durationHours,
      quality: quality,
    ));
    _sleepRecords = await _db.getSleepRecords();
    notifyListeners();
  }

  Future<void> toggleSleepAlarm(int id, bool val) async {
    await _db.toggleSleepAlarm(id, val);
    _sleepRecords = await _db.getSleepRecords();
    notifyListeners();
  }

  // --- Measurements ---
  Future<void> logMeasurement(MeasurementRecord r) async {
    await _db.insertMeasurement(r);
    _measurements = await _db.getMeasurements();
    if (_user != null) {
      await updateUserProfile(_user!.copyWith(weightKg: r.weightKg));
    }
    notifyListeners();
  }

  // --- Notifications / Favorites / Challenges ---
  Future<void> markAllNotificationsRead() async {
    await _db.markAllNotificationsRead();
    _notifications = await _db.getNotifications();
    notifyListeners();
  }

  bool isFavorite(String id) => _favorites.contains(id);

  Future<void> toggleFavorite(String id, String type) async {
    await _db.toggleFavorite(id, type);
    _favorites = await _db.getFavorites();
    notifyListeners();
  }

  void toggleChallenge(String id) {
    if (_joinedChallenges.contains(id)) {
      _joinedChallenges.remove(id);
    } else {
      _joinedChallenges.add(id);
    }
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _db.resetDemoData();
    final u = await _db.getFirstUser();
    _user = u;
    if (u?.id != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('session_user_id', u!.id!);
    }
    await refreshAllData();
  }
}
