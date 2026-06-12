import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_empty_state.dart';
import 'package:smartsantren/core/widgets/solarium_input.dart';
import 'package:smartsantren/core/widgets/solarium_skeleton.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';

import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../cubit/mentor_cubit.dart';

class MentorAddSantriDialog extends StatefulWidget {
  const MentorAddSantriDialog({super.key});

  @override
  State<MentorAddSantriDialog> createState() => _MentorAddSantriDialogState();
}

class _MentorAddSantriDialogState extends State<MentorAddSantriDialog> {
  final _searchController = TextEditingController();
  List<SantriModel> _availableSantris = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGlobalSantris();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGlobalSantris() async {
    final cubit = context.read<MentorCubit>();
    final data = await cubit.getAvailableSantrisFromDB();
    if (mounted) {
      setState(() {
        _availableSantris = data;
        _isLoading = false;
      });
    }
  }

  List<SantriModel> get _filteredSantris {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _availableSantris;

    return _availableSantris.where((santri) {
      return santri.name.toLowerCase().contains(query) ||
          santri.id.toLowerCase().contains(query) ||
          santri.activeTarget.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;
    final listHeight = (MediaQuery.sizeOf(context).height * 0.42).clamp(
      220.0,
      340.0,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SolariumCard(
          padding: const EdgeInsets.all(20),
          borderRadius: 28,
          glassVariant: SolariumGlassVariant.modal,
          enableBlur: true,
          blurSigma: 18,
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MentorAddDialogHeader(
                accentColor: accentColor,
                isDark: isDark,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              if (!_isLoading && _availableSantris.isNotEmpty) ...[
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: solariumInputDecoration(
                    context,
                    hintText: 'Cari nama, ID, atau target...',
                    prefixIcon: Icons.search_rounded,
                    accentColor: accentColor,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                height: listHeight,
                child: _buildBody(isDark: isDark, accentColor: accentColor),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Santri yang tampil adalah santri yang belum memiliki pembimbing.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        height: 1.35,
                        color: AppColors.textSecondary(isDark),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Tutup',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w800,
                        color: AppColors.textSecondary(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody({required bool isDark, required Color accentColor}) {
    if (_isLoading) {
      return SolariumSkeleton(
        enabled: true,
        child: ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, __) => _buildSkeletonItem(isDark, accentColor),
        ),
      );
    }

    if (_availableSantris.isEmpty) {
      return const SolariumEmptyState(
        icon: Icons.verified_user_rounded,
        title: 'Semua santri sudah dibimbing',
        subtitle: 'Tidak ada santri tanpa pembimbing untuk ditambahkan.',
        iconSize: 44,
      );
    }

    final filteredSantris = _filteredSantris;
    if (filteredSantris.isEmpty) {
      return const SolariumEmptyState(
        icon: Icons.person_search_rounded,
        title: 'Santri tidak ditemukan',
        subtitle: 'Coba gunakan nama, ID, atau target hafalan lain.',
        iconSize: 44,
      );
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: filteredSantris.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final santri = filteredSantris[index];
        return _buildSantriItem(context, santri, isDark, accentColor);
      },
    );
  }

  Widget _buildSkeletonItem(bool isDark, Color accentColor) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      glassVariant: SolariumGlassVariant.control,
      shadows: const [],
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.accentSurface(accentColor, isDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 150,
                  decoration: BoxDecoration(
                    color: AppColors.divider(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 11,
                  width: 110,
                  decoration: BoxDecoration(
                    color: AppColors.divider(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 34,
            width: 72,
            decoration: BoxDecoration(
              color: AppColors.accentSurface(accentColor, isDark),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSantriItem(
    BuildContext context,
    SantriModel santri,
    bool isDark,
    Color accentColor,
  ) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      glassVariant: SolariumGlassVariant.control,
      shadows: const [],
      onTap: () => _assignSantri(context, santri),
      child: Row(
        children: [
          SolariumAvatar(
            size: 44,
            name: santri.name,
            photoUrl: santri.photoUrl,
            isDark: isDark,
            accentColor: accentColor,
            role: SolariumAvatarRole.santri,
            gender: SolariumAvatarGenderParser.fromValue(
              santri.personalia['gender'],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  santri.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.textPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${santri.id} - Target: ${santri.activeTarget}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: AppColors.onAccent(accentColor),
                ),
                const SizedBox(width: 4),
                Text(
                  'Tambah',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: AppColors.onAccent(accentColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _assignSantri(BuildContext context, SantriModel santri) async {
    final success = await context.read<MentorCubit>().addSantriToMyList(santri);
    if (!context.mounted) return;

    if (!success) {
      SolariumToast.showError(
        context,
        'Izin tambah bimbingan sedang dinonaktifkan.',
      );
      return;
    }

    context.read<NotificationCubit>().addNotification(
      type: 'assignment',
      title: 'Santri Ditambahkan ke Bimbingan',
      body: '${santri.name} masuk ke daftar bimbingan mentor.',
    );
    HapticFeedback.mediumImpact();
    SolariumToast.showSuccess(
      context,
      '${santri.name} berhasil ditambahkan',
      fromTop: true,
    );
    Navigator.of(context).pop();
  }
}

class _MentorAddDialogHeader extends StatelessWidget {
  final Color accentColor;
  final bool isDark;
  final VoidCallback onClose;

  const _MentorAddDialogHeader({
    required this.accentColor,
    required this.isDark,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.accentSurface(accentColor, isDark),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.accentBorder(accentColor, isDark),
            ),
          ),
          child: Icon(Icons.group_add_rounded, color: accentColor, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah ke Bimbingan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary(isDark),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih santri yang belum dibina untuk masuk daftar bimbingan Anda.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  height: 1.35,
                  color: AppColors.textSecondary(isDark),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onClose,
          tooltip: 'Tutup',
          icon: Icon(
            Icons.close_rounded,
            color: AppColors.textSecondary(isDark),
          ),
        ),
      ],
    );
  }
}
