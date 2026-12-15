import 'package:aicv_pj/core/utils/nutrition_calculator.dart';
import 'package:aicv_pj/data/models/user_profile.dart';
import 'package:aicv_pj/data/repositories/food_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NutritionCalculator', () {
    test('calculates BMR accurately for male and female', () {
      const male = UserProfile(
        weightKg: 70,
        heightCm: 175,
        age: 25,
        gender: Gender.male,
      );
      const female = UserProfile(
        weightKg: 55,
        heightCm: 162,
        age: 25,
        gender: Gender.female,
      );

      expect(NutritionCalculator.calculateBmr(male), closeTo(1673.75, 0.1));
      expect(NutritionCalculator.calculateBmr(female), closeTo(1276.5, 0.1));
    });

    test('adjusts daily calorie target by fitness goal', () {
      const maintain = UserProfile(goal: FitnessGoal.maintain);
      const lose = UserProfile(goal: FitnessGoal.lose);
      const gain = UserProfile(goal: FitnessGoal.gain);

      final maintainKcal =
          NutritionCalculator.calculateDailyCalorieTarget(maintain);
      final loseKcal = NutritionCalculator.calculateDailyCalorieTarget(lose);
      final gainKcal = NutritionCalculator.calculateDailyCalorieTarget(gain);

      expect(loseKcal, lessThan(maintainKcal));
      expect(gainKcal, greaterThan(maintainKcal));
    });

    test('assigns Nutri-Score A/B for healthy foods and D/E for sugary drinks', () {
      final salad = FoodCatalog.findById('salad_uc_ga')!;
      final boba = FoodCatalog.findById('tra_sua')!;

      expect(
        NutritionCalculator.calculateNutriScore(salad),
        anyOf('A', 'B'),
      );
      expect(
        NutritionCalculator.calculateNutriScore(boba),
        anyOf('D', 'E'),
      );
    });

    test('scales nutrition values by serving multiplier', () {
      expect(NutritionCalculator.scale(430, 1.5), 645.0);
      expect(NutritionCalculator.scale(28, 0.5), 14.0);
    });
  });
}
