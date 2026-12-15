import '../../data/models/food_item.dart';
import '../../data/models/user_profile.dart';

class MacroTargets {
  const MacroTargets({
    required this.calories,
    required this.carbsGrams,
    required this.proteinGrams,
    required this.fatGrams,
  });

  final int calories;
  final int carbsGrams;
  final int proteinGrams;
  final int fatGrams;
}

class NutritionCalculator {
  const NutritionCalculator._();

  /// Mifflin-St Jeor Equation for Basal Metabolic Rate (BMR).
  static double calculateBmr(UserProfile profile) {
    final base = 10 * profile.weightKg +
        6.25 * profile.heightCm -
        5 * profile.age;
    return profile.gender == Gender.male ? base + 5 : base - 161;
  }

  /// Total Daily Energy Expenditure adjusted for user fitness goal.
  static int calculateDailyCalorieTarget(UserProfile profile) {
    final tdee = calculateBmr(profile) * profile.activityFactor;
    final adjusted = switch (profile.goal) {
      FitnessGoal.lose => tdee - 400,
      FitnessGoal.maintain => tdee,
      FitnessGoal.gain => tdee + 300,
    };
    return adjusted.clamp(1200, 4500).round();
  }

  /// Recommended macro split: 50% carbs, 25% protein, 25% fat.
  static MacroTargets calculateMacroTargets(UserProfile profile) {
    final kcal = calculateDailyCalorieTarget(profile);
    return MacroTargets(
      calories: kcal,
      carbsGrams: ((kcal * 0.50) / 4).round(),
      proteinGrams: ((kcal * 0.25) / 4).round(),
      fatGrams: ((kcal * 0.25) / 9).round(),
    );
  }

  /// Simple Nutri-Score grade (A..E) based on energy density, sugar, fat, protein & fiber.
  static String calculateNutriScore(FoodItem food) {
    var score = 0;
    if (food.calories > 600) {
      score += 3;
    } else if (food.calories > 450) {
      score += 2;
    } else if (food.calories > 300) {
      score += 1;
    }

    if (food.sugar > 30) {
      score += 4;
    } else if (food.sugar > 20) {
      score += 3;
    } else if (food.sugar > 10) {
      score += 2;
    } else if (food.sugar > 5) {
      score += 1;
    }

    if (food.fat > 22) {
      score += 2;
    } else if (food.fat > 12) {
      score += 1;
    }

    if (food.protein >= 20) score -= 2;
    if (food.fiber >= 4) score -= 2;

    if (score <= 0) return 'A';
    if (score <= 2) return 'B';
    if (score <= 4) return 'C';
    if (score <= 6) return 'D';
    return 'E';
  }

  static double scale(double baseValue, double servings) =>
      double.parse((baseValue * servings).toStringAsFixed(1));
}
