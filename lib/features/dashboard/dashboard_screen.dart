import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/async_state_view.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_entry.dart';
import '../../data/repositories/food_catalog.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/meal_diary_provider.dart';
import '../../providers/settings_provider.dart';
import '../food_detail/food_detail_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, required this.onOpenScanner});

  final VoidCallback onOpenScanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final diaryAsync = ref.watch(mealDiaryProvider);
    final todayMeals = ref.watch(todayMealsProvider);
    final summary = ref.watch(todaySummaryProvider);
    final targets = ref.watch(settingsProvider).macroTargets;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.appTitle,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              l10n.appTagline,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: onOpenScanner,
              icon: const Icon(Icons.videocam_outlined, size: 18),
              label: Text(l10n.navScan),
            ),
          ),
        ],
      ),
      body: diaryAsync.when(
        loading: () => const LoadingStateView(),
        error: (err, _) => ErrorStateView(
          message: l10n.errorGeneric,
          retryLabel: l10n.retry,
          onRetry: () => ref.read(mealDiaryProvider.notifier).loadMeals(),
        ),
        data: (_) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 760;
              final summaryCard = _CalorieSummaryCard(
                summary: summary,
                targetKcal: targets.calories,
                carbsTarget: targets.carbsGrams,
                proteinTarget: targets.proteinGrams,
                fatTarget: targets.fatGrams,
              );
              final mealsList = _TodayMealsSection(
                meals: todayMeals,
                lang: lang,
                onDelete: (id) =>
                    ref.read(mealDiaryProvider.notifier).removeMeal(id),
              );

              if (isTablet) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: summaryCard),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 7,
                        child: SingleChildScrollView(child: mealsList),
                      ),
                    ],
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  summaryCard,
                  const SizedBox(height: 20),
                  mealsList,
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _CalorieSummaryCard extends StatelessWidget {
  const _CalorieSummaryCard({
    required this.summary,
    required this.targetKcal,
    required this.carbsTarget,
    required this.proteinTarget,
    required this.fatTarget,
  });

  final DailyNutritionSummary summary;
  final int targetKcal;
  final int carbsTarget;
  final int proteinTarget;
  final int fatTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final progress = (summary.calories / targetKcal).clamp(0.0, 1.0);
    final diff = targetKcal - summary.calories.round();
    final isOver = diff < 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.todayCalories,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 11,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: isOver ? scheme.error : scheme.primary,
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${summary.calories.round()}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'kcal',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOver
                            ? l10n.caloriesExceeded(diff.abs())
                            : l10n.caloriesRemaining(diff),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isOver ? scheme.error : scheme.primary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${l10n.consumed}: ${summary.calories.round()} kcal',
                      ),
                      Text('${l10n.target}: $targetKcal kcal'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _MacroProgressRow(
              label: l10n.carbs,
              current: summary.carbs,
              target: carbsTarget,
              color: Colors.amber.shade700,
            ),
            const SizedBox(height: 10),
            _MacroProgressRow(
              label: l10n.protein,
              current: summary.protein,
              target: proteinTarget,
              color: Colors.blue.shade600,
            ),
            const SizedBox(height: 10),
            _MacroProgressRow(
              label: l10n.fat,
              current: summary.fat,
              target: fatTarget,
              color: Colors.orange.shade700,
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroProgressRow extends StatelessWidget {
  const _MacroProgressRow({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  });

  final String label;
  final double current;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = target == 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${current.round()}g / ${target}g'),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

class _TodayMealsSection extends StatelessWidget {
  const _TodayMealsSection({
    required this.meals,
    required this.lang,
    required this.onDelete,
  });

  final List<MealEntry> meals;
  final String lang;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.todayMeals,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (meals.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 40,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.noMealsYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          )
        else
          ...meals.map((meal) {
            final mealLabel = switch (meal.mealType) {
              MealType.breakfast => l10n.breakfast,
              MealType.lunch => l10n.lunch,
              MealType.dinner => l10n.dinner,
              MealType.snack => l10n.snack,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  onTap: () {
                    final item = FoodCatalog.findById(meal.foodId) ??
                        FoodItem(
                          id: meal.foodId,
                          nameVi: meal.foodNameVi,
                          nameEn: meal.foodNameEn,
                          servingLabelVi: '1 khẩu phần',
                          servingLabelEn: '1 serving',
                          servingGrams: 250,
                          calories: meal.servings > 0
                              ? meal.calories / meal.servings
                              : meal.calories,
                          carbs: meal.servings > 0
                              ? meal.carbs / meal.servings
                              : meal.carbs,
                          protein: meal.servings > 0
                              ? meal.protein / meal.servings
                              : meal.protein,
                          fat: meal.servings > 0
                              ? meal.fat / meal.servings
                              : meal.fat,
                          fiber: 2,
                          sugar: 4,
                          category: FoodCategory.vietnamese,
                          ingredientsVi: const [],
                          ingredientsEn: const [],
                          tipVi: 'Món ăn được nhận diện bằng CAIIO Gemini AI.',
                          tipEn: 'Dish recognized by CAIIO Gemini AI.',
                          keywords: const [],
                          emoji: meal.emoji,
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FoodDetailScreen(food: item),
                      ),
                    );
                  },
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Text(meal.emoji, style: const TextStyle(fontSize: 22)),
                  ),
                  title: Text(
                    meal.localizedName(lang),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '$mealLabel • ${meal.servings.toStringAsFixed(1)}x • ${meal.calories.round()} kcal',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onDelete(meal.id),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}
