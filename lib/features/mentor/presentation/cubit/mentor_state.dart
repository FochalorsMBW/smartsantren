import '../../data/models/santri_model.dart';

abstract class MentorState {}

class MentorInitial extends MentorState {}

class MentorLoading extends MentorState {}

class MentorLoaded extends MentorState {
  final List<SantriModel> santriList;
  final bool isSearching;

  MentorLoaded(this.santriList, {this.isSearching = false});
}

class MentorError extends MentorState {
  final String message;
  MentorError(this.message);
}
