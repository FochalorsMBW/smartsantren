import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';

abstract class SantriRepository {
  List<UserModel> get users;
  List<SantriModel> get santris;

  List<SantriModel> getAssignedSantris(String mentorId);
  List<SantriModel> getUnassignedSantris();

  void assignSantri(String santriId, String? mentorId);
  void addUser(UserModel user, {String? initialTarget});
  void updateSantriPersonalia(String id, Map<String, String> personalia);
  void updateUserPersonalia(String id, Map<String, String> personalia);
  String generateNextId(UserRole role);
  void updateSantriProgress(String santriId, Map<String, dynamic> data);
  void deleteSantri(String id);
  void deleteUser(String id);

  // For reactivity in Clean Architecture, we can use a Stream or a listener pattern.
  // Given the existing codebase uses ChangeNotifier, we'll keep the listener support
  // in the implementation but the interface will focus on the data.
  void addListener(VoidCallback listener);
  void removeListener(VoidCallback listener);
}

typedef VoidCallback = void Function();
