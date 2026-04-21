import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';

abstract class AdminState {}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class AdminLoaded extends AdminState {
  final List<UserModel> users;
  final List<SantriModel> santris;
  final List<UserModel> allMentors;
  final int totalAdminCount;
  final int totalMentorCount;
  final int totalSantriCount;
  final bool isSearching;
  final String selectedGender;
  final bool sortAscending;
  final String selectedStatus;
  final String mentorFilter;
  final bool isLoadingMore;
  final bool hasReachedMax;

  AdminLoaded(
    this.users,
    this.santris,
    this.allMentors, {
    this.totalAdminCount = 0,
    this.totalMentorCount = 0,
    this.totalSantriCount = 0,
    this.isSearching = false,
    this.selectedGender = 'Semua',
    this.sortAscending = true,
    this.selectedStatus = 'Semua',
    this.mentorFilter = 'Semua',
    this.isLoadingMore = false,
    this.hasReachedMax = true,
  });
}

class AdminError extends AdminState {
  final String message;
  AdminError(this.message);
}

class AdminCubit extends Cubit<AdminState> {
  final SantriRepository repository;

  AdminCubit(this.repository) : super(AdminInitial()) {
    repository.addListener(_onRepositoryChanged);
  }

  void _onRepositoryChanged() {
    final selectedGender =
        state is AdminLoaded ? (state as AdminLoaded).selectedGender : 'Semua';
    final sortAscending =
        state is AdminLoaded ? (state as AdminLoaded).sortAscending : true;
    final isSearching =
        state is AdminLoaded ? (state as AdminLoaded).isSearching : false;
    final selectedStatus =
        state is AdminLoaded ? (state as AdminLoaded).selectedStatus : 'Semua';
    final mentorFilter =
        state is AdminLoaded ? (state as AdminLoaded).mentorFilter : 'Semua';

    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        isSearching ? null : '', // searchBoxQuery
        selectedGender: selectedGender,
        sortAscending: sortAscending,
        isSearching: isSearching,
        selectedStatus: selectedStatus,
        mentorFilter: mentorFilter,
      ),
    );
  }

  void fetchAdminData() async {
    emit(AdminLoading());
    await Future.delayed(const Duration(milliseconds: 100));
    emit(_applyFilterAndSort(repository.users, repository.santris, null));
  }

  void addUser(UserModel newUser, {String? initialTarget}) async {
    emit(AdminLoading());
    await Future.delayed(const Duration(milliseconds: 50));
    try {
      repository.addUser(newUser, initialTarget: initialTarget);
    } catch (e) {
      emit(AdminError(e.toString()));
    }
  }

  void searchUsersAndSantris(String query) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;

    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        query,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        isSearching: query.isNotEmpty,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
      ),
    );
  }

  void setGenderFilter(String gender) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        null,
        selectedGender: gender,
        sortAscending: cur.sortAscending,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
      ),
    );
  }

  void setStatusFilter(String status) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        null,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        isSearching: cur.isSearching,
        selectedStatus: status,
        mentorFilter: cur.mentorFilter,
      ),
    );
  }

  void setMentorFilter(String filter) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        null,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: filter,
      ),
    );
  }

  void toggleSortOrder() {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        null,
        selectedGender: cur.selectedGender,
        sortAscending: !cur.sortAscending,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
      ),
    );
  }

  AdminLoaded _applyFilterAndSort(
    List<UserModel> users,
    List<SantriModel> santris,
    String? searchBoxQuery, {
    String selectedGender = 'Semua',
    bool sortAscending = true,
    bool isSearching = false,
    String selectedStatus = 'Semua',
    String mentorFilter = 'Semua',
  }) {
    // Initialize u with non-santri users, and s with all santris
    Iterable<UserModel> u = users.where((user) => user.role != UserRole.santri);
    Iterable<SantriModel> s = santris;

    if (searchBoxQuery != null && searchBoxQuery.isNotEmpty) {
      final q = searchBoxQuery.toLowerCase();
      u = u.where(
        (user) =>
            user.name.toLowerCase().contains(q) ||
            (user.email?.toLowerCase().contains(q) ?? false),
      );
      s = s.where(
        (san) =>
            san.name.toLowerCase().contains(q) ||
            san.progressList.any((p) => p.surahName.toLowerCase().contains(q)),
      );
    }

    // ── Santri Specific Filters ──
    if (mentorFilter == 'Tanpa Mentor') {
      s = s.where((santri) => santri.mentorId == null);
    }

    if (selectedStatus != 'Semua') {
      if (selectedStatus == 'Nonaktif') {
        s = s.where(
          (_) => false,
        ); // Model doesn't have isActive, assuming all are Active
      }
    }

    // ── Gender Filter ──
    if (selectedGender != 'Semua') {
      u = u.where((user) {
        final g = user.personalia['gender'];
        if (selectedGender == 'Ustadz') return g == 'L';
        if (selectedGender == 'Ustadzah') return g == 'P';
        return true;
      });
    }

    final sortedUsers =
        u.toList()..sort((a, b) {
          return sortAscending
              ? a.name.compareTo(b.name)
              : b.name.compareTo(a.name);
        });

    final sortedSantris =
        s.toList()..sort((a, b) {
          return sortAscending
              ? a.name.compareTo(b.name)
              : b.name.compareTo(a.name);
        });

    final fullMentors = users.where((u) => u.role == UserRole.mentor).toList();
    final totalAdminCount = users.where((u) => u.role == UserRole.admin).length;
    final totalMentorCount = fullMentors.length;
    final totalSantriCount = santris.length;

    return AdminLoaded(
      sortedUsers,
      sortedSantris,
      fullMentors,
      totalAdminCount: totalAdminCount,
      totalMentorCount: totalMentorCount,
      totalSantriCount: totalSantriCount,
      isSearching: isSearching,
      selectedGender: selectedGender,
      sortAscending: sortAscending,
      selectedStatus: selectedStatus,
      mentorFilter: mentorFilter,
    );
  }

  void updateSantriPersonalia(String santriId, Map<String, String> personalia) {
    repository.updateSantriPersonalia(santriId, personalia);
  }

  void updateUserPersonalia(String userId, Map<String, String> personalia) {
    repository.updateUserPersonalia(userId, personalia);
  }

  void deleteSantri(String santriId) {
    repository.deleteSantri(santriId);
  }

  void deleteUser(String userId) {
    repository.deleteUser(userId);
  }

  void assignSantri(String santriId, String? mentorId) {
    repository.assignSantri(santriId, mentorId);
  }

  // Backward-compatible API: older UI triggers pagination on scroll.
  void loadMore() {}

  @override
  Future<void> close() {
    repository.removeListener(_onRepositoryChanged);
    return super.close();
  }
}
