// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'santri_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetoranLog _$SetoranLogFromJson(Map<String, dynamic> json) => SetoranLog(
  surahName: json['surahName'] as String,
  startAyat: (json['startAyat'] as num).toInt(),
  endAyat: (json['endAyat'] as num).toInt(),
  date: DateTime.parse(json['date'] as String),
  type: json['type'] as String? ?? 'Ziyadah',
  assessment:
      (json['assessment'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      {},
  notes: json['notes'] as String?,
  mentorName: json['mentorName'] as String?,
);

Map<String, dynamic> _$SetoranLogToJson(SetoranLog instance) =>
    <String, dynamic>{
      'surahName': instance.surahName,
      'startAyat': instance.startAyat,
      'endAyat': instance.endAyat,
      'date': instance.date.toIso8601String(),
      'type': instance.type,
      'assessment': instance.assessment,
      'notes': instance.notes,
      'mentorName': instance.mentorName,
    };

TadarusLog _$TadarusLogFromJson(Map<String, dynamic> json) => TadarusLog(
  surahName: json['surahName'] as String,
  ayat: (json['ayat'] as num).toInt(),
  date: DateTime.parse(json['date'] as String),
);

Map<String, dynamic> _$TadarusLogToJson(TadarusLog instance) =>
    <String, dynamic>{
      'surahName': instance.surahName,
      'ayat': instance.ayat,
      'date': instance.date.toIso8601String(),
    };

SholatRecord _$SholatRecordFromJson(Map<String, dynamic> json) => SholatRecord(
  date: DateTime.parse(json['date'] as String),
  trackingType: json['trackingType'] as String? ?? 'wajib',
  isSubuh: json['isSubuh'] as bool? ?? false,
  isDzuhur: json['isDzuhur'] as bool? ?? false,
  isAshar: json['isAshar'] as bool? ?? false,
  isMaghrib: json['isMaghrib'] as bool? ?? false,
  isIsya: json['isIsya'] as bool? ?? false,
  isDhuha: json['isDhuha'] as bool? ?? false,
  isTahajjud: json['isTahajjud'] as bool? ?? false,
  isWitir: json['isWitir'] as bool? ?? false,
  isRawatib: json['isRawatib'] as bool? ?? false,
);

Map<String, dynamic> _$SholatRecordToJson(SholatRecord instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'trackingType': instance.trackingType,
      'isSubuh': instance.isSubuh,
      'isDzuhur': instance.isDzuhur,
      'isAshar': instance.isAshar,
      'isMaghrib': instance.isMaghrib,
      'isIsya': instance.isIsya,
      'isDhuha': instance.isDhuha,
      'isTahajjud': instance.isTahajjud,
      'isWitir': instance.isWitir,
      'isRawatib': instance.isRawatib,
    };

SurahProgress _$SurahProgressFromJson(Map<String, dynamic> json) =>
    SurahProgress(
      surahName: json['surahName'] as String,
      completedAyahs: (json['completedAyahs'] as num).toInt(),
    );

Map<String, dynamic> _$SurahProgressToJson(SurahProgress instance) =>
    <String, dynamic>{
      'surahName': instance.surahName,
      'completedAyahs': instance.completedAyahs,
    };

SantriModel _$SantriModelFromJson(Map<String, dynamic> json) => SantriModel(
  id: json['_id'] as String,
  name: json['name'] as String,
  progressList:
      (json['progressList'] as List<dynamic>?)
          ?.map((e) => SurahProgress.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  history:
      (json['history'] as List<dynamic>?)
          ?.map((e) => SetoranLog.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  tadarusHistory:
      (json['tadarusHistory'] as List<dynamic>?)
          ?.map((e) => TadarusLog.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  sholatRecords:
      (json['sholatRecords'] as List<dynamic>?)
          ?.map((e) => SholatRecord.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  photoUrl: json['photo_url'] as String,
  mentorId: json['mentorId'] as String?,
  personalia:
      (json['personalia'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      {},
);

Map<String, dynamic> _$SantriModelToJson(SantriModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'name': instance.name,
      'progressList': instance.progressList.map((e) => e.toJson()).toList(),
      'history': instance.history.map((e) => e.toJson()).toList(),
      'tadarusHistory': instance.tadarusHistory.map((e) => e.toJson()).toList(),
      'sholatRecords': instance.sholatRecords.map((e) => e.toJson()).toList(),
      'photo_url': instance.photoUrl,
      'mentorId': instance.mentorId,
      'personalia': instance.personalia,
    };
