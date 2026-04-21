import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/santri_repository.dart';
import '../../data/models/santri_model.dart';
import 'mentor_state.dart';

class MentorCubit extends Cubit<MentorState> {
  final SantriRepository repository;
  final String mentorId;

  MentorCubit(this.repository, this.mentorId) : super(MentorInitial()) {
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

  void updateSantriProgress(String santriId, Map<String, dynamic> data) {
    repository.updateSantriProgress(santriId, data);
    // State will be updated via the listener _onRepositoryChanged
  }

  void addSantriToMyList(SantriModel santri) async {
    emit(MentorLoading());
    await Future.delayed(const Duration(milliseconds: 50));
    try {
      repository.assignSantri(santri.id, mentorId);
      emit(MentorLoaded(repository.getAssignedSantris(mentorId)));
    } catch (e, stack) {
      print('MentorCubit: Error assigning santri: $e');
      print(stack);
      emit(MentorError(e.toString()));
    }
  }

  // Backward-compatible API used by legacy dialog.
  void submitRegistrationRequest(
    dynamic santriOrName, {
    String? target,
    Map<String, String>? personalia,
  }) {
    if (santriOrName is SantriModel) {
      addSantriToMyList(santriOrName);
      return;
    }

    if (santriOrName is String) {
      final generatedId = 'santri_${DateTime.now().millisecondsSinceEpoch}';
      final newSantri = SantriModel(
        id: generatedId,
        name: santriOrName,
        progressList: [],
        history: [],
        photoUrl: '',
        mentorId: mentorId,
        personalia: {
          ...?personalia,
          if (target != null) 'target': target,
        },
      );
      addSantriToMyList(newSantri);
    }
  }

  void deleteSantri(String id) {
    repository.deleteSantri(id);
    // State will be updated via listener
  }

  void updateSantriPersonalia(String id, Map<String, String> personalia) {
    repository.updateSantriPersonalia(id, personalia);
    // State will be updated via listener
  }

  // Phase 5: Ambil daftar Santri dari "Global DB" yang belum punya Mentor
  Future<List<SantriModel>> getAvailableSantrisFromDB() async {
    // Reduced simulated delay
    await Future.delayed(const Duration(milliseconds: 100));

    return repository.getUnassignedSantris();
  }

  @override
  Future<void> close() {
    repository.removeListener(_onRepositoryChanged);
    return super.close();
  }
}
