import 'package:flutter/foundation.dart';

import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';
import '../entities/approval_request.dart';
import '../entities/directory_models.dart';

abstract class SantriRepository extends Listenable {
  List<UserModel> get users;
  List<SantriModel> get santris;
  List<ApprovalRequest> get approvalRequests;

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
}
