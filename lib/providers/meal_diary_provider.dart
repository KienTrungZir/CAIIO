import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/nutrition_calculator.dart';
import '../data/models/food_item.dart';
import '../data/models/meal_entry.dart';
import '../data/services/local_storage_service.dart';
import 'settings_provider.dart';

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class DailyNutritionSummary {
  const DailyNutritionSummary({
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
  });

  final double calories;
  final double carbs;
  final double protein;
  final double fat;
}

class MealDiaryNotifier extends StateNotifier<AsyncValue<List<MealEntry>>> {
  MealDiaryNotifier(this._storage) : super(const AsyncValue.loading()) {
    loadMeals();
  }

  final LocalStorageService _storage;

  Future<void> loadMeals() async {
    state = const AsyncValue.loading();
    try {
      final meals = await _storage.loadMeals();
      state = AsyncValue.data(meals);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _updateMeals(
    List<MealEntry> previous,
    List<MealEntry> updated,
  ) async {
    state = AsyncValue.data(updated);
    try {
      await _storage.saveMeals(updated);
    } catch (e, st) {
      state = AsyncValue.data(previous);
      Error.throwWithStackTrace(e, st);
    }
  }

  Future<void> addMeal({
    required FoodItem food,
    required double servings,
    required MealType mealType,
  }) async {
    if (servings <= 0) return;
    final current = state.valueOrNull ?? [];
    final entry = MealEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}_${food.id}',
      foodId: food.id,
      foodNameVi: food.nameVi,
      foodNameEn: food.nameEn,
      emoji: food.emoji,
      servings: servings,
      calories: NutritionCalculator.scale(food.calories, servings),
      carbs: NutritionCalculator.scale(food.carbs, servings),
      protein: NutritionCalculator.scale(food.protein, servings),
      fat: NutritionCalculator.scale(food.fat, servings),
      mealType: mealType,
      timestamp: DateTime.now(),
    );
    final updated = [entry, ...current];
    await _updateMeals(current, updated);
  }

  Future<void> removeMeal(String id) async {
    final current = state.valueOrNull ?? [];
    final updated = current.where((m) => m.id != id).toList();
    await _updateMeals(current, updated);
  }

  Future<void> clearTodayMeals() async {
    final now = DateTime.now();
    final current = state.valueOrNull ?? [];
    final updated = current.where((m) => !_isSameDay(m.timestamp, now)).toList();
    await _updateMeals(current, updated);
  }
}

final mealDiaryProvider =
    StateNotifierProvider<MealDiaryNotifier, AsyncValue<List<MealEntry>>>((ref) {
  return MealDiaryNotifier(ref.watch(localStorageProvider));
});

final todayMealsProvider = Provider<List<MealEntry>>((ref) {
  final now = DateTime.now();
  final meals = ref.watch(mealDiaryProvider).valueOrNull ?? [];
  return meals.where((m) => _isSameDay(m.timestamp, now)).toList();
});

final todaySummaryProvider = Provider<DailyNutritionSummary>((ref) {
  final today = ref.watch(todayMealsProvider);
  var kcal = 0.0;
  var carbs = 0.0;
  var protein = 0.0;
  var fat = 0.0;
  for (final m in today) {
    kcal += m.calories;
    carbs += m.carbs;
    protein += m.protein;
    fat += m.fat;
  }
  return DailyNutritionSummary(
    calories: kcal,
    carbs: carbs,
    protein: protein,
    fat: fat,
  );
});

final weeklyCaloriesProvider = Provider<List<(DateTime day, double kcal)>>((ref) {
  final meals = ref.watch(mealDiaryProvider).valueOrNull ?? [];
  final today = DateTime.now();
  final result = <(DateTime, double)>[];

  for (var offset = 6; offset >= 0; offset--) {
    final day = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: offset));
    final total = meals
        .where((m) => _isSameDay(m.timestamp, day))
        .fold<double>(0, (sum, m) => sum + m.calories);
    result.add((day, total));
  }
  return result;
});
