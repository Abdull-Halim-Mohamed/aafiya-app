class SleepRecord {
  final int? id;
  final String date; // yyyy-MM-dd
  final String bedtime; // HH:mm
  final String wakeTime; // HH:mm
  final double durationHours;
  final String quality; // Great | Good | Fair | Low
  final bool alarmEnabled;

  const SleepRecord({
    this.id,
    required this.date,
    required this.bedtime,
    required this.wakeTime,
    required this.durationHours,
    this.quality = 'Good',
    this.alarmEnabled = true,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date': date,
        'bedtime': bedtime,
        'wake_time': wakeTime,
        'duration_hours': durationHours,
        'quality': quality,
        'alarm_enabled': alarmEnabled ? 1 : 0,
      };

  factory SleepRecord.fromMap(Map<String, dynamic> m) => SleepRecord(
        id: m['id'] as int?,
        date: m['date'] as String,
        bedtime: m['bedtime'] as String,
        wakeTime: m['wake_time'] as String,
        durationHours: (m['duration_hours'] as num).toDouble(),
        quality: (m['quality'] ?? 'Good') as String,
        alarmEnabled: (m['alarm_enabled'] as int? ?? 1) == 1,
      );
}

class MeasurementRecord {
  final int? id;
  final String date;
  final double weightKg;
  final double waistCm;
  final double chestCm;
  final double armsCm;
  final double hipsCm;

  const MeasurementRecord({
    this.id,
    required this.date,
    required this.weightKg,
    this.waistCm = 0,
    this.chestCm = 0,
    this.armsCm = 0,
    this.hipsCm = 0,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date': date,
        'weight_kg': weightKg,
        'waist_cm': waistCm,
        'chest_cm': chestCm,
        'arms_cm': armsCm,
        'hips_cm': hipsCm,
      };

  factory MeasurementRecord.fromMap(Map<String, dynamic> m) =>
      MeasurementRecord(
        id: m['id'] as int?,
        date: m['date'] as String,
        weightKg: (m['weight_kg'] as num).toDouble(),
        waistCm: (m['waist_cm'] as num?)?.toDouble() ?? 0,
        chestCm: (m['chest_cm'] as num?)?.toDouble() ?? 0,
        armsCm: (m['arms_cm'] as num?)?.toDouble() ?? 0,
        hipsCm: (m['hips_cm'] as num?)?.toDouble() ?? 0,
      );
}

class NotificationItem {
  final int? id;
  final String titleEn;
  final String titleAr;
  final String timeLabel;
  final String iconType; // meal | workout | water | sleep | trophy
  final bool isRead;

  const NotificationItem({
    this.id,
    required this.titleEn,
    required this.titleAr,
    required this.timeLabel,
    required this.iconType,
    this.isRead = false,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title_en': titleEn,
        'title_ar': titleAr,
        'time_label': timeLabel,
        'icon_type': iconType,
        'is_read': isRead ? 1 : 0,
      };

  factory NotificationItem.fromMap(Map<String, dynamic> m) => NotificationItem(
        id: m['id'] as int?,
        titleEn: m['title_en'] as String,
        titleAr: m['title_ar'] as String,
        timeLabel: m['time_label'] as String,
        iconType: m['icon_type'] as String,
        isRead: (m['is_read'] as int? ?? 0) == 1,
      );
}

class AchievementItem {
  final String id;
  final String titleEn;
  final String titleAr;
  final String descEn;
  final String descAr;
  final String badge;
  final bool unlocked;
  final double progress; // 0..1

  const AchievementItem({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.descEn,
    required this.descAr,
    required this.badge,
    required this.unlocked,
    required this.progress,
  });

  String title(bool isAr) => isAr ? titleAr : titleEn;
  String desc(bool isAr) => isAr ? descAr : descEn;
}
