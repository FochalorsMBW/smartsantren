import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── State ──────────────────────────────────────────────────────────────────
class SettingsState {
  final double fontSize;
  final bool notificationsEnabled;
  final String language;

  const SettingsState({
    required this.fontSize,
    required this.notificationsEnabled,
    required this.language,
  });

  SettingsState copyWith({
    double? fontSize,
    bool? notificationsEnabled,
    String? language,
  }) {
    return SettingsState(
      fontSize: fontSize ?? this.fontSize,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
    );
  }
}

// ─── Cubit ──────────────────────────────────────────────────────────────────
class SettingsCubit extends Cubit<SettingsState> {
  static const _keyFontSize = 'settings_font_size';
  static const _keyNotifications = 'settings_notifications';
  static const _keyLanguage = 'settings_language';

  SettingsCubit()
    : super(
        const SettingsState(
          fontSize: 14.0,
          notificationsEnabled: true,
          language: 'Bahasa Indonesia',
        ),
      );

  /// Load settings from shared_preferences
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final fontSize = prefs.getDouble(_keyFontSize) ?? 14.0;
    final notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
    final language = prefs.getString(_keyLanguage) ?? 'Bahasa Indonesia';

    emit(
      SettingsState(
        fontSize: fontSize,
        notificationsEnabled: notificationsEnabled,
        language: language,
      ),
    );
  }

  /// Change global font size
  Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, size);
    emit(state.copyWith(fontSize: size));
  }

  /// Toggle in-app activity notifications.
  Future<void> toggleNotifications(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, enabled);
    emit(state.copyWith(notificationsEnabled: enabled));
  }

  /// Set app language
  Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
    emit(state.copyWith(language: lang));
  }
}
