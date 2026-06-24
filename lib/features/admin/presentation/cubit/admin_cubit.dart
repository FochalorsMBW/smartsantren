import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../mentor/domain/entities/approval_request.dart';
import '../../../mentor/domain/entities/directory_models.dart';
import '../../../mentor/domain/entities/santri_search_index.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';

abstract class AdminState {}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

const Object _unset = Object();

class DirectoryViewState<T> {
  final List<T> items;
  final DirectoryQuery query;
  final bool isInitialLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final bool hasLoaded;
  final String? nextCursor;
  final int totalCount;
  final String? error;

  const DirectoryViewState({
    this.items = const [],
    this.query = const DirectoryQuery(),
    this.isInitialLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.hasLoaded = false,
    this.nextCursor,
    this.totalCount = 0,
    this.error,
  });

  DirectoryViewState<T> copyWith({
    List<T>? items,
    DirectoryQuery? query,
    bool? isInitialLoading,
    bool? isLoadingMore,
    bool? hasMore,
    bool? hasLoaded,
    Object? nextCursor = _unset,
    int? totalCount,
    Object? error = _unset,
  }) {
    return DirectoryViewState<T>(
      items: items ?? this.items,
      query: query ?? this.query,
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      nextCursor:
          identical(nextCursor, _unset)
              ? this.nextCursor
              : nextCursor as String?,
      totalCount: totalCount ?? this.totalCount,
      error: identical(error, _unset) ? this.error : error as String?,
    );
  }

  bool shouldLoadInitial(int limit) {
    return !isInitialLoading &&
        !isLoadingMore &&
        (!hasLoaded || query.limit != limit);
  }
}

class AdminLoaded extends AdminState {
  final List<UserModel> users;
  final List<SantriModel> santris;
  final List<UserModel> allMentors;
  final int totalAdminCount;
  final int totalMentorCount;
  final int totalSantriCount;
  final int unassignedSantriCount;
  final int pendingApprovalCount;
  final int recordsNeedCheckCount;
  final int mentorLoadAttentionCount;
  final String searchQuery;
  final bool isSearching;
  final String selectedGender;
  final bool sortAscending;
  final String selectedStatus;
  final String mentorFilter;
  final int mentorPage;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final DirectoryViewState<SantriDirectoryItem> santriDirectory;
  final DirectoryViewState<MentorDirectoryItem> mentorDirectory;
  final List<ApprovalRequest> approvalRequests;
  final int dataSignature;

  AdminLoaded(
    this.users,
    this.santris,
    this.allMentors, {
    this.totalAdminCount = 0,
    this.totalMentorCount = 0,
    this.totalSantriCount = 0,
    this.unassignedSantriCount = 0,
    this.pendingApprovalCount = 0,
    this.recordsNeedCheckCount = 0,
    this.mentorLoadAttentionCount = 0,
    this.searchQuery = '',
    this.isSearching = false,
    this.selectedGender = 'Semua',
    this.sortAscending = true,
    this.selectedStatus = 'Semua',
    this.mentorFilter = 'Semua',
    this.mentorPage = 0,
    this.isLoadingMore = false,
    this.hasReachedMax = true,
    DirectoryViewState<SantriDirectoryItem>? santriDirectory,
    DirectoryViewState<MentorDirectoryItem>? mentorDirectory,
    this.approvalRequests = const [],
    this.dataSignature = 0,
  }) : santriDirectory =
           santriDirectory ?? const DirectoryViewState<SantriDirectoryItem>(),
       mentorDirectory =
           mentorDirectory ?? const DirectoryViewState<MentorDirectoryItem>();

