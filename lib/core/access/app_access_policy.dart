import 'package:smartsantren/features/auth/data/models/user_model.dart';

class AppAccessPolicy {
  const AppAccessPolicy._();

  static const bool directSantriAccessEnabled = false;
  static const bool showSantriDemoLogin = false;

  static bool canOpenDirectSantriDashboard(UserRole role) {
    return role == UserRole.santri && directSantriAccessEnabled;
  }
}
