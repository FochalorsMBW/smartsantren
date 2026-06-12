class SantriPersonaliaFormData {
  const SantriPersonaliaFormData({
    required this.gender,
    required this.target,
    required this.placeOfBirth,
    required this.dateOfBirth,
    required this.phone,
    required this.regency,
    required this.district,
    required this.addressDetail,
    required this.guardianName,
    required this.entryYear,
  });

  static const provinceName = 'Sumatera Barat';

  final String gender;
  final String target;
  final String placeOfBirth;
  final String dateOfBirth;
  final String phone;
  final String? regency;
  final String? district;
  final String addressDetail;
  final String guardianName;
  final String entryYear;

  String get normalizedPhone => normalizePhone(phone);

  String get normalizedEntryYear => normalizeEntryYear(entryYear);

  String get address {
    return [
      addressDetail.trim(),
      district?.trim(),
      regency?.trim(),
      provinceName,
    ].whereType<String>().where((part) => part.isNotEmpty).join(', ');
  }

  Map<String, String> toPersonalia({String? santriId}) {
    final phoneValue = normalizedPhone;
    final guardian = guardianName.trim();
    final payload = <String, String>{
      'pob': placeOfBirth.trim(),
      'dob': dateOfBirth.trim(),
      'province': provinceName,
      'regency': regency?.trim() ?? '',
      'district': district?.trim() ?? '',
      'address_detail': addressDetail.trim(),
      'address': address,
      'alamat': address,
      'hp': phoneValue,
      'phone': phoneValue,
      'wali': guardian,
      'guardianName': guardian,
      'tahunMasuk': normalizedEntryYear,
      'gender': normalizeGender(gender),
      'target': target.trim(),
    };
    if (santriId != null && santriId.trim().isNotEmpty) {
      payload['santriId'] = santriId.trim();
    }
    return payload;
  }

  static String normalizeGender(String value) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'p' || normalized.contains('perempuan')) return 'P';
    return 'L';
  }

  static String normalizePhone(String value) {
    var raw = value.replaceAll(RegExp(r'[^0-9+]'), '');
    if (raw.startsWith('+')) raw = raw.substring(1);
    if (raw.startsWith('0')) {
      raw = '62${raw.substring(1)}';
    } else if (raw.startsWith('8')) {
      raw = '62$raw';
    }
    return raw;
  }

  static String normalizeEntryYear(String value, {DateTime? now}) {
    final currentYear = (now ?? DateTime.now()).year;
    final parsed = int.tryParse(value.trim());
    final normalized = (parsed ?? currentYear).clamp(1900, currentYear);
    return normalized.toString();
  }
}