  AdminLoaded copyWith({
    List<UserModel>? users,
    List<SantriModel>? santris,
    List<UserModel>? allMentors,
    int? totalAdminCount,
    int? totalMentorCount,
    int? totalSantriCount,
    int? unassignedSantriCount,
    int? pendingApprovalCount,
    int? recordsNeedCheckCount,
    int? mentorLoadAttentionCount,
    String? searchQuery,
    bool? isSearching,
    String? selectedGender,
    bool? sortAscending,
    String? selectedStatus,
    String? mentorFilter,
    int? mentorPage,
    bool? isLoadingMore,
    bool? hasReachedMax,
    DirectoryViewState<SantriDirectoryItem>? santriDirectory,
    DirectoryViewState<MentorDirectoryItem>? mentorDirectory,
    List<ApprovalRequest>? approvalRequests,
    int? dataSignature,
  }) {
    return AdminLoaded(
      users ?? this.users,
      santris ?? this.santris,
      allMentors ?? this.allMentors,
      totalAdminCount: totalAdminCount ?? this.totalAdminCount,
      totalMentorCount: totalMentorCount ?? this.totalMentorCount,
      totalSantriCount: totalSantriCount ?? this.totalSantriCount,
      unassignedSantriCount:
          unassignedSantriCount ?? this.unassignedSantriCount,
      pendingApprovalCount: pendingApprovalCount ?? this.pendingApprovalCount,
      recordsNeedCheckCount:
          recordsNeedCheckCount ?? this.recordsNeedCheckCount,
      mentorLoadAttentionCount:
          mentorLoadAttentionCount ?? this.mentorLoadAttentionCount,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      selectedGender: selectedGender ?? this.selectedGender,
      sortAscending: sortAscending ?? this.sortAscending,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      mentorFilter: mentorFilter ?? this.mentorFilter,
      mentorPage: mentorPage ?? this.mentorPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      santriDirectory: santriDirectory ?? this.santriDirectory,
      mentorDirectory: mentorDirectory ?? this.mentorDirectory,
      approvalRequests: approvalRequests ?? this.approvalRequests,
      dataSignature: dataSignature ?? this.dataSignature,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AdminLoaded) return false;
    return totalSantriCount == other.totalSantriCount &&
        totalMentorCount == other.totalMentorCount &&
        totalAdminCount == other.totalAdminCount &&
        unassignedSantriCount == other.unassignedSantriCount &&
        pendingApprovalCount == other.pendingApprovalCount &&
        recordsNeedCheckCount == other.recordsNeedCheckCount &&
        mentorLoadAttentionCount == other.mentorLoadAttentionCount &&
        searchQuery == other.searchQuery &&
        isSearching == other.isSearching &&
        selectedGender == other.selectedGender &&
        sortAscending == other.sortAscending &&
        selectedStatus == other.selectedStatus &&
        mentorFilter == other.mentorFilter &&
        mentorPage == other.mentorPage &&
        isLoadingMore == other.isLoadingMore &&
        hasReachedMax == other.hasReachedMax &&
        santriDirectory.items.length == other.santriDirectory.items.length &&
        santriDirectory.isInitialLoading ==
            other.santriDirectory.isInitialLoading &&
        santriDirectory.isLoadingMore == other.santriDirectory.isLoadingMore &&
        santriDirectory.hasMore == other.santriDirectory.hasMore &&
        santriDirectory.hasLoaded == other.santriDirectory.hasLoaded &&
        mentorDirectory.items.length == other.mentorDirectory.items.length &&
        mentorDirectory.isInitialLoading ==
            other.mentorDirectory.isInitialLoading &&
        mentorDirectory.isLoadingMore == other.mentorDirectory.isLoadingMore &&
        mentorDirectory.hasMore == other.mentorDirectory.hasMore &&
        mentorDirectory.hasLoaded == other.mentorDirectory.hasLoaded &&
        approvalRequests.length == other.approvalRequests.length &&
        users.length == other.users.length &&
        santris.length == other.santris.length &&
        dataSignature == other.dataSignature;
  }

