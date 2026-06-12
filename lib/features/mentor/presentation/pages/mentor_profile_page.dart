import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class MentorProfilePage extends StatefulWidget {
  final List<SantriModel> santriList;
  const MentorProfilePage({super.key, required this.santriList});

  @override
  State<MentorProfilePage> createState() => _MentorProfilePageState();
}

class _MentorProfilePageState extends State<MentorProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _halaqohController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  void _loadCurrentData() {
    final authState = context.read<AuthCubit>().state;
    String name = 'Ustadz';
    String bio = 'Mentor Senior di SmartSantren, pembimbing Halaqoh Tahfidz.';
    String halaqoh = 'Halaqoh Abu Bakar';

    if (authState is Authenticated) {
      final user = authState.user;
      name = user.name;
      bio = user.personalia['bio'] ?? bio;
      halaqoh = user.personalia['halaqoh'] ?? halaqoh;
    }

    _nameController = TextEditingController(text: name);
    _bioController = TextEditingController(text: bio);
    _halaqohController = TextEditingController(text: halaqoh);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _halaqohController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      SolariumToast.showError(
        context,
        'Nama mentor tidak boleh kosong.',
        fromTop: true,
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await context.read<AuthCubit>().updateProfile(
        name: trimmedName,
        bio: _bioController.text,
        halaqoh: _halaqohController.text,
      );

      if (!mounted) return;

      SolariumToast.showSuccess(
        context,
        'Profil berhasil diperbarui!',
        fromTop: true,
      );
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      SolariumToast.showError(
        context,
        'Profil gagal diperbarui.',
        fromTop: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const accentColor = Color(0xFF1B5E20);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Profil Mentor',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SolariumBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // ── HEADER ──
                Center(
                  child: BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      String mentorId = '000';
                      String mentorGender = 'L';
                      if (state is Authenticated) {
                        mentorId = state.user.id;
                        mentorGender = state.user.personalia['gender'] ?? 'L';
                        // If the ID is too long (like a UUID), we can take the first few chars
                        if (mentorId.length > 8) {
                          mentorId = mentorId.substring(0, 8).toUpperCase();
                        }
                      }
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accentColor.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: SolariumAvatar(
                              size: 100,
                              name: _nameController.text,
                              photoUrl:
                                  'https://ui-avatars.com/api/?name=${_nameController.text.replaceAll(' ', '+')}&background=1B5E20&color=fff&size=256',
                              isDark: isDark,
                              accentColor: accentColor,
                              role: SolariumAvatarRole.mentor,
                              gender: SolariumAvatarGenderParser.fromValue(
                                mentorGender,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _nameController.text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'ID Mentor: #M-$mentorId',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),

                // ── EDIT PROFILE SECTION ──
                _sectionHeader('Detail Akun & Personalia', isDark),
                SolariumCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildTextField(
                        label: 'Nama Lengkap',
                        controller: _nameController,
                        icon: Icons.person_outline,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Nama Halaqoh',
                        controller: _halaqohController,
                        icon: Icons.school_outlined,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Bio Singkat',
                        controller: _bioController,
                        icon: Icons.info_outline,
                        isDark: isDark,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child:
                              _isSaving
                                  ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : Text(
                                    'Simpan Perubahan',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white70 : Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white60 : Colors.black54,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: GoogleFonts.plusJakartaSans(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 18),
            filled: true,
            fillColor:
                isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
