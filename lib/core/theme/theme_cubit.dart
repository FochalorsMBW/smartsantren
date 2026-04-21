import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── State ──────────────────────────────────────────────────────────────────
class ThemeState {
  final ThemeMode mode;
  final Color accentColor;
  const ThemeState(this.mode, {this.accentColor = const Color(0xFF1B5E20)});
}

// ─── Cubit ──────────────────────────────────────────────────────────────────
class ThemeCubit extends Cubit<ThemeState> {
  static const _key = 'solarium_theme_mode';
  static const _accentKey = 'solarium_accent_color';
  static const presets = <Color>[
    Color(0xFF1B5E20),
    Color(0xFF0D47A1),
    Color(0xFF6A1B9A),
    Color(0xFFEF6C00),
    Color(0xFFC62828),
  ];

  ThemeCubit() : super(const ThemeState(ThemeMode.system));

  /// Load saved theme from shared_preferences on app start
  Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_key) ?? ThemeMode.system.index;
    final savedAccent = prefs.getInt(_accentKey);
    emit(
      ThemeState(
        ThemeMode.values[savedIndex],
        accentColor: Color(savedAccent ?? presets.first.value),
      ),
    );
  }

  /// Change theme and persist the choice
  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
    emit(ThemeState(mode, accentColor: state.accentColor));
  }

  ThemeMode get currentMode => state.mode;

  Future<void> setAccentColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, color.value);
    emit(ThemeState(state.mode, accentColor: color));
  }
}