  @override
  int get hashCode => Object.hashAll([
    totalSantriCount,
    totalMentorCount,
    totalAdminCount,
    unassignedSantriCount,
    pendingApprovalCount,
    recordsNeedCheckCount,
    mentorLoadAttentionCount,
    searchQuery,
    isSearching,
    selectedGender,
    sortAscending,
    selectedStatus,
    mentorFilter,
    mentorPage,
    isLoadingMore,
    hasReachedMax,
    santriDirectory.items.length,
    santriDirectory.isInitialLoading,
    santriDirectory.isLoadingMore,
    santriDirectory.hasMore,
    santriDirectory.hasLoaded,
    mentorDirectory.items.length,
    mentorDirectory.isInitialLoading,
    mentorDirectory.isLoadingMore,
    mentorDirectory.hasMore,
    mentorDirectory.hasLoaded,
    approvalRequests.length,
    users.length,
    santris.length,
    dataSignature,
  ]);
}

class AdminError extends AdminState {
  final String message;
  AdminError(this.message);
}

class AdminCubit extends Cubit<AdminState> {
  final SantriRepository repository;
  final AccessCubit? accessCubit;
  int _santriDirectoryRequestId = 0;
  int _mentorDirectoryRequestId = 0;

  AdminCubit(this.repository, {this.accessCubit}) : super(AdminInitial()) {
    repository.addListener(_onRepositoryChanged);
  }

  String? get lastTemporaryPassword => repository.lastTemporaryPassword;

