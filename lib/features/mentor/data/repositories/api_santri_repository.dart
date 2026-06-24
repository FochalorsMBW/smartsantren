import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/result.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../admin/data/repositories/admin_repository.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/approval_request.dart';
import '../../domain/entities/directory_models.dart';
import '../../domain/repositories/santri_repository.dart';
import '../dtos/santri_api_dtos.dart';
import '../models/santri_model.dart';
import 'mentor_repository.dart';

/// Compatibility repository for the existing UI.
///
/// The cache is memory-only. The API is the sole source of operational data.
class ApiSantriRepository extends ChangeNotifier implements SantriRepository {
  ApiSantriRepository({
    required this.adminRepository,
    required this.mentorRepository,
    required this.secureStorage,
  });

  final AdminRepository adminRepository;
  final MentorRepository mentorRepository;
  final SecureStorageService secureStorage;
  final List<UserModel> _users = [];
  final List<SantriModel> _santris = [];
  final List<ApprovalRequest> _approvalRequests = [];
  String? _lastTemporaryPassword;
  int _totalAdminCount = 0;
  int _totalMentorCount = 0;
  int _totalSantriCount = 0;
  int _unassignedSantriCount = 0;
  int _pendingApprovalCount = 0;
  int _recordsNeedCheckCount = 0;
  int _mentorLoadAttentionCount = 0;

  @override
  List<UserModel> get users => List.unmodifiable(_users);

  @override
  List<SantriModel> get santris => List.unmodifiable(_santris);

  @override
  List<ApprovalRequest> get approvalRequests =>
      List.unmodifiable(_approvalRequests);

  @override
  String? get lastTemporaryPassword => _lastTemporaryPassword;

  @override
  int get totalAdminCount => _totalAdminCount;

  @override
  int get totalMentorCount => _totalMentorCount;

  @override
  int get totalSantriCount => _totalSantriCount;

  @override
  int get unassignedSantriCount => _unassignedSantriCount;

  @override
  int get pendingApprovalCount => _pendingApprovalCount;

  @override
  int get recordsNeedCheckCount => _recordsNeedCheckCount;

  @override
  int get mentorLoadAttentionCount => _mentorLoadAttentionCount;

  @override
  Future<void> refreshAll() async {
    final role = await secureStorage.getUserRole();
    _users.clear();
    _santris.clear();
    _approvalRequests.clear();
    await _restoreAuthenticatedUser();

    if (role == UserRole.admin.name) {
      await Future.wait([
        _loadAdminOverview(),
        _loadAdminSantriSnapshot(),
        _loadMentorSnapshot('/admin/mentors'),
        _loadApprovals(),
      ]);
    } else if (role == UserRole.mentor.name) {
      await Future.wait([
        _loadMentorSantriSnapshot(),
        _loadMentorSnapshot('/mentor/mentors'),
      ]);
      _totalSantriCount = _santris.length;
      _totalMentorCount =
          _users.where((user) => user.role == UserRole.mentor).length;
      _totalAdminCount = 0;
    }

    notifyListeners();
  }

  Future<void> _restoreAuthenticatedUser() async {
    final encoded = await secureStorage.getCurrentUserJson();
    if (encoded == null || encoded.isEmpty) return;
    try {
      _upsertUser(UserModel.fromJson(jsonDecode(encoded)));
    } catch (_) {
      // /auth/me will replace invalid cached session data.
    }
  }

