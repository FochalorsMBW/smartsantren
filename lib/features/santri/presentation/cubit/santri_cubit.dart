import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/data/models/user_model.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../mentor/domain/repositories/santri_repository.dart';
import 'santri_dashboard_state.dart';

/// Cubit for the logged-in santri backed by the shared repository.
class SantriCubit extends Cubit<SantriDashboardState> {
  final SantriRepository repository;
  final AuthCubit authCubit;

  StreamSubscription<AuthState>? _authSubscription;
  UserModel? _activeUser;

  SantriCubit({required this.repository, required this.authCubit})
    : super(SantriDashboardInitial()) {
    repository.addListener(_onRepositoryChanged);
    _authSubscription = authCubit.stream.listen(_handleAuthState);
    _handleAuthState(authCubit.state);
  }

  void _handleAuthState(AuthState authState) {
    if (authState is Authenticated && authState.user.role == UserRole.santri) {
      _activeUser = authState.user;
      _emitSantriForActiveUser(showLoading: state is! SantriDashboardLoaded);
      return;
    }

    _activeUser = null;
    if (state is! SantriDashboardInitial) {
      emit(SantriDashboardInitial());
    }
  }

  void _onRepositoryChanged() {
    if (_activeUser != null) {
      _emitSantriForActiveUser();
    }
  }

  void _emitSantriForActiveUser({bool showLoading = false}) {
    final user = _activeUser;
    if (user == null) return;

    if (showLoading) {
      emit(SantriDashboardLoading());
    }

    final santri = repository.findSantriForUser(user);
    if (santri == null) {
      emit(
        const SantriDashboardError(
          'Data santri untuk akun ini belum tersedia.',
        ),
      );
      return;
    }

    emit(SantriDashboardLoaded(santri));
  }

  /// Compatibility helper for older call sites.
  void loadSantri({String? userId}) {
    if (userId != null) {
      emit(SantriDashboardLoading());
      final santri = repository.getSantriById(userId);
      if (santri == null) {
        emit(const SantriDashboardError('Data santri tidak ditemukan.'));
        return;
      }
      emit(SantriDashboardLoaded(santri));
      return;
    }

    _emitSantriForActiveUser(showLoading: true);
  }

  void addTadarusLog(TadarusLog log) {
    final current = state;
    if (current is! SantriDashboardLoaded) return;

    repository.addTadarusLog(current.santri.id, log);
  }

  void addSholatRecord(SholatRecord record) {
    final current = state;
    if (current is! SantriDashboardLoaded) return;

    repository.addSholatRecord(current.santri.id, record);
  }

  void recordAttendance() {
    final current = state;
    if (current is! SantriDashboardLoaded) return;

    final santri = current.santri;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    List<String> attendanceList = [];
    final existingJson = santri.personalia['attendance'];
    if (existingJson != null && existingJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(existingJson);
        if (decoded is List) {
          attendanceList = decoded.cast<String>();
        }
      } catch (_) {}
    }

    if (!attendanceList.contains(todayStr)) {
      attendanceList.add(todayStr);
      final updatedJson = jsonEncode(attendanceList);
      repository.updateSantriPersonalia(santri.id, {
        'attendance': updatedJson,
      });
    }
  }

  @override
  Future<void> close() async {
    repository.removeListener(_onRepositoryChanged);
    await _authSubscription?.cancel();
    return super.close();
  }
}
