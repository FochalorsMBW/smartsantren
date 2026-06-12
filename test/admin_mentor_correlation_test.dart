import 'package:flutter_test/flutter_test.dart';

import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_cubit.dart';
import 'package:smartsantren/features/mentor/presentation/cubit/mentor_state.dart';

void main() {
  test('mentor assignment updates shared admin and mentor state', () async {
    final repository = SantriRepositoryImpl();
    final adminCubit = AdminCubit(repository);
    final mentorCubit = MentorCubit(repository, '888');
    addTearDown(adminCubit.close);
    addTearDown(mentorCubit.close);

    adminCubit.fetchAdminData();
    mentorCubit.fetchSantriList();
    await Future<void>.delayed(const Duration(milliseconds: 260));

    final initialAdmin = adminCubit.state as AdminLoaded;
    final initialMentor = mentorCubit.state as MentorLoaded;
    final initialUnassigned = _unassignedCount(initialAdmin);
    expect(initialUnassigned, greaterThan(0));
    expect(initialMentor.santriList.length, 2);

    final santriToAssign = repository.getUnassignedSantris().first;
    mentorCubit.addSantriToMyList(santriToAssign);
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final updatedAdmin = adminCubit.state as AdminLoaded;
    final updatedMentor = mentorCubit.state as MentorLoaded;
    expect(repository.getSantriById(santriToAssign.id)?.mentorId, '888');
    expect(_unassignedCount(updatedAdmin), initialUnassigned - 1);
    expect(
      updatedMentor.santriList.map((santri) => santri.id),
      contains(santriToAssign.id),
    );
    expect(
      updatedAdmin.santris
          .firstWhere((santri) => santri.id == santriToAssign.id)
          .mentorId,
      '888',
    );
  });

  test('mentor ibadah records refresh shared admin state', () async {
    final repository = SantriRepositoryImpl();
    final adminCubit = AdminCubit(repository);
    addTearDown(adminCubit.close);

    adminCubit.fetchAdminData();
    await Future<void>.delayed(const Duration(milliseconds: 260));

    final initialAdmin = adminCubit.state as AdminLoaded;
    final santriId = initialAdmin.santris.first.id;
    expect(
      initialAdmin.santris
          .firstWhere((santri) => santri.id == santriId)
          .tadarusHistory,
      isEmpty,
    );

    repository.addTadarusLog(
      santriId,
      TadarusLog(surahName: 'Al-Fatihah', ayat: 7, date: DateTime(2026, 6, 5)),
    );
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final updatedAdmin = adminCubit.state as AdminLoaded;
    expect(
      updatedAdmin.santris
          .firstWhere((santri) => santri.id == santriId)
          .tadarusHistory,
      hasLength(1),
    );
  });

  test('deleting mentor clears assigned santri references', () {
    final repository = SantriRepositoryImpl();
    final assignedToMentor =
        repository
            .getAssignedSantris('888')
            .map((santri) => santri.id)
            .toList();
    expect(assignedToMentor, isNotEmpty);

    repository.deleteUser('888');

    expect(repository.users.any((user) => user.id == '888'), isFalse);
    expect(repository.getAssignedSantris('888'), isEmpty);
    for (final santriId in assignedToMentor) {
      expect(repository.getSantriById(santriId)?.mentorId, isNull);
    }
  });
}

int _unassignedCount(AdminLoaded state) {
  final mentorIds = state.allMentors.map((mentor) => mentor.id).toSet();
  return state.santris
      .where(
        (santri) =>
            santri.mentorId == null || !mentorIds.contains(santri.mentorId),
      )
      .length;
}
