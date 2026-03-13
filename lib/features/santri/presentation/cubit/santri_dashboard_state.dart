import 'package:equatable/equatable.dart';
import '../../../mentor/data/models/santri_model.dart';

abstract class SantriDashboardState extends Equatable {
  const SantriDashboardState();

  @override
  List<Object?> get props => [];
}

class SantriDashboardInitial extends SantriDashboardState {}

class SantriDashboardLoading extends SantriDashboardState {}

class SantriDashboardLoaded extends SantriDashboardState {
  final SantriModel santri;

  const SantriDashboardLoaded(this.santri);

  @override
  List<Object?> get props => [santri];
}

class SantriDashboardError extends SantriDashboardState {
  final String message;

  const SantriDashboardError(this.message);

  @override
  List<Object?> get props => [message];
}
