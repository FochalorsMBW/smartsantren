import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';

class AccessManagementPage extends StatelessWidget {
  const AccessManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Manajemen Akses',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SolariumBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildModernHeader(accentColor, isDark),
              const SizedBox(height: 32),
              _buildRoleHierarchy(context, accentColor, isDark),
              const SizedBox(height: 24),
              _buildPermissionGrid(context, accentColor, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernHeader(Color accentColor, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Konfigurasi Hak Akses',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Atur tingkatan hierarki dan izin operasional untuk setiap peran dalam ekosistem SmartSantren.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleHierarchy(BuildContext context, Color accentColor, bool isDark) {
    return SolariumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_tree_rounded, color: accentColor),
              const SizedBox(width: 12),
              Text(
                'Hierarki Peran',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildRoleItem('Super Admin', 'Akses penuh ke seluruh sistem & audit log', Icons.verified_user, Colors.purple, true),
          _buildRoleItem('Administrator', 'Manajemen operasional harian & data master', Icons.admin_panel_settings, accentColor, false),
          _buildRoleItem('Mentor (Ustadz)', 'Manajemen akademik & bimbingan santri', Icons.school_rounded, Colors.green, false),
          _buildRoleItem('Santri', 'Akses personal, setoran, dan riwayat ibadah', Icons.person, Colors.orange, false),
        ],
      ),
    );
  }

  Widget _buildRoleItem(String title, String subtitle, IconData icon, Color color, bool isTop) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          if (!isTop)
            Icon(Icons.lock_open_rounded, color: Colors.green.withValues(alpha: 0.5), size: 16),
        ],
      ),
    );
  }

  Widget _buildPermissionGrid(BuildContext context, Color accentColor, bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildPermissionCard('Audit Log', Icons.history, accentColor, true),
        _buildPermissionCard('Data Master', Icons.storage, Colors.indigo, true),
        _buildPermissionCard('Keuangan', Icons.payments_outlined, Colors.teal, false),
        _buildPermissionCard('Akademik', Icons.school_outlined, Colors.amber, true),
      ],
    );
  }

  Widget _buildPermissionCard(String title, IconData icon, Color color, bool isEnabled) {
    return SolariumCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Switch.adaptive(
                value: isEnabled,
                onChanged: (v) {},
                activeColor: color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
