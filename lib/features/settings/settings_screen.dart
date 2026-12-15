import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../providers/meal_diary_provider.dart';
import '../../providers/settings_provider.dart';
import '../profile/profile_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final isDark = settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: Text(l10n.darkMode),
                      value: isDark,
                      onChanged: (v) =>
                          ref.read(settingsProvider.notifier).toggleDarkMode(v),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(l10n.language),
                      trailing: SegmentedButton<String>(
                        segments: [
                          ButtonSegment(value: 'vi', label: Text(l10n.vietnamese)),
                          ButtonSegment(value: 'en', label: Text(l10n.english)),
                        ],
                        selected: {settings.locale.languageCode},
                        onSelectionChanged: (s) => ref
                            .read(settingsProvider.notifier)
                            .setLocale(Locale(s.first)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(l10n.bodyProfile),
                  subtitle: Text(
                    '${l10n.target}: ${settings.macroTargets.calories} kcal/day',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.delete_sweep_outlined,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    l10n.clearAllMeals,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  onTap: () =>
                      ref.read(mealDiaryProvider.notifier).clearTodayMeals(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