  void _onRepositoryChanged() {
    final current = state is AdminLoaded ? state as AdminLoaded : null;
    final selectedGender =
        current is AdminLoaded ? current.selectedGender : 'Semua';
    final sortAscending = current is AdminLoaded ? current.sortAscending : true;
    final searchQuery = current is AdminLoaded ? current.searchQuery : '';
    final isSearching = searchQuery.isNotEmpty;
    final selectedStatus =
        current is AdminLoaded ? current.selectedStatus : 'Semua';
    final mentorFilter =
        current is AdminLoaded ? current.mentorFilter : 'Semua';
    final mentorPage = current is AdminLoaded ? current.mentorPage : 0;
    final santriLimit = current?.santriDirectory.query.limit ?? 40;
    final mentorLimit = current?.mentorDirectory.query.limit ?? 20;

    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        searchQuery,
        selectedGender: selectedGender,
        sortAscending: sortAscending,
        searchQuery: searchQuery,
        isSearching: isSearching,
        selectedStatus: selectedStatus,
        mentorFilter: mentorFilter,
        mentorPage: mentorPage,
        santriDirectory: current?.santriDirectory,
        mentorDirectory: current?.mentorDirectory,
      ),
    );
    refreshSantriDirectory(limit: santriLimit);
    refreshMentorDirectory(limit: mentorLimit);
  }

  void fetchAdminData() async {
    emit(AdminLoading());
    await Future.delayed(const Duration(milliseconds: 100));
    emit(_applyFilterAndSort(repository.users, repository.santris, null));
    refreshSantriDirectory(limit: 40);
    refreshMentorDirectory(limit: 20);
  }

  void refreshFromRepository() {
    if (state is AdminLoaded) {
      _onRepositoryChanged();
      return;
    }
    fetchAdminData();
  }

  Future<bool> addUser(UserModel newUser, {String? initialTarget}) async {
    if (newUser.role == UserRole.admin) {
      emit(
        AdminError('Pendaftaran admin hanya dapat dilakukan oleh Super Admin.'),
      );
      return false;
    }

    emit(AdminLoading());
    await Future.delayed(const Duration(milliseconds: 50));
    try {
      await repository.createUser(newUser, initialTarget: initialTarget);
      emit(_applyFilterAndSort(repository.users, repository.santris, null));
      refreshSantriDirectory(limit: 40);
      refreshMentorDirectory(limit: 20);
      return true;
    } catch (e) {
      emit(AdminError(e.toString()));
      return false;
    }
  }

  DirectoryQuery _directoryQueryFromState(
    AdminLoaded state,
    DirectoryQuery currentQuery, {
    int? limit,
  }) {
    return currentQuery.copyWith(
      search: state.searchQuery,
      status: state.selectedStatus,
      gender: state.selectedGender,
      mentorFilter: state.mentorFilter,
      sortField: 'nameLowercase',
      sortDirection:
          state.sortAscending
              ? DirectorySortDirection.ascending
              : DirectorySortDirection.descending,
      limit: limit ?? currentQuery.limit,
      clearCursor: true,
    );
  }

  Future<void> refreshSantriDirectory({int? limit}) async {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    final query = _directoryQueryFromState(
      cur,
      cur.santriDirectory.query,
      limit: limit,
    );
    final requestId = ++_santriDirectoryRequestId;

    emit(
      cur.copyWith(
        santriDirectory: cur.santriDirectory.copyWith(
          items: const <SantriDirectoryItem>[],
          query: query,
          isInitialLoading: true,
          isLoadingMore: false,
          hasMore: false,
          hasLoaded: false,
          nextCursor: null,
          error: null,
          totalCount: 0,
        ),
      ),
    );

    try {
      final page = await repository.fetchSantriDirectory(query);
      if (requestId != _santriDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          santriDirectory: latest.santriDirectory.copyWith(
            items: page.items,
            isInitialLoading: false,
            isLoadingMore: false,
            hasMore: page.hasMore,
            hasLoaded: true,
            nextCursor: page.nextCursor,
            totalCount: page.totalCount,
            error: null,
          ),
        ),
      );
    } catch (e) {
      if (requestId != _santriDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          santriDirectory: latest.santriDirectory.copyWith(
            isInitialLoading: false,
            isLoadingMore: false,
            hasLoaded: true,
            error: e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> refreshMentorDirectory({int? limit}) async {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    final query = _directoryQueryFromState(
      cur,
      cur.mentorDirectory.query,
      limit: limit,
    );
    final requestId = ++_mentorDirectoryRequestId;

    emit(
      cur.copyWith(
        mentorDirectory: cur.mentorDirectory.copyWith(
          items: const <MentorDirectoryItem>[],
          query: query,
          isInitialLoading: true,
          isLoadingMore: false,
          hasMore: false,
          hasLoaded: false,
          nextCursor: null,
          error: null,
          totalCount: 0,
        ),
      ),
    );

    try {
      final page = await repository.fetchMentorDirectory(query);
      if (requestId != _mentorDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          mentorDirectory: latest.mentorDirectory.copyWith(
            items: page.items,
            isInitialLoading: false,
            isLoadingMore: false,
            hasMore: page.hasMore,
            hasLoaded: true,
            nextCursor: page.nextCursor,
            totalCount: page.totalCount,
            error: null,
          ),
        ),
      );
    } catch (e) {
      if (requestId != _mentorDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          mentorDirectory: latest.mentorDirectory.copyWith(
            isInitialLoading: false,
            isLoadingMore: false,
            hasLoaded: true,
            error: e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> loadMoreSantriDirectory() async {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    final directory = cur.santriDirectory;
    if (directory.isInitialLoading ||
        directory.isLoadingMore ||
        !directory.hasMore ||
        directory.nextCursor == null) {
      return;
    }
    final query = directory.query.copyWith(cursor: directory.nextCursor);
    final requestId = _santriDirectoryRequestId;

    emit(
      cur.copyWith(
        santriDirectory: directory.copyWith(isLoadingMore: true, error: null),
      ),
    );

    try {
      final page = await repository.fetchSantriDirectory(query);
      if (requestId != _santriDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          santriDirectory: latest.santriDirectory.copyWith(
            items: [...latest.santriDirectory.items, ...page.items],
            isLoadingMore: false,
            hasMore: page.hasMore,
            nextCursor: page.nextCursor,
            totalCount: page.totalCount,
            error: null,
          ),
        ),
      );
    } catch (e) {
      if (requestId != _santriDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          santriDirectory: latest.santriDirectory.copyWith(
            isLoadingMore: false,
            error: e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> loadMoreMentorDirectory() async {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    final directory = cur.mentorDirectory;
    if (directory.isInitialLoading ||
        directory.isLoadingMore ||
        !directory.hasMore ||
        directory.nextCursor == null) {
      return;
    }
    final query = directory.query.copyWith(cursor: directory.nextCursor);
    final requestId = _mentorDirectoryRequestId;

    emit(
      cur.copyWith(
        mentorDirectory: directory.copyWith(isLoadingMore: true, error: null),
      ),
    );

    try {
      final page = await repository.fetchMentorDirectory(query);
      if (requestId != _mentorDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          mentorDirectory: latest.mentorDirectory.copyWith(
            items: [...latest.mentorDirectory.items, ...page.items],
            isLoadingMore: false,
            hasMore: page.hasMore,
            nextCursor: page.nextCursor,
            totalCount: page.totalCount,
            error: null,
          ),
        ),
      );
    } catch (e) {
      if (requestId != _mentorDirectoryRequestId || state is! AdminLoaded) {
        return;
      }
      final latest = state as AdminLoaded;
      emit(
        latest.copyWith(
          mentorDirectory: latest.mentorDirectory.copyWith(
            isLoadingMore: false,
            error: e.toString(),
          ),
        ),
      );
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
        searchQuery: query,
        isSearching: query.isNotEmpty,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory();
    refreshMentorDirectory();
  }

  void setGenderFilter(String gender) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        cur.searchQuery,
        selectedGender: gender,
        sortAscending: cur.sortAscending,
        searchQuery: cur.searchQuery,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory();
    refreshMentorDirectory();
  }

  void setStatusFilter(String status) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        cur.searchQuery,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        searchQuery: cur.searchQuery,
        isSearching: cur.isSearching,
        selectedStatus: status,
        mentorFilter: cur.mentorFilter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory();
    refreshMentorDirectory();
  }

  void setMentorFilter(String filter) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        cur.searchQuery,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        searchQuery: cur.searchQuery,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: filter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory();
    refreshMentorDirectory();
  }

  void toggleSortOrder() {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        cur.searchQuery,
        selectedGender: cur.selectedGender,
        sortAscending: !cur.sortAscending,
        searchQuery: cur.searchQuery,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory();
    refreshMentorDirectory();
  }

  void resetDirectoryControls({int? santriLimit, int? mentorLimit}) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    const defaultSearch = '';
    const defaultGender = 'Semua';
    const defaultStatus = 'Semua';
    const defaultMentorFilter = 'Semua';
    const defaultSortAscending = true;

    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        defaultSearch,
        selectedGender: defaultGender,
        sortAscending: defaultSortAscending,
        searchQuery: defaultSearch,
        isSearching: false,
        selectedStatus: defaultStatus,
        mentorFilter: defaultMentorFilter,
        mentorPage: 0,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
    refreshSantriDirectory(limit: santriLimit);
    refreshMentorDirectory(limit: mentorLimit);
  }

  void setMentorPage(int page) {
    if (state is! AdminLoaded) return;
    final cur = state as AdminLoaded;
    emit(
      _applyFilterAndSort(
        repository.users,
        repository.santris,
        cur.searchQuery,
        selectedGender: cur.selectedGender,
        sortAscending: cur.sortAscending,
        searchQuery: cur.searchQuery,
        isSearching: cur.isSearching,
        selectedStatus: cur.selectedStatus,
        mentorFilter: cur.mentorFilter,
        mentorPage: page < 0 ? 0 : page,
        santriDirectory: cur.santriDirectory,
        mentorDirectory: cur.mentorDirectory,
      ),
    );
  }

  AdminLoaded _applyFilterAndSort(
    List<UserModel> users,
    List<SantriModel> santris,
    String? searchBoxQuery, {
    String selectedGender = 'Semua',
    bool sortAscending = true,
    String searchQuery = '',
    bool isSearching = false,
    String selectedStatus = 'Semua',
    String mentorFilter = 'Semua',
    int mentorPage = 0,
    DirectoryViewState<SantriDirectoryItem>? santriDirectory,
    DirectoryViewState<MentorDirectoryItem>? mentorDirectory,
  }) {
    // Initialize u with non-santri users, and s with all santris
    Iterable<UserModel> u = users.where((user) => user.role != UserRole.santri);
    Iterable<SantriModel> s = santris;

    if (searchBoxQuery != null && searchBoxQuery.isNotEmpty) {
      final q = SantriSearchIndex.normalize(searchBoxQuery);
      final mentorNamesById = {
        for (final user in users.where((user) => user.role == UserRole.mentor))
          user.id: user.name,
      };
      u = u.where((user) => SantriSearchIndex.matchesMentor(user, q));
      s = s.where((san) => _matchesSmartSantriSearch(san, q, mentorNamesById));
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
        if (selectedGender == 'Laki-laki' || selectedGender == 'Ustadz') {
          return g == 'L';
        }
        if (selectedGender == 'Perempuan' || selectedGender == 'Ustadzah') {
          return g == 'P';
        }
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
    final totalAdminCount = repository.totalAdminCount;
    final totalMentorCount = repository.totalMentorCount;
    final totalSantriCount = repository.totalSantriCount;
    final approvals = repository.approvalRequests;
    final dataSignature = _dataSignature(users, santris, approvals);

    return AdminLoaded(
      sortedUsers,
      sortedSantris,
      fullMentors,
      totalAdminCount: totalAdminCount,
      totalMentorCount: totalMentorCount,
      totalSantriCount: totalSantriCount,
      unassignedSantriCount: repository.unassignedSantriCount,
      pendingApprovalCount: repository.pendingApprovalCount,
      recordsNeedCheckCount: repository.recordsNeedCheckCount,
      mentorLoadAttentionCount: repository.mentorLoadAttentionCount,
      searchQuery: searchQuery,
      isSearching: isSearching,
      selectedGender: selectedGender,
      sortAscending: sortAscending,
      selectedStatus: selectedStatus,
      mentorFilter: mentorFilter,
      mentorPage: mentorPage,
      santriDirectory: santriDirectory,
      mentorDirectory: mentorDirectory,
      approvalRequests: approvals,
      dataSignature: dataSignature,
    );
  }

  bool _matchesSmartSantriSearch(
    SantriModel santri,
    String query,
    Map<String, String> mentorNamesById,
  ) {
    return SantriSearchIndex.matchesSantri(
      santri,
      query,
      mentorNamesById: mentorNamesById,
      mentorCodesById: {
        for (final mentor in repository.users.where(
          (user) => user.role == UserRole.mentor,
        ))
          mentor.id: _mentorDisplayCode(mentor),
      },
    );
  }

  String _mentorDisplayCode(UserModel mentor) {
    final explicitCode = mentor.personalia['mentorCode'];
    if (explicitCode != null && explicitCode.trim().isNotEmpty) {
      return explicitCode.trim();
    }
    final numeric = int.tryParse(mentor.id);
    if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
    if (mentor.id.toUpperCase().startsWith('M')) return mentor.id.toUpperCase();
    final clean = SantriSearchIndex.normalize(mentor.id).replaceAll(' ', '');
    return 'M${clean.toUpperCase()}';
  }

  int _dataSignature(
    List<UserModel> users,
    List<SantriModel> santris,
    List<ApprovalRequest> approvalRequests,
  ) {
    return Object.hashAll([
      for (final user in users)
        Object.hash(
          user.id,
          user.name,
          user.email,
          user.role.name,
          user.personalia['status'],
          user.personalia['gender'],
        ),
      for (final santri in santris)
        Object.hash(
          santri.id,
          santri.name,
          santri.mentorId,
          santri.personalia['status'],
          santri.personalia['gender'],
          Object.hashAll(
            santri.progressList.map(
              (progress) =>
                  Object.hash(progress.surahName, progress.completedAyahs),
            ),
          ),
          Object.hashAll(
            santri.history.map(
              (log) => Object.hash(
                log.surahName,
                log.startAyat,
                log.endAyat,
                log.date.millisecondsSinceEpoch,
                log.type,
                log.notes,
                log.mentorName,
                Object.hashAll(
                  log.assessment.entries.map(
                    (entry) => Object.hash(entry.key, entry.value),
                  ),
                ),
              ),
            ),
          ),
          Object.hashAll(
            santri.tadarusHistory.map(
              (log) => Object.hash(
                log.surahName,
                log.ayat,
                log.date.millisecondsSinceEpoch,
              ),
            ),
          ),
          Object.hashAll(
            santri.sholatRecords.map(
              (record) => Object.hash(
                record.date.millisecondsSinceEpoch,
                record.trackingType,
                record.isSubuh,
                record.isDzuhur,
                record.isAshar,
                record.isMaghrib,
                record.isIsya,
                record.isDhuha,
                record.isTahajjud,
                record.isWitir,
                record.isRawatib,
              ),
            ),
          ),
        ),
      for (final request in approvalRequests)
        Object.hash(
          request.id,
          request.type.name,
          request.status.name,
          request.santriId,
          request.santriName,
          request.requestedById,
          request.toMentorId,
          request.decidedAt?.millisecondsSinceEpoch,
        ),
    ]);
  }

  Future<void> updateSantriPersonalia(
    String santriId,
    Map<String, String> personalia,
  ) async {
    await repository.saveSantriPersonalia(santriId, personalia);
  }

  Future<bool> updateUserPersonalia(
    String userId,
    Map<String, String> personalia,
  ) async {
    if (personalia.containsKey('password') && !_canResetPasswords()) {
      return false;
    }
    try {
      await repository.saveUserPersonalia(userId, personalia);
      return true;
    } catch (e) {
      emit(AdminError(e.toString()));
      return false;
    }
  }

  Future<String?> resetMentorPassword(String userId) async {
    if (!_canResetPasswords()) return null;
    try {
      return await repository.resetMentorPassword(userId);
    } catch (e) {
      emit(AdminError(e.toString()));
      return null;
    }
  }

  Future<void> deleteSantri(String santriId) async {
    await repository.removeSantri(santriId);
  }

  Future<void> deleteUser(String userId) async {
    await repository.removeUser(userId);
  }

  Future<void> assignSantri(String santriId, String? mentorId) async {
    await repository.saveAssignment(santriId, mentorId);
  }

  Future<bool> approveApprovalRequest(String requestId, {String? note}) async {
    try {
      await repository.decideApproval(
        requestId,
        approve: true,
        approverId: 'admin',
        approverName: 'Admin Pusat',
        note: note,
      );
      return true;
    } catch (e) {
      emit(AdminError(e.toString()));
      return false;
    }
  }

  Future<bool> rejectApprovalRequest(String requestId, {String? note}) async {
    try {
      await repository.decideApproval(
        requestId,
        approve: false,
        approverId: 'admin',
        approverName: 'Admin Pusat',
        note: note,
      );
      return true;
    } catch (e) {
      emit(AdminError(e.toString()));
      return false;
    }
  }

  bool _canResetPasswords() =>
      accessCubit?.state.adminCanResetPasswords ?? true;

  // Backward-compatible API: older UI triggers pagination on scroll.
  void loadMore() {
    loadMoreSantriDirectory();
  }

  @override
  Future<void> close() {
    repository.removeListener(_onRepositoryChanged);
    return super.close();
  }
}
