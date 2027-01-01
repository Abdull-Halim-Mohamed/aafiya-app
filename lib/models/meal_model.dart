class MealRecipe {
  final String id;
  final String nameEn;
  final String nameAr;
  final String category; // breakfast | lunch | dinner | snacks
  final String difficulty;
  final int prepMinutes;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final String illustration;
  final String descEn;
  final String descAr;
  final List<String> ingredientsEn;
  final List<String> ingredientsAr;
  final List<String> stepsEn;
  final List<String> stepsAr;

  const MealRecipe({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.category,
    required this.difficulty,
    required this.prepMinutes,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.illustration,
    required this.descEn,
    required this.descAr,
    required this.ingredientsEn,
    required this.ingredientsAr,
    required this.stepsEn,
    required this.stepsAr,
  });

  String name(bool isAr) => isAr ? nameAr : nameEn;
  String description(bool isAr) => isAr ? descAr : descEn;
  List<String> ingredients(bool isAr) => isAr ? ingredientsAr : ingredientsEn;
  List<String> steps(bool isAr) => isAr ? stepsAr : stepsEn;
}

class MealLog {
  final int? id;
  final String mealId;
  final String name;
  final String category; // breakfast | lunch | dinner | snacks
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String date; // yyyy-MM-dd
  final String time; // HH:mm

  const MealLog({
    this.id,
    required this.mealId,
    required this.name,
    required this.category,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'meal_id': mealId,
        'name': name,
        'category': category,
        'calories': calories,
        'protein_g': proteinG,
        'carbs_g': carbsG,
        'fat_g': fatG,
        'date': date,
        'time': time,
      };

  factory MealLog.fromMap(Map<String, dynamic> m) => MealLog(
        id: m['id'] as int?,
        mealId: m['meal_id'] as String,
        name: m['name'] as String,
        category: m['category'] as String,
        calories: (m['calories'] as num).toInt(),
        proteinG: (m['protein_g'] as num).toDouble(),
        carbsG: (m['carbs_g'] as num).toDouble(),
        fatG: (m['fat_g'] as num).toDouble(),
        date: m['date'] as String,
        time: m['time'] as String,
      );
}
