import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';

class SantriSearchIndex {
  SantriSearchIndex._();

  static String normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool isUnassignedQuery(String query) {
    final q = normalize(query);
    if (q.isEmpty) return false;
    if (q == 'unassigned') return true;
    final hasNoOwner = q.contains('tanpa') || q.contains('belum');
    final ownerTerm =
        q.contains('mentor') ||
        q.contains('pembimbing') ||
        q.contains('binaan') ||
        q.contains('dibina');
    return hasNoOwner && ownerTerm;
  }

  static bool matchesMentor(UserModel mentor, String query) {
    final q = normalize(query);
    if (q.isEmpty) return true;
    final haystack = normalize(
      [
        mentor.id,
        mentor.name,
        mentor.email,
        mentor.personalia['gender'] == 'P'
            ? 'perempuan ustadzah'
            : 'laki laki ustadz',
        mentor.personalia['status'] ?? 'Aktif',
        mentor.personalia['regency'],
        mentor.personalia['district'],
        mentor.personalia['address'],
        mentor.personalia['address_detail'],
      ].whereType<String>().join(' '),
    );
    return _containsSmart(haystack, q);
  }

  static bool matchesSantri(
    SantriModel santri,
    String query, {
    Map<String, String> mentorNamesById = const {},
    Map<String, String> mentorCodesById = const {},
  }) {
    final q = normalize(query);
    if (q.isEmpty) return true;
    if (isUnassignedQuery(q)) return santri.mentorId == null;

    final mentorId = santri.mentorId ?? '';
    final mentorName =
        santri.mentorId == null ? '' : (mentorNamesById[santri.mentorId] ?? '');
    final mentorCode =
        santri.mentorId == null
            ? ''
            : (mentorCodesById[santri.mentorId] ?? _mentorCodeFromId(mentorId));
    final target =
        santri.progressList.isEmpty ? '' : santri.progressList.first.surahName;
    final status = santri.personalia['status'] ?? 'Aktif';
    final gender =
        santri.personalia['gender'] == 'P'
            ? 'perempuan santriwati'
            : 'laki laki santri';
    final assignment =
        santri.mentorId == null
            ? 'tanpa mentor belum dibina belum ada pembimbing'
            : 'sudah dibina punya mentor';
    final haystack = normalize(
      [
        santri.id,
        santri.name,
        'santri',
        target,
        mentorId,
        mentorName,
        mentorCode,
        status,
        gender,
        assignment,
        santri.personalia['pob'],
        santri.personalia['dob'],
        santri.personalia['alamat'],
        santri.personalia['address'],
        santri.personalia['regency'],
        santri.personalia['district'],
        santri.personalia['province'],
        santri.personalia['hp'],
        santri.personalia['phone'],
        santri.personalia['wali'],
        santri.personalia['guardianName'],
        santri.personalia['tahunMasuk'],
      ].whereType<String>().join(' '),
    );

    return _containsSmart(haystack, q);
  }

  static bool _containsSmart(String haystack, String query) {
    if (haystack.contains(query)) return true;
    final haystackTokens = haystack.split(' ').where((t) => t.isNotEmpty);
    final queryTokens = query.split(' ').where((t) => t.isNotEmpty);
    return queryTokens.every((token) {
      if (haystack.contains(token)) return true;
      if (token.length < 4) return false;
      return haystackTokens.any(
        (candidate) =>
            candidate.startsWith(token) ||
            token.startsWith(candidate) ||
            _levenshteinAtMostOne(candidate, token),
      );
    });
  }

  static String _mentorCodeFromId(String id) {
    final numeric = int.tryParse(id);
    if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
    if (id.toUpperCase().startsWith('M')) return id.toUpperCase();
    return id;
  }

  static bool _levenshteinAtMostOne(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    if (a == b) return true;
    var edits = 0;
    var i = 0;
    var j = 0;
    while (i < a.length && j < b.length) {
      if (a.codeUnitAt(i) == b.codeUnitAt(j)) {
        i++;
        j++;
        continue;
      }
      edits++;
      if (edits > 1) return false;
      if (a.length > b.length) {
        i++;
      } else if (b.length > a.length) {
        j++;
      } else {
        i++;
        j++;
      }
    }
    if (i < a.length || j < b.length) edits++;
    return edits <= 1;
  }
}