  Future<void> _loadAdminOverview() async {
    final response = await _get<Map<String, dynamic>>('/admin/overview');
    final totals =
        response.data?['totals'] is Map
            ? Map<String, dynamic>.from(response.data!['totals'] as Map)
            : const <String, dynamic>{};
    _totalAdminCount = (totals['admins'] as num?)?.toInt() ?? 0;
    _totalMentorCount = (totals['mentors'] as num?)?.toInt() ?? 0;
    _totalSantriCount = (totals['santris'] as num?)?.toInt() ?? 0;
    final insights =
        response.data?['insights'] is Map
            ? Map<String, dynamic>.from(response.data!['insights'] as Map)
            : const <String, dynamic>{};
    _unassignedSantriCount = (insights['belum_dibina'] as num?)?.toInt() ?? 0;
    _pendingApprovalCount =
        (insights['antrean_persetujuan'] as num?)?.toInt() ?? 0;
    _recordsNeedCheckCount =
        (insights['catatan_perlu_dicek'] as num?)?.toInt() ?? 0;
    _mentorLoadAttentionCount =
        ((insights['mentor_kosong'] as num?)?.toInt() ?? 0) +
        ((insights['mentor_overload'] as num?)?.toInt() ?? 0);
  }

  Future<void> _loadAdminSantriSnapshot() async {
    final response = await _get<Map<String, dynamic>>(
      '/admin/santris',
      queryParameters: const {'limit': 100},
    );
    for (final item in (response.data?['items'] as List? ?? const [])) {
      if (item is Map) _upsertSantri(_mapSantri(item));
    }
  }

  Future<void> _loadMentorSantriSnapshot() async {
    final response = await _get<Map<String, dynamic>>(
      '/mentor/santris',
      queryParameters: const {'limit': 100},
    );
    for (final item in (response.data?['items'] as List? ?? const [])) {
      if (item is Map) _upsertSantri(_mapSantri(item));
    }
  }

  Future<void> _loadMentorSnapshot(String path) async {
    final response = await _get<Map<String, dynamic>>(
      path,
      queryParameters: const {'limit': 100},
    );
    for (final item in (response.data?['items'] as List? ?? const [])) {
      if (item is Map) _upsertUser(_mapMentor(item));
    }
  }

  Future<void> _loadApprovals() async {
    final response = await _get<Map<String, dynamic>>('/admin/approvals');
    for (final item in (response.data?['items'] as List? ?? const [])) {
      if (item is Map) {
        _approvalRequests.add(_mapApproval(item));
      }
    }
  }

  @override
  SantriModel? getSantriById(String id) {
    for (final santri in _santris) {
      if (santri.id == id) return santri;
    }
    return null;
  }

  @override
  SantriModel? findSantriForUser(UserModel user) =>
      getSantriById(user.personalia['santriId'] ?? user.id);

  @override
  List<SantriModel> getAssignedSantris(String mentorId) =>
      _santris.where((santri) => santri.mentorId == mentorId).toList();

  @override
  List<SantriModel> getUnassignedSantris() =>
      _santris.where((santri) => santri.mentorId == null).toList();

  @override
  List<ApprovalRequest> getPendingApprovalRequests() =>
      _approvalRequests.where((request) => request.isPending).toList();

