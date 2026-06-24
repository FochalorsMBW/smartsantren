import 'package:flutter/foundation.dart';

import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';
import '../entities/approval_request.dart';
import '../entities/directory_models.dart';

abstract class SantriRepository extends Listenable {
  List<UserModel> get users;
  List<SantriModel> get santris;
  List<ApprovalRequest> get approvalRequests;
  String? get lastTemporaryPassword => null;
  int get totalAdminCount;
  int get totalMentorCount;
  int get totalSantriCount;
  int get unassignedSantriCount;
  int get pendingApprovalCount;
  int get recordsNeedCheckCount;
  int get mentorLoadAttentionCount;

  SantriModel? getSantriById(String id);
  SantriModel? findSantriForUser(UserModel user);
  List<SantriModel> getAssignedSantris(String mentorId);
  List<SantriModel> getUnassignedSantris();

  Future<DirectoryPage<SantriDirectoryItem>> fetchSantriDirectory(
    DirectoryQuery query,
  );
  Future<DirectoryPage<MentorDirectoryItem>> fetchMentorDirectory(
    DirectoryQuery query,
  );
  Future<SantriModel?> fetchSantriDetail(String id);
  Future<UserModel?> fetchMentorDetail(String id);
  Future<DirectoryPage<SantriDirectoryItem>> fetchAssignedSantris(
    String mentorId,
    DirectoryQuery query,
  );

  List<ApprovalRequest> getPendingApprovalRequests();
  ApprovalRequest submitSantriRegistrationRequest({
    required String santriName,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    String? targetSurahName,
    Map<String, String> personalia,
    String? reason,
  });
  ApprovalRequest submitMentorTransferRequest({
    required String santriId,
    required String requestedById,
    required String requestedByName,
    required UserRole requestedByRole,
    required String toMentorId,
    String? reason,
  });
  void approveApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  });
  void rejectApprovalRequest(
    String requestId, {
    required String approverId,
    required String approverName,
    String? note,
  });

  void assignSantri(String santriId, String? mentorId);
  void addUser(UserModel user, {String? initialTarget});
  void updateSantriPersonalia(String id, Map<String, String> personalia);
  void updateUserPersonalia(String id, Map<String, String> personalia);
  String generateNextId(UserRole role);
  void updateSantriProgress(String santriId, Map<String, dynamic> data);
  void addTadarusLog(String santriId, TadarusLog log);
  void addSholatRecord(String santriId, SholatRecord record);
  void deleteSantri(String id);
  void deleteUser(String id);

  /// Loads the current server-backed snapshot after authentication.
  Future<void> refreshAll() async {}

  Future<void> createUser(UserModel user, {String? initialTarget}) async {
    addUser(user, initialTarget: initialTarget);
  }

  Future<void> saveSantriPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    updateSantriPersonalia(id, personalia);
  }

  Future<void> saveUserPersonalia(
    String id,
    Map<String, String> personalia,
  ) async {
    updateUserPersonalia(id, personalia);
  }

  Future<String?> resetMentorPassword(String id) async {
    return null;
  }

  Future<void> saveSantriProgress(
    String santriId,
    Map<String, dynamic> data,
  ) async {
    updateSantriProgress(santriId, data);
  }

  Future<void> saveTadarusLog(String santriId, TadarusLog log) async {
    addTadarusLog(santriId, log);
  }

  Future<void> saveSholatRecord(String santriId, SholatRecord record) async {
    addSholatRecord(santriId, record);
  }

  Future<void> removeSantri(String id) async {
    deleteSantri(id);
  }

  Future<void> removeUser(String id) async {
    deleteUser(id);
  }

  Future<void> saveAssignment(String santriId, String? mentorId) async {
    assignSantri(santriId, mentorId);
  }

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
