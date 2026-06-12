import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/secure_storage_service.dart';

class AccessState {
  // ... (existing fields)
  final bool mentorCanEditSantri;
  final bool mentorCanDeleteSantri;
  final bool mentorCanInputSetoran;
  final bool mentorCanTransferSantri;
  final bool mentorCanViewFinancials;
  final bool santriCanEditProfile;
  final bool santriCanInputTadarus;
  final bool santriCanInputSholat;
  final bool adminCanExportData;
  final bool adminCanResetPasswords;
  final bool adminCanManageAnnouncements;
  final bool auditLogEnabled;
  final bool maintenanceMode;

  const AccessState({
    this.mentorCanEditSantri = true,
    this.mentorCanDeleteSantri = false,
    this.mentorCanInputSetoran = true,
    this.mentorCanTransferSantri = true,
    this.mentorCanViewFinancials = false,
    this.santriCanEditProfile = true,
    this.santriCanInputTadarus = true,
    this.santriCanInputSholat = true,
    this.adminCanExportData = true,
    this.adminCanResetPasswords = true,
    this.adminCanManageAnnouncements = false,
    this.auditLogEnabled = true,
    this.maintenanceMode = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'mentorCanEditSantri': mentorCanEditSantri,
      'mentorCanDeleteSantri': mentorCanDeleteSantri,
      'mentorCanInputSetoran': mentorCanInputSetoran,
      'mentorCanTransferSantri': mentorCanTransferSantri,
      'mentorCanViewFinancials': mentorCanViewFinancials,
      'santriCanEditProfile': santriCanEditProfile,
      'santriCanInputTadarus': santriCanInputTadarus,
      'santriCanInputSholat': santriCanInputSholat,
      'adminCanExportData': adminCanExportData,
      'adminCanResetPasswords': adminCanResetPasswords,
      'adminCanManageAnnouncements': adminCanManageAnnouncements,
      'auditLogEnabled': auditLogEnabled,
      'maintenanceMode': maintenanceMode,
    };
  }

  factory AccessState.fromMap(Map<String, dynamic> map) {
    return AccessState(
      mentorCanEditSantri: map['mentorCanEditSantri'] ?? true,
      mentorCanDeleteSantri: map['mentorCanDeleteSantri'] ?? false,
      mentorCanInputSetoran: map['mentorCanInputSetoran'] ?? true,
      mentorCanTransferSantri: map['mentorCanTransferSantri'] ?? true,
      mentorCanViewFinancials: map['mentorCanViewFinancials'] ?? false,
      santriCanEditProfile: map['santriCanEditProfile'] ?? true,
      santriCanInputTadarus: map['santriCanInputTadarus'] ?? true,
      santriCanInputSholat: map['santriCanInputSholat'] ?? true,
      adminCanExportData: map['adminCanExportData'] ?? true,
      adminCanResetPasswords: map['adminCanResetPasswords'] ?? true,
      adminCanManageAnnouncements: map['adminCanManageAnnouncements'] ?? false,
      auditLogEnabled: map['auditLogEnabled'] ?? true,
      maintenanceMode: map['maintenanceMode'] ?? false,
    );
  }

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
      mentorCanDeleteSantri:
          mentorCanDeleteSantri ?? this.mentorCanDeleteSantri,
      mentorCanInputSetoran:
          mentorCanInputSetoran ?? this.mentorCanInputSetoran,
      mentorCanTransferSantri:
          mentorCanTransferSantri ?? this.mentorCanTransferSantri,
      mentorCanViewFinancials:
          mentorCanViewFinancials ?? this.mentorCanViewFinancials,
      santriCanEditProfile: santriCanEditProfile ?? this.santriCanEditProfile,
      santriCanInputTadarus:
          santriCanInputTadarus ?? this.santriCanInputTadarus,
      santriCanInputSholat: santriCanInputSholat ?? this.santriCanInputSholat,
      adminCanExportData: adminCanExportData ?? this.adminCanExportData,
      adminCanResetPasswords:
          adminCanResetPasswords ?? this.adminCanResetPasswords,
      adminCanManageAnnouncements:
          adminCanManageAnnouncements ?? this.adminCanManageAnnouncements,
      auditLogEnabled: auditLogEnabled ?? this.auditLogEnabled,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
    );
  }
}

class AccessCubit extends Cubit<AccessState> {
  final SecureStorageService _storage;

  AccessCubit(this._storage) : super(const AccessState());

  Future<void> init() async {
    final saved = await _storage.getAccessState();
    if (saved != null) {
      try {
        final decoded = json.decode(saved);
        emit(AccessState.fromMap(decoded));
      } catch (e) {
        // Fallback if data is corrupted
      }
    }
  }

  void togglePermission(String key, bool value) {
    AccessState newState;
    switch (key) {
      case 'mentorCanEditSantri':
        newState = state.copyWith(mentorCanEditSantri: value);
        break;
      case 'mentorCanDeleteSantri':
        newState = state.copyWith(mentorCanDeleteSantri: value);
        break;
      case 'mentorCanInputSetoran':
        newState = state.copyWith(mentorCanInputSetoran: value);
        break;
      case 'mentorCanTransferSantri':
        newState = state.copyWith(mentorCanTransferSantri: value);
        break;
      case 'mentorCanViewFinancials':
        newState = state.copyWith(mentorCanViewFinancials: false);
        break;
      case 'santriCanEditProfile':
        newState = state.copyWith(santriCanEditProfile: value);
        break;
      case 'santriCanInputTadarus':
        newState = state.copyWith(santriCanInputTadarus: value);
        break;
      case 'santriCanInputSholat':
        newState = state.copyWith(santriCanInputSholat: value);
        break;
      case 'adminCanExportData':
        newState = state.copyWith(adminCanExportData: value);
        break;
      case 'adminCanResetPasswords':
        newState = state.copyWith(adminCanResetPasswords: value);
        break;
      case 'adminCanManageAnnouncements':
        newState = state.copyWith(adminCanManageAnnouncements: false);
        break;
      case 'auditLogEnabled':
        newState = state.copyWith(auditLogEnabled: value);
        break;
      case 'maintenanceMode':
        newState = state.copyWith(maintenanceMode: value);
        break;
      default:
        return;
    }

    emit(newState);
    _storage.saveAccessState(json.encode(newState.toMap()));
  }
}
