enum MealType { breakfast, lunch, dinner, snack }

class MealEntry {
  const MealEntry({
    required this.id,
    required this.foodId,
    required this.foodNameVi,
    required this.foodNameEn,
    required this.emoji,
    required this.servings,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.mealType,
    required this.timestamp,
  });

  final String id;
  final String foodId;
  final String foodNameVi;
  final String foodNameEn;
  final String emoji;
  final double servings;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final MealType mealType;
  final DateTime timestamp;

  String localizedName(String languageCode) =>
      languageCode == 'vi' ? foodNameVi : foodNameEn;

  Map<String, dynamic> toJson() => {
        'id': id,
        'foodId': foodId,
        'foodNameVi': foodNameVi,
        'foodNameEn': foodNameEn,
        'emoji': emoji,
        'servings': servings,
        'calories': calories,
        'carbs': carbs,
        'protein': protein,
        'fat': fat,
        'mealType': mealType.name,
        'timestamp': timestamp.toIso8601String(),
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        id: json['id'] as String,
        foodId: json['foodId'] as String,
        foodNameVi: json['foodNameVi'] as String,
        foodNameEn: json['foodNameEn'] as String,
        emoji: json['emoji'] as String? ?? '🍽️',
        servings: (json['servings'] as num).toDouble(),
        calories: (json['calories'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        mealType: MealType.values.firstWhere(
          (e) => e.name == json['mealType'],
          orElse: () => MealType.lunch,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
