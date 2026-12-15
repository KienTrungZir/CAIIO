import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/nutrition_calculator.dart';
import '../../data/models/food_item.dart';
import '../../data/models/meal_entry.dart';
import '../../data/repositories/food_catalog.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/meal_diary_provider.dart';
import '../food_detail/food_detail_screen.dart';

class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  String _query = '';
  FoodCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    final items = FoodCatalog.search(_query, category: _selectedCategory);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSearch)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchHint,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l10n.allCategories),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.vietnameseFood),
                  selected: _selectedCategory == FoodCategory.vietnamese,
                  onSelected: (_) => setState(
                    () => _selectedCategory = FoodCategory.vietnamese,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.healthyFood),
                  selected: _selectedCategory == FoodCategory.healthy,
                  onSelected: (_) => setState(
                    () => _selectedCategory = FoodCategory.healthy,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.fastFood),
                  selected: _selectedCategory == FoodCategory.fastFood,
                  onSelected: (_) => setState(
                    () => _selectedCategory = FoodCategory.fastFood,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.drinks),
                  selected: _selectedCategory == FoodCategory.drinks,
                  onSelected: (_) => setState(
                    () => _selectedCategory = FoodCategory.drinks,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 760 ? 2 : 1;
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 96,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final food = items[index];
                    final score = NutritionCalculator.calculateNutriScore(food);
                    final scoreColor = AppTheme.nutriScoreColor(score);
                    return Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FoodDetailScreen(food: food),
                          ),
                        ),
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: scheme.primaryContainer,
                          child: Text(
                            food.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        title: Text(
                          food.localizedName(lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${food.calories.round()} kcal • ${food.localizedServing(lang)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: scoreColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                score,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: scoreColor,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.quickAdd,
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                await ref
                                    .read(mealDiaryProvider.notifier)
                                    .addMeal(
                                      food: food,
                                      servings: 1.0,
                                      mealType: MealType.lunch,
                                    );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.addedToMeal(
                                        food.localizedName(lang),
                                        l10n.lunch,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
