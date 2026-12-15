import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers/meal_diary_provider.dart';
import '../../providers/settings_provider.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final weekly = ref.watch(weeklyCaloriesProvider);
    final summary = ref.watch(todaySummaryProvider);
    final targetKcal = ref.watch(settingsProvider).macroTargets.calories;
    final scheme = Theme.of(context).colorScheme;

    final nonZeroDays = weekly.where((e) => e.$2 > 0).toList();
    final avgKcal = nonZeroDays.isEmpty
        ? 0
        : (nonZeroDays.fold<double>(0, (s, e) => s + e.$2) / nonZeroDays.length)
            .round();
    final streak = weekly.reversed
        .takeWhile((e) => e.$2 > 0 && e.$2 <= targetKcal * 1.1)
        .length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navStats)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 760;
          final kpiRow = Row(
            children: [
              Expanded(
                child: _StatKpiCard(
                  icon: Icons.local_fire_department_outlined,
                  label: l10n.averageDaily,
                  value: '$avgKcal kcal',
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatKpiCard(
                  icon: Icons.emoji_events_outlined,
                  label: l10n.streakDays,
                  value: l10n.daysUnit(streak),
                  color: Colors.amber.shade700,
                ),
              ),
            ],
          );

          final barCard = _WeeklyBarCard(
            title: l10n.weeklyCalories,
            weekly: weekly,
            targetKcal: targetKcal.toDouble(),
          );
          final pieCard = _MacroPieCard(
            title: l10n.macroBreakdown,
            summary: summary,
          );

          if (isTablet) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                kpiRow,
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: barCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: pieCard),
                  ],
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              kpiRow,
              const SizedBox(height: 16),
              barCard,
              const SizedBox(height: 16),
              pieCard,
            ],
          );
        },
      ),
    );
  }
}

class _StatKpiCard extends StatelessWidget {
  const _StatKpiCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyBarCard extends StatelessWidget {
  const _WeeklyBarCard({
    required this.title,
    required this.weekly,
    required this.targetKcal,
  });

  final String title;
  final List<(DateTime day, double kcal)> weekly;
  final double targetKcal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxY = [
      targetKcal * 1.2,
      ...weekly.map((e) => e.$2 * 1.2),
    ].reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maxY < 1000 ? 2000 : maxY,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= weekly.length) {
                            return const SizedBox.shrink();
                          }
                          final d = weekly[idx].$1;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${d.day}/${d.month}',
                              style: const TextStyle(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(weekly.length, (i) {
                    final kcal = weekly[i].$2;
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: kcal,
                          width: 18,
                          borderRadius: BorderRadius.circular(6),
                          color: kcal > targetKcal
                              ? scheme.error
                              : scheme.primary,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroPieCard extends StatelessWidget {
  const _MacroPieCard({
    required this.title,
    required this.summary,
  });

  final String title;
  final DailyNutritionSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = summary.carbs + summary.protein + summary.fat;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: total == 0
                  ? Center(child: Text(l10n.noMealsYet, textAlign: TextAlign.center))
                  : PieChart(
                      PieChartData(
                        centerSpaceRadius: 42,
                        sectionsSpace: 3,
                        sections: [
                          PieChartSectionData(
                            value: summary.carbs,
                            color: Colors.amber.shade700,
                            title: '${l10n.carbs}\n${summary.carbs.round()}g',
                            radius: 56,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          PieChartSectionData(
                            value: summary.protein,
                            color: Colors.blue.shade600,
                            title: '${l10n.protein}\n${summary.protein.round()}g',
                            radius: 56,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          PieChartSectionData(
                            value: summary.fat,
                            color: Colors.orange.shade700,
                            title: '${l10n.fat}\n${summary.fat.round()}g',
                            radius: 56,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
