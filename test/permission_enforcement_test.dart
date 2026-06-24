import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_cubit.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final secureStore = <String, String>{};
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
          switch (call.method) {
            case 'write':
              secureStore[call.arguments['key'] as String] =
                  call.arguments['value'] as String? ?? '';
              return null;
            case 'read':
              return secureStore[call.arguments['key'] as String];
            case 'delete':
              secureStore.remove(call.arguments['key'] as String);
              return null;
            case 'deleteAll':
              secureStore.clear();
              return null;
            case 'readAll':
              return Map<String, String>.from(secureStore);
            case 'containsKey':
              return secureStore.containsKey(call.arguments['key'] as String);
            default:
              return null;
          }
        });
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  setUp(() async {
    secureStore.clear();
    SharedPreferences.setMockInitialValues({});
    await SantriRepositoryImpl().resetToSeedData();
  });

  test('mentor input setoran is blocked when permission is disabled', () {
    final repository = SantriRepositoryImpl();
    final accessCubit =
        _TestAccessCubit()
          ..setAccess(const AccessState(mentorCanInputSetoran: false));
    final mentorCubit = MentorCubit(
      repository,
      '888',
      accessCubit: accessCubit,
    );
    addTearDown(mentorCubit.close);
    addTearDown(accessCubit.close);

    final santri = repository.getAssignedSantris('888').first;
    final initialHistoryCount = santri.history.length;

    mentorCubit.updateSantriProgress(santri.id, {
      'surahName': 'Al-Mulk',
      'startAyat': 1,
      'endAyat': 3,
      'date': DateTime(2026, 6, 5),
      'type': 'Ziyadah',
      'assessment': const <String, int>{},
    });

    expect(mentorCubit.state, isA<MentorError>());
    expect(
      repository.getSantriById(santri.id)!.history,
      hasLength(initialHistoryCount),
    );
  });

  test(
    'mentor ibadah notes are blocked when input permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanInputSetoran: false));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final santri = repository.getAssignedSantris('888').first;
      final initialTadarusCount = santri.tadarusHistory.length;
      final initialSholatCount = santri.sholatRecords.length;

      final tadarusSuccess = await mentorCubit.addTadarusLog(
        santri.id,
        TadarusLog(
          surahName: 'Al-Fatihah',
          ayat: 7,
          date: DateTime(2026, 6, 7),
        ),
      );
      final sholatSuccess = await mentorCubit.addSholatRecord(
        santri.id,
        SholatRecord.sunnah(date: DateTime(2026, 6, 7), isDhuha: true),
      );

      expect(tadarusSuccess, isFalse);
      expect(sholatSuccess, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(
        repository.getSantriById(santri.id)!.tadarusHistory,
        hasLength(initialTadarusCount),
      );
      expect(
        repository.getSantriById(santri.id)!.sholatRecords,
        hasLength(initialSholatCount),
      );
    },
  );

  test('future permissions stay disabled in V1', () {
    final accessCubit = _TestAccessCubit();
    addTearDown(accessCubit.close);

    expect(accessCubit.state.mentorCanViewFinancials, isFalse);
    expect(accessCubit.state.adminCanManageAnnouncements, isFalse);

    accessCubit.togglePermission('mentorCanViewFinancials', true);
    accessCubit.togglePermission('adminCanManageAnnouncements', true);

    expect(accessCubit.state.mentorCanViewFinancials, isFalse);
    expect(accessCubit.state.adminCanManageAnnouncements, isFalse);
  });

  test(
    'admin reset password is blocked when reset permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(adminCanResetPasswords: false));
      final adminCubit = AdminCubit(repository, accessCubit: accessCubit);
      addTearDown(adminCubit.close);
      addTearDown(accessCubit.close);

      final user = repository.users.firstWhere((u) => u.role.name != 'admin');
      final originalPassword = user.personalia['password'];

      final success = await adminCubit.updateUserPersonalia(user.id, {
        'password': 'new-secret-password',
      });

      expect(success, isFalse);
      expect(
        repository.users
            .firstWhere((candidate) => candidate.id == user.id)
            .personalia['password'],
        originalPassword,
      );
    },
  );

  test(
    'mentor registration request is blocked when edit permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanEditSantri: false));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final initialSantriCount = repository.santris.length;

      final success = await mentorCubit.submitRegistrationRequest(
        'Santri Tidak Diizinkan',
        target: 'Al-Mulk',
        personalia: const {'gender': 'L'},
      );

      expect(success, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(repository.santris, hasLength(initialSantriCount));
      expect(
        repository.santris.map((santri) => santri.name),
        isNot(contains('Santri Tidak Diizinkan')),
      );
    },
  );

  test(
    'mentor assignment is blocked when transfer permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanTransferSantri: false));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final santri = repository.getUnassignedSantris().first;

      final success = await mentorCubit.addSantriToMyList(santri);

      expect(success, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(repository.getSantriById(santri.id)!.mentorId, isNull);
    },
  );

  test(
    'mentor assignment is allowed by transfer permission even if edit is off',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()..setAccess(
            const AccessState(
              mentorCanEditSantri: false,
              mentorCanTransferSantri: true,
            ),
          );
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final santri = repository.getUnassignedSantris().first;

      final success = await mentorCubit.addSantriToMyList(santri);

      expect(success, isTrue);
      expect(repository.getSantriById(santri.id)!.mentorId, '888');
    },
  );

  test(
    'mentor transfer request is blocked when transfer permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final sourceMentor = repository.users.firstWhere(
        (user) => user.role == UserRole.mentor,
      );
      final targetMentor = repository.users.firstWhere(
        (user) => user.role == UserRole.mentor && user.id != sourceMentor.id,
      );
      final assignedSantris = repository.getAssignedSantris(sourceMentor.id);
      var santri = assignedSantris.isEmpty ? null : assignedSantris.first;
      if (santri == null) {
        santri = repository.getUnassignedSantris().first;
        repository.assignSantri(santri.id, sourceMentor.id);
        santri = repository.getSantriById(santri.id)!;
      }
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanTransferSantri: false));
      final mentorCubit = MentorCubit(
        repository,
        sourceMentor.id,
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final success = await mentorCubit.requestSantriTransfer(
        santri.id,
        targetMentor.id,
      );

      expect(success, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(repository.getPendingApprovalRequests(), isEmpty);
      expect(repository.getSantriById(santri.id)!.mentorId, sourceMentor.id);
    },
  );

  test(
    'mentor edit personalia is blocked when edit permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanEditSantri: false));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final santri = repository.getAssignedSantris('888').first;
      final originalPhone = santri.personalia['phone'];

      final success = await mentorCubit.updateSantriPersonalia(santri.id, {
        'phone': '08123456789',
      });

      expect(success, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(
        repository.getSantriById(santri.id)!.personalia['phone'],
        originalPhone,
      );
    },
  );

  test(
    'mentor delete santri is blocked when delete permission is disabled',
    () async {
      final repository = SantriRepositoryImpl();
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanDeleteSantri: false));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(mentorCubit.close);
      addTearDown(accessCubit.close);

      final santri = repository.getAssignedSantris('888').first;
      final initialCount = repository.santris.length;

      final success = await mentorCubit.deleteSantri(santri.id);

      expect(success, isFalse);
      expect(mentorCubit.state, isA<MentorError>());
      expect(repository.santris, hasLength(initialCount));
      expect(repository.getSantriById(santri.id), isNotNull);
    },
  );
}

class _TestAccessCubit extends AccessCubit {
  _TestAccessCubit() : super(SecureStorageService());

  void setAccess(AccessState state) => emit(state);
}
