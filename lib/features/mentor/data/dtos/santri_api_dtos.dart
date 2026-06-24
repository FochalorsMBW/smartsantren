import '../../../auth/data/models/user_model.dart';
import '../../domain/entities/approval_request.dart';
import '../../domain/entities/directory_models.dart';
import '../models/santri_model.dart';

class MentorApiDto {
  const MentorApiDto(this.json);

  final Map<String, dynamic> json;

  factory MentorApiDto.fromJson(Map raw) =>
      MentorApiDto(Map<String, dynamic>.from(raw));

  UserModel toUserModel() => UserModel(
    id: _string(json['id']),
    name: _string(json['name']),
    email: json['email']?.toString(),
    role: UserRole.mentor,
    personalia: {
      'mentorCode': _string(json['mentor_code'] ?? json['display_code']),
      'gender': _string(json['gender']),
      'status': _status(json['status']),
      'phone': _string(json['phone']),
      'whatsapp': _string(json['phone']),
      'pob': _string(json['birth_place']),
      'dob': _string(json['birth_date']),
      'address_detail': _string(json['address_detail']),
    },
  );

  MentorDirectoryItem toDirectoryItem() => MentorDirectoryItem(
    id: _string(json['id']),
    name: _string(json['name']),
    email: json['email']?.toString(),
    mentorCode: _string(json['mentor_code'] ?? json['display_code']),
    gender: _string(json['gender']),
    status: _status(json['status']),
    santriCount: _integer(json['santri_count']),
  );
}

class SantriDirectoryApiDto {
  const SantriDirectoryApiDto(this.json);

  final Map<String, dynamic> json;

  factory SantriDirectoryApiDto.fromJson(Map raw) =>
      SantriDirectoryApiDto(Map<String, dynamic>.from(raw));

  SantriDirectoryItem toDomain() => SantriDirectoryItem(
    id: _string(json['id']),
    name: _string(json['name']),
    photoUrl: _string(json['photo_url']),
    gender: _string(json['gender']),
    mentorId: json['mentor_id']?.toString(),
    mentorName: json['mentor_name']?.toString(),
    status: _status(json['status']),
    targetSurahName: _string(json['target_surah_name'], fallback: '-'),
  );
}

class SantriDetailApiDto {
  const SantriDetailApiDto(this.json);

  final Map<String, dynamic> json;

  factory SantriDetailApiDto.fromJson(Map raw) =>
      SantriDetailApiDto(Map<String, dynamic>.from(raw));

