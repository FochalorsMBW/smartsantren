import 'package:flutter_test/flutter_test.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/mentor/data/repositories/santri_repository_impl.dart';
import 'package:smartsantren/features/mentor/domain/entities/directory_models.dart';

void main() {
  group('Directory pagination repository', () {
    test('returns stable santri pages without duplicates', () async {
      final repository = SantriRepositoryImpl();

      final first = await repository.fetchSantriDirectory(
        const DirectoryQuery(limit: 5),
      );
      final second = await repository.fetchSantriDirectory(
        DirectoryQuery(limit: 5, cursor: first.nextCursor),
      );

      expect(first.items, hasLength(5));
      expect(first.hasMore, isTrue);
      expect(first.nextCursor, isNotNull);

      final firstIds = first.items.map((item) => item.id).toSet();
      final secondIds = second.items.map((item) => item.id).toSet();
      expect(firstIds.intersection(secondIds), isEmpty);
    });

    test('search and sort are deterministic', () async {
      final repository = SantriRepositoryImpl();

      final result = await repository.fetchSantriDirectory(
        const DirectoryQuery(
          search: 'Ahmad',
          limit: 20,
          sortDirection: DirectorySortDirection.ascending,
        ),
      );

      expect(result.items, isNotEmpty);
      expect(
        result.items.every(
          (item) =>
              item.name.toLowerCase().contains('ahmad') ||
              item.id.toLowerCase().contains('ahmad') ||
              item.targetSurahName.toLowerCase().contains('ahmad') ||
              (item.mentorName?.toLowerCase().contains('ahmad') ?? false),
        ),
        isTrue,
      );
    });

    test('mentor directory provides precomputed santri counts', () async {
      final repository = SantriRepositoryImpl();

      final page = await repository.fetchMentorDirectory(
        const DirectoryQuery(limit: 100),
      );

      expect(page.items, isNotEmpty);
      for (final mentor in page.items) {
        final expectedCount =
            repository.santris
                .where((santri) => santri.mentorId == mentor.id)
                .length;
        expect(mentor.santriCount, expectedCount);
        expect(mentor.mentorCode, isNotEmpty);
      }
      final mentorDemo = page.items.firstWhere((mentor) => mentor.id == '888');
      expect(mentorDemo.mentorCode, 'M888');
    });

    test(
      'smart santri search matches mentor code, target, and unassigned alias',
      () async {
        final repository = SantriRepositoryImpl();

        final byMentorCode = await repository.fetchSantriDirectory(
          const DirectoryQuery(search: 'M888', limit: 20),
        );
        expect(byMentorCode.items, isNotEmpty);
        expect(
          byMentorCode.items.every((item) => item.mentorId == '888'),
          isTrue,
        );

        final byMentorCodeFallback = await repository.fetchSantriDirectory(
          const DirectoryQuery(search: 'M201', limit: 40),
        );
        expect(byMentorCodeFallback.items, isNotEmpty);
        expect(
          byMentorCodeFallback.items.every((item) => item.mentorId == '201'),
          isTrue,
        );

        final byTarget = await repository.fetchSantriDirectory(
          const DirectoryQuery(search: 'kahf', limit: 20),
        );
        expect(byTarget.items.map((item) => item.name), contains('Bima Sakti'));

        final unassigned = await repository.fetchSantriDirectory(
          const DirectoryQuery(search: 'belum pembimbing', limit: 20),
        );
        expect(unassigned.items, isNotEmpty);
        expect(unassigned.items.every((item) => item.mentorId == null), isTrue);
      },
    );
  });

  group('AdminCubit paged directories', () {
    test('loads and appends santri directory pages', () async {
      final cubit = AdminCubit(SantriRepositoryImpl());
      addTearDown(cubit.close);

      cubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      await cubit.refreshSantriDirectory(limit: 5);

      final firstState = cubit.state as AdminLoaded;
      final firstIds =
          firstState.santriDirectory.items.map((item) => item.id).toSet();
      expect(firstState.santriDirectory.items, hasLength(5));
      expect(firstState.santriDirectory.hasMore, isTrue);

      await cubit.loadMoreSantriDirectory();
      final secondState = cubit.state as AdminLoaded;
      final secondIds =
          secondState.santriDirectory.items.map((item) => item.id).toSet();

      expect(secondState.santriDirectory.items.length, greaterThan(5));
      expect(secondIds.length, secondState.santriDirectory.items.length);
      expect(firstIds.difference(secondIds), isEmpty);
    });

    test('search resets santri directory query', () async {
      final cubit = AdminCubit(SantriRepositoryImpl());
      addTearDown(cubit.close);

      cubit.fetchAdminData();
      await Future<void>.delayed(const Duration(milliseconds: 180));
      cubit.searchUsersAndSantris('Ahmad');
      await Future<void>.delayed(const Duration(milliseconds: 80));

      final state = cubit.state as AdminLoaded;
      expect(state.searchQuery, 'Ahmad');
      expect(state.santriDirectory.query.search, 'Ahmad');
      expect(state.santriDirectory.items, isNotEmpty);
    });

    test(
      'resetDirectoryControls clears cross-section directory state',
      () async {
        final cubit = AdminCubit(SantriRepositoryImpl());
        addTearDown(cubit.close);

        cubit.fetchAdminData();
        await Future<void>.delayed(const Duration(milliseconds: 180));
        cubit.searchUsersAndSantris('kahf');
        cubit.setGenderFilter('Laki-laki');
        cubit.setStatusFilter('Aktif');
        cubit.setMentorFilter('Tanpa Mentor');
        cubit.toggleSortOrder();
        await Future<void>.delayed(const Duration(milliseconds: 120));

        final dirty = cubit.state as AdminLoaded;
        expect(dirty.searchQuery, 'kahf');
        expect(dirty.selectedGender, 'Laki-laki');
        expect(dirty.mentorFilter, 'Tanpa Mentor');
        expect(dirty.sortAscending, isFalse);

        cubit.resetDirectoryControls(santriLimit: 40, mentorLimit: 20);
        await Future<void>.delayed(const Duration(milliseconds: 120));

        final reset = cubit.state as AdminLoaded;
        expect(reset.searchQuery, isEmpty);
        expect(reset.isSearching, isFalse);
        expect(reset.selectedGender, 'Semua');
        expect(reset.selectedStatus, 'Semua');
        expect(reset.mentorFilter, 'Semua');
        expect(reset.sortAscending, isTrue);
        expect(reset.santriDirectory.query.search, isEmpty);
        expect(reset.mentorDirectory.query.search, isEmpty);
        expect(reset.santriDirectory.query.limit, 40);
        expect(reset.mentorDirectory.query.limit, 20);
      },
    );
  });
}
