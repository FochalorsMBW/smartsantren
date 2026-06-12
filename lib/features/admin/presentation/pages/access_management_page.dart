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

  Widget _buildRoleHierarchy(
    BuildContext context,
    Color accentColor,
    bool isDark,
  ) {
    return SolariumCard(
      glassVariant: SolariumGlassVariant.panel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_tree_rounded, color: accentColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hierarki Peran',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildRoleItem(
            'Super Admin',
            'Akses penuh ke seluruh sistem & audit log',
            Icons.verified_user,
            Colors.purple,
            true,
          ),
          _buildRoleItem(
            'Administrator',
            'Manajemen operasional harian & data master',
            Icons.admin_panel_settings,
            accentColor,
            false,
          ),
          _buildRoleItem(
            'Mentor',
            'Manajemen akademik & bimbingan santri',
            Icons.school_rounded,
            Colors.green,
            false,
          ),
          _buildRoleItem(
            'Santri',
            'Data santri dikelola admin dan mentor; akses aplikasi langsung diarsipkan.',
            Icons.person,
            Colors.orange,
            false,
          ),
        ],
      ),
    );
  }

  Widget _buildRoleItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool isTop,
  ) {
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
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!isTop)
            Icon(
              Icons.lock_open_rounded,
              color: Colors.green.withValues(alpha: 0.5),
              size: 16,
            ),
        ],
      ),
    );
  }

  Widget _buildPermissionGrid(
    BuildContext context,
    Color accentColor,
    bool isDark,
  ) {
    final cards = [
      _buildPermissionCard(
        'Audit Log',
        Icons.history,
        accentColor,
        'Tersedia',
        true,
      ),
      _buildPermissionCard(
        'Data Master',
        Icons.storage,
        Colors.indigo,
        'Tersedia',
        true,
      ),
      _buildPermissionCard(
        'Keuangan',
        Icons.payments_outlined,
        Colors.teal,
        'Segera hadir',
        false,
      ),
      _buildPermissionCard(
        'Akademik',
        Icons.school_outlined,
        Colors.amber,
        'Tersedia',
        true,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 2 : 1;

        if (columns == 1) {
          return Column(
            children: [
              for (var index = 0; index < cards.length; index++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: index == cards.length - 1 ? 0 : 12,
                  ),
                  child: cards[index],
                ),
            ],
          );
        }

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.1,
          children: cards,
        );
      },
    );
  }

  Widget _buildPermissionCard(
    String title,
    IconData icon,
    Color color,
    String status,
    bool isEnabled,
  ) {
    return SolariumCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      glassVariant: SolariumGlassVariant.panel,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          _AccessStatusPill(label: status, color: color, isEnabled: isEnabled),
        ],
      ),
    );
  }
}

class _AccessStatusPill extends StatelessWidget {
  const _AccessStatusPill({
    required this.label,
    required this.color,
    required this.isEnabled,
  });

  final String label;
  final Color color;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pillColor = isEnabled ? color : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: pillColor.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: pillColor.withValues(alpha: 0.22)),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: pillColor,
        ),
      ),
    );
  }
}
