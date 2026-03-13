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
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tambah Santri Baru',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.greenAccent : deepGreen,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 300,
                child:
                    _isLoading
                        ? Skeletonizer(
                            enabled: true,
                            child: ListView.separated(
                              itemCount: 6,
                              separatorBuilder:
                                  (_, __) => Divider(
                                    color: isDark ? Colors.white10 : Colors.black12,
                                    height: 1,
                                  ),
                              itemBuilder: (_, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: deepGreen.withOpacity(0.1),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              height: 14,
                                              width: 120,
                                              decoration: BoxDecoration(
                                                color: Colors.grey.withOpacity(0.3),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
                                              height: 12,
                                              width: 80,
                                              decoration: BoxDecoration(
                                                color: Colors.grey.withOpacity(0.2),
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
                              },
                            ),
                          )
                        : _availableSantris.isEmpty
                        ? Center(
                          child: Text(
                            'Tidak ada santri yang tersedia.',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey,
                            ),
                          ),
                        )
                        : ListView.separated(
                          itemCount: _availableSantris.length,
                          separatorBuilder:
                              (context, index) => Divider(
                                color: isDark ? Colors.white10 : Colors.black12,
                                height: 1,
                              ),
                          itemBuilder: (context, index) {
                            final santri = _availableSantris[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: deepGreen.withOpacity(0.1),
                                    backgroundImage:
                                        santri.photoUrl.isNotEmpty
                                            ? ResizeImage(
                                              NetworkImage(santri.photoUrl),
                                              width: 144,
                                              height: 144,
                                            )
                                            : null,
                                    child:
                                        santri.photoUrl.isEmpty
                                            ? Icon(
                                              Icons.person,
                                              color: deepGreen,
                                            )
                                            : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          santri.name,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Target: ${santri.activeTarget}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: Colors.grey,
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      context
                                          .read<MentorCubit>()
                                          .addSantriToMyList(santri);
                                      HapticFeedback.mediumImpact();
                                      SolariumToast.showSuccess(
                                        context,
                                        '${santri.name} berhasil ditambahkan',
                                        fromTop: true,
                                      );
                                      Navigator.of(context).pop();
                                    },
                                    child: Text(
                                      'Tambah',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Tutup',
                    style: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
