// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String,
  name: json['name'] as String,
  email: json['email'] as String?,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  personalia:
      (json['personalia'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      {},
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'role': _$UserRoleEnumMap[instance.role]!,
  'personalia': instance.personalia,
};

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.mentor: 'mentor',
  UserRole.santri: 'santri',
};
