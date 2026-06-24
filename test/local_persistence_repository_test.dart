import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SantriRepositoryImpl().resetToSeedData();
  });

  test('blank startup keeps only the primary admin account', () async {
    final repository = SantriRepositoryImpl();
    await repository.resetToSeedData();
    SharedPreferences.setMockInitialValues({});

    await repository.loadPersistedData(seedWhenEmpty: false);

    expect(repository.santris, isEmpty);
    expect(repository.approvalRequests, isEmpty);
    expect(repository.users, hasLength(1));
    expect(repository.users.single.role, UserRole.admin);
    expect(repository.users.single.email, 'admin@smartsantren.id');
  });

  test('santri mutations persist after local reload', () async {
    final repository = SantriRepositoryImpl();
    final santriId = repository.generateNextId(UserRole.santri);

    repository.addUser(
      UserModel(
        id: santriId,
        name: 'Persist Santri',
        email: 'persist-santri@smartsantren.local',
        role: UserRole.santri,
        personalia: const {'gender': 'L'},
      ),
      initialTarget: 'Al-Mulk',
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    repository.assignSantri(santriId, '888');
    repository.addTadarusLog(
      santriId,
      TadarusLog(surahName: 'Al-Mulk', ayat: 8, date: DateTime(2026, 6, 5)),
    );
    repository.addSholatRecord(
      santriId,
      SholatRecord(date: DateTime(2026, 6, 5), isSubuh: true, isDzuhur: true),
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));

    await repository.loadPersistedData();
    final persisted = repository.getSantriById(santriId);

    expect(persisted, isNotNull);
    expect(persisted!.mentorId, '888');
    expect(persisted.progressList.first.surahName, 'Al-Mulk');
    expect(persisted.tadarusHistory, hasLength(1));
    expect(persisted.sholatRecords, hasLength(1));
  });

  test('delete santri persists after local reload', () async {
    final repository = SantriRepositoryImpl();
    final santriId = repository.generateNextId(UserRole.santri);

    repository.addUser(
      UserModel(
        id: santriId,
        name: 'Delete Persist Santri',
        role: UserRole.santri,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    repository.deleteSantri(santriId);
    await Future<void>.delayed(const Duration(milliseconds: 80));

    await repository.loadPersistedData();

    expect(repository.getSantriById(santriId), isNull);
    expect(repository.users.where((user) => user.id == santriId), isEmpty);
  });

  test('repository rejects duplicate mentor email', () {
    final repository = SantriRepositoryImpl();

    expect(
      () => repository.addUser(
        UserModel(
          id: 'M900',
          name: 'Mentor Email Duplikat',
          email: 'ahmad@smartsantren.id',
          role: UserRole.mentor,
          personalia: const {'gender': 'L'},
        ),
      ),
      throwsArgumentError,
    );
  });

  test('repository rejects duplicate phone across roles', () {
    final repository = SantriRepositoryImpl();

    repository.addUser(
      UserModel(
        id: 'S900',
        name: 'Santri Nomor Unik',
        role: UserRole.santri,
        personalia: const {
          'gender': 'L',
          'phone': '0812-3456-7890',
          'tahunMasuk': '2026',
        },
      ),
    );

    expect(
      () => repository.addUser(
        UserModel(
          id: 'M901',
          name: 'Mentor Nomor Duplikat',
          email: 'mentor-phone-dup@smartsantren.local',
          role: UserRole.mentor,
          personalia: const {'gender': 'L', 'whatsapp': '+62 812 3456 7890'},
        ),
      ),
      throwsArgumentError,
    );
  });

  test('repository rejects future entry year', () {
    final repository = SantriRepositoryImpl();
    final nextYear = DateTime.now().year + 1;

    expect(
      () => repository.addUser(
        UserModel(
          id: 'S901',
          name: 'Santri Tahun Depan',
          role: UserRole.santri,
          personalia: {'gender': 'L', 'tahunMasuk': '$nextYear'},
        ),
      ),
      throwsArgumentError,
    );
  });

  test('repository normalizes structured santri address', () {
    final repository = SantriRepositoryImpl();
    final santriId = repository.generateNextId(UserRole.santri);

    repository.addUser(
      UserModel(
        id: santriId,
        name: 'Santri Alamat Sumbar',
        role: UserRole.santri,
        personalia: const {
          'gender': 'L',
          'regency': 'Kota Padang',
          'district': 'Kuranji',
          'address_detail': 'Lubuk Lintah',
          'tahunMasuk': '2026',
        },
      ),
    );

    final santri = repository.getSantriById(santriId)!;
    expect(santri.personalia['province'], 'Sumatera Barat');
    expect(
      santri.personalia['address'],
      'Lubuk Lintah, Kuranji, Kota Padang, Sumatera Barat',
    );
    expect(santri.personalia['alamat'], santri.personalia['address']);
  });

  test('repository normalizes email and phone values', () {
    final repository = SantriRepositoryImpl();

    repository.addUser(
      UserModel(
        id: 'M902',
        name: 'Mentor Normalisasi',
        email: 'MENTOR-NORMALISASI@SMARTSANTREN.LOCAL',
        role: UserRole.mentor,
        personalia: const {'gender': 'Laki-laki', 'whatsapp': '0812 9999 0000'},
      ),
    );

    final mentor = repository.users.firstWhere((user) => user.id == 'M902');
    expect(mentor.email, 'mentor-normalisasi@smartsantren.local');
    expect(mentor.personalia['gender'], 'L');
    expect(mentor.personalia['whatsapp'], '+6281299990000');
  });
}