  SantriModel toDomain() {
    final progress =
        _mapList(json['progress'])
            .map(
              (item) => SurahProgress(
                surahName: _string(item['surah_name']),
                completedAyahs: _integer(item['completed_ayahs']),
              ),
            )
            .toList();
    final setoran =
        _mapList(json['setoran_logs'])
            .map(
              (item) => SetoranLog(
                surahName: _string(item['surah_name']),
                startAyat: _integer(item['start_ayah']),
                endAyat: _integer(item['end_ayah']),
                date: _date(item['recorded_at']),
                type: _string(item['type'], fallback: 'ziyadah'),
                assessment: {
                  if (item['tajwid_score'] != null)
                    'tajwid': _integer(item['tajwid_score']),
                  if (item['lancar_score'] != null)
                    'lancar': _integer(item['lancar_score']),
                  if (item['fasohah_score'] != null)
                    'fasohah': _integer(item['fasohah_score']),
                },
                notes: item['notes']?.toString(),
                mentorName:
                    item['mentor'] is Map
                        ? (item['mentor'] as Map)['name']?.toString()
                        : null,
              ),
            )
            .toList();
    final tilawah =
        _mapList(json['tilawah_logs'])
            .map(
              (item) => TadarusLog(
                surahName: _string(item['surah_name']),
                ayat: _integer(item['ayah_count']),
                date: _date(item['recorded_at']),
              ),
            )
            .toList();
    final sholat =
        _mapList(json['sholat_records'])
            .map(
              (item) => SholatRecord(
                date: _date(item['record_date']),
                trackingType: _string(
                  item['tracking_type'],
                  fallback: SholatRecord.trackingTypeWajib,
                ),
                isSubuh: item['is_subuh'] == true,
                isDzuhur: item['is_dzuhur'] == true,
                isAshar: item['is_ashar'] == true,
                isMaghrib: item['is_maghrib'] == true,
                isIsya: item['is_isya'] == true,
                isDhuha: item['is_dhuha'] == true,
                isTahajjud: item['is_tahajjud'] == true,
                isWitir: item['is_witir'] == true,
                isRawatib: item['is_rawatib'] == true,
              ),
            )
            .toList();

    return SantriModel(
      id: _string(json['id']),
      name: _string(json['name']),
      progressList: progress,
      history: setoran,
      tadarusHistory: tilawah,
      sholatRecords: sholat,
      photoUrl: _string(json['photo_url']),
      mentorId:
          json['mentor_id']?.toString() ??
          (json['active_mentor'] is Map
              ? (json['active_mentor'] as Map)['id']?.toString()
              : null),
      personalia: {
        'idSantri': _string(json['display_code']),
        'gender': _string(json['gender']),
        'status': _status(json['status']),
        'pob': _string(json['birth_place']),
        'dob': _string(json['birth_date']),
        'phone': _string(json['phone']),
        'hp': _string(json['phone']),
        'guardianName': _string(json['guardian_name']),
        'wali': _string(json['guardian_name']),
        'province': _string(json['province']),
        'regency': _string(json['regency']),
        'district': _string(json['district']),
        'address_detail': _string(json['address_detail']),
        'address': _string(json['address_detail']),
        'alamat': _string(json['address_detail']),
        'tahunMasuk': _string(json['entry_year']),
      },
    );
  }
}

class ApprovalApiDto {
  const ApprovalApiDto(this.json);

  final Map<String, dynamic> json;

  factory ApprovalApiDto.fromJson(Map raw) =>
      ApprovalApiDto(Map<String, dynamic>.from(raw));

  ApprovalRequest toDomain(UserModel? Function(String? id) findUser) {
    final requestedBy = findUser(json['requested_by_id']?.toString());
    final fromMentor = findUser(json['from_mentor_id']?.toString());
    final toMentor = findUser(json['to_mentor_id']?.toString());
    return ApprovalRequest(
      id: _string(json['id']),
      type:
          json['type'] == 'transfer'
              ? ApprovalRequestType.transfer
              : ApprovalRequestType.registration,
      status: ApprovalRequestStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => ApprovalRequestStatus.pending,
      ),
      santriId: _string(json['santri_id']),
      santriName: _string(json['santri_name']),
      requestedById: _string(json['requested_by_id']),
      requestedByName: requestedBy?.name ?? 'Mentor',
      requestedByRole: UserRole.values.firstWhere(
        (role) => role.name == json['requested_by_role'],
        orElse: () => UserRole.mentor,
      ),
      fromMentorId: json['from_mentor_id']?.toString(),
      fromMentorName: fromMentor?.name,
      toMentorId: json['to_mentor_id']?.toString(),
      toMentorName: toMentor?.name,
      targetSurahName: json['target_surah_name']?.toString(),
      personalia: _stringMap(json['payload']),
      reason: json['reason']?.toString(),
      decidedById: json['decided_by_id']?.toString(),
      decidedAt: DateTime.tryParse(_string(json['decided_at'])),
      decisionNote: json['decision_note']?.toString(),
      createdAt: _date(json['created_at']),
    );
  }
}

String _string(Object? value, {String fallback = ''}) =>
    value?.toString() ?? fallback;

int _integer(Object? value) => value is num ? value.toInt() : 0;

String _status(Object? value) => value == 'active' ? 'Aktif' : 'Nonaktif';

DateTime _date(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '') ??
    DateTime.fromMillisecondsSinceEpoch(0);

List<Map<String, dynamic>> _mapList(Object? value) =>
    (value as List? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();

Map<String, String> _stringMap(Object? value) {
  if (value is! Map) return const {};
  return value.map(
    (key, item) => MapEntry(key.toString(), item?.toString() ?? ''),
  );
}
