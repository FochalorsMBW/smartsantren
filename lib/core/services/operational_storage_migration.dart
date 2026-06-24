import 'package:shared_preferences/shared_preferences.dart';

class OperationalStorageMigration {
  static const _marker = 'operational_data_migrated_to_api_v1';
  static const _obsoleteKeys = [
    'smartsantren_users_v1',
    'smartsantren_santris_v1',
    'smartsantren_approval_requests_v1',
    'smartsantren_users_v2_blank',
    'smartsantren_santris_v2_blank',
    'smartsantren_approval_requests_v2_blank',
    'activity_notifications_v2_blank',
  ];

  static Future<void> run() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_marker) == true) return;

    for (final key in _obsoleteKeys) {
      await prefs.remove(key);
    }
    await prefs.setBool(_marker, true);
  }
}
