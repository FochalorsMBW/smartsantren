import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/core/utils/pdf_generator.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/entities/approval_request.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_personalia_form_data.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_cubit.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SantriRepositoryImpl().resetToSeedData();
  });

  test(
    'admin-created assignment flows to mentor, setoran, admin, and reload',
    () async {
      final repository = SantriRepositoryImpl();
      final adminCubit = AdminCubit(repository);
      addTearDown(adminCubit.close);

      adminCubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final mentorId = repository.generateNextId(UserRole.mentor);
      adminCubit.addUser(
        UserModel(
          id: mentorId,
          name: 'Mentor E2E',
          email: 'mentor-e2e@smartsantren.local',
          role: UserRole.mentor,
          personalia: const {'gender': 'L', 'status': 'Aktif'},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final santriId = repository.generateNextId(UserRole.santri);
      adminCubit.addUser(
        UserModel(
          id: santriId,
          name: 'Santri E2E',
          email: 'santri-e2e@smartsantren.local',
          role: UserRole.santri,
          personalia: const {'gender': 'L', 'status': 'Aktif'},
        ),
        initialTarget: 'Al-Mulk',
      );
      await Future<void>.delayed(const Duration(milliseconds: 180));

      adminCubit.assignSantri(santriId, mentorId);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final mentorCubit = MentorCubit(repository, mentorId)..fetchSantriList();
      addTearDown(mentorCubit.close);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final assignedFromAdmin = (adminCubit.state as AdminLoaded).santris
          .firstWhere((santri) => santri.id == santriId);
      final assignedFromMentor = mentorCubit.state as MentorLoaded;

      expect(assignedFromAdmin.mentorId, mentorId);
      expect(
        assignedFromMentor.santriList.map((santri) => santri.id),
        contains(santriId),
      );

      mentorCubit.updateSantriProgress(santriId, {
        'surahName': 'Al-Mulk',
        'startAyat': 1,
        'endAyat': 5,
        'date': DateTime(2026, 6, 5),
        'type': 'Ziyadah',
        'assessment': const <String, int>{'tajwid': 85},
        'notes': 'Setoran awal E2E',
      });
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final afterSetoranAdmin = (adminCubit.state as AdminLoaded).santris
          .firstWhere((santri) => santri.id == santriId);
      expect(afterSetoranAdmin.history, hasLength(1));
      expect(afterSetoranAdmin.history.first.endAyat, 5);

      await Future<void>.delayed(const Duration(milliseconds: 120));
      await repository.loadPersistedData();

      final persisted = repository.getSantriById(santriId);
      expect(persisted, isNotNull);
      expect(persisted!.mentorId, mentorId);
      expect(persisted.history, hasLength(1));
      expect(persisted.history.first.notes, 'Setoran awal E2E');

      final reloadedMentorCubit = MentorCubit(repository, mentorId)
        ..fetchSantriList();
      addTearDown(reloadedMentorCubit.close);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final reloadedMentorState = reloadedMentorCubit.state as MentorLoaded;
      expect(
        reloadedMentorState.santriList.map((santri) => santri.id),
        contains(santriId),
      );
      expect(
        reloadedMentorState.santriList
            .firstWhere((santri) => santri.id == santriId)
            .history,
        hasLength(1),
      );
    },
  );

  test(
    'mentor add-santri permission assigns unassigned santri and admin sees it',
    () async {
      final repository = SantriRepositoryImpl();
      final adminCubit = AdminCubit(repository);
      final accessCubit =
          _TestAccessCubit()
            ..setAccess(const AccessState(mentorCanTransferSantri: true));
      final mentorCubit = MentorCubit(
        repository,
        '888',
        accessCubit: accessCubit,
      );
      addTearDown(adminCubit.close);
      addTearDown(accessCubit.close);
      addTearDown(mentorCubit.close);

      final unassignedSantri = repository.getUnassignedSantris().first;
      final beforeCount = repository.getAssignedSantris('888').length;

      final success = await mentorCubit.addSantriToMyList(unassignedSantri);
      await Future<void>.delayed(const Duration(milliseconds: 180));
      adminCubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final mentorState = mentorCubit.state as MentorLoaded;
      final adminState = adminCubit.state as AdminLoaded;
      final assignedFromAdmin = adminState.santris.firstWhere(
        (santri) => santri.id == unassignedSantri.id,
      );

      expect(success, isTrue);
      expect(repository.getSantriById(unassignedSantri.id)!.mentorId, '888');
      expect(mentorState.santriList, hasLength(beforeCount + 1));
      expect(
        mentorState.santriList.map((santri) => santri.id),
        contains(unassignedSantri.id),
      );
      expect(assignedFromAdmin.mentorId, '888');

      await repository.loadPersistedData();
      expect(repository.getSantriById(unassignedSantri.id)!.mentorId, '888');
    },
  );

  test(
    'mentor transfer approval moves santri between mentors and persists',
    () async {
      final repository = SantriRepositoryImpl();
      final adminCubit = AdminCubit(repository);
      final mentors =
          repository.users
              .where((user) => user.role == UserRole.mentor)
              .take(2)
              .toList();
      expect(mentors, hasLength(2));

      final sourceMentor = mentors.first;
      final targetMentor = mentors.last;
      var santri = _firstOrNull(repository.getAssignedSantris(sourceMentor.id));
      if (santri == null) {
        santri = repository.getUnassignedSantris().first;
        repository.assignSantri(santri.id, sourceMentor.id);
        santri = repository.getSantriById(santri.id)!;
      }
      final transferredSantriId = santri.id;

      final sourceCubit = MentorCubit(repository, sourceMentor.id)
        ..fetchSantriList();
      final targetCubit = MentorCubit(repository, targetMentor.id)
        ..fetchSantriList();
      addTearDown(adminCubit.close);
      addTearDown(sourceCubit.close);
      addTearDown(targetCubit.close);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      expect(
        (sourceCubit.state as MentorLoaded).santriList.map((item) => item.id),
        contains(santri.id),
      );
      expect(
        (targetCubit.state as MentorLoaded).santriList.map((item) => item.id),
        isNot(contains(santri.id)),
      );

      final requested = await sourceCubit.requestSantriTransfer(
        santri.id,
        targetMentor.id,
        reason: 'Pemerataan binaan',
      );
      expect(requested, isTrue);
      expect(repository.getSantriById(santri.id)!.mentorId, sourceMentor.id);
      expect(repository.getPendingApprovalRequests(), hasLength(1));

      final request = repository.getPendingApprovalRequests().single;
      expect(request.type, ApprovalRequestType.transfer);
      expect(request.fromMentorId, sourceMentor.id);
      expect(request.toMentorId, targetMentor.id);
      expect(request.reason, 'Pemerataan binaan');

      adminCubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(
        (adminCubit.state as AdminLoaded).approvalRequests.map(
          (item) => item.id,
        ),
        contains(request.id),
      );

      final approved = await adminCubit.approveApprovalRequest(request.id);
      expect(approved, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      sourceCubit.fetchSantriList();
      targetCubit.fetchSantriList();
      await Future<void>.delayed(const Duration(milliseconds: 180));

      expect(repository.getPendingApprovalRequests(), isEmpty);
      expect(repository.getSantriById(santri.id)!.mentorId, targetMentor.id);
      expect(
        (sourceCubit.state as MentorLoaded).santriList.map((item) => item.id),
        isNot(contains(santri.id)),
      );
      expect(
        (targetCubit.state as MentorLoaded).santriList.map((item) => item.id),
        contains(santri.id),
      );
      expect(
        (adminCubit.state as AdminLoaded).santris
            .firstWhere((item) => item.id == transferredSantriId)
            .mentorId,
        targetMentor.id,
      );

      await repository.loadPersistedData();
      expect(repository.getSantriById(santri.id)!.mentorId, targetMentor.id);
      expect(
        repository.approvalRequests
            .firstWhere((item) => item.id == request.id)
            .status,
        ApprovalRequestStatus.approved,
      );
    },
  );

  test(
    'demo flow: mentor registration, admin approval, ibadah input, and reports',
    () async {
      final repository = SantriRepositoryImpl();
      final adminCubit = AdminCubit(repository);
      final mentorCubit = MentorCubit(repository, '888');
      addTearDown(adminCubit.close);
      addTearDown(mentorCubit.close);

      adminCubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      final initialAdminState = adminCubit.state as AdminLoaded;
      final initialSantriCount = initialAdminState.santris.length;

      const target = 'Al-Mulk';
      final formData = SantriPersonaliaFormData(
        gender: 'Laki-laki',
        target: target,
        placeOfBirth: 'Padang',
        dateOfBirth: '12/06/2014',
        phone: '081234567891',
        regency: 'Kota Padang',
        district: 'Kuranji',
        addressDetail: 'Gunung Sarik Demo',
        guardianName: 'Wali Demo E2E',
        entryYear: '2026',
      );

      final submitted = await mentorCubit.submitRegistrationRequest(
        'Santri Demo End To End',
        target: target,
        personalia: formData.toPersonalia(),
      );

      expect(submitted, isTrue);
      expect(repository.santris, hasLength(initialSantriCount));
      expect(repository.getPendingApprovalRequests(), hasLength(1));

      final request = repository.getPendingApprovalRequests().single;
      expect(request.type, ApprovalRequestType.registration);
      expect(request.toMentorId, '888');
      expect(request.personalia['regency'], 'Kota Padang');
      expect(request.personalia['district'], 'Kuranji');
      expect(request.personalia['target'], target);
      expect(request.personalia.containsKey('nik'), isFalse);

      adminCubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(
        (adminCubit.state as AdminLoaded).approvalRequests.map(
          (item) => item.id,
        ),
        contains(request.id),
      );

      final approved = await adminCubit.approveApprovalRequest(request.id);
      expect(approved, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final createdSantri = repository.getSantriById(request.santriId);
      expect(createdSantri, isNotNull);
      expect(createdSantri!.name, 'Santri Demo End To End');
      expect(createdSantri.mentorId, '888');
      expect(createdSantri.personalia['guardianName'], 'Wali Demo E2E');
      expect(createdSantri.personalia['tahunMasuk'], '2026');
      expect(repository.getPendingApprovalRequests(), isEmpty);

      mentorCubit.fetchSantriList();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      expect(
        (mentorCubit.state as MentorLoaded).santriList.map((item) => item.id),
        contains(createdSantri.id),
      );

      final setoranOk = await mentorCubit.updateSantriProgress(
        createdSantri.id,
        {
          'surahName': target,
          'startAyat': 1,
          'endAyat': 10,
          'date': DateTime(2026, 6, 12),
          'type': 'Ziyadah',
          'assessment': const <String, int>{
            'tajwid': 88,
            'lancar': 90,
            'fasohah': 86,
          },
          'notes': 'Setoran demo end-to-end',
        },
      );
      final tilawahOk = await mentorCubit.addTadarusLog(
        createdSantri.id,
        TadarusLog(
          surahName: 'Al-Baqarah',
          ayat: 25,
          date: DateTime(2026, 6, 12),
        ),
      );
      final sholatOk = await mentorCubit.addSholatRecord(
        createdSantri.id,
        SholatRecord(
          date: DateTime(2026, 6, 12),
          isSubuh: true,
          isDzuhur: true,
          isAshar: true,
          isMaghrib: true,
          isIsya: true,
        ),
      );

      expect(setoranOk, isTrue);
      expect(tilawahOk, isTrue);
      expect(sholatOk, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 180));

      adminCubit.fetchAdminData();
      mentorCubit.fetchSantriList();
      await Future<void>.delayed(const Duration(milliseconds: 180));

      final adminSantri = (adminCubit.state as AdminLoaded).santris.firstWhere(
        (item) => item.id == createdSantri.id,
      );
      final mentorSantri = (mentorCubit.state as MentorLoaded).santriList
          .firstWhere((item) => item.id == createdSantri.id);

      expect(adminSantri.history, hasLength(1));
      expect(adminSantri.tadarusHistory, hasLength(1));
      expect(adminSantri.sholatRecords, hasLength(1));
      expect(mentorSantri.history.single.notes, 'Setoran demo end-to-end');
      expect(mentorSantri.tadarusHistory.single.ayat, 25);
      expect(mentorSantri.sholatRecords.single.trackingType, 'wajib');

      final adminReportBytes = await PdfGenerator.buildAdminReportBytes(
        santris: (adminCubit.state as AdminLoaded).santris,
        mentors: (adminCubit.state as AdminLoaded).allMentors,
        pondokName: 'Pondok Demo SmartSantren',
        pondokAddress: 'Jl. Demo QA',
        pondokContact: '0812-0000-0000',
        generatedAt: DateTime(2026, 6, 12, 9),
        loadLogo: false,
      );
      final mentorReportBytes = await PdfGenerator.buildMentorReportBytes(
        santris: (mentorCubit.state as MentorLoaded).santriList,
        pondokName: 'Pondok Demo SmartSantren',
        generatedAt: DateTime(2026, 6, 12, 9),
        loadLogo: false,
      );

      expect(String.fromCharCodes(adminReportBytes.take(5)), '%PDF-');
      expect(String.fromCharCodes(mentorReportBytes.take(5)), '%PDF-');
      expect(adminReportBytes.length, greaterThan(1500));
      expect(mentorReportBytes.length, greaterThan(1500));

      await repository.loadPersistedData();
      final persistedSantri = repository.getSantriById(createdSantri.id);
      expect(persistedSantri, isNotNull);
      expect(persistedSantri!.mentorId, '888');
      expect(persistedSantri.history, hasLength(1));
      expect(persistedSantri.tadarusHistory, hasLength(1));
      expect(persistedSantri.sholatRecords, hasLength(1));
      expect(
        repository.approvalRequests
            .firstWhere((item) => item.id == request.id)
            .status,
        ApprovalRequestStatus.approved,
      );
    },
  );
}

class _TestAccessCubit extends AccessCubit {
  _TestAccessCubit() : super(SecureStorageService());

  void setAccess(AccessState state) => emit(state);
}

T? _firstOrNull<T>(List<T> items) => items.isEmpty ? null : items.first;
