import '../../../auth/data/models/user_model.dart';

enum ApprovalRequestType { registration, transfer }

enum ApprovalRequestStatus { pending, approved, rejected, cancelled }

class ApprovalRequest {
  const ApprovalRequest({
    required this.id,
    required this.type,
    required this.status,
    required this.santriId,
    required this.santriName,
    required this.requestedById,
    required this.requestedByName,
    required this.requestedByRole,
    required this.createdAt,
    this.fromMentorId,
    this.fromMentorName,
    this.toMentorId,
    this.toMentorName,
    this.targetSurahName,
    this.personalia = const {},
    this.reason,
    this.decidedById,
    this.decidedByName,
    this.decidedAt,
    this.decisionNote,
  });

  final String id;
  final ApprovalRequestType type;
  final ApprovalRequestStatus status;
  final String santriId;
  final String santriName;
  final String requestedById;
  final String requestedByName;
  final UserRole requestedByRole;
  final String? fromMentorId;
  final String? fromMentorName;
  final String? toMentorId;
  final String? toMentorName;
  final String? targetSurahName;
  final Map<String, String> personalia;
  final String? reason;
  final String? decidedById;
  final String? decidedByName;
  final DateTime? decidedAt;
  final String? decisionNote;
  final DateTime createdAt;

  bool get isPending => status == ApprovalRequestStatus.pending;

  String get typeLabel {
    switch (type) {
      case ApprovalRequestType.registration:
        return 'Pendaftaran Baru';
      case ApprovalRequestType.transfer:
        return 'Transfer Mentor';
    }
  }

  String get statusLabel {
    switch (status) {
      case ApprovalRequestStatus.pending:
        return 'Menunggu';
      case ApprovalRequestStatus.approved:
        return 'Disetujui';
      case ApprovalRequestStatus.rejected:
        return 'Ditolak';
      case ApprovalRequestStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  ApprovalRequest copyWith({
    ApprovalRequestStatus? status,
    String? decidedById,
    String? decidedByName,
    DateTime? decidedAt,
    String? decisionNote,
  }) {
    return ApprovalRequest(
      id: id,
      type: type,
      status: status ?? this.status,
      santriId: santriId,
      santriName: santriName,
      requestedById: requestedById,
      requestedByName: requestedByName,
      requestedByRole: requestedByRole,
      fromMentorId: fromMentorId,
      fromMentorName: fromMentorName,
      toMentorId: toMentorId,
      toMentorName: toMentorName,
      targetSurahName: targetSurahName,
      personalia: personalia,
      reason: reason,
      decidedById: decidedById ?? this.decidedById,
      decidedByName: decidedByName ?? this.decidedByName,
      decidedAt: decidedAt ?? this.decidedAt,
      decisionNote: decisionNote ?? this.decisionNote,
      createdAt: createdAt,
    );
  }

  factory ApprovalRequest.fromJson(Map<String, dynamic> json) {
    return ApprovalRequest(
      id: json['id'] as String? ?? '',
      type: _typeFromJson(json['type'] as String?),
      status: _statusFromJson(json['status'] as String?),
      santriId: json['santriId'] as String? ?? '',
      santriName: json['santriName'] as String? ?? '',
      requestedById: json['requestedById'] as String? ?? '',
      requestedByName: json['requestedByName'] as String? ?? '',
      requestedByRole: _roleFromJson(json['requestedByRole'] as String?),
      fromMentorId: json['fromMentorId'] as String?,
      fromMentorName: json['fromMentorName'] as String?,
      toMentorId: json['toMentorId'] as String?,
      toMentorName: json['toMentorName'] as String?,
      targetSurahName: json['targetSurahName'] as String?,
      personalia: _stringMapFromJson(json['personalia']),
      reason: json['reason'] as String?,
      decidedById: json['decidedById'] as String?,
      decidedByName: json['decidedByName'] as String?,
      decidedAt: _dateFromJson(json['decidedAt'] as String?),
      decisionNote: json['decisionNote'] as String?,
      createdAt:
          _dateFromJson(json['createdAt'] as String?) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'status': status.name,
      'santriId': santriId,
      'santriName': santriName,
      'requestedById': requestedById,
      'requestedByName': requestedByName,
      'requestedByRole': requestedByRole.name,
      if (fromMentorId != null) 'fromMentorId': fromMentorId,
      if (fromMentorName != null) 'fromMentorName': fromMentorName,
      if (toMentorId != null) 'toMentorId': toMentorId,
      if (toMentorName != null) 'toMentorName': toMentorName,
      if (targetSurahName != null) 'targetSurahName': targetSurahName,
      'personalia': personalia,
      if (reason != null) 'reason': reason,
      if (decidedById != null) 'decidedById': decidedById,
      if (decidedByName != null) 'decidedByName': decidedByName,
      if (decidedAt != null) 'decidedAt': decidedAt!.toIso8601String(),
      if (decisionNote != null) 'decisionNote': decisionNote,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static ApprovalRequestType _typeFromJson(String? value) {
    return ApprovalRequestType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => ApprovalRequestType.registration,
    );
  }

  static ApprovalRequestStatus _statusFromJson(String? value) {
    return ApprovalRequestStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => ApprovalRequestStatus.pending,
    );
  }

  static UserRole _roleFromJson(String? value) {
    return UserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => UserRole.mentor,
    );
  }

  static DateTime? _dateFromJson(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  static Map<String, String> _stringMapFromJson(Object? value) {
    if (value is! Map) return const {};
    return value.map(
      (key, item) => MapEntry(key.toString(), item?.toString() ?? ''),
    );
  }
}
