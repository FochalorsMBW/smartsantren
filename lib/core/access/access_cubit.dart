import 'package:flutter_bloc/flutter_bloc.dart';

class AccessState {
  // Mentor Permissions
  final bool mentorCanEditSantri;
  final bool mentorCanDeleteSantri;
  final bool mentorCanInputSetoran;
  final bool mentorCanTransferSantri;
  final bool mentorCanViewFinancials;

  // Santri Permissions
  final bool santriCanEditProfile;
  final bool santriCanInputTadarus;
  final bool santriCanInputSholat;

  // Admin/Global Permissions
  final bool adminCanExportData;
  final bool adminCanResetPasswords;
  final bool adminCanManageAnnouncements;
  final bool auditLogEnabled;
  final bool maintenanceMode;

  const AccessState({
    this.mentorCanEditSantri = true,
    this.mentorCanDeleteSantri = false,
    this.mentorCanInputSetoran = true,
    this.mentorCanTransferSantri = false,
    this.mentorCanViewFinancials = false,
    this.santriCanEditProfile = true,
    this.santriCanInputTadarus = true,
    this.santriCanInputSholat = true,
    this.adminCanExportData = true,
    this.adminCanResetPasswords = true,
    this.adminCanManageAnnouncements = true,
    this.auditLogEnabled = true,
    this.maintenanceMode = false,
  });

  AccessState copyWith({
    bool? mentorCanEditSantri,
    bool? mentorCanDeleteSantri,
    bool? mentorCanInputSetoran,
    bool? mentorCanTransferSantri,
    bool? mentorCanViewFinancials,
    bool? santriCanEditProfile,
    bool? santriCanInputTadarus,
    bool? santriCanInputSholat,
    bool? adminCanExportData,
    bool? adminCanResetPasswords,
    bool? adminCanManageAnnouncements,
    bool? auditLogEnabled,
    bool? maintenanceMode,
  }) {
    return AccessState(
      mentorCanEditSantri: mentorCanEditSantri ?? this.mentorCanEditSantri,
      mentorCanDeleteSantri: mentorCanDeleteSantri ?? this.mentorCanDeleteSantri,
      mentorCanInputSetoran: mentorCanInputSetoran ?? this.mentorCanInputSetoran,
      mentorCanTransferSantri: mentorCanTransferSantri ?? this.mentorCanTransferSantri,
      mentorCanViewFinancials: mentorCanViewFinancials ?? this.mentorCanViewFinancials,
      santriCanEditProfile: santriCanEditProfile ?? this.santriCanEditProfile,
      santriCanInputTadarus: santriCanInputTadarus ?? this.santriCanInputTadarus,
      santriCanInputSholat: santriCanInputSholat ?? this.santriCanInputSholat,
      adminCanExportData: adminCanExportData ?? this.adminCanExportData,
      adminCanResetPasswords: adminCanResetPasswords ?? this.adminCanResetPasswords,
      adminCanManageAnnouncements: adminCanManageAnnouncements ?? this.adminCanManageAnnouncements,
      auditLogEnabled: auditLogEnabled ?? this.auditLogEnabled,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
    );
  }
}

class AccessCubit extends Cubit<AccessState> {
  AccessCubit() : super(const AccessState());

  void togglePermission(String key, bool value) {
    switch (key) {
      case 'mentorCanEditSantri':
        emit(state.copyWith(mentorCanEditSantri: value));
        break;
      case 'mentorCanDeleteSantri':
        emit(state.copyWith(mentorCanDeleteSantri: value));
        break;
      case 'mentorCanInputSetoran':
        emit(state.copyWith(mentorCanInputSetoran: value));
        break;
      case 'mentorCanTransferSantri':
        emit(state.copyWith(mentorCanTransferSantri: value));
        break;
      case 'mentorCanViewFinancials':
        emit(state.copyWith(mentorCanViewFinancials: value));
        break;
      case 'santriCanEditProfile':
        emit(state.copyWith(santriCanEditProfile: value));
        break;
      case 'santriCanInputTadarus':
        emit(state.copyWith(santriCanInputTadarus: value));
        break;
      case 'santriCanInputSholat':
        emit(state.copyWith(santriCanInputSholat: value));
        break;
      case 'adminCanExportData':
        emit(state.copyWith(adminCanExportData: value));
        break;
      case 'adminCanResetPasswords':
        emit(state.copyWith(adminCanResetPasswords: value));
        break;
      case 'adminCanManageAnnouncements':
        emit(state.copyWith(adminCanManageAnnouncements: value));
        break;
      case 'auditLogEnabled':
        emit(state.copyWith(auditLogEnabled: value));
        break;
      case 'maintenanceMode':
        emit(state.copyWith(maintenanceMode: value));
        break;
    }
  }
}
