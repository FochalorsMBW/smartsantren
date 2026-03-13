import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── State ──────────────────────────────────────────────────────────────────
class ThemeState {
  final ThemeMode mode;
  const ThemeState(this.mode);
}

// ─── Cubit ──────────────────────────────────────────────────────────────────
class ThemeCubit extends Cubit<ThemeState> {
  static const _key = 'solarium_theme_mode';

  ThemeCubit() : super(const ThemeState(ThemeMode.system));

  /// Load saved theme from shared_preferences on app start
  Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_key) ?? ThemeMode.system.index;
    emit(ThemeState(ThemeMode.values[savedIndex]));
  }

  /// Change theme and persist the choice
  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
    emit(ThemeState(mode));
  }

  ThemeMode get currentMode => state.mode;
}
