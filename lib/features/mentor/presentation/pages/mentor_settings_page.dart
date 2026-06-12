import 'package:flutter/material.dart';

import 'package:smartsantren/features/profile/presentation/pages/app_preferences_page.dart';

class MentorSettingsPage extends StatelessWidget {
  const MentorSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPreferencesPage();
  }
}

/// Backward-compatible wrapper for mentor dashboard tabs.
class MentorSettingsPanel extends StatelessWidget {
  const MentorSettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPreferencesPanel();
  }
}
