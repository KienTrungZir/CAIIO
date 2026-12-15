import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/nutrition_calculator.dart';
import '../data/models/user_profile.dart';
import '../data/services/local_storage_service.dart';

final localStorageProvider = Provider<LocalStorageService>(
  (ref) => LocalStorageService(),
);

class SettingsState {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('vi'),
    this.profile = const UserProfile(),
    this.isLoading = false,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final UserProfile profile;
  final bool isLoading;

  MacroTargets get macroTargets =>
      NutritionCalculator.calculateMacroTargets(profile);

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    UserProfile? profile,
    bool? isLoading,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._storage) : super(const SettingsState(isLoading: true)) {
    _init();
  }

  final LocalStorageService _storage;

  Future<void> _init() async {
    try {
      final themeMode = await _storage.loadThemeMode();
      final locale = await _storage.loadLocale();
      final profile = await _storage.loadProfile();
      state = SettingsState(
        themeMode: themeMode,
        locale: locale,
        profile: profile,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _storage.saveThemeMode(mode);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _storage.saveLocale(locale);
  }

  Future<void> updateProfile(UserProfile profile) async {
    state = state.copyWith(profile: profile);
    await _storage.saveProfile(profile);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref.watch(localStorageProvider));
});
