import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/user_profile.dart';
import '../models/workout_model.dart';
import '../models/meal_model.dart';
import '../models/wellness_models.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'aafiya_wellness.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: _onCreate,
    );
    return _db!;
  }

  static String hashPassword(String password) {
    const salt = 'aafiya_v1_secure_local_salt';
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        gender TEXT,
        date_of_birth TEXT,
        height_cm REAL,
        weight_kg REAL,
        goal TEXT,
        daily_calorie_goal INTEGER DEFAULT 2000,
        daily_step_goal INTEGER DEFAULT 8000,
        daily_water_ml_goal INTEGER DEFAULT 3000,
        daily_sleep_goal_hrs REAL DEFAULT 8.0,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_stats (
        date TEXT PRIMARY KEY,
        steps INTEGER DEFAULT 0,
        water_ml INTEGER DEFAULT 0,
        calories_burned INTEGER DEFAULT 0,
        heart_rate_avg INTEGER DEFAULT 74
      )
    ''');

    await db.execute('''
      CREATE TABLE workout_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workout_id TEXT NOT NULL,
        title TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        calories_burned INTEGER NOT NULL,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE scheduled_workouts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workout_id TEXT NOT NULL,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        reminder_enabled INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        meal_id TEXT NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein_g REAL NOT NULL,
        carbs_g REAL NOT NULL,
        fat_g REAL NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sleep_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        bedtime TEXT NOT NULL,
        wake_time TEXT NOT NULL,
        duration_hours REAL NOT NULL,
        quality TEXT,
        alarm_enabled INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        weight_kg REAL NOT NULL,
        waist_cm REAL DEFAULT 0,
        chest_cm REAL DEFAULT 0,
        arms_cm REAL DEFAULT 0,
        hips_cm REAL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title_en TEXT NOT NULL,
        title_ar TEXT NOT NULL,
        time_label TEXT NOT NULL,
        icon_type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        item_id TEXT PRIMARY KEY,
        item_type TEXT NOT NULL
      )
    ''');

    await _seedSampleData(db);
  }

  String _todayStr([int offsetDays = 0]) {
    final d = DateTime.now().add(Duration(days: offsetDays));
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _seedSampleData(Database db) async {
    final today = _todayStr();
    // Default sample account
    await db.insert('users', {
      'first_name': 'Amina',
      'last_name': 'Hassan',
      'email': 'amina@aafiya.app',
      'password_hash': hashPassword('123456'),
      'gender': 'female',
      'date_of_birth': '1999-04-12',
      'height_cm': 168.0,
      'weight_kg': 64.0,
      'goal': 'shape',
      'daily_calorie_goal': 1950,
      'daily_step_goal': 8000,
      'daily_water_ml_goal': 3000,
      'daily_sleep_goal_hrs': 8.0,
      'created_at': DateTime.now().toIso8601String(),
    });

    // Weekly daily stats
    final sampleSteps = [5200, 6800, 4900, 8100, 7400, 9200, 6240];
    final sampleWater = [2000, 2500, 1800, 3000, 2250, 2750, 2250];
    final sampleBurn = [240, 380, 190, 420, 310, 490, 290];
    for (int i = 0; i < 7; i++) {
      await db.insert(
        'daily_stats',
        {
          'date': _todayStr(i - 6),
          'steps': sampleSteps[i],
          'water_ml': sampleWater[i],
          'calories_burned': sampleBurn[i],
          'heart_rate_avg': 72 + (i % 5),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    // Recent workout logs
    await db.insert('workout_logs', {
      'workout_id': 'plan_fullbody',
      'title': 'Fullbody Workout',
      'duration_minutes': 32,
      'calories_burned': 320,
      'completed_at': '${_todayStr(-1)} 07:30',
    });
    await db.insert('workout_logs', {
      'workout_id': 'plan_lowerbody',
      'title': 'Lowerbody Workout',
      'duration_minutes': 25,
      'calories_burned': 260,
      'completed_at': '${_todayStr(-2)} 18:00',
    });

    // Scheduled workouts
    await db.insert('scheduled_workouts', {
      'workout_id': 'plan_fullbody',
      'title': 'Fullbody Workout',
      'date': today,
      'time': '09:00',
      'completed': 0,
      'reminder_enabled': 1,
    });
    await db.insert('scheduled_workouts', {
      'workout_id': 'plan_core',
      'title': 'AB & Core Workout',
      'date': today,
      'time': '17:30',
      'completed': 0,
      'reminder_enabled': 1,
    });

    // Today's meals
    await db.insert('meal_logs', {
      'meal_id': 'meal_honey_pancake',
      'name': 'Honey Oat Pancake',
      'category': 'breakfast',
      'calories': 240,
      'protein_g': 9,
      'carbs_g': 36,
      'fat_g': 7,
      'date': today,
      'time': '08:00',
    });
    await db.insert('meal_logs', {
      'meal_id': 'meal_med_salad',
      'name': 'Mediterranean Chicken Bowl',
      'category': 'lunch',
      'calories': 430,
      'protein_g': 36,
      'carbs_g': 34,
      'fat_g': 16,
      'date': today,
      'time': '13:30',
    });
    await db.insert('meal_logs', {
      'meal_id': 'meal_dates_almonds',
      'name': 'Dates & Almond Energy Snack',
      'category': 'snacks',
      'calories': 175,
      'protein_g': 5,
      'carbs_g': 23,
      'fat_g': 8,
      'date': today,
      'time': '16:15',
    });

    // Sleep records
    final sleepHrs = [7.0, 6.5, 8.0, 7.5, 8.5, 7.8, 8.3];
    for (int i = 0; i < 7; i++) {
      await db.insert('sleep_records', {
        'date': _todayStr(i - 6),
        'bedtime': '22:30',
        'wake_time': '06:45',
        'duration_hours': sleepHrs[i],
        'quality': sleepHrs[i] >= 7.5 ? 'Great' : 'Good',
        'alarm_enabled': 1,
      });
    }

    // Measurements
    final weights = [66.5, 66.0, 65.4, 64.9, 64.4, 64.0];
    for (int i = 0; i < weights.length; i++) {
      await db.insert('measurements', {
        'date': _todayStr((i - 5) * 7),
        'weight_kg': weights[i],
        'waist_cm': 74.0 - i * 0.5,
        'chest_cm': 92.0,
        'arms_cm': 28.5,
        'hips_cm': 96.0 - i * 0.3,
      });
    }

    // Notifications
    final notifs = [
      {
        'title_en': "Hey, it's time for lunch — try the Mediterranean Bowl!",
        'title_ar': 'حان وقت الغداء — جرّب طبق الدجاج المتوسطي!',
        'time_label': '1 min ago',
        'icon_type': 'meal',
        'is_read': 0,
      },
      {
        'title_en': "Don't miss your Lowerbody Workout scheduled today",
        'title_ar': 'لا تفوّت تمرين الجزء السفلي المجدول اليوم',
        'time_label': 'About 1 hour ago',
        'icon_type': 'workout',
        'is_read': 0,
      },
      {
        'title_en': 'Remember to drink a glass of water (250 ml)',
        'title_ar': 'تذكير: اشرب كوباً من الماء (250 مل)',
        'time_label': 'About 2 hours ago',
        'icon_type': 'water',
        'is_read': 1,
      },
      {
        'title_en': 'Great job! You completed 8 hours of restful sleep',
        'title_ar': 'أحسنت! حققت 8 ساعات من النوم الهانئ',
        'time_label': 'Today morning',
        'icon_type': 'sleep',
        'is_read': 1,
      },
    ];
    for (final n in notifs) {
      await db.insert('notifications', n);
    }

    // Default favorite
    await db.insert('favorites', {'item_id': 'plan_fullbody', 'item_type': 'workout'});
    await db.insert('favorites', {'item_id': 'meal_honey_pancake', 'item_type': 'meal'});
  }

  // --- Users & Auth ---
  Future<UserProfile?> login(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password_hash = ?',
      whereArgs: [email.trim().toLowerCase(), hashPassword(password)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<UserProfile?> register(
    UserProfile profile,
    String password,
  ) async {
    final db = await database;
    final existing = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [profile.email.trim().toLowerCase()],
    );
    if (existing.isNotEmpty) return null;
    final map = profile.toMap();
    map['email'] = profile.email.trim().toLowerCase();
    map['password_hash'] = hashPassword(password);
    map['created_at'] = DateTime.now().toIso8601String();
    final id = await db.insert('users', map);
    return profile.copyWith(id: id);
  }

  Future<UserProfile?> getFirstUser() async {
    final db = await database;
    final rows = await db.query('users', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<UserProfile?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<void> updateUser(UserProfile user) async {
    if (user.id == null) return;
    final db = await database;
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // --- Daily Stats ---
  Future<Map<String, dynamic>> getDailyStat(String date) async {
    final db = await database;
    final rows = await db.query(
      'daily_stats',
      where: 'date = ?',
      whereArgs: [date],
    );
    if (rows.isEmpty) {
      return {
        'date': date,
        'steps': 0,
        'water_ml': 0,
        'calories_burned': 0,
        'heart_rate_avg': 74,
      };
    }
    return rows.first;
  }

  Future<List<Map<String, dynamic>>> getWeeklyStats() async {
    final db = await database;
    final rows = await db.query(
      'daily_stats',
      orderBy: 'date ASC',
      limit: 7,
    );
    return rows;
  }

  Future<void> upsertDailyStat(Map<String, dynamic> stat) async {
    final db = await database;
    await db.insert(
      'daily_stats',
      stat,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Workouts ---
  Future<List<WorkoutLog>> getWorkoutLogs() async {
    final db = await database;
    final rows = await db.query('workout_logs', orderBy: 'id DESC');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  Future<int> insertWorkoutLog(WorkoutLog log) async {
    final db = await database;
    return db.insert('workout_logs', log.toMap());
  }

  Future<List<ScheduledWorkout>> getScheduledWorkouts() async {
    final db = await database;
    final rows = await db.query('scheduled_workouts', orderBy: 'date ASC, time ASC');
    return rows.map(ScheduledWorkout.fromMap).toList();
  }

  Future<int> insertScheduledWorkout(ScheduledWorkout item) async {
    final db = await database;
    return db.insert('scheduled_workouts', item.toMap());
  }

  Future<void> toggleScheduledWorkoutReminder(int id, bool enabled) async {
    final db = await database;
    await db.update(
      'scheduled_workouts',
      {'reminder_enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleScheduledWorkoutCompleted(int id, bool completed) async {
    final db = await database;
    await db.update(
      'scheduled_workouts',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteScheduledWorkout(int id) async {
    final db = await database;
    await db.delete('scheduled_workouts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Meals ---
  Future<List<MealLog>> getMealLogsByDate(String date) async {
    final db = await database;
    final rows = await db.query(
      'meal_logs',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
    return rows.map(MealLog.fromMap).toList();
  }

  Future<List<MealLog>> getAllMealLogs() async {
    final db = await database;
    final rows = await db.query('meal_logs', orderBy: 'id DESC');
    return rows.map(MealLog.fromMap).toList();
  }

  Future<int> insertMealLog(MealLog log) async {
    final db = await database;
    return db.insert('meal_logs', log.toMap());
  }

  Future<void> deleteMealLog(int id) async {
    final db = await database;
    await db.delete('meal_logs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Sleep ---
  Future<List<SleepRecord>> getSleepRecords() async {
    final db = await database;
    final rows = await db.query('sleep_records', orderBy: 'date DESC, id DESC');
    return rows.map(SleepRecord.fromMap).toList();
  }

  Future<int> insertSleepRecord(SleepRecord record) async {
    final db = await database;
    return db.insert('sleep_records', record.toMap());
  }

  Future<void> toggleSleepAlarm(int id, bool enabled) async {
    final db = await database;
    await db.update(
      'sleep_records',
      {'alarm_enabled': enabled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Measurements ---
  Future<List<MeasurementRecord>> getMeasurements() async {
    final db = await database;
    final rows = await db.query('measurements', orderBy: 'date ASC, id ASC');
    return rows.map(MeasurementRecord.fromMap).toList();
  }

  Future<int> insertMeasurement(MeasurementRecord r) async {
    final db = await database;
    return db.insert('measurements', r.toMap());
  }

  // --- Notifications ---
  Future<List<NotificationItem>> getNotifications() async {
    final db = await database;
    final rows = await db.query('notifications', orderBy: 'id DESC');
    return rows.map(NotificationItem.fromMap).toList();
  }

  Future<void> markAllNotificationsRead() async {
    final db = await database;
    await db.update('notifications', {'is_read': 1});
  }

  Future<void> insertNotification(NotificationItem item) async {
    final db = await database;
    await db.insert('notifications', item.toMap());
  }

  // --- Favorites ---
  Future<Set<String>> getFavorites() async {
    final db = await database;
    final rows = await db.query('favorites');
    return rows.map((r) => r['item_id'] as String).toSet();
  }

  Future<void> toggleFavorite(String itemId, String itemType) async {
    final db = await database;
    final existing = await db.query(
      'favorites',
      where: 'item_id = ?',
      whereArgs: [itemId],
    );
    if (existing.isNotEmpty) {
      await db.delete('favorites', where: 'item_id = ?', whereArgs: [itemId]);
    } else {
      await db.insert('favorites', {'item_id': itemId, 'item_type': itemType});
    }
  }

  Future<void> resetDemoData() async {
    final db = await database;
    await db.delete('daily_stats');
    await db.delete('workout_logs');
    await db.delete('scheduled_workouts');
    await db.delete('meal_logs');
    await db.delete('sleep_records');
    await db.delete('measurements');
    await db.delete('notifications');
    await db.delete('favorites');
    await db.delete('users');
    await _seedSampleData(db);
  }
}
