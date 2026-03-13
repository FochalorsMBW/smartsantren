// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'setoran_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SetoranModel _$SetoranModelFromJson(Map<String, dynamic> json) => SetoranModel(
  id: json['_id'] as String,
  santriId: json['santri_id'] as String,
  mentorId: json['mentor_id'] as String,
  hafalan: json['hafalan'] as String,
  nilai: json['nilai'] as String,
  catatan: json['catatan'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  status: json['status'] as String,
);

Map<String, dynamic> _$SetoranModelToJson(SetoranModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'santri_id': instance.santriId,
      'mentor_id': instance.mentorId,
      'hafalan': instance.hafalan,
      'nilai': instance.nilai,
      'catatan': instance.catatan,
      'created_at': instance.createdAt.toIso8601String(),
      'status': instance.status,
    };
