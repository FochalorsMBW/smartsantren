import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Models ─────────────────────────────────────────────────────────────────
class SolariumAccentColor {
  final String name;
  final Color color;
  const SolariumAccentColor(this.name, this.color);
}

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

  static const List<SolariumAccentColor> presets = [
    SolariumAccentColor('Forest', Color(0xFF1B5E20)),
    SolariumAccentColor('Ocean', Color(0xFF0D47A1)),
    SolariumAccentColor('Royal', Color(0xFF6A1B9A)),
    SolariumAccentColor('Sunset', Color(0xFFEF6C00)),
    SolariumAccentColor('Ruby', Color(0xFFC62828)),
  ];

  ThemeCubit() : super(const ThemeState(ThemeMode.system));

  /// Load saved theme from shared_preferences on app start
  Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_key) ?? ThemeMode.system.index;
    final savedAccentValue = prefs.getInt(_accentKey);

    // Default to Forest if not found
    Color accent = presets.first.color;
    if (savedAccentValue != null) {
      accent = Color(savedAccentValue);
    }

    emit(ThemeState(ThemeMode.values[savedIndex], accentColor: accent));
  }

  /// Change theme and persist the choice
  Future<void> setTheme(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, mode.index);
    emit(ThemeState(mode, accentColor: state.accentColor));
  }

  Future<void> setAccentColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_accentKey, color.toARGB32());
    emit(ThemeState(state.mode, accentColor: color));
  }
}
