import 'package:json_annotation/json_annotation.dart';

part 'santri_model.g.dart';

@JsonSerializable()
class SetoranLog {
  final String surahName;
  final int startAyat;
  final int endAyat;
  final DateTime date;

  /// Type of submission: 'Ziyadah' (New), 'Muroja'ah' (Review), or 'Imtihan' (Exam)
  @JsonKey(defaultValue: 'Ziyadah')
  final String type;

  /// Multi-dimensional assessment scores (0-100)
  /// Keys: 'tajwid', 'lancar', 'fasohah'
  @JsonKey(defaultValue: {})
  final Map<String, int> assessment;

  final String? notes;
  final String? mentorName;

  SetoranLog({
    required this.surahName,
    required this.startAyat,
    required this.endAyat,
    required this.date,
    this.type = 'Ziyadah',
    this.assessment = const {},
    this.notes,
    this.mentorName,
  });

  factory SetoranLog.fromJson(Map<String, dynamic> json) =>
      _$SetoranLogFromJson(json);
  Map<String, dynamic> toJson() => _$SetoranLogToJson(this);
}

@JsonSerializable()
class TadarusLog {
  final String surahName;
  final int ayat;
  final DateTime date;

  TadarusLog({required this.surahName, required this.ayat, required this.date});

  factory TadarusLog.fromJson(Map<String, dynamic> json) =>
      _$TadarusLogFromJson(json);
  Map<String, dynamic> toJson() => _$TadarusLogToJson(this);
}

@JsonSerializable()
class SholatRecord {
  final DateTime date;
  final bool isSubuh;
  final bool isDzuhur;
  final bool isAshar;
  final bool isMaghrib;
  final bool isIsya;

  SholatRecord({
    required this.date,
    this.isSubuh = false,
    this.isDzuhur = false,
    this.isAshar = false,
    this.isMaghrib = false,
    this.isIsya = false,
  });

  factory SholatRecord.fromJson(Map<String, dynamic> json) =>
      _$SholatRecordFromJson(json);
  Map<String, dynamic> toJson() => _$SholatRecordToJson(this);
}

@JsonSerializable()
class SurahProgress {
  final String surahName;
  final int completedAyahs;

  SurahProgress({required this.surahName, required this.completedAyahs});

  factory SurahProgress.fromJson(Map<String, dynamic> json) =>
      _$SurahProgressFromJson(json);
  Map<String, dynamic> toJson() => _$SurahProgressToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SantriModel {
  @JsonKey(name: '_id')
  final String id;

  final String name;
  @JsonKey(defaultValue: [])
  final List<SurahProgress> progressList;

  @JsonKey(defaultValue: [])
  final List<SetoranLog> history;

  // Modul Tadarus
  @JsonKey(defaultValue: [])
  final List<TadarusLog> tadarusHistory;

  // Modul Sholat
  @JsonKey(defaultValue: [])
  final List<SholatRecord> sholatRecords;

  @JsonKey(name: 'photo_url')
  final String photoUrl;

  /// ID of the mentor assigned to this santri (null if unassigned)
  final String? mentorId;

  /// Extra personalia fields (NIK, alamat, TTL, dll) — optional, editable by admin
  @JsonKey(defaultValue: {})
  final Map<String, String> personalia;

  SantriModel({
    required this.id,
    required this.name,
    required this.progressList,
    required this.history,
    this.tadarusHistory = const [],
    this.sholatRecords = const [],
    required this.photoUrl,
    this.mentorId,
    this.personalia = const {},
  });

  factory SantriModel.fromJson(Map<String, dynamic> json) =>
      _$SantriModelFromJson(json);
  Map<String, dynamic> toJson() => _$SantriModelToJson(this);
}
