import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../network/result.dart';
import '../services/secure_storage_service.dart';
import '../settings/system_settings_repository.dart';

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
  final SystemSettingsRepository? _systemSettingsRepository;

  AccessCubit(
    this._storage, {
    SystemSettingsRepository? systemSettingsRepository,
  }) : _systemSettingsRepository = systemSettingsRepository,
       super(const AccessState());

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

  Future<void> refreshFromApi() async {
    final repository = _systemSettingsRepository;
    if (repository == null) return;
    try {
      final role = await _storage.getUserRole();
      final snapshot = (await repository.fetchSessionAccess()).getOrThrow();
      final next = _fromApi(
        snapshot.permissions,
        maintenanceMode: snapshot.maintenanceMode,
      );
      emit(next);
      await _storage.saveAccessState(json.encode(next.toMap()));

      if (role == 'admin') {
        final settings =
            (await repository.fetchAdminAccessSettings()).getOrThrow();
        final merged = _fromApi(
          settings,
          maintenanceMode: next.maintenanceMode,
        );
        emit(merged);
        await _storage.saveAccessState(json.encode(merged.toMap()));
      }
    } catch (_) {
      // Cached access state remains available for rendering. The backend still
      // enforces every protected mutation.
    }
  }

  Future<void> togglePermission(String key, bool value) async {
    final previousState = state;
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
    await _storage.saveAccessState(json.encode(newState.toMap()));

    final repository = _systemSettingsRepository;
    final apiKey = _apiKey(key);
    if (repository == null) return;
    try {
      if (key == 'maintenanceMode') {
        final pondok = (await repository.fetchPondokSettings()).getOrThrow();
        (await repository.updatePondokSettings({
          'pondok_name': pondok['pondok_name'] ?? 'SmartSantren',
          'address': pondok['address'],
          'contact': pondok['contact'],
          'website': pondok['website'],
          'maintenance_mode': value,
        })).getOrThrow();
      } else if (apiKey != null) {
        (await repository.updatePermission(apiKey, value)).getOrThrow();
      }
    } catch (_) {
      emit(previousState);
      await _storage.saveAccessState(json.encode(previousState.toMap()));
    }
  }

  AccessState _fromApi(
    Map<String, dynamic> values, {
    required bool maintenanceMode,
  }) {
    bool read(String key, bool fallback) =>
        values.containsKey(key) ? values[key] == true : fallback;
    return state.copyWith(
      mentorCanEditSantri: read(
        'mentor_can_edit_santri',
        state.mentorCanEditSantri,
      ),
      mentorCanDeleteSantri: read(
        'mentor_can_delete_santri',
        state.mentorCanDeleteSantri,
      ),
      mentorCanInputSetoran: read(
        'mentor_can_input_setoran',
        state.mentorCanInputSetoran,
      ),
      mentorCanTransferSantri: read(
        'mentor_can_transfer_santri',
        state.mentorCanTransferSantri,
      ),
      adminCanExportData: read(
        'admin_can_export_data',
        state.adminCanExportData,
      ),
      adminCanResetPasswords: read(
        'admin_can_reset_passwords',
        state.adminCanResetPasswords,
      ),
      maintenanceMode: maintenanceMode,
    );
  }

  String? _apiKey(String key) => switch (key) {
    'mentorCanEditSantri' => 'mentor_can_edit_santri',
    'mentorCanDeleteSantri' => 'mentor_can_delete_santri',
    'mentorCanInputSetoran' => 'mentor_can_input_setoran',
    'mentorCanTransferSantri' => 'mentor_can_transfer_santri',
    'adminCanExportData' => 'admin_can_export_data',
    'adminCanResetPasswords' => 'admin_can_reset_passwords',
    _ => null,
  };
}
