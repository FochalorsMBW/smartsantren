import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

/// Role enumerator, mapped to string values from backend
enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('mentor')
  mentor,
  @JsonValue('santri')
  santri,
}

/// User Data Transfer Object (DTO) for Authenticaton
@JsonSerializable()
class UserModel {
  final String id;
  final String name;
  final String? email;
  final UserRole role;

  /// Extra personalia fields — optional, editable by admin
  @JsonKey(defaultValue: {})
  final Map<String, String> personalia;

  UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.role,
    this.personalia = const {},
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
}
