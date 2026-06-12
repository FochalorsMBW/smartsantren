import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../../core/widgets/solarium_avatar.dart';
import '../../../../core/widgets/solarium_card.dart';

class MentorBiodataDialog extends StatelessWidget {
  final UserModel mentor;
  final bool isDark;
  final Color accentColor;
  final int santriCount;

  const MentorBiodataDialog({
    super.key,
    required this.mentor,
    required this.isDark,
    required this.accentColor,
    this.santriCount = 0,
  });

  static void show(
    BuildContext context,
    UserModel mentor,
    bool isDark,
    Color accent, {
    int santriCount = 0,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder:
          (context) => MentorBiodataDialog(
            mentor: mentor,
            isDark: isDark,
            accentColor: accent,
            santriCount: santriCount,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final personalia = mentor.personalia;
    final mentorCode = _mentorDisplayCode(mentor);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: SolariumCard(
            padding: EdgeInsets.zero,
            enableBlur: true,
            blurSigma: 18,
            glassVariant: SolariumGlassVariant.modal,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header / Hero Section
                  Stack(
                    children: [
                      Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              accentColor,
                              accentColor.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          top: 80,
                          left: 24,
                          right: 24,
                          bottom: 20,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color:
                                    isDark
                                        ? const Color(0xFF1C1917)
                                        : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: SolariumAvatar(
                                size: 90,
                                name: mentor.name,
                                isDark: isDark,
                                accentColor: accentColor,
                                role: SolariumAvatarRole.mentor,
                                gender: SolariumAvatarGenderParser.fromValue(
                                  mentor.personalia['gender'],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      mentor.name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        color:
                                            isDark
                                                ? Colors.white
                                                : Colors.black87,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    Text(
                                      mentorCode,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: accentColor,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      mentor.email ?? 'Email tidak tersedia',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        color:
                                            isDark
                                                ? Colors.white60
                                                : Colors.black54,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Data Sections
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(),
                        const SizedBox(height: 16),

                        _SectionTitle(
                          title: 'Data Mentor',
                          icon: Icons.person_outline,
                          color: accentColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _InfoGrid(
                          items: [
                            _InfoItem(
                              label: 'ID Mentor',
                              value: mentorCode,
                              isDark: isDark,
                            ),
                            _InfoItem(
                              label: 'Jenis Kelamin',
                              value:
                                  personalia['gender'] == 'L'
                                      ? 'Laki-laki'
                                      : 'Perempuan',
                              isDark: isDark,
                            ),
                            _InfoItem(
                              label: 'Status',
                              value: personalia['status'] ?? 'Aktif',
                              isDark: isDark,
                            ),
                            _InfoItem(
                              label: 'Jumlah Binaan',
                              value: '$santriCount Santri',
                              isDark: isDark,
                            ),
                            _InfoItem(
                              label: 'Bidang Keahlian',
                              value: personalia['expertise'] ?? '-',
                              isDark: isDark,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        _SectionTitle(
                          title: 'Kontak & Wilayah',
                          icon: Icons.contact_mail_outlined,
                          color: accentColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        _InfoRow(
                          label: 'WhatsApp',
                          value: personalia['whatsapp'] ?? '-',
                          icon: Icons.chat_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: 'Kabupaten/Kota',
                          value: personalia['regency'] ?? '-',
                          icon: Icons.location_city_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: 'Kecamatan',
                          value: personalia['district'] ?? '-',
                          icon: Icons.map_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          label: 'Detail Alamat',
                          value:
                              personalia['address_detail'] ??
                              personalia['address'] ??
                              '-',
                          icon: Icons.home_outlined,
                          isDark: isDark,
                        ),

                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Selesai'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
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
        ),
      ),
    );
  }

  String _mentorDisplayCode(UserModel mentor) {
    final explicitCode = mentor.personalia['mentorCode'];
    if (explicitCode != null && explicitCode.trim().isNotEmpty) {
      return explicitCode.trim();
    }
    if (mentor.id.toUpperCase().startsWith('M')) return mentor.id;
    final numeric = int.tryParse(mentor.id);
    if (numeric != null) return 'M${numeric.toString().padLeft(3, '0')}';
    return mentor.id;
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _SectionTitle({
    required this.title,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final List<_InfoItem> items;

  const _InfoGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 52,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) => items[index],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _InfoItem({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9,
              color: isDark ? Colors.white38 : Colors.black38,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isDark;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(isDark),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isDark ? Colors.white38 : Colors.black38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 9,
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
