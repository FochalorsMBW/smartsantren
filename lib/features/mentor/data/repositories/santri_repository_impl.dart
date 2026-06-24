import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/santri_repository.dart';
import '../../domain/entities/approval_request.dart';
import '../../domain/entities/directory_models.dart';
import '../../domain/entities/santri_search_index.dart';
import '../datasources/mock_santri_datasource.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';

class SantriRepositoryImpl extends ChangeNotifier implements SantriRepository {
  // Singleton pattern preserved for current state management compatibility
  static final SantriRepositoryImpl _instance =
      SantriRepositoryImpl._internal();
  factory SantriRepositoryImpl() => _instance;

  static const _usersStorageKey = 'smartsantren_users_v2_blank';
  static const _santrisStorageKey = 'smartsantren_santris_v2_blank';
  static const _approvalRequestsStorageKey =
      'smartsantren_approval_requests_v2_blank';
  static const _westSumatraProvinceName = 'Sumatera Barat';

  final List<UserModel> _users;
  final List<SantriModel> _santris;
  final List<ApprovalRequest> _approvalRequests;
  String? _lastTemporaryPassword;

  SantriRepositoryImpl._internal()
    : _users = MockSantriDataSource().users,
      _santris = MockSantriDataSource().santris,
      _approvalRequests = <ApprovalRequest>[];

  @override
  List<UserModel> get users => List.unmodifiable(_users);

  @override
  List<SantriModel> get santris => List.unmodifiable(_santris);

