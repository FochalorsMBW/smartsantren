import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../cubit/mentor_cubit.dart';

class MentorAddSantriDialog extends StatefulWidget {
  const MentorAddSantriDialog({Key? key}) : super(key: key);

  @override
  State<MentorAddSantriDialog> createState() => _MentorAddSantriDialogState();
}

class _MentorAddSantriDialogState extends State<MentorAddSantriDialog> {
  List<SantriModel> _availableSantris = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGlobalSantris();
  }

  void _loadGlobalSantris() async {
    final cubit = context.read<MentorCubit>();
    final data = await cubit.getAvailableSantrisFromDB();
    if (mounted) {
      setState(() {
        _availableSantris = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final deepGreen = const Color(0xFF1B5E20);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SolariumCard(
          padding: EdgeInsets.zero,
          borderRadius: 24,
          isLiquid: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- High Contrast Header ---
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      deepGreen,
                      deepGreen.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Santri Baru',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Pilih santri untuk ditambahkan ke bimbingan Anda',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // --- Body Content ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: SizedBox(
                  height: 300,
                  child: _isLoading
                      ? Skeletonizer(
                          enabled: true,
                          child: ListView.separated(
                            itemCount: 6,
                            separatorBuilder: (_, __) => Divider(
                              color: isDark ? Colors.white10 : Colors.black12,
                              height: 1,
                            ),
                            itemBuilder: (_, index) => _buildSkeletonItem(isDark, deepGreen),
                          ),
                        )
                      : _availableSantris.isEmpty
                          ? Center(
                              child: Text(
                                'Tidak ada santri yang tersedia.',
                                style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _availableSantris.length,
                              separatorBuilder: (_, __) => Divider(
                                color: isDark ? Colors.white10 : Colors.black12,
                                height: 1,
                              ),
                              itemBuilder: (context, index) {
                                final santri = _availableSantris[index];
                                return _buildSantriItem(context, santri, isDark, deepGreen);
                              },
                            ),
                ),
              ),
              
              // --- Footer ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Column(
                  children: [
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Tutup',
                          style: GoogleFonts.plusJakartaSans(
                            color: isDark ? Colors.white38 : Colors.black38,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonItem(bool isDark, Color deepGreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: deepGreen.withOpacity(0.1)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  width: 140,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 100,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 36,
            width: 72,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSantriItem(BuildContext context, SantriModel santri, bool isDark, Color deepGreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: deepGreen.withOpacity(0.1),
            backgroundImage: santri.photoUrl.isNotEmpty
                ? ResizeImage(NetworkImage(santri.photoUrl), width: 144, height: 144)
                : null,
            child: santri.photoUrl.isEmpty ? Icon(Icons.person, color: deepGreen) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  santri.name,
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Target: ${santri.activeTarget}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: deepGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              context.read<MentorCubit>().addSantriToMyList(santri);
              HapticFeedback.mediumImpact();
              SolariumToast.showSuccess(context, '${santri.name} berhasil ditambahkan', fromTop: true);
              Navigator.of(context).pop();
            },
            child: Text(
              'Tambah',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
