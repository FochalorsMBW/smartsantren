import '../../data/models/santri_model.dart';
import '../../../auth/data/models/user_model.dart';

enum DirectorySortDirection { ascending, descending }

class DirectoryQuery {
  final String search;
  final String status;
  final String gender;
  final String mentorFilter;
  final String sortField;
  final DirectorySortDirection sortDirection;
  final String? cursor;
  final int limit;

  const DirectoryQuery({
    this.search = '',
    this.status = 'Semua',
    this.gender = 'Semua',
    this.mentorFilter = 'Semua',
    this.sortField = 'nameLowercase',
    this.sortDirection = DirectorySortDirection.ascending,
    this.cursor,
    this.limit = 40,
  });

  DirectoryQuery copyWith({
    String? search,
    String? status,
    String? gender,
    String? mentorFilter,
    String? sortField,
    DirectorySortDirection? sortDirection,
    String? cursor,
    bool clearCursor = false,
    int? limit,
  }) {
    return DirectoryQuery(
      search: search ?? this.search,
      status: status ?? this.status,
      gender: gender ?? this.gender,
      mentorFilter: mentorFilter ?? this.mentorFilter,
      sortField: sortField ?? this.sortField,
      sortDirection: sortDirection ?? this.sortDirection,
      cursor: clearCursor ? null : (cursor ?? this.cursor),
      limit: limit ?? this.limit,
    );
  }
}

class DirectoryPage<T> {
  final List<T> items;
  final String? nextCursor;
  final bool hasMore;
  final int totalCount;

  const DirectoryPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
    required this.totalCount,
  });
}

class SantriDirectoryItem {
  final String id;
  final String name;
  final String photoUrl;
  final String gender;
  final String? mentorId;
  final String? mentorName;
  final String status;
  final String targetSurahName;

  const SantriDirectoryItem({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.gender,
    required this.mentorId,
    required this.mentorName,
    required this.status,
    required this.targetSurahName,
  });

  factory SantriDirectoryItem.fromModel(
    SantriModel santri, {
    String? mentorName,
  }) {
    return SantriDirectoryItem(
      id: santri.id,
      name: santri.name,
      photoUrl: santri.photoUrl,
      gender: santri.personalia['gender'] ?? '',
      mentorId: santri.mentorId,
      mentorName: mentorName,
      status: santri.personalia['status'] ?? 'Aktif',
      targetSurahName:
          santri.progressList.isNotEmpty
              ? santri.progressList.first.surahName
              : '-',
    );
  }
}

class MentorDirectoryItem {
  final String id;
  final String name;
  final String? email;
  final String mentorCode;
  final String gender;
  final String status;
  final int santriCount;

  const MentorDirectoryItem({
    required this.id,
    required this.name,
    required this.email,
    required this.mentorCode,
    required this.gender,
    required this.status,
    required this.santriCount,
  });

  factory MentorDirectoryItem.fromUser(
    UserModel mentor, {
    required int santriCount,
  }) {
    return MentorDirectoryItem(
      id: mentor.id,
      name: mentor.name,
      email: mentor.email,
      mentorCode: _mentorDisplayCode(mentor),
      gender: mentor.personalia['gender'] ?? '',
      status: mentor.personalia['status'] ?? 'Aktif',
      santriCount: santriCount,
    );
  }

  UserModel toLightUserModel() {
    return UserModel(
      id: id,
      name: name,
      email: email,
      role: UserRole.mentor,
      personalia: {
        'gender': gender,
        'status': status,
        'mentorCode': mentorCode,
      },
    );
  }

  static String _mentorDisplayCode(UserModel mentor) {
    final explicitCode = mentor.personalia['mentorCode'];
    if (explicitCode != null && explicitCode.trim().isNotEmpty) {
      return explicitCode.trim();
    }
    if (mentor.id.toUpperCase().startsWith('M')) return mentor.id;
    final numeric = int.tryParse(mentor.id);
    if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
    return mentor.id;
  }
}
