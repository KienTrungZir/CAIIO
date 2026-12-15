import 'dart:ui';

enum FoodCategory { vietnamese, healthy, fastFood, drinks }

class FoodItem {
  const FoodItem({
    required this.id,
    required this.nameVi,
    required this.nameEn,
    required this.servingLabelVi,
    required this.servingLabelEn,
    required this.servingGrams,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.category,
    required this.ingredientsVi,
    required this.ingredientsEn,
    required this.tipVi,
    required this.tipEn,
    required this.keywords,
    required this.emoji,
  });

  final String id;
  final String nameVi;
  final String nameEn;
  final String servingLabelVi;
  final String servingLabelEn;
  final int servingGrams;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final double fiber;
  final double sugar;
  final FoodCategory category;
  final List<String> ingredientsVi;
  final List<String> ingredientsEn;
  final String tipVi;
  final String tipEn;
  final List<String> keywords;
  final String emoji;

  String localizedName(String languageCode) =>
      languageCode == 'vi' ? nameVi : nameEn;

  String localizedServing(String languageCode) =>
      languageCode == 'vi' ? servingLabelVi : servingLabelEn;

  List<String> localizedIngredients(String languageCode) =>
      languageCode == 'vi' ? ingredientsVi : ingredientsEn;

  String localizedTip(String languageCode) =>
      languageCode == 'vi' ? tipVi : tipEn;
}

/// Represents a food item detected by Live Camera or Photo Scan,
/// including its normalized bounding box (0.0..1.0) on the camera preview.
class DetectedFood {
  const DetectedFood({
    required this.food,
    required this.confidence,
    required this.boundingBox,
  });

  final FoodItem food;
  final double confidence;
  final Rect boundingBox;
}