  @override
  List<ApprovalRequest> get approvalRequests {
    final sorted = List<ApprovalRequest>.from(_approvalRequests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  @override
  String? get lastTemporaryPassword => _lastTemporaryPassword;

  @override
  int get totalAdminCount =>
      _users.where((user) => user.role == UserRole.admin).length;

  @override
  int get totalMentorCount =>
      _users.where((user) => user.role == UserRole.mentor).length;

  @override
  int get totalSantriCount => _santris.length;

  @override
  int get unassignedSantriCount =>
      _santris.where((santri) => santri.mentorId == null).length;

  @override
  int get pendingApprovalCount =>
      _approvalRequests.where((request) => request.isPending).length;

  @override
  int get recordsNeedCheckCount {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return _santris.where((santri) {
      final hasSetoran = santri.history.any((item) => item.date.isAfter(since));
      final hasTilawah = santri.tadarusHistory.any(
        (item) => item.date.isAfter(since),
      );
      final hasSholat = santri.sholatRecords.any(
        (item) => item.date.isAfter(since),
      );
      return !hasSetoran || !hasTilawah || !hasSholat;
    }).length;
  }

  @override
  int get mentorLoadAttentionCount {
    final mentors = _users.where((user) => user.role == UserRole.mentor);
    return mentors.where((mentor) {
      final count =
          _santris.where((santri) => santri.mentorId == mentor.id).length;
      return count == 0 || count >= 30;
    }).length;
  }

  List<UserModel> _blankUsers() => [
    UserModel(
      id: '1',
      name: 'Admin Pusat',
      email: 'admin@smartsantren.id',
      role: UserRole.admin,
      personalia: {'gender': 'L'},
    ),
  ];

  Future<void> loadPersistedData({bool seedWhenEmpty = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final encodedUsers = prefs.getString(_usersStorageKey);
    final encodedSantris = prefs.getString(_santrisStorageKey);
    final encodedRequests = prefs.getString(_approvalRequestsStorageKey);

    if (encodedUsers == null ||
        encodedUsers.isEmpty ||
        encodedSantris == null ||
        encodedSantris.isEmpty) {
      if (!seedWhenEmpty) {
        await resetToBlankData();
        return;
      }
      await _persistAll();
      return;
    }

    try {
      final decodedUsers = jsonDecode(encodedUsers);
      final decodedSantris = jsonDecode(encodedSantris);
      final decodedRequests =
          encodedRequests == null || encodedRequests.isEmpty
              ? const <Object>[]
              : jsonDecode(encodedRequests);
      if (decodedUsers is! List || decodedSantris is! List) {
        await _persistAll();
        return;
      }
      if (decodedRequests is! List) {
        await _persistAll();
        return;
      }

      _users
        ..clear()
        ..addAll(
          decodedUsers.whereType<Map>().map(
            (json) => UserModel.fromJson(Map<String, dynamic>.from(json)),
          ),
        );
      _santris
        ..clear()
        ..addAll(
          decodedSantris.whereType<Map>().map(
            (json) => SantriModel.fromJson(Map<String, dynamic>.from(json)),
          ),
        );
      _approvalRequests
        ..clear()
        ..addAll(
          decodedRequests.whereType<Map>().map(
            (json) => ApprovalRequest.fromJson(Map<String, dynamic>.from(json)),
          ),
        );
      notifyListeners();
    } catch (_) {
      await _persistAll();
    }
  }

  Future<void> resetToSeedData() async {
    final seed = MockSantriDataSource();
    _users
      ..clear()
      ..addAll(seed.users);
    _santris
      ..clear()
      ..addAll(seed.santris);
    _approvalRequests.clear();
    await _persistAll();
    notifyListeners();
  }

  Future<void> resetToBlankData() async {
    _users
      ..clear()
      ..addAll(_blankUsers());
    _santris.clear();
    _approvalRequests.clear();
    await _persistAll();
    notifyListeners();
  }

  Future<void> _persistUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _usersStorageKey,
      jsonEncode(_users.map((user) => user.toJson()).toList()),
    );
  }

  Future<void> _persistSantris() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _santrisStorageKey,
      jsonEncode(_santris.map((santri) => santri.toJson()).toList()),
    );
  }

  Future<void> _persistApprovalRequests() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _approvalRequestsStorageKey,
      jsonEncode(_approvalRequests.map((request) => request.toJson()).toList()),
    );
  }

  Future<void> _persistAll() async {
    await Future.wait([
      _persistUsers(),
      _persistSantris(),
      _persistApprovalRequests(),
    ]);
  }

  void _commit() {
    unawaited(_persistAll().catchError((_) {}));
    notifyListeners();
  }

  @override
  Future<DirectoryPage<SantriDirectoryItem>> fetchSantriDirectory(
    DirectoryQuery query,
  ) async {
    final mentorNames = _mentorNamesById();
    final filtered =
        _filteredSantris(query).toList()
          ..sort((a, b) => _compareSantri(a, b, query));
    return _page(
      filtered
          .map(
            (santri) => SantriDirectoryItem.fromModel(
              santri,
              mentorName:
                  santri.mentorId == null ? null : mentorNames[santri.mentorId],
            ),
          )
          .toList(),
      query,
    );
  }

  @override
  Future<DirectoryPage<MentorDirectoryItem>> fetchMentorDirectory(
    DirectoryQuery query,
  ) async {
    final counts = _santriCountsByMentorId();
    final filtered =
        _filteredMentors(query).toList()
          ..sort((a, b) => _compareUser(a, b, query));
    return _page(
      filtered
          .map(
            (mentor) => MentorDirectoryItem.fromUser(
              mentor,
              santriCount: counts[mentor.id] ?? 0,
            ),
          )
          .toList(),
      query,
    );
  }

  @override
  Future<SantriModel?> fetchSantriDetail(String id) async {
    return getSantriById(id);
  }

  @override
  Future<UserModel?> fetchMentorDetail(String id) async {
    for (final user in _users) {
      if (user.id == id && user.role == UserRole.mentor) return user;
    }
    return null;
  }

  @override
  Future<DirectoryPage<SantriDirectoryItem>> fetchAssignedSantris(
    String mentorId,
    DirectoryQuery query,
  ) async {
    final mentorNames = _mentorNamesById();
    final filtered =
        _filteredSantris(
            query,
          ).where((santri) => santri.mentorId == mentorId).toList()
          ..sort((a, b) => _compareSantri(a, b, query));
    return _page(
      filtered
          .map(
            (santri) => SantriDirectoryItem.fromModel(
              santri,
              mentorName:
                  santri.mentorId == null ? null : mentorNames[santri.mentorId],
            ),
          )
          .toList(),
      query,
    );
  }

  @override
  SantriModel? getSantriById(String id) {
    for (final santri in _santris) {
      if (santri.id == id) return santri;
    }
    return null;
  }

  Iterable<SantriModel> _filteredSantris(DirectoryQuery query) {
    final normalizedSearch = SantriSearchIndex.normalize(query.search);
    final mentorNames = _mentorNamesById();
    final mentorCodes = {
      for (final user in _users.where((u) => u.role == UserRole.mentor))
        user.id: _mentorDisplayCode(user),
    };
    return _santris.where((santri) {
      if (!_matchesStatus(santri.personalia['status'], query.status)) {
        return false;
      }
      if (!_matchesGender(santri.personalia['gender'], query.gender)) {
        return false;
      }
      if (query.mentorFilter == 'Tanpa Mentor' && santri.mentorId != null) {
        return false;
      }
      if (normalizedSearch.isEmpty) return true;
      return SantriSearchIndex.matchesSantri(
        santri,
        normalizedSearch,
        mentorNamesById: mentorNames,
        mentorCodesById: mentorCodes,
      );
    });
  }

  Iterable<UserModel> _filteredMentors(DirectoryQuery query) {
    final normalizedSearch = SantriSearchIndex.normalize(query.search);
    return _users.where((user) {
      if (user.role != UserRole.mentor) return false;
      if (!_matchesStatus(user.personalia['status'], query.status)) {
        return false;
      }
      if (!_matchesGender(user.personalia['gender'], query.gender)) {
        return false;
      }
      if (normalizedSearch.isEmpty) return true;

      return SantriSearchIndex.matchesMentor(user, normalizedSearch);
    });
  }

  String _mentorDisplayCode(UserModel mentor) {
    final explicitCode = mentor.personalia['mentorCode'];
    if (explicitCode != null && explicitCode.trim().isNotEmpty) {
      return explicitCode.trim();
    }
    final numeric = int.tryParse(mentor.id);
    if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
    if (mentor.id.toUpperCase().startsWith('M')) return mentor.id.toUpperCase();
    final clean = SantriSearchIndex.normalize(mentor.id).replaceAll(' ', '');
    return 'M${clean.toUpperCase()}';
  }

  UserModel? _mentorById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final user in _users) {
      if (user.id == id && user.role == UserRole.mentor) return user;
    }
    return null;
  }

  String _generateRequestId(String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return '$prefix-$stamp-${_approvalRequests.length + 1}';
  }

  String _generateNextSantriIdIncludingPending() {
    final ids = <String>[
      ..._santris.map((santri) => santri.id),
      ..._approvalRequests
          .where((request) => request.type == ApprovalRequestType.registration)
          .map((request) => request.santriId),
    ];
    final numbers =
        ids
            .where((id) => id.startsWith('S') && id.length > 1)
            .map((id) => int.tryParse(id.substring(1)) ?? 0)
            .where((number) => number > 0)
            .toList();
    if (numbers.isEmpty) return 'S001';
    final maxNum = numbers.reduce((a, b) => a > b ? a : b);
    return 'S${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  void _validateNoPendingRegistrationForName(String name) {
    final normalizedName = name.trim().toLowerCase();
    final exists = _approvalRequests.any(
      (request) =>
          request.type == ApprovalRequestType.registration &&
          request.status == ApprovalRequestStatus.pending &&
          request.santriName.trim().toLowerCase() == normalizedName,
    );
    if (exists) {
      throw ArgumentError('Nama santri sudah memiliki pengajuan aktif.');
    }
  }

  int _compareSantri(
    SantriModel left,
    SantriModel right,
    DirectoryQuery query,
  ) {
    final direction = query.sortDirection;
    final primary =
        query.sortField == 'id'
            ? left.id.compareTo(right.id)
            : left.name.toLowerCase().compareTo(right.name.toLowerCase());
    if (primary != 0) {
      return direction == DirectorySortDirection.ascending ? primary : -primary;
    }
    return left.id.compareTo(right.id);
  }

  int _compareUser(UserModel left, UserModel right, DirectoryQuery query) {
    final direction = query.sortDirection;
    final primary =
        query.sortField == 'id'
            ? left.id.compareTo(right.id)
            : left.name.toLowerCase().compareTo(right.name.toLowerCase());
    if (primary != 0) {
      return direction == DirectorySortDirection.ascending ? primary : -primary;
    }
    return left.id.compareTo(right.id);
  }

  bool _matchesStatus(String? actualStatus, String selectedStatus) {
    if (selectedStatus == 'Semua') return true;
    return (actualStatus ?? 'Aktif') == selectedStatus;
  }

  bool _matchesGender(String? actualGender, String selectedGender) {
    if (selectedGender == 'Semua') return true;
    if (selectedGender == 'Laki-laki' || selectedGender == 'Ustadz') {
      return actualGender == 'L';
    }
    if (selectedGender == 'Perempuan' || selectedGender == 'Ustadzah') {
      return actualGender == 'P';
    }
    return true;
  }

  Map<String, String> _mentorNamesById() {
    return {
      for (final user in _users)
        if (user.role == UserRole.mentor) user.id: user.name,
    };
  }

  Map<String, int> _santriCountsByMentorId() {
    final counts = <String, int>{};
    for (final santri in _santris) {
      final mentorId = santri.mentorId;
      if (mentorId == null) continue;
      counts[mentorId] = (counts[mentorId] ?? 0) + 1;
    }
    return counts;
  }

  DirectoryPage<T> _page<T>(List<T> items, DirectoryQuery query) {
    final total = items.length;
    final limit = query.limit.clamp(1, 100).toInt();
    final start = _offsetFromCursor(query.cursor).clamp(0, total).toInt();
    final end = (start + limit).clamp(0, total).toInt();
    final pageItems = items.sublist(start, end);
    final hasMore = end < total;
    return DirectoryPage<T>(
      items: pageItems,
      nextCursor: hasMore ? 'offset:$end' : null,
      hasMore: hasMore,
      totalCount: total,
    );
  }

  int _offsetFromCursor(String? cursor) {
    if (cursor == null || cursor.isEmpty) return 0;
    if (!cursor.startsWith('offset:')) return 0;
    return int.tryParse(cursor.substring('offset:'.length)) ?? 0;
  }

  @override
  SantriModel? findSantriForUser(UserModel user) {
    final linkedSantriId = user.personalia['santriId'];
    if (linkedSantriId != null && linkedSantriId.isNotEmpty) {
      final linkedSantri = getSantriById(linkedSantriId);
      if (linkedSantri != null) return linkedSantri;
    }

    final byUserId = getSantriById(user.id);
    if (byUserId != null) return byUserId;

    final normalizedName = user.name.trim().toLowerCase();
    for (final santri in _santris) {
      if (santri.name.trim().toLowerCase() == normalizedName) {
        return santri;
      }
    }

    return null;
  }

  @override
  List<SantriModel> getAssignedSantris(String mentorId) {
    return _santris.where((s) => s.mentorId == mentorId).toList();
  }

  @override
  List<SantriModel> getUnassignedSantris() {
    return _santris.where((s) => s.mentorId == null).toList();
  }

  @override
  List<ApprovalRequest> getPendingApprovalRequests() {
    return approvalRequests
        .where((request) => request.status == ApprovalRequestStatus.pending)
        .toList(growable: false);
  }

  @override
  ApprovalRequest submitSantriRegistrationRequest({
    required String santriName,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    String? targetSurahName,
    Map<String, String> personalia = const {},
    String? reason,
  }) {
    final normalizedName = _compactText(santriName);
    _validateName(normalizedName);
    _validateDuplicateName(
      normalizedName,
      UserRole.santri,
      exceptId: '__pending__',
    );
    _validateNoPendingRegistrationForName(normalizedName);

    final normalizedPersonalia = _normalizedPersonalia({
      ...personalia,
      'name': normalizedName,
      if (targetSurahName != null && targetSurahName.trim().isNotEmpty)
        'target': targetSurahName,
    });
    final generatedId = _generateNextSantriIdIncludingPending();
    final request = ApprovalRequest(
      id: _generateRequestId('REG'),
      type: ApprovalRequestType.registration,
      status: ApprovalRequestStatus.pending,
      santriId: generatedId,
      santriName: normalizedName,
      requestedById: requestedById,
      requestedByName: _compactText(requestedByName),
      requestedByRole: requestedByRole,
      toMentorId:
          requestedByRole == UserRole.mentor && requestedById.isNotEmpty
              ? requestedById
              : null,
      toMentorName:
          requestedByRole == UserRole.mentor && requestedByName.isNotEmpty
              ? _compactText(requestedByName)
              : null,
      targetSurahName:
          targetSurahName == null || targetSurahName.trim().isEmpty
              ? null
              : _compactText(targetSurahName),
      personalia: {...normalizedPersonalia, 'santriId': generatedId},
      reason:
          reason == null || reason.trim().isEmpty ? null : _compactText(reason),
      createdAt: DateTime.now(),
    );
    _approvalRequests.insert(0, request);
    _commit();
    return request;
  }

  @override
  ApprovalRequest submitMentorTransferRequest({
    required String santriId,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    required String toMentorId,
    String? reason,
  }) {
    final santri = getSantriById(santriId);
    if (santri == null) {
      throw ArgumentError('Santri tidak ditemukan.');
    }
    final targetMentor = _users.firstWhere(
      (user) => user.id == toMentorId && user.role == UserRole.mentor,
      orElse: () => throw ArgumentError('Mentor tujuan tidak ditemukan.'),
    );
    if (santri.mentorId == toMentorId) {
      throw ArgumentError('Santri sudah berada pada mentor tersebut.');
    }
    if (_approvalRequests.any(
      (request) =>
          request.type == ApprovalRequestType.transfer &&
          request.status == ApprovalRequestStatus.pending &&
          request.santriId == santriId,
    )) {
      throw ArgumentError(
        'Santri ini sudah memiliki pengajuan transfer aktif.',
      );
    }

    final fromMentor = _mentorById(santri.mentorId);
    final request = ApprovalRequest(
      id: _generateRequestId('TRF'),
      type: ApprovalRequestType.transfer,
      status: ApprovalRequestStatus.pending,
      santriId: santri.id,
      santriName: santri.name,
      requestedById: requestedById,
      requestedByName: _compactText(requestedByName),
      requestedByRole: requestedByRole,
      fromMentorId: fromMentor?.id,
      fromMentorName: fromMentor?.name,
      toMentorId: targetMentor.id,
      toMentorName: targetMentor.name,
      targetSurahName:
          santri.progressList.isEmpty
              ? null
              : santri.progressList.first.surahName,
      personalia: santri.personalia,
      reason:
          reason == null || reason.trim().isEmpty ? null : _compactText(reason),
      createdAt: DateTime.now(),
    );
    _approvalRequests.insert(0, request);
    _commit();
    return request;
  }

  @override
  void approveApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  }) {
    final idx = _approvalRequests.indexWhere(
      (request) => request.id == requestId,
    );
    if (idx == -1) throw ArgumentError('Pengajuan tidak ditemukan.');
    final request = _approvalRequests[idx];
    if (!request.isPending) {
      throw ArgumentError('Pengajuan sudah diproses.');
    }

    switch (request.type) {
      case ApprovalRequestType.registration:
        _addUserToStore(
          UserModel(
            id: request.santriId,
            name: request.santriName,
            email: '${request.santriId.toLowerCase()}@smartsantren.local',
            role: UserRole.santri,
            personalia: request.personalia,
          ),
          initialTarget: request.targetSurahName,
        );
        if (request.toMentorId != null && request.toMentorId!.isNotEmpty) {
          _assignSantriInStore(request.santriId, request.toMentorId);
        }
        break;
      case ApprovalRequestType.transfer:
        _assignSantriInStore(request.santriId, request.toMentorId);
        break;
    }

    _approvalRequests[idx] = request.copyWith(
      status: ApprovalRequestStatus.approved,
      decidedById: approverId,
      decidedByName: approverName,
      decidedAt: DateTime.now(),
      decisionNote: note,
    );
    _commit();
  }

  @override
  void rejectApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  }) {
    final idx = _approvalRequests.indexWhere(
      (request) => request.id == requestId,
    );
    if (idx == -1) throw ArgumentError('Pengajuan tidak ditemukan.');
    final request = _approvalRequests[idx];
    if (!request.isPending) {
      throw ArgumentError('Pengajuan sudah diproses.');
    }
    _approvalRequests[idx] = request.copyWith(
      status: ApprovalRequestStatus.rejected,
      decidedById: approverId,
      decidedByName: approverName,
      decidedAt: DateTime.now(),
      decisionNote: note,
    );
    _commit();
  }

  @override
  void assignSantri(String santriId, String? mentorId) {
    if (_assignSantriInStore(santriId, mentorId)) {
      _commit();
    }
  }

  bool _assignSantriInStore(String santriId, String? mentorId) {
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
      return true;
    }
    return false;
  }

  @override
  void addUser(UserModel user, {String? initialTarget}) {
    _addUserToStore(user, initialTarget: initialTarget);
    _commit();
  }

  void _addUserToStore(UserModel user, {String? initialTarget}) {
    final normalizedUser = _normalizedUser(user);
    _validateNewUser(normalizedUser);

    final userToStore =
        normalizedUser.role == UserRole.santri
            ? UserModel(
              id: normalizedUser.id,
              name: normalizedUser.name,
              email: normalizedUser.email,
              role: normalizedUser.role,
              personalia: {
                ...normalizedUser.personalia,
                'santriId': normalizedUser.id,
              },
            )
            : normalizedUser;

    _users.add(userToStore);
    if (userToStore.role == UserRole.santri) {
      _santris.add(
        SantriModel(
          id: userToStore.id,
          name: userToStore.name,
          progressList: [
            SurahProgress(
              surahName:
                  initialTarget == null || initialTarget.trim().isEmpty
                      ? "An-Naba'"
                      : initialTarget.trim(),
              completedAyahs: 0,
            ),
          ],
          history: [],
          photoUrl:
              'https://ui-avatars.com/api/?name=${userToStore.name.replaceAll(' ', '+')}',
          personalia: userToStore.personalia,
        ),
      );
    }
  }

  @override
  void updateSantriPersonalia(String id, Map<String, String> personalia) {
    final idx = _santris.indexWhere((s) => s.id == id);
    if (idx != -1) {
      final old = _santris[idx];
      final normalizedPersonalia = _normalizedPersonalia(personalia);
      _validatePersonaliaUpdate(
        id: id,
        role: UserRole.santri,
        personalia: normalizedPersonalia,
      );

      // Update name if provided in personalia map
      String currentName = old.name;
      if (normalizedPersonalia.containsKey('name')) {
        currentName = normalizedPersonalia['name']!;
      }

      // Special handling for 'target' key to sync with progressList
      List<SurahProgress> newList = List.from(old.progressList);
      if (normalizedPersonalia.containsKey('target')) {
        final newTarget = normalizedPersonalia['target']!;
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
        personalia: {...old.personalia, ...normalizedPersonalia},
      );
      _commit();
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
    } else if (role == UserRole.mentor) {
      final mentorIds =
          _users
              .where((u) => u.role == UserRole.mentor)
              .map((u) => u.id)
              .where((id) => id.startsWith('M') && id.length > 1)
              .toList();

      if (mentorIds.isEmpty) return 'M001';

      final numbers =
          mentorIds
              .map((id) => int.tryParse(id.substring(1)) ?? 0)
              .where((n) => n > 0)
              .toList();

      if (numbers.isEmpty) return 'M001';

      final maxNum = numbers.reduce((a, b) => a > b ? a : b);
      return 'M${(maxNum + 1).toString().padLeft(3, '0')}';
    } else {
      // Admin: find highest numeric ID
      final numericIds =
          _users
              .where((u) => u.role == UserRole.admin)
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
      final normalizedPersonalia = _normalizedPersonalia(personalia);
      _validatePersonaliaUpdate(
        id: id,
        role: old.role,
        personalia: normalizedPersonalia,
      );
      final newName = normalizedPersonalia['name'] ?? old.name;
      final newEmail =
          _normalizedEmail(normalizedPersonalia['email']) ?? old.email;
      _users[idx] = UserModel(
        id: old.id,
        name: newName,
        email: newEmail,
        role: old.role,
        personalia: {...old.personalia, ...normalizedPersonalia},
      );

      // If this user is a santri, update the corresponding SantriModel
      if (old.role == UserRole.santri) {
        final sIdx = _santris.indexWhere((s) => s.id == id);
        if (sIdx != -1) {
          final oldSantri = _santris[sIdx];
          _santris[sIdx] = SantriModel(
            id: oldSantri.id,
            name: newName,
            progressList: oldSantri.progressList,
            history: oldSantri.history,
            tadarusHistory: oldSantri.tadarusHistory,
            sholatRecords: oldSantri.sholatRecords,
            photoUrl: oldSantri.photoUrl,
            mentorId: oldSantri.mentorId,
            personalia: {...oldSantri.personalia, ...normalizedPersonalia},
          );
        }
      }
      _commit();
    }
  }

  UserModel _normalizedUser(UserModel user) {
    final personalia = _normalizedPersonalia(user.personalia);
    final normalizedEmail = _normalizedEmail(user.email);
    return UserModel(
      id: user.id.trim(),
      name: _compactText(user.name),
      email: normalizedEmail,
      role: user.role,
      personalia: personalia,
    );
  }

  Map<String, String> _normalizedPersonalia(Map<String, String> personalia) {
    final normalized = <String, String>{};

    for (final entry in personalia.entries) {
      final key = entry.key.trim();
      if (key.isEmpty) continue;
      normalized[key] = _compactText(entry.value);
    }

    if (normalized.containsKey('email')) {
      final email = _normalizedEmail(normalized['email']);
      if (email == null) {
        normalized.remove('email');
      } else {
        normalized['email'] = email;
      }
    }

    for (final key in const ['phone', 'hp', 'whatsapp']) {
      final value = normalized[key];
      if (value == null || value.isEmpty) continue;
      normalized[key] = _normalizedPhone(value);
    }

    final phone =
        normalized['phone'] ?? normalized['hp'] ?? normalized['whatsapp'];
    if (phone != null && phone.isNotEmpty) {
      if (normalized.containsKey('hp')) normalized['hp'] = phone;
      if (normalized.containsKey('phone')) normalized['phone'] = phone;
      if (normalized.containsKey('whatsapp')) normalized['whatsapp'] = phone;
    }

    final gender = normalized['gender'];
    if (gender != null && gender.isNotEmpty) {
      normalized['gender'] = _normalizedGender(gender);
    }

    final status = normalized['status'];
    if (status != null && status.isNotEmpty) {
      normalized['status'] = _compactText(status);
    }

    _normalizeAddressValues(normalized);
    _validateEntryYear(normalized);
    return normalized;
  }

  void _normalizeAddressValues(Map<String, String> normalized) {
    final regency = normalized['regency']?.trim() ?? '';
    final district = normalized['district']?.trim() ?? '';
    final detail = normalized['address_detail']?.trim() ?? '';
    final hasStructuredAddress =
        regency.isNotEmpty || district.isNotEmpty || detail.isNotEmpty;

    if (hasStructuredAddress) {
      normalized['province'] =
          (normalized['province']?.trim().isNotEmpty ?? false)
              ? normalized['province']!.trim()
              : _westSumatraProvinceName;
      final addressParts = [
        detail,
        district,
        regency,
        normalized['province']!,
      ].where((part) => part.isNotEmpty);
      final address = addressParts.join(', ');
      normalized['address'] = address;
      normalized['alamat'] = address;
      return;
    }

    final address = normalized['address'] ?? normalized['alamat'];
    if (address != null && address.trim().isNotEmpty) {
      final compactAddress = _compactText(address);
      normalized['address'] = compactAddress;
      normalized['alamat'] = compactAddress;
    }
  }

  void _validateNewUser(UserModel user) {
    if (user.id.isEmpty) {
      throw ArgumentError('ID wajib diisi.');
    }
    if (_users.any((existing) => existing.id == user.id) ||
        _santris.any((existing) => existing.id == user.id)) {
      throw ArgumentError('ID ${user.id} sudah digunakan.');
    }

    _validateName(user.name);
    _validateDuplicateName(user.name, user.role, exceptId: user.id);

    if (user.role == UserRole.mentor) {
      final email = _normalizedEmail(user.email);
      if (email == null || email.isEmpty) {
        throw ArgumentError('Email mentor wajib diisi.');
      }
      _validateEmail(email);
      _validateDuplicateEmail(email, exceptId: user.id);
    } else if (user.email != null && user.email!.trim().isNotEmpty) {
      final email = _normalizedEmail(user.email)!;
      _validateEmail(email);
      _validateDuplicateEmail(email, exceptId: user.id);
    }

    _validatePhoneValues(user.personalia, exceptId: user.id);
    _validateOptionalGender(user.personalia['gender']);
  }

  void _validatePersonaliaUpdate({
    required String id,
    required UserRole role,
    required Map<String, String> personalia,
  }) {
    final name = personalia['name'];
    if (name != null) {
      _validateName(name);
      _validateDuplicateName(name, role, exceptId: id);
    }

    final email = personalia['email'];
    if (email != null && email.isNotEmpty) {
      _validateEmail(email);
      _validateDuplicateEmail(email, exceptId: id);
    }

    _validatePhoneValues(personalia, exceptId: id);
    _validateOptionalGender(personalia['gender']);
  }

  void _validateName(String name) {
    if (name.trim().isEmpty) throw ArgumentError('Nama wajib diisi.');
    if (name.trim().length < 3) {
      throw ArgumentError('Nama minimal 3 karakter.');
    }
  }

  void _validateDuplicateName(
    String name,
    UserRole role, {
    required String exceptId,
  }) {
    final normalizedName = name.trim().toLowerCase();
    final exists =
        role == UserRole.santri
            ? _santris.any(
              (santri) =>
                  santri.id != exceptId &&
                  santri.name.trim().toLowerCase() == normalizedName,
            )
            : _users.any(
              (user) =>
                  user.id != exceptId &&
                  user.role == role &&
                  user.name.trim().toLowerCase() == normalizedName,
            );

    if (exists) {
      throw ArgumentError(
        role == UserRole.santri
            ? 'Nama santri sudah terdaftar.'
            : 'Nama mentor sudah terdaftar.',
      );
    }
  }

  void _validateEmail(String email) {
    final valid = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      caseSensitive: false,
    ).hasMatch(email);
    if (!valid) throw ArgumentError('Format email tidak valid.');
  }

  void _validateDuplicateEmail(String email, {required String exceptId}) {
    final normalizedEmail = email.trim().toLowerCase();
    final exists = _users.any(
      (user) =>
          user.id != exceptId &&
          user.email?.trim().toLowerCase() == normalizedEmail,
    );
    if (exists) throw ArgumentError('Email sudah digunakan.');
  }

  void _validatePhoneValues(
    Map<String, String> personalia, {
    required String exceptId,
  }) {
    for (final key in const ['phone', 'hp', 'whatsapp']) {
      final value = personalia[key];
      if (value == null || value.trim().isEmpty) continue;
      final phone = _normalizedPhone(value);
      if (phone.length < 11 || phone.length > 16) {
        throw ArgumentError('Nomor HP/WhatsApp tidak valid.');
      }
      if (_phoneExists(phone, exceptId: exceptId)) {
        throw ArgumentError('Nomor HP/WhatsApp sudah digunakan.');
      }
    }
  }

  bool _phoneExists(String normalizedPhone, {required String exceptId}) {
    bool matches(String? value) =>
        _normalizedPhone(value ?? '') == normalizedPhone;

    for (final user in _users) {
      if (user.id == exceptId) continue;
      if (matches(user.personalia['phone']) ||
          matches(user.personalia['hp']) ||
          matches(user.personalia['whatsapp'])) {
        return true;
      }
    }

    for (final santri in _santris) {
      if (santri.id == exceptId) continue;
      if (matches(santri.personalia['phone']) ||
          matches(santri.personalia['hp']) ||
          matches(santri.personalia['whatsapp'])) {
        return true;
      }
    }

    return false;
  }

  void _validateOptionalGender(String? gender) {
    if (gender == null || gender.trim().isEmpty) return;
    final normalizedGender = _normalizedGender(gender);
    if (normalizedGender != 'L' && normalizedGender != 'P') {
      throw ArgumentError('Jenis kelamin tidak valid.');
    }
  }

  void _validateEntryYear(Map<String, String> personalia) {
    final value = personalia['tahunMasuk'];
    if (value == null || value.trim().isEmpty) return;
    final currentYear = DateTime.now().year;
    final year = int.tryParse(value);
    if (year == null || year < 1900) {
      throw ArgumentError('Tahun masuk tidak valid.');
    }
    if (year > currentYear) {
      throw ArgumentError('Tahun masuk maksimal $currentYear.');
    }
  }

  String _compactText(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String? _normalizedEmail(String? email) {
    final normalized = email?.trim().toLowerCase();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  String _normalizedGender(String gender) {
    final normalized = gender.trim().toLowerCase();
    if (normalized == 'l' ||
        normalized == 'laki-laki' ||
        normalized == 'laki laki') {
      return 'L';
    }
    if (normalized == 'p' || normalized == 'perempuan') return 'P';
    return gender.trim();
  }

  String _normalizedPhone(String value) {
    var raw = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (raw.startsWith('+')) raw = raw.substring(1);
    if (raw.startsWith('0')) {
      raw = '62${raw.substring(1)}';
    } else if (raw.startsWith('8')) {
      raw = '62$raw';
    }
    return raw.isEmpty ? '' : '+$raw';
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
    _commit();
  }

  @override
  void addTadarusLog(String santriId, TadarusLog log) {
    final idx = _santris.indexWhere((s) => s.id == santriId);
    if (idx == -1) return;

    final santri = _santris[idx];
    final updatedHistory = [...santri.tadarusHistory, log]
      ..sort((a, b) => b.date.compareTo(a.date));
    _santris[idx] = SantriModel(
      id: santri.id,
      name: santri.name,
      photoUrl: santri.photoUrl,
      progressList: santri.progressList,
      history: santri.history,
      tadarusHistory: updatedHistory,
      sholatRecords: santri.sholatRecords,
      mentorId: santri.mentorId,
      personalia: santri.personalia,
    );
    _commit();
  }

  @override
  void addSholatRecord(String santriId, SholatRecord record) {
    final idx = _santris.indexWhere((s) => s.id == santriId);
    if (idx == -1) return;

    final santri = _santris[idx];
    final updatedRecords = [...santri.sholatRecords];
    final existingIndex = updatedRecords.indexWhere(
      (existing) =>
          existing.trackingType == record.trackingType &&
          _isSameCalendarDay(existing.date, record.date),
    );

    if (existingIndex >= 0) {
      updatedRecords[existingIndex] = record;
    } else {
      updatedRecords.add(record);
    }

    updatedRecords.sort((a, b) => b.date.compareTo(a.date));

    _santris[idx] = SantriModel(
      id: santri.id,
      name: santri.name,
      photoUrl: santri.photoUrl,
      progressList: santri.progressList,
      history: santri.history,
      tadarusHistory: santri.tadarusHistory,
      sholatRecords: updatedRecords,
      mentorId: santri.mentorId,
      personalia: santri.personalia,
    );
    _commit();
  }

  bool _isSameCalendarDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }

  @override
  void deleteSantri(String id) {
    _santris.removeWhere((s) => s.id == id);
    _users.removeWhere((u) => u.id == id && u.role == UserRole.santri);
    _commit();
  }

  @override
  void deleteUser(String id) {
    final userIndex = _users.indexWhere((u) => u.id == id);
    final user = userIndex == -1 ? null : _users[userIndex];
    _users.removeWhere((u) => u.id == id);

    if (user?.role == UserRole.mentor) {
      for (var i = 0; i < _santris.length; i++) {
        final santri = _santris[i];
        if (santri.mentorId != id) continue;
        _santris[i] = SantriModel(
          id: santri.id,
          name: santri.name,
          progressList: santri.progressList,
          history: santri.history,
          tadarusHistory: santri.tadarusHistory,
          sholatRecords: santri.sholatRecords,
          photoUrl: santri.photoUrl,
          mentorId: null,
          personalia: santri.personalia,
        );
      }
    } else {
      _santris.removeWhere((s) => s.id == id);
    }

    _commit();
  }

  @override
  Future<void> refreshAll() async {}

  @override
  Future<void> createUser(UserModel user, {String? initialTarget}) async {
    _lastTemporaryPassword =
        user.role == UserRole.mentor
            ? 'SS-${DateTime.now().millisecondsSinceEpoch}'
            : null;
    addUser(user, initialTarget: initialTarget);
  }

  @override
  Future<void> saveSantriPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    updateSantriPersonalia(id, personalia);
  }

  @override
  Future<void> saveUserPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    updateUserPersonalia(id, personalia);
  }

  @override
  Future<String?> resetMentorPassword(String id) async {
    final password = 'SS-${DateTime.now().millisecondsSinceEpoch}';
    updateUserPersonalia(id, {
      'password': password,
      'mustChangePassword': 'true',
    });
    _lastTemporaryPassword = password;
    return password;
  }

  @override
  Future<void> saveSantriProgress(
    String santriId,
    Map<String, dynamic> data,
  ) async {
    updateSantriProgress(santriId, data);
  }

  @override
  Future<void> saveTadarusLog(String santriId, TadarusLog log) async {
    addTadarusLog(santriId, log);
  }

  @override
  Future<void> saveSholatRecord(String santriId, SholatRecord record) async {
    addSholatRecord(santriId, record);
  }

  @override
  Future<void> removeSantri(String id) async {
    deleteSantri(id);
  }

  @override
  Future<void> removeUser(String id) async {
    deleteUser(id);
  }

  @override
  Future<void> saveAssignment(String santriId, String? mentorId) async {
    assignSantri(santriId, mentorId);
  }

  @override
  Future<ApprovalRequest> createRegistrationRequest({
    required String santriName,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    String? targetSurahName,
    Map<String, String> personalia = const {},
    String? reason,
  }) async {
    return submitSantriRegistrationRequest(
      santriName: santriName,
      requestedById: requestedById,
      requestedByName: requestedByName,
      requestedByRole: requestedByRole,
      targetSurahName: targetSurahName,
      personalia: personalia,
      reason: reason,
    );
  }

  @override
  Future<ApprovalRequest> createTransferRequest({
    required String santriId,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    required String toMentorId,
    String? reason,
  }) async {
    return submitMentorTransferRequest(
      santriId: santriId,
      requestedById: requestedById,
      requestedByName: requestedByName,
      requestedByRole: requestedByRole,
      toMentorId: toMentorId,
      reason: reason,
    );
  }

  @override
  Future<void> decideApproval(
    String requestId, {
    required bool approve,
    required String approverId,
    required String approverName,
    String? note,
  }) async {
    if (approve) {
      approveApprovalRequest(
        requestId,
        approverId: approverId,
        approverName: approverName,
        note: note,
      );
    } else {
      rejectApprovalRequest(
        requestId,
        approverId: approverId,
        approverName: approverName,
        note: note,
      );
    }
  }
}