  @override
  Future<DirectoryPage<SantriDirectoryItem>> fetchSantriDirectory(
    DirectoryQuery query,
  ) async {
    final role = await secureStorage.getUserRole();
    final path =
        role == UserRole.mentor.name ? '/mentor/santris' : '/admin/santris';
    final response = await _get<Map<String, dynamic>>(
      path,
      queryParameters: _queryParameters(query),
    );
    final data = response.data ?? const <String, dynamic>{};
    final items =
        (data['items'] as List? ?? const [])
            .whereType<Map>()
            .map((item) => _mapSantriDirectory(item))
            .toList();
    return DirectoryPage(
      items: items,
      nextCursor: data['next_cursor'] as String?,
      hasMore: data['has_more'] == true,
      totalCount: (data['total_count'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  Future<DirectoryPage<MentorDirectoryItem>> fetchMentorDirectory(
    DirectoryQuery query,
  ) async {
    final role = await secureStorage.getUserRole();
    final path =
        role == UserRole.mentor.name ? '/mentor/mentors' : '/admin/mentors';
    final response = await _get<Map<String, dynamic>>(
      path,
      queryParameters: _queryParameters(query),
    );
    final data = response.data ?? const <String, dynamic>{};
    final items =
        (data['items'] as List? ?? const [])
            .whereType<Map>()
            .map((item) => _mapMentorDirectory(item))
            .toList();
    return DirectoryPage(
      items: items,
      nextCursor: data['next_cursor'] as String?,
      hasMore: data['has_more'] == true,
      totalCount: (data['total_count'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  Future<SantriModel?> fetchSantriDetail(String id) async {
    final role = await secureStorage.getUserRole();
    final path =
        role == UserRole.mentor.name
            ? '/mentor/santris/$id'
            : '/admin/santris/$id';
    final response = await _get<Map<String, dynamic>>(path);
    final raw = response.data?['data'];
    if (raw is! Map) return null;
    final santri = _mapSantri(raw);
    _upsertSantri(santri);
    notifyListeners();
    return santri;
  }

  @override
  Future<UserModel?> fetchMentorDetail(String id) async {
    final response = await _get<Map<String, dynamic>>('/admin/mentors/$id');
    final raw = response.data?['data'];
    if (raw is! Map) return null;
    final mentor = _mapMentor(raw);
    _upsertUser(mentor);
    notifyListeners();
    return mentor;
  }

  @override
  Future<DirectoryPage<SantriDirectoryItem>> fetchAssignedSantris(
    String mentorId,
    DirectoryQuery query,
  ) async {
    final role = await secureStorage.getUserRole();
    if (role == UserRole.mentor.name) {
      return fetchSantriDirectory(query);
    }
    final response = await _get<Map<String, dynamic>>(
      '/admin/santris',
      queryParameters: {..._queryParameters(query), 'mentor_id': mentorId},
    );
    final data = response.data ?? const <String, dynamic>{};
    final items =
        (data['items'] as List? ?? const [])
            .whereType<Map>()
            .map(_mapSantriDirectory)
            .toList();
    return DirectoryPage(
      items: items,
      nextCursor: data['next_cursor'] as String?,
      hasMore: data['has_more'] == true,
      totalCount: (data['total_count'] as num?)?.toInt() ?? items.length,
    );
  }

  @override
  Future<void> createUser(UserModel user, {String? initialTarget}) async {
    _lastTemporaryPassword = null;
    if (user.role == UserRole.mentor) {
      final response = await _post<Map<String, dynamic>>(
        '/admin/mentors',
        data: {
          'name': user.name,
          'email': user.email,
          if ((user.personalia['password'] ?? '').isNotEmpty)
            'password': user.personalia['password'],
          'gender': user.personalia['gender'],
          'phone': user.personalia['phone'] ?? user.personalia['whatsapp'],
          'status': _apiStatus(user.personalia['status']),
        },
      );
      _lastTemporaryPassword = response.data?['temporary_password']?.toString();
    } else if (user.role == UserRole.santri) {
      await _post<Map<String, dynamic>>(
        '/admin/santris',
        data: _santriPayload(user.name, user.personalia, initialTarget),
      );
    } else {
      throw UnsupportedError('Admin baru tidak dapat dibuat dari aplikasi.');
    }
    await refreshAll();
  }

  @override
  Future<void> saveSantriPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    final role = await secureStorage.getUserRole();
    final path =
        role == UserRole.mentor.name
            ? '/mentor/santris/$id'
            : '/admin/santris/$id';
    await _request<void>(
      path,
      data: _personaliaPayload(personalia),
      method: role == UserRole.mentor.name ? 'PATCH' : 'PUT',
    );
    await fetchSantriDetail(id);
  }

  @override
  Future<void> saveUserPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    final password = personalia['password'];
    final update = _mentorPayload(personalia);
    if (update.isNotEmpty) {
      await _put<void>('/admin/mentors/$id', data: update);
    }
    if (password != null && password.isNotEmpty) {
      await _post<void>(
        '/admin/mentors/$id/reset-password',
        data: {'password': password},
      );
    }
    await refreshAll();
  }

  @override
  Future<String?> resetMentorPassword(String id) async {
    final response = await _post<Map<String, dynamic>>(
      '/admin/mentors/$id/reset-password',
    );
    final password = response.data?['temporary_password']?.toString();
    _lastTemporaryPassword = password;
    await refreshAll();
    return password;
  }

  @override
  Future<void> saveSantriProgress(
    String santriId,
    Map<String, dynamic> data,
  ) async {
    final assessment = Map<String, dynamic>.from(
      data['assessment'] as Map? ?? const {},
    );
    await _post<void>(
      '/mentor/santris/$santriId/setoran',
      data: {
        'surah_name': data['surahName'],
        'start_ayah': data['startAyat'],
        'end_ayah': data['endAyat'],
        'type': _setoranType(data['type']?.toString()),
        'tajwid_score': assessment['tajwid'],
        'lancar_score': assessment['lancar'],
        'fasohah_score': assessment['fasohah'],
        'notes': data['notes'],
        'recorded_at': (data['date'] as DateTime?)?.toUtc().toIso8601String(),
      },
    );
    await fetchSantriDetail(santriId);
  }

  @override
  Future<void> saveTadarusLog(String santriId, TadarusLog log) async {
    await _post<void>(
      '/mentor/santris/$santriId/tilawah',
      data: {
        'surah_name': log.surahName,
        'ayah_count': log.ayat,
        'recorded_at': log.date.toUtc().toIso8601String(),
      },
    );
    await fetchSantriDetail(santriId);
  }

  @override
  Future<void> saveSholatRecord(String santriId, SholatRecord record) async {
    await _post<void>(
      '/mentor/santris/$santriId/sholat',
      data: {
        'record_date': record.date.toIso8601String().substring(0, 10),
        'tracking_type': record.trackingType,
        'is_subuh': record.isSubuh,
        'is_dzuhur': record.isDzuhur,
        'is_ashar': record.isAshar,
        'is_maghrib': record.isMaghrib,
        'is_isya': record.isIsya,
        'is_dhuha': record.isDhuha,
        'is_tahajjud': record.isTahajjud,
        'is_witir': record.isWitir,
        'is_rawatib': record.isRawatib,
      },
    );
    await fetchSantriDetail(santriId);
  }

  @override
  Future<void> removeSantri(String id) async {
    final role = await secureStorage.getUserRole();
    final path =
        role == UserRole.mentor.name
            ? '/mentor/santris/$id'
            : '/admin/santris/$id';
    await _delete<void>(path);
    await refreshAll();
  }

  @override
  Future<void> removeUser(String id) async {
    await _delete<void>('/admin/mentors/$id');
    await refreshAll();
  }

  @override
  Future<void> saveAssignment(String santriId, String? mentorId) async {
    await _put<void>(
      '/admin/santris/$santriId/assignment',
      data: {'mentor_id': mentorId},
    );
    await refreshAll();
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
    final response = await _post<Map<String, dynamic>>(
      '/mentor/santri-proposals',
      data: {
        ..._santriPayload(santriName, personalia, targetSurahName),
        'reason': reason,
      },
    );
    final request = _mapApproval(response.data?['data'] as Map? ?? const {});
    _approvalRequests.insert(0, request);
    notifyListeners();
    return request;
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
    final response = await _post<Map<String, dynamic>>(
      '/mentor/transfer-requests',
      data: {
        'santri_id': santriId,
        'to_mentor_id': toMentorId,
        'reason': reason,
      },
    );
    final request = _mapApproval(response.data?['data'] as Map? ?? const {});
    _approvalRequests.insert(0, request);
    notifyListeners();
    return request;
  }

  @override
  Future<void> decideApproval(
    String requestId, {
    required bool approve,
    required String approverId,
    required String approverName,
    String? note,
  }) async {
    await _post<void>(
      '/admin/approvals/$requestId/${approve ? 'approve' : 'reject'}',
      data: {'note': note},
    );
    await refreshAll();
  }

  Future<Response<T>> _get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final result =
        path.startsWith('/admin/')
            ? await adminRepository.get<T>(
              path,
              queryParameters: queryParameters,
            )
            : await mentorRepository.get<T>(
              path,
              queryParameters: queryParameters,
            );
    return result.getOrThrow();
  }

  Future<Response<T>> _post<T>(String path, {Object? data}) async {
    final result =
        path.startsWith('/admin/')
            ? await adminRepository.post<T>(path, data: data)
            : await mentorRepository.post<T>(path, data: data);
    return result.getOrThrow();
  }

  Future<Response<T>> _put<T>(String path, {Object? data}) async {
    final result = await adminRepository.put<T>(path, data: data);
    return result.getOrThrow();
  }

  Future<Response<T>> _delete<T>(String path) async {
    final result =
        path.startsWith('/admin/')
            ? await adminRepository.delete<T>(path)
            : await mentorRepository.delete<T>(path);
    return result.getOrThrow();
  }

  Future<Response<T>> _request<T>(
    String path, {
    Object? data,
    required String method,
  }) async {
    final result =
        path.startsWith('/admin/')
            ? await adminRepository.request<T>(path, data: data, method: method)
            : await mentorRepository.request<T>(
              path,
              data: data,
              method: method,
            );
    return result.getOrThrow();
  }

  Map<String, dynamic> _queryParameters(DirectoryQuery query) => {
    'search': query.search,
    'status': query.status,
    'gender': query.gender,
    'mentor_filter': query.mentorFilter,
    'sort_direction':
        query.sortDirection == DirectorySortDirection.descending
            ? 'desc'
            : 'asc',
    'limit': query.limit,
    if (query.cursor != null) 'cursor': query.cursor,
  };

  UserModel _mapMentor(Map raw) {
    return MentorApiDto.fromJson(raw).toUserModel();
  }

  MentorDirectoryItem _mapMentorDirectory(Map raw) {
    return MentorApiDto.fromJson(raw).toDirectoryItem();
  }

  SantriDirectoryItem _mapSantriDirectory(Map raw) {
    return SantriDirectoryApiDto.fromJson(raw).toDomain();
  }

  SantriModel _mapSantri(Map raw) {
    return SantriDetailApiDto.fromJson(raw).toDomain();
  }

  ApprovalRequest _mapApproval(Map raw) {
    return ApprovalApiDto.fromJson(raw).toDomain(_findUser);
  }

  Map<String, dynamic> _santriPayload(
    String name,
    Map<String, String> personalia,
    String? target,
  ) => {
    'name': name,
    'gender': _fullGender(personalia['gender']),
    'target_surah_name': target,
    'birth_place': personalia['pob'],
    'birth_date': _apiDate(personalia['dob']),
    'phone': personalia['phone'] ?? personalia['hp'],
    'guardian_name': personalia['guardianName'] ?? personalia['wali'],
    'province': personalia['province'] ?? 'Sumatera Barat',
    'regency': personalia['regency'],
    'district': personalia['district'],
    'address_detail':
        personalia['address_detail'] ??
        personalia['address'] ??
        personalia['alamat'],
    'entry_year': int.tryParse(personalia['tahunMasuk'] ?? ''),
  };

  Map<String, dynamic> _personaliaPayload(Map<String, String> personalia) => {
    if (personalia.containsKey('name')) 'name': personalia['name'],
    if (personalia.containsKey('gender'))
      'gender': _fullGender(personalia['gender']),
    if (personalia.containsKey('status'))
      'status': _apiStatus(personalia['status']),
    if (personalia.containsKey('pob')) 'birth_place': personalia['pob'],
    if (personalia.containsKey('dob'))
      'birth_date': _apiDate(personalia['dob']),
    if (personalia.containsKey('phone') || personalia.containsKey('hp'))
      'phone': personalia['phone'] ?? personalia['hp'],
    if (personalia.containsKey('guardianName') ||
        personalia.containsKey('wali'))
      'guardian_name': personalia['guardianName'] ?? personalia['wali'],
    if (personalia.containsKey('province')) 'province': personalia['province'],
    if (personalia.containsKey('regency')) 'regency': personalia['regency'],
    if (personalia.containsKey('district')) 'district': personalia['district'],
    if (personalia.containsKey('address_detail') ||
        personalia.containsKey('address'))
      'address_detail': personalia['address_detail'] ?? personalia['address'],
    if (personalia.containsKey('tahunMasuk'))
      'entry_year': int.tryParse(personalia['tahunMasuk'] ?? ''),
  };

  Map<String, dynamic> _mentorPayload(Map<String, String> personalia) => {
    if (personalia.containsKey('name')) 'name': personalia['name'],
    if (personalia.containsKey('email')) 'email': personalia['email'],
    if (personalia.containsKey('gender')) 'gender': personalia['gender'],
    if (personalia.containsKey('status'))
      'status': _apiStatus(personalia['status']),
    if (personalia.containsKey('phone') || personalia.containsKey('whatsapp'))
      'phone': personalia['phone'] ?? personalia['whatsapp'],
  };

  void _upsertUser(UserModel user) {
    final index = _users.indexWhere((item) => item.id == user.id);
    if (index == -1) {
      _users.add(user);
    } else {
      _users[index] = user;
    }
  }

  void _upsertSantri(SantriModel santri) {
    final index = _santris.indexWhere((item) => item.id == santri.id);
    if (index == -1) {
      _santris.add(santri);
    } else {
      _santris[index] = santri;
    }
  }

  UserModel? _findUser(String? id) {
    if (id == null) return null;
    for (final user in _users) {
      if (user.id == id) return user;
    }
    return null;
  }

  String _apiStatus(String? status) =>
      status == 'Nonaktif' ? 'inactive' : 'active';

  String _fullGender(String? gender) =>
      gender == 'P' || gender == 'Perempuan' ? 'Perempuan' : 'Laki-laki';

  String? _apiDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final direct = DateTime.tryParse(value);
    if (direct != null) return direct.toIso8601String().substring(0, 10);
    final parts = value.split('/');
    if (parts.length == 3) {
      return '${parts[2].padLeft(4, '0')}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
    }
    return value;
  }

  String _setoranType(String? type) {
    final normalized = type?.toLowerCase() ?? 'ziyadah';
    if (normalized.contains('muro')) return 'murojaah';
    if (normalized.contains('imtihan')) return 'imtihan';
    return 'ziyadah';
  }

  Never _syncMutation() =>
      throw UnsupportedError('Gunakan operasi async pada repository API.');

  @override
  void addUser(UserModel user, {String? initialTarget}) => _syncMutation();
  @override
  void updateSantriPersonalia(String id, Map<String, String> personalia) =>
      _syncMutation();
  @override
  void updateUserPersonalia(String id, Map<String, String> personalia) =>
      _syncMutation();
  @override
  void updateSantriProgress(String santriId, Map<String, dynamic> data) =>
      _syncMutation();
  @override
  void addTadarusLog(String santriId, TadarusLog log) => _syncMutation();
  @override
  void addSholatRecord(String santriId, SholatRecord record) => _syncMutation();
  @override
  void deleteSantri(String id) => _syncMutation();
  @override
  void deleteUser(String id) => _syncMutation();
  @override
  void assignSantri(String santriId, String? mentorId) => _syncMutation();
  @override
  ApprovalRequest submitSantriRegistrationRequest({
    required String santriName,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    String? targetSurahName,
    Map<String, String> personalia = const {},
    String? reason,
  }) => _syncMutation();
  @override
  ApprovalRequest submitMentorTransferRequest({
    required String santriId,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    required String toMentorId,
    String? reason,
  }) => _syncMutation();
  @override
  void approveApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  }) => _syncMutation();
  @override
  void rejectApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  }) => _syncMutation();

  @override
  String generateNextId(UserRole role) {
    final prefix = switch (role) {
      UserRole.admin => 'A',
      UserRole.mentor => 'M',
      UserRole.santri => 'S',
    };
    return '$prefix${DateTime.now().millisecondsSinceEpoch}';
  }
}
