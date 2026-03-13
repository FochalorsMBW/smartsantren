import 'package:flutter/foundation.dart';
import '../../domain/repositories/santri_repository.dart';
import '../datasources/mock_santri_datasource.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';

class SantriRepositoryImpl extends ChangeNotifier implements SantriRepository {
  // Singleton pattern preserved for current state management compatibility
  static final SantriRepositoryImpl _instance =
      SantriRepositoryImpl._internal();
  factory SantriRepositoryImpl() => _instance;

  final List<UserModel> _users;
  final List<SantriModel> _santris;

  SantriRepositoryImpl._internal()
    : _users = MockSantriDataSource().users,
      _santris = MockSantriDataSource().santris;

  @override
  List<UserModel> get users => List.unmodifiable(_users);

  @override
  List<SantriModel> get santris => List.unmodifiable(_santris);

  @override
  List<SantriModel> getAssignedSantris(String mentorId) {
    return _santris.where((s) => s.mentorId == mentorId).toList();
  }

  @override
  List<SantriModel> getUnassignedSantris() {
    return _santris.where((s) => s.mentorId == null).toList();
  }

  @override
  void assignSantri(String santriId, String? mentorId) {
    final idx = _santris.indexWhere((s) => s.id == santriId);
    if (idx != -1) {
      final old = _santris[idx];
      _santris[idx] = SantriModel(
        id: old.id,
        name: old.name,
        progressList: old.progressList,
        history: old.history,
        tadarusHistory: old.tadarusHistory,
        sholatRecords: old.sholatRecords,
        photoUrl: old.photoUrl,
        mentorId: mentorId,
        personalia: old.personalia,
      );
      notifyListeners();
    }
  }

  @override
  void addUser(UserModel user, {String? initialTarget}) {
    _users.add(user);
    if (user.role == UserRole.santri) {
      _santris.add(
        SantriModel(
          id: user.id,
          name: user.name,
          progressList: [
            SurahProgress(
              surahName: initialTarget ?? "An-Naba'",
              completedAyahs: 0,
            ),
          ],
          history: [],
          photoUrl:
              'https://ui-avatars.com/api/?name=${user.name.replaceAll(' ', '+')}',
        ),
      );
    }
    notifyListeners();
  }

  @override
  void updateSantriPersonalia(String id, Map<String, String> personalia) {
    final idx = _santris.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final old = _santris[idx];

      // Update name if provided in personalia map
      String currentName = old.name;
      if (personalia.containsKey('name')) {
        currentName = personalia['name']!;
      }

      // Special handling for 'target' key to sync with progressList
      List<SurahProgress> newList = List.from(old.progressList);
      if (personalia.containsKey('target')) {
        final newTarget = personalia['target']!;
        if (newTarget.isEmpty) {
          if (newList.isNotEmpty) {
            newList.removeAt(0);
          }
        } else {
          if (newList.isNotEmpty) {
            newList[0] = SurahProgress(
              surahName: newTarget,
              completedAyahs: newList[0].completedAyahs,
            );
          } else {
            newList.add(SurahProgress(surahName: newTarget, completedAyahs: 0));
          }
        }
      }

      _santris[idx] = SantriModel(
        id: old.id,
        name: currentName,
        progressList: newList,
        history: old.history,
        tadarusHistory: old.tadarusHistory,
        sholatRecords: old.sholatRecords,
        photoUrl: old.photoUrl,
        mentorId: old.mentorId,
        personalia: {...old.personalia, ...personalia},
      );
      notifyListeners();
    }
  }

  @override
  String generateNextId(UserRole role) {
    if (role == UserRole.santri) {
      // Find IDs that match S followed by digits
      final santriIds =
          _santris
              .map((s) => s.id)
              .where((id) => id.startsWith('S') && id.length > 1)
              .toList();

      if (santriIds.isEmpty) return 'S001';

      final numbers =
          santriIds
              .map((id) => int.tryParse(id.substring(1)) ?? 0)
              .where((n) => n > 0)
              .toList();

      if (numbers.isEmpty) return 'S001';

      final maxNum = numbers.reduce((a, b) => a > b ? a : b);
      return 'S${(maxNum + 1).toString().padLeft(3, '0')}';
    } else {
      // Mentor/Admin: find highest numeric ID
      final numericIds =
          _users
              .map((u) => int.tryParse(u.id) ?? 0)
              .where((id) => id > 0)
              .toList();

      if (numericIds.isEmpty) return '1';
      final maxId = numericIds.reduce((a, b) => a > b ? a : b);
      return (maxId + 1).toString();
    }
  }

  @override
  void updateUserPersonalia(String id, Map<String, String> personalia) {
    final idx = _users.indexWhere((u) => u.id == id);
    if (idx != -1) {
      final old = _users[idx];
      _users[idx] = UserModel(
        id: old.id,
        name: old.name,
        email: old.email,
        role: old.role,
        personalia: {...old.personalia, ...personalia},
      );
      notifyListeners();
    }
  }

  @override
  void updateSantriProgress(String santriId, Map<String, dynamic> data) {
    final idx = _santris.indexWhere((s) => s.id == santriId);
    if (idx == -1) return;

    final santri = _santris[idx];
    final surahName = data['surahName'] as String;
    final endAyat = data['endAyat'] as int;

    final newList = List<SurahProgress>.from(santri.progressList);
    final pIndex = newList.indexWhere((p) => p.surahName == surahName);

    if (pIndex != -1) {
      if (endAyat > newList[pIndex].completedAyahs) {
        newList[pIndex] = SurahProgress(
          surahName: surahName,
          completedAyahs: endAyat,
        );
      }
    } else {
      newList.add(SurahProgress(surahName: surahName, completedAyahs: endAyat));
    }

    final newHistory = List<SetoranLog>.from(santri.history);
    newHistory.insert(
      0,
      SetoranLog(
        surahName: surahName,
        startAyat: data['startAyat'] as int,
        endAyat: endAyat,
        date: data['date'] as DateTime,
        type: data['type'] as String? ?? 'Ziyadah',
        assessment: Map<String, int>.from(data['assessment'] ?? {}),
        notes: data['notes'] as String?,
        mentorName: 'Ust. Fulan',
      ),
    );

    _santris[idx] = SantriModel(
      id: santri.id,
      name: santri.name,
      photoUrl: santri.photoUrl,
      progressList: newList,
      history: newHistory,
      tadarusHistory: santri.tadarusHistory,
      sholatRecords: santri.sholatRecords,
      mentorId: santri.mentorId,
      personalia: santri.personalia,
    );
    notifyListeners();
  }

  @override
  void deleteSantri(String id) {
    _santris.removeWhere((s) => s.id == id);
    _users.removeWhere((u) => u.id == id && u.role == UserRole.santri);
    notifyListeners();
  }

  @override
  void deleteUser(String id) {
    _users.removeWhere((u) => u.id == id);
    _santris.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
