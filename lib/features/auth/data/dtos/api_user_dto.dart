import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class ApiUserDto {
  const ApiUserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.personalia,
  });

  final String id;
  final String name;
  final String? email;
  final String role;
  final Map<String, String> personalia;

  factory ApiUserDto.fromEnvelope(
    Object? rawUser,
    Map<String, dynamic> envelope,
  ) {
    if (rawUser is! Map) {
      throw const FormatException('Payload pengguna tidak valid.');
    }
    final json = Map<String, dynamic>.from(rawUser);
    final metadata =
        json['metadata'] is Map
            ? Map<String, dynamic>.from(json['metadata'] as Map)
            : <String, dynamic>{};
    return ApiUserDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      role: json['role']?.toString() ?? 'santri',
      personalia: {
        'displayCode': json['display_code']?.toString() ?? '',
        'gender': json['gender']?.toString() ?? '',
        'status': json['status'] == 'active' ? 'Aktif' : 'Nonaktif',
        'phone': json['phone']?.toString() ?? '',
        'pob': json['birth_place']?.toString() ?? '',
        'dob': json['birth_date']?.toString() ?? '',
        'address_detail': json['address_detail']?.toString() ?? '',
        'mustChangePassword':
            (envelope['must_change_password'] ??
                    json['must_change_password'] ??
                    false)
                .toString(),
        'accessStatus': envelope['access_status']?.toString() ?? 'active',
        'maintenanceMode': (envelope['maintenance_mode'] ?? false).toString(),
        for (final entry in metadata.entries)
          entry.key: entry.value?.toString() ?? '',
      },
    );
  }

  User toDomain(String token) => User(
    id: id,
    name: name,
    email: email,
    role: UserRole.values.firstWhere(
      (candidate) => candidate.name == role,
      orElse: () => UserRole.santri,
    ),
    token: token,
    personalia: personalia,
  );
}
