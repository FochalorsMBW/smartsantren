import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/services/secure_storage_service.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_dashboard_sections.dart';
import 'package:smartsantren/features/auth/data/models/user_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/entities/approval_request.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_personalia_form_data.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_cubit.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await SantriRepositoryImpl().resetToSeedData();
  });

  test('mentor registration request waits for admin approval', () async {
    final repository = SantriRepositoryImpl();
    final mentorCubit = MentorCubit(repository, '888');
    final adminCubit = AdminCubit(repository);
    addTearDown(mentorCubit.close);
    addTearDown(adminCubit.close);

    final initialSantriCount = repository.santris.length;

    const target = 'Al-Mulk';
    final formData = SantriPersonaliaFormData(
      gender: 'Laki-laki',
      target: target,
      placeOfBirth: 'Padang',
      dateOfBirth: '04/06/2014',
      phone: '081234567890',
      regency: 'Kota Padang',
      district: 'Kuranji',
      addressDetail: 'Gunung Sarik',
      guardianName: 'Wali Pengajuan',
      entryYear: '2026',
    );

    final success = await mentorCubit.submitRegistrationRequest(
      'Santri Pengajuan Baru',
      target: target,
      personalia: formData.toPersonalia(),
    );

    expect(success, isTrue);
    expect(repository.santris, hasLength(initialSantriCount));
    expect(repository.approvalRequests, hasLength(1));
    expect(repository.getPendingApprovalRequests(), hasLength(1));

    final request = repository.getPendingApprovalRequests().single;
    expect(request.type, ApprovalRequestType.registration);
    expect(request.santriName, 'Santri Pengajuan Baru');
    expect(request.toMentorId, '888');
    expect(request.personalia['pob'], 'Padang');
    expect(request.personalia['dob'], '04/06/2014');
    expect(request.personalia['province'], 'Sumatera Barat');
    expect(request.personalia['regency'], 'Kota Padang');
    expect(request.personalia['district'], 'Kuranji');
    expect(request.personalia['address_detail'], 'Gunung Sarik');
    expect(request.personalia['hp'], '+6281234567890');
    expect(request.personalia['phone'], '+6281234567890');
    expect(request.personalia['wali'], 'Wali Pengajuan');
    expect(request.personalia['guardianName'], 'Wali Pengajuan');
    expect(request.personalia['tahunMasuk'], '2026');
    expect(request.personalia['target'], target);
    expect(request.personalia.containsKey('expertise'), isFalse);
    expect(request.personalia.containsKey('nik'), isFalse);

    adminCubit.fetchAdminData();
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final loadedBeforeApproval = adminCubit.state as AdminLoaded;
    expect(loadedBeforeApproval.approvalRequests, hasLength(1));

    final approved = await adminCubit.approveApprovalRequest(request.id);

    expect(approved, isTrue);
    final createdSantri = repository.getSantriById(request.santriId);
    expect(createdSantri, isNotNull);
    expect(createdSantri!.name, 'Santri Pengajuan Baru');
    expect(createdSantri.mentorId, '888');
    expect(createdSantri.personalia['regency'], 'Kota Padang');
    expect(createdSantri.personalia['district'], 'Kuranji');
    expect(createdSantri.personalia['wali'], 'Wali Pengajuan');
    expect(createdSantri.personalia['tahunMasuk'], '2026');
    expect(repository.getPendingApprovalRequests(), isEmpty);
    expect(
      repository.approvalRequests.single.status,
      ApprovalRequestStatus.approved,
    );
  });

  test('mentor outgoing transfer request waits for admin approval', () async {
    final repository = SantriRepositoryImpl();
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

    final mentorCubit = MentorCubit(repository, sourceMentor.id);
    final adminCubit = AdminCubit(repository);
    addTearDown(mentorCubit.close);
    addTearDown(adminCubit.close);

    final success = await mentorCubit.requestSantriTransfer(
      santri.id,
      targetMentor.id,
    );

    expect(success, isTrue);
    expect(repository.getSantriById(santri.id)!.mentorId, sourceMentor.id);
    expect(repository.getPendingApprovalRequests(), hasLength(1));

    final request = repository.getPendingApprovalRequests().single;
    expect(request.type, ApprovalRequestType.transfer);
    expect(request.santriId, santri.id);
    expect(request.fromMentorId, sourceMentor.id);
    expect(request.toMentorId, targetMentor.id);

    final approved = await adminCubit.approveApprovalRequest(request.id);

    expect(approved, isTrue);
    expect(repository.getSantriById(santri.id)!.mentorId, targetMentor.id);
    expect(repository.getPendingApprovalRequests(), isEmpty);
  });

  testWidgets('admin overview renders real approval queue preview', (
    tester,
  ) async {
    final repository = SantriRepositoryImpl();
    final adminCubit = AdminCubit(repository);
    final accessCubit = AccessCubit(SecureStorageService());
    addTearDown(adminCubit.close);
    addTearDown(accessCubit.close);

    final state = AdminLoaded(
      repository.users,
      repository.santris,
      repository.users.where((user) => user.role == UserRole.mentor).toList(),
      totalAdminCount:
          repository.users.where((user) => user.role == UserRole.admin).length,
      totalMentorCount:
          repository.users.where((user) => user.role == UserRole.mentor).length,
      totalSantriCount: repository.santris.length,
      approvalRequests: [
        ApprovalRequest(
          id: 'REG-visual',
          type: ApprovalRequestType.registration,
          status: ApprovalRequestStatus.pending,
          santriId: 'S999',
          santriName: 'Santri Visual QA',
          requestedById: '888',
          requestedByName: 'Mentor Demo',
          requestedByRole: UserRole.mentor,
          toMentorId: '888',
          toMentorName: 'Mentor Demo',
          targetSurahName: 'Al-Mulk',
          createdAt: DateTime.now(),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AdminCubit>.value(value: adminCubit),
            BlocProvider<AccessCubit>.value(value: accessCubit),
          ],
          child: Builder(
            builder: (context) {
              return Scaffold(
                body: CustomScrollView(
                  slivers: buildAdminOverviewSlivers(
                    context: context,
                    state: state,
                    isDark: false,
                    accentColor: Colors.green,
                    isDesktop: false,
                    onMenuSelected: (_) {},
                    onAddUser: () {},
                    onExportPdf: () {},
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Antrean Persetujuan'), findsOneWidget);
    expect(find.text('Pengajuan Terbaru'), findsOneWidget);
    expect(find.text('1 Menunggu'), findsOneWidget);
    expect(find.text('Pendaftaran Baru'), findsOneWidget);
    expect(find.text('Santri Visual QA'), findsOneWidget);
    expect(find.text('Fulan bin Fulan'), findsNothing);
  });
}

T? _firstOrNull<T>(List<T> items) => items.isEmpty ? null : items.first;
