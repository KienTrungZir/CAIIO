import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/nutrition_calculator.dart';
import '../../data/models/user_profile.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../providers/settings_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _ageCtrl;
  late Gender _gender;
  late FitnessGoal _goal;

  @override
  void initState() {
    super.initState();
    final p = ref.read(settingsProvider).profile;
    _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(0));
    _heightCtrl = TextEditingController(text: p.heightCm.toStringAsFixed(0));
    _ageCtrl = TextEditingController(text: p.age.toString());
    _gender = p.gender;
    _goal = p.goal;
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final updated = ref.read(settingsProvider).profile.copyWith(
          weightKg: double.parse(_weightCtrl.text.trim()),
          heightCm: double.parse(_heightCtrl.text.trim()),
          age: int.parse(_ageCtrl.text.trim()),
          gender: _gender,
          goal: _goal,
        );
    await ref.read(settingsProvider.notifier).updateProfile(updated);
    final newTarget = NutritionCalculator.calculateDailyCalorieTarget(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.dailyGoalUpdated(newTarget))),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bodyProfile)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.weightKg),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n < 25 || n > 250) return '25 - 250 kg';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.heightCm),
                  validator: (v) {
                    final n = double.tryParse(v ?? '');
                    if (n == null || n < 100 || n > 240) return '100 - 240 cm';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: l10n.ageYears),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n < 10 || n > 100) return '10 - 100';
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.gender,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SegmentedButton<Gender>(
                  segments: [
                    ButtonSegment(value: Gender.male, label: Text(l10n.male)),
                    ButtonSegment(value: Gender.female, label: Text(l10n.female)),
                  ],
                  selected: {_gender},
                  onSelectionChanged: (s) => setState(() => _gender = s.first),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.goal,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SegmentedButton<FitnessGoal>(
                  segments: [
                    ButtonSegment(
                      value: FitnessGoal.lose,
                      label: Text(l10n.goalLose),
                    ),
                    ButtonSegment(
                      value: FitnessGoal.maintain,
                      label: Text(l10n.goalMaintain),
                    ),
                    ButtonSegment(
                      value: FitnessGoal.gain,
                      label: Text(l10n.goalGain),
                    ),
                  ],
                  selected: {_goal},
                  onSelectionChanged: (s) => setState(() => _goal = s.first),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.saveProfile),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
