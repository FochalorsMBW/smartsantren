import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import '../../../auth/data/models/user_model.dart';
import '../../domain/repositories/santri_repository.dart';
import '../../data/models/santri_model.dart';
import 'mentor_state.dart';

class MentorCubit extends Cubit<MentorState> {
  final SantriRepository repository;
  final String mentorId;
  final AccessCubit? accessCubit;

  MentorCubit(this.repository, this.mentorId, {this.accessCubit})
    : super(MentorInitial()) {
    // Listen to repository changes to update UI automatically
    repository.addListener(_onRepositoryChanged);
  }

  void _onRepositoryChanged() {
    final isSearching =
        state is MentorLoaded ? (state as MentorLoaded).isSearching : false;
    if (!isSearching) {
      emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
    }
  }

  void fetchSantriList() async {
    emit(MentorLoading());
    // Reduced simulated delay for snappier UI
    await Future.delayed(const Duration(milliseconds: 100));
    emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
  }

  void searchSantris(String query) {
    if (query.isEmpty) {
      emit(
        MentorLoaded(
          repository.getAssignedSantris(mentorId),
          isSearching: false,
        ),
      );
      return;
    }

    final all = repository.getAssignedSantris(mentorId);
    final lowerQuery = query.toLowerCase();
    final filtered =
        all.where((santri) {
          final matchName = santri.name.toLowerCase().contains(lowerQuery);
          final matchTarget = santri.progressList.any(
            (p) => p.surahName.toLowerCase().contains(lowerQuery),
          );
          return matchName || matchTarget;
        }).toList();

    emit(MentorLoaded(filtered, isSearching: true));
  }

  bool updateSantriProgress(String santriId, Map<String, dynamic> data) {
    if (!_canInputSetoran()) {
      emit(MentorError('Izin input setoran mentor sedang dinonaktifkan.'));
      return false;
    }
    repository.updateSantriProgress(santriId, data);
    // State will be updated via the listener _onRepositoryChanged
    return true;
  }

  bool addTadarusLog(String santriId, TadarusLog log) {
    if (!_canInputSetoran()) {
      emit(MentorError('Izin input catatan mentor sedang dinonaktifkan.'));
      return false;
    }
    repository.addTadarusLog(santriId, log);
    return true;
  }

  bool addSholatRecord(String santriId, SholatRecord record) {
    if (!_canInputSetoran()) {
      emit(MentorError('Izin input catatan mentor sedang dinonaktifkan.'));
      return false;
    }
    repository.addSholatRecord(santriId, record);
    return true;
  }

  Future<bool> addSantriToMyList(SantriModel santri) async {
    if (!_canTransferSantri()) {
      emit(MentorError('Izin transfer santri mentor sedang dinonaktifkan.'));
      return false;
    }
    emit(MentorLoading());
    await Future.delayed(const Duration(milliseconds: 50));
    try {
      if (santri.mentorId == null) {
        repository.assignSantri(santri.id, mentorId);
        emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
      } else if (santri.mentorId != mentorId) {
        repository.submitMentorTransferRequest(
          santriId: santri.id,
          requestedById: mentorId,
          requestedByName: _mentorDisplayName(),
          requestedByRole: UserRole.mentor,
          toMentorId: mentorId,
        );
        emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
      }
      return true;
    } catch (e, stack) {
      addError(e, stack);
      emit(MentorError(e.toString()));
      return false;
    }
  }

  Future<bool> requestSantriTransfer(
    String santriId,
    String targetMentorId, {
    String? reason,
  }) async {
    if (!_canTransferSantri()) {
      emit(MentorError('Izin transfer santri mentor sedang dinonaktifkan.'));
      return false;
    }
    final santri = repository.getSantriById(santriId);
    if (santri == null || santri.mentorId != mentorId) {
      emit(
        MentorError(
          'Transfer hanya dapat diajukan untuk santri bimbingan Anda.',
        ),
      );
      return false;
    }
    try {
      repository.submitMentorTransferRequest(
        santriId: santriId,
        requestedById: mentorId,
        requestedByName: _mentorDisplayName(),
        requestedByRole: UserRole.mentor,
        toMentorId: targetMentorId,
        reason: reason,
      );
      emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
      return true;
    } catch (e, stack) {
      addError(e, stack);
      emit(MentorError(e.toString()));
      return false;
    }
  }

  // Backward-compatible API used by legacy dialog.
  Future<bool> submitRegistrationRequest(
    dynamic santriOrName, {
    String? target,
    Map<String, String>? personalia,
  }) async {
    if (!_canEditSantri()) {
      emit(MentorError('Izin tambah santri mentor sedang dinonaktifkan.'));
      return false;
    }

    if (santriOrName is SantriModel) {
      return addSantriToMyList(santriOrName);
    }

    if (santriOrName is String) {
      repository.submitSantriRegistrationRequest(
        santriName: santriOrName,
        requestedById: mentorId,
        requestedByName: _mentorDisplayName(),
        requestedByRole: UserRole.mentor,
        targetSurahName: target,
        personalia: personalia ?? const {},
      );
      return true;
    }

    return false;
  }

  bool deleteSantri(String id) {
    if (!_canDeleteSantri()) {
      emit(MentorError('Izin hapus santri mentor sedang dinonaktifkan.'));
      return false;
    }
    repository.deleteSantri(id);
    // State will be updated via listener
    return true;
  }

  bool updateSantriPersonalia(String id, Map<String, String> personalia) {
    if (!_canEditSantri()) {
      emit(MentorError('Izin edit data santri mentor sedang dinonaktifkan.'));
      return false;
    }
    repository.updateSantriPersonalia(id, personalia);
    // State will be updated via listener
    return true;
  }

  // Phase 5: Ambil daftar Santri dari "Global DB" yang belum punya Mentor
  Future<List<SantriModel>> getAvailableSantrisFromDB() async {
    // Reduced simulated delay
    await Future.delayed(const Duration(milliseconds: 100));

    return repository.getUnassignedSantris();
  }

  bool _canEditSantri() => accessCubit?.state.mentorCanEditSantri ?? true;

  bool _canDeleteSantri() => accessCubit?.state.mentorCanDeleteSantri ?? true;

  bool _canInputSetoran() => accessCubit?.state.mentorCanInputSetoran ?? true;

  bool _canTransferSantri() =>
      accessCubit?.state.mentorCanTransferSantri ?? true;

  String _mentorDisplayName() {
    for (final user in repository.users) {
      if (user.id == mentorId && user.role == UserRole.mentor) {
        return user.name;
      }
    }
    return 'Mentor';
  }

  @override
  Future<void> close() {
    repository.removeListener(_onRepositoryChanged);
    return super.close();
  }
}
