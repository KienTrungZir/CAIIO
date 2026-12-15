import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nutrition_calculator.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_entry.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/meal_diary_provider.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  const FoodDetailScreen({
    super.key,
    required this.food,
    this.confidence,
  });

  final FoodItem food;
  final double? confidence;

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  double _servings = 1.0;
  MealType _mealType = MealType.lunch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final food = widget.food;
    final scheme = Theme.of(context).colorScheme;
    final nutriScore = NutritionCalculator.calculateNutriScore(food);
    final scoreColor = AppTheme.nutriScoreColor(nutriScore);

    final scaledKcal = NutritionCalculator.scale(food.calories, _servings);
    final scaledCarbs = NutritionCalculator.scale(food.carbs, _servings);
    final scaledProtein = NutritionCalculator.scale(food.protein, _servings);
    final scaledFat = NutritionCalculator.scale(food.fat, _servings);
    final scaledFiber = NutritionCalculator.scale(food.fiber, _servings);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.foodDetailTitle)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final headerCard = _buildHeaderCard(
            context,
            l10n,
            lang,
            nutriScore,
            scoreColor,
            scaledKcal,
          );
          final nutritionSection = _buildNutritionSection(
            context,
            l10n,
            lang,
            scaledCarbs,
            scaledProtein,
            scaledFat,
            scaledFiber,
            scheme,
          );

          if (isWide) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: headerCard),
                  const SizedBox(width: 24),
                  Expanded(flex: 7, child: nutritionSection),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                headerCard,
                const SizedBox(height: 16),
                nutritionSection,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    AppLocalizations l10n,
    String lang,
    String nutriScore,
    Color scoreColor,
    double scaledKcal,
  ) {
    final food = widget.food;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Text(food.emoji, style: const TextStyle(fontSize: 36)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        food.localizedName(lang),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        food.localizedServing(lang),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      if (widget.confidence != null) ...[
                        const SizedBox(height: 6),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.auto_awesome, size: 16),
                          label: Text(
                            l10n.confidence(
                              (widget.confidence! * 100).round(),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${scaledKcal.round()} kcal',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                    ),
                    Text(
                      '${(food.servingGrams * _servings).round()} g',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: scoreColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scoreColor),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.nutriScore,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        nutriScore,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: scoreColor,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionSection(
    BuildContext context,
    AppLocalizations l10n,
    String lang,
    double carbs,
    double protein,
    double fat,
    double fiber,
    ColorScheme scheme,
  ) {
    final food = widget.food;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.servingSize,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      l10n.servingsCount(_servings.toStringAsFixed(1)),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                Slider(
                  value: _servings,
                  min: 0.5,
                  max: 3.0,
                  divisions: 5,
                  label: '${_servings.toStringAsFixed(1)}x',
                  onChanged: (v) => setState(() => _servings = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MacroTile(
                      label: l10n.carbs,
                      value: '${carbs}g',
                      color: Colors.amber.shade700,
                    ),
                    _MacroTile(
                      label: l10n.protein,
                      value: '${protein}g',
                      color: Colors.blue.shade600,
                    ),
                    _MacroTile(
                      label: l10n.fat,
                      value: '${fat}g',
                      color: Colors.orange.shade700,
                    ),
                    _MacroTile(
                      label: l10n.fiber,
                      value: '${fiber}g',
                      color: Colors.green.shade600,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ingredients,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: food
                      .localizedIngredients(lang)
                      .map((ing) => Chip(label: Text(ing)))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.healthTip,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  food.localizedTip(lang),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<MealType>(
          segments: [
            ButtonSegment(value: MealType.breakfast, label: Text(l10n.breakfast)),
            ButtonSegment(value: MealType.lunch, label: Text(l10n.lunch)),
            ButtonSegment(value: MealType.dinner, label: Text(l10n.dinner)),
            ButtonSegment(value: MealType.snack, label: Text(l10n.snack)),
          ],
          selected: {_mealType},
          onSelectionChanged: (set) => setState(() => _mealType = set.first),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () async {
            await ref.read(mealDiaryProvider.notifier).addMeal(
                  food: food,
                  servings: _servings,
                  mealType: _mealType,
                );
            if (!context.mounted) return;
            final mealLabel = switch (_mealType) {
              MealType.breakfast => l10n.breakfast,
              MealType.lunch => l10n.lunch,
              MealType.dinner => l10n.dinner,
              MealType.snack => l10n.snack,
            };
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.addedToMeal(food.localizedName(lang), mealLabel),
                ),
              ),
            );
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.add_circle_outline),
          label: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l10n.addToMeal),
          ),
        ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
