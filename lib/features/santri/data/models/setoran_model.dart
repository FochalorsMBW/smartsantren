import 'package:json_annotation/json_annotation.dart';

part 'setoran_model.g.dart';

@JsonSerializable()
class SetoranModel {
  @JsonKey(name: '_id')
  final String id;

  @JsonKey(name: 'santri_id')
  final String santriId;

  @JsonKey(name: 'mentor_id')
  final String mentorId;

  final String hafalan; // e.g., "Surah An-Naba Ayat 1-40"
  final String nilai; // e.g., "A", "B+", "Mumtaz"
  final String catatan; // e.g., "Makhroj perlu diperbaiki"

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  final String status; // e.g., "Selesai", "Draft"

  SetoranModel({
    required this.id,
    required this.santriId,
    required this.mentorId,
    required this.hafalan,
    required this.nilai,
    required this.catatan,
    required this.createdAt,
    required this.status,
  });

  factory SetoranModel.fromJson(Map<String, dynamic> json) =>
      _$SetoranModelFromJson(json);
  Map<String, dynamic> toJson() => _$SetoranModelToJson(this);
}
