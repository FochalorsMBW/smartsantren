import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';
import 'package:smartsantren/core/widgets/solarium_toast.dart';
import 'package:smartsantren/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:smartsantren/features/admin/presentation/widgets/admin_ui_tokens.dart';
import 'package:smartsantren/features/mentor/data/models/santri_model.dart';
import 'package:smartsantren/features/mentor/domain/entities/approval_request.dart';
import 'package:smartsantren/features/mentor/domain/entities/santri_extensions.dart';
import 'package:smartsantren/features/notifications/presentation/cubit/notification_cubit.dart';

List<Widget> buildAdminOverviewSlivers({
  required BuildContext context,
  required AdminLoaded state,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
  required ValueChanged<String> onMenuSelected,
  required VoidCallback onAddUser,
  required VoidCallback onExportPdf,
}) {
  final accessState = context.watch<AccessCubit>().state;
  final isMaintenance = accessState.maintenanceMode;
  final unassignedCount = _overviewUnassignedCount(state.santris);
  final pendingApprovalCount = _overviewPendingApprovalCount(state);
  final recordsNeedCheck = _overviewRecordsNeedCheckCount(state.santris);
  final mentorLoadAttention = _overviewMentorLoadAttentionCount(state);

  return [
    if (isMaintenance)
      SliverToBoxAdapter(
        child: Container(
          margin: EdgeInsets.fromLTRB(
            isDesktop ? 32 : 16,
            16,
            isDesktop ? 32 : 16,
            0,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: isDark ? 0.08 : 0.06),
            borderRadius: BorderRadius.circular(AdminUiTokens.controlRadius),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(
                    AdminUiTokens.compactRadius,
                  ),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amber,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mode Perawatan Aktif',
                      style: adminDisplayTextStyle(
                        isDark: false,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.amber,
                      ),
                    ),
                    Text(
                      'Akses Santri & Mentor saat ini dibatasi.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.amber.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    SliverPadding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 32 : 16,
        20,
        isDesktop ? 32 : 16,
        0,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard',
              style: adminDisplayTextStyle(
                isDark: isDark,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 16),
            isDesktop
                ? Row(
                  key: const ValueKey('bento_desktop'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildBentoCard(
                        title: 'Belum Dibina',
                        value: unassignedCount.toString(),
                        subtitle: 'perlu pembimbing',
                        icon: Icons.person_search_rounded,
                        color: accentColor,
                        isDark: isDark,
                        isFeatured: true,
                        onTap: () => onMenuSelected('Santri Binaan'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildBentoCard(
                            title: 'Antrean Persetujuan',
                            value: pendingApprovalCount.toString(),
                            icon: Icons.pending_actions_rounded,
                            color: accentColor,
                            isDark: isDark,
                            onTap:
                                () => _showApprovalQueueSheet(
                                  context: context,
                                  isDark: isDark,
                                  accentColor: accentColor,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildBentoCard(
                                  title: 'Catatan Perlu Dicek',
                                  value: recordsNeedCheck.toString(),
                                  icon: Icons.fact_check_rounded,
                                  color: Colors.orange,
                                  isDark: isDark,
                                  compact: true,
                                  onTap:
                                      () =>
                                          onMenuSelected('Rekapitulasi Ibadah'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildBentoCard(
                                  title: 'Beban Mentor',
                                  value: mentorLoadAttention.toString(),
                                  icon: Icons.balance_rounded,
                                  color: Colors.teal,
                                  isDark: isDark,
                                  compact: true,
                                  onTap: () => onMenuSelected('Monitoring'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                : Column(
                  key: const ValueKey('bento_mobile'),
                  children: [
                    _buildBentoCard(
                      title: 'Belum Dibina',
                      value: unassignedCount.toString(),
                      subtitle: 'perlu pembimbing',
                      icon: Icons.person_search_rounded,
                      color: accentColor,
                      isDark: isDark,
                      isFeatured: true,
                      onTap: () => onMenuSelected('Santri Binaan'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildBentoCard(
                            title: 'Antrean Persetujuan',
                            value: pendingApprovalCount.toString(),
                            icon: Icons.pending_actions_rounded,
                            color: accentColor,
                            isDark: isDark,
                            compact: true,
                            onTap:
                                () => _showApprovalQueueSheet(
                                  context: context,
                                  isDark: isDark,
                                  accentColor: accentColor,
                                ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildBentoCard(
                            title: 'Catatan Perlu Dicek',
                            value: recordsNeedCheck.toString(),
                            icon: Icons.fact_check_rounded,
                            color: Colors.orange,
                            isDark: isDark,
                            compact: true,
                            onTap: () => onMenuSelected('Rekapitulasi Ibadah'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildBentoCard(
                      title: 'Beban Mentor',
                      value: mentorLoadAttention.toString(),
                      subtitle: 'perlu ditinjau',
                      icon: Icons.balance_rounded,
                      color: Colors.teal,
                      isDark: isDark,
                      compact: true,
                      onTap: () => onMenuSelected('Monitoring'),
                    ),
                  ],
                ),
            const SizedBox(height: 28),
            Text(
              'Aksi Cepat',
              style: adminDisplayTextStyle(
                isDark: isDark,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black54,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildActionPill(
                  context: context,
                  icon: Icons.person_add_rounded,
                  label: 'Pendaftaran',
                  color: accentColor,
                  isDark: isDark,
                  onTap: onAddUser,
                ),
                _buildActionPill(
                  context: context,
                  icon: Icons.tune_rounded,
                  label: 'Pengaturan',
                  color: Colors.orange,
                  isDark: isDark,
                  onTap: () => onMenuSelected('Pengaturan'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Laporan & Ekspor',
              style: adminDisplayTextStyle(
                isDark: isDark,
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black54,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),
            _buildActionPill(
              context: context,
              icon: Icons.ios_share_rounded,
              label: 'Ekspor Laporan Admin',
              color: accentColor,
              isDark: isDark,
              onTap: onExportPdf,
              disabledMessage: 'Izin ekspor data admin sedang dinonaktifkan.',
              enabled: accessState.adminCanExportData,
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pengajuan Terbaru',
                    style: adminDisplayTextStyle(
                      isDark: isDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isDark ? Colors.white70 : Colors.black54,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap:
                      () => _showApprovalQueueSheet(
                        context: context,
                        isDark: isDark,
                        accentColor: accentColor,
                      ),
                  child: Text(
                    'Lihat semua',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildQueueSection(
              context: context,
              state: state,
              isDesktop: isDesktop,
              accentColor: accentColor,
              isDark: isDark,
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    ),
  ];
}

int _overviewUnassignedCount(List<SantriModel> santris) {
  return santris
      .where((santri) => (santri.mentorId ?? '').trim().isEmpty)
      .length;
}

int _overviewPendingApprovalCount(AdminLoaded state) {
  return state.approvalRequests
      .where((request) => request.status == ApprovalRequestStatus.pending)
      .length;
}

int _overviewRecordsNeedCheckCount(List<SantriModel> santris) {
  final now = DateTime.now();
  final start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(const Duration(days: 6));

  bool inRange(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return !normalized.isBefore(start);
  }

  return santris.where((santri) {
    final hasRecentSetoran = santri.history.any((log) => inRange(log.date));
    final hasRecentSholat = santri.sholatRecords.any(
      (record) => inRange(record.date),
    );
    final hasRecentTilawah = santri.tadarusHistory.any(
      (log) => inRange(log.date),
    );
    return !(hasRecentSetoran || hasRecentSholat || hasRecentTilawah);
  }).length;
}

int _overviewMentorLoadAttentionCount(AdminLoaded state) {
  if (state.allMentors.isEmpty) return 0;

  final countByMentor = <String, int>{};
  for (final mentor in state.allMentors) {
    countByMentor[mentor.id] = 0;
  }
  for (final santri in state.santris) {
    final mentorId = (santri.mentorId ?? '').trim();
    if (mentorId.isEmpty || !countByMentor.containsKey(mentorId)) continue;
    countByMentor[mentorId] = countByMentor[mentorId]! + 1;
  }

  return countByMentor.values
      .where((count) => count == 0 || count >= 30)
      .length;
}

List<Widget> buildAdminRekapitulasiSlivers({
  required AdminLoaded state,
  required bool isDark,
  required Color accentColor,
  required bool isDesktop,
}) {
  return [
    SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverToBoxAdapter(
        child: _RekapIbadahPanel(
          santris: state.santris,
          isDark: isDark,
          accentColor: accentColor,
          isDesktop: isDesktop,
        ),
      ),
    ),
  ];
}

enum _IbadahPeriod { today, sevenDays, thirtyDays, month }

extension _IbadahPeriodLabel on _IbadahPeriod {
  String get label {
    switch (this) {
      case _IbadahPeriod.today:
        return 'Hari Ini';
      case _IbadahPeriod.sevenDays:
        return '7 Hari';
      case _IbadahPeriod.thirtyDays:
        return '30 Hari';
      case _IbadahPeriod.month:
        return 'Bulan Ini';
    }
  }
}

class _RekapIbadahPanel extends StatefulWidget {
  const _RekapIbadahPanel({
    required this.santris,
    required this.isDark,
    required this.accentColor,
    required this.isDesktop,
  });

  final List<SantriModel> santris;
  final bool isDark;
  final Color accentColor;
  final bool isDesktop;

  @override
  State<_RekapIbadahPanel> createState() => _RekapIbadahPanelState();
}

class _RekapIbadahPanelState extends State<_RekapIbadahPanel> {
  _IbadahPeriod _period = _IbadahPeriod.sevenDays;

  @override
  Widget build(BuildContext context) {
    final range = _IbadahDateRange.fromPeriod(_period);
    final summary = _IbadahSummary.fromSantris(widget.santris, range);
    final trend = _buildSevenDayTrend(widget.santris);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rekap Ibadah',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: widget.isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Pantau keterisian catatan sholat dan tilawah santri.',
          style: GoogleFonts.plusJakartaSans(
            color: widget.isDark ? Colors.white60 : Colors.black54,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        _buildEthicalNote(),
        const SizedBox(height: 18),
        _buildPeriodFilter(),
        const SizedBox(height: 18),
        _buildSummaryGrid(summary),
        const SizedBox(height: 18),
        _buildFollowUpSection(summary.followUps),
        const SizedBox(height: 18),
        _buildTrendSection(trend),
        SizedBox(height: widget.isDesktop ? 24 : 96),
      ],
    );
  }

  Widget _buildEthicalNote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: widget.accentColor.withValues(
          alpha: widget.isDark ? 0.10 : 0.06,
        ),
        borderRadius: BorderRadius.circular(AdminUiTokens.controlRadius),
        border: Border.all(
          color: widget.accentColor.withValues(
            alpha: widget.isDark ? 0.18 : 0.12,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: widget.accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data ini membaca keterisian laporan, bukan penilaian ibadah santri.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w600,
                color: widget.isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodFilter() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          _IbadahPeriod.values.map((period) {
            final selected = period == _period;
            return ChoiceChip(
              selected: selected,
              label: Text(period.label),
              onSelected: (_) => setState(() => _period = period),
              showCheckmark: false,
              selectedColor: widget.accentColor.withValues(alpha: 0.18),
              backgroundColor: AppColors.surfaceControl(widget.isDark),
              side: BorderSide(
                color:
                    selected
                        ? widget.accentColor.withValues(alpha: 0.34)
                        : AppColors.border(widget.isDark),
              ),
              labelStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color:
                    selected
                        ? widget.accentColor
                        : (widget.isDark ? Colors.white70 : Colors.black54),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildSummaryGrid(_IbadahSummary summary) {
    final metrics = [
      _IbadahMetric(
        'Catatan Terisi',
        '${summary.filledCount}',
        Icons.fact_check_rounded,
        widget.accentColor,
      ),
      _IbadahMetric(
        'Belum Input',
        '${summary.emptyCount}',
        Icons.pending_actions_rounded,
        Colors.blueGrey,
      ),
      _IbadahMetric(
        'Tilawah Aktif',
        '${summary.tadarusActiveCount}',
        Icons.menu_book_rounded,
        Colors.teal,
      ),
      _IbadahMetric(
        'Perlu Tindak Lanjut',
        '${summary.followUps.length}',
        Icons.volunteer_activism_rounded,
        Colors.orangeAccent,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720 ? 4 : 2;
        final itemWidth =
            (constraints.maxWidth - ((columns - 1) * 10)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children:
              metrics
                  .map((metric) => _buildSummaryCard(metric, itemWidth))
                  .toList(),
        );
      },
    );
  }

  Widget _buildSummaryCard(_IbadahMetric metric, double width) {
    return SizedBox(
      width: width,
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        enableBlur: false,
        glassVariant: SolariumGlassVariant.panel,
        borderRadius: AdminUiTokens.controlRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(metric.icon, color: metric.color, size: 19),
            const SizedBox(height: 12),
            Text(
              metric.value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                height: 1,
                fontWeight: FontWeight.w900,
                color: metric.color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              metric.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: widget.isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowUpSection(List<_IbadahFollowUpItem> followUps) {
    final visibleItems = followUps.take(8).toList();
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      enableBlur: false,
      glassVariant: SolariumGlassVariant.panel,
      borderRadius: AdminUiTokens.surfaceRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.volunteer_activism_rounded,
                color: widget.accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Perlu Tindak Lanjut',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: widget.isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              if (followUps.length > visibleItems.length)
                Text(
                  '+${followUps.length - visibleItems.length}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: widget.accentColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (visibleItems.isEmpty)
            _buildFollowUpEmpty()
          else
            ...visibleItems.map(_buildFollowUpTile),
        ],
      ),
    );
  }

  Widget _buildFollowUpEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(widget.isDark),
        borderRadius: BorderRadius.circular(AdminUiTokens.controlRadius),
        border: Border.all(color: AppColors.borderSubtle(widget.isDark)),
      ),
      child: Text(
        'Belum ada catatan yang perlu ditindaklanjuti pada periode ini.',
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: widget.isDark ? Colors.white60 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildFollowUpTile(_IbadahFollowUpItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(widget.isDark),
        borderRadius: BorderRadius.circular(AdminUiTokens.controlRadius),
        border: Border.all(color: AppColors.borderSubtle(widget.isDark)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: item.color.withValues(alpha: 0.14),
            child: Icon(item.icon, size: 18, color: item.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.santriName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: widget.isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: item.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendSection(List<_IbadahTrendPoint> trend) {
    final hasData = trend.any((point) => point.count > 0);
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      enableBlur: false,
      glassVariant: SolariumGlassVariant.panel,
      borderRadius: AdminUiTokens.surfaceRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kelengkapan Catatan 7 Hari',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: widget.isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jumlah santri yang memiliki catatan sholat atau tilawah per hari.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: widget.isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 18),
          if (!hasData)
            _buildTrendEmpty()
          else
            SizedBox(height: 190, child: _buildTrendChart(trend)),
        ],
      ),
    );
  }

  Widget _buildTrendEmpty() {
    return Container(
      width: double.infinity,
      height: 150,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceControl(widget.isDark),
        borderRadius: BorderRadius.circular(AdminUiTokens.controlRadius),
        border: Border.all(color: AppColors.borderSubtle(widget.isDark)),
      ),
      child: Text(
        'Belum ada catatan pada 7 hari terakhir.',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: widget.isDark ? Colors.white60 : Colors.black54,
        ),
      ),
    );
  }

  Widget _buildTrendChart(List<_IbadahTrendPoint> trend) {
    final maxCount = widget.santris.isEmpty ? 1 : widget.santris.length;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxCount.toDouble(),
        barTouchData: BarTouchData(
          enabled: !widget.isDesktop,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final point = trend[group.x.toInt()];
              return BarTooltipItem(
                '${_shortDayLabel(point.date)}\n${point.count} santri',
                const TextStyle(color: Colors.white, fontSize: 12),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= trend.length) {
                  return const SizedBox.shrink();
                }
                return Text(
                  _shortDayLabel(trend[index].date),
                  style: TextStyle(
                    fontSize: 10,
                    color: widget.isDark ? Colors.white60 : Colors.black54,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == maxCount || value == maxCount / 2) {
                  return Text(
                    value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: widget.isDark ? Colors.white38 : Colors.black38,
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxCount <= 4 ? 1 : (maxCount / 2),
          getDrawingHorizontalLine:
              (value) => FlLine(
                color: widget.isDark ? Colors.white10 : Colors.grey.shade200,
                strokeWidth: 1,
              ),
        ),
        barGroups:
            trend
                .asMap()
                .entries
                .map(
                  (entry) => BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.count.toDouble(),
                        color: widget.accentColor,
                        width: 16,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                )
                .toList(),
      ),
    );
  }
}

class _IbadahMetric {
  const _IbadahMetric(this.label, this.value, this.icon, this.color);

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _IbadahDateRange {
  const _IbadahDateRange({required this.start, required this.endExclusive});

  final DateTime start;
  final DateTime endExclusive;

  factory _IbadahDateRange.fromPeriod(_IbadahPeriod period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (period) {
      case _IbadahPeriod.today:
        return _IbadahDateRange(
          start: today,
          endExclusive: today.add(const Duration(days: 1)),
        );
      case _IbadahPeriod.sevenDays:
        return _IbadahDateRange(
          start: today.subtract(const Duration(days: 6)),
          endExclusive: today.add(const Duration(days: 1)),
        );
      case _IbadahPeriod.thirtyDays:
        return _IbadahDateRange(
          start: today.subtract(const Duration(days: 29)),
          endExclusive: today.add(const Duration(days: 1)),
        );
      case _IbadahPeriod.month:
        return _IbadahDateRange(
          start: DateTime(today.year, today.month),
          endExclusive: today.add(const Duration(days: 1)),
        );
    }
  }

  bool contains(DateTime date) =>
      !date.isBefore(start) && date.isBefore(endExclusive);
}

class _IbadahSummary {
  const _IbadahSummary({
    required this.filledCount,
    required this.emptyCount,
    required this.tadarusActiveCount,
    required this.followUps,
  });

  final int filledCount;
  final int emptyCount;
  final int tadarusActiveCount;
  final List<_IbadahFollowUpItem> followUps;

  factory _IbadahSummary.fromSantris(
    List<SantriModel> santris,
    _IbadahDateRange range,
  ) {
    var filled = 0;
    var empty = 0;
    var tadarusActive = 0;
    final followUps = <_IbadahFollowUpItem>[];

    for (final santri in santris) {
      final sholatRecords = santri.sholatRecords.where(
        (record) => range.contains(record.date),
      );
      final tadarusLogs = santri.tadarusHistory.where(
        (log) => range.contains(log.date),
      );
      final hasSholat = sholatRecords.isNotEmpty;
      final hasTadarus = tadarusLogs.isNotEmpty;
      final hasAny = hasSholat || hasTadarus;

      if (hasAny) {
        filled++;
      } else {
        empty++;
      }
      if (hasTadarus) tadarusActive++;

      final completedSholat = sholatRecords.fold<int>(
        0,
        (sum, record) => sum + record.completedCount,
      );
      final trackedSholat = sholatRecords.fold<int>(
        0,
        (sum, record) => sum + record.trackedCount,
      );

      if (!hasAny) {
        followUps.add(
          _IbadahFollowUpItem(
            santriName: santri.name,
            reason: 'Belum ada catatan',
            icon: Icons.pending_actions_rounded,
            color: Colors.blueGrey,
          ),
        );
      } else if (!hasSholat || completedSholat < trackedSholat) {
        followUps.add(
          _IbadahFollowUpItem(
            santriName: santri.name,
            reason: 'Catatan sholat belum lengkap',
            icon: Icons.mosque_rounded,
            color: Colors.orangeAccent,
          ),
        );
      } else if (!hasTadarus) {
        followUps.add(
          _IbadahFollowUpItem(
            santriName: santri.name,
            reason: 'Tilawah belum tercatat',
            icon: Icons.menu_book_rounded,
            color: Colors.teal,
          ),
        );
      }
    }

    return _IbadahSummary(
      filledCount: filled,
      emptyCount: empty,
      tadarusActiveCount: tadarusActive,
      followUps: followUps,
    );
  }
}

class _IbadahFollowUpItem {
  const _IbadahFollowUpItem({
    required this.santriName,
    required this.reason,
    required this.icon,
    required this.color,
  });

  final String santriName;
  final String reason;
  final IconData icon;
  final Color color;
}

class _IbadahTrendPoint {
  const _IbadahTrendPoint({required this.date, required this.count});

  final DateTime date;
  final int count;
}

List<_IbadahTrendPoint> _buildSevenDayTrend(List<SantriModel> santris) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return List.generate(7, (index) {
    final date = today.subtract(Duration(days: 6 - index));
    final count =
        santris.where((santri) {
          final hasSholat = santri.sholatRecords.any(
            (record) => record.occursOn(date),
          );
          final hasTadarus = santri.tadarusHistory.any(
            (log) => _occursOn(log.date, date),
          );
          return hasSholat || hasTadarus;
        }).length;
    return _IbadahTrendPoint(date: date, count: count);
  });
}

bool _occursOn(DateTime value, DateTime date) {
  return value.year == date.year &&
      value.month == date.month &&
      value.day == date.day;
}

String _shortDayLabel(DateTime date) {
  const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  return labels[date.weekday - 1];
}

Widget _buildBentoCard({
  required String title,
  required String value,
  required IconData icon,
  required Color color,
  required bool isDark,
  String? subtitle,
  bool isFeatured = false,
  bool compact = false,
  VoidCallback? onTap,
}) {
  final height =
      isFeatured
          ? 200.0
          : compact
          ? 150.0
          : 170.0;

  return GestureDetector(
    onTap: onTap,
    child: SizedBox(
      height: height,
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.all(compact ? 14 : 20),
        enableBlur: true,
        blurSigma: 18,
        useRepaintBoundary: true,
        glassVariant: SolariumGlassVariant.card,
        borderRadius: AdminUiTokens.surfaceRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(compact ? 6 : 10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      AdminUiTokens.compactRadius,
                    ),
                  ),
                  child: Icon(icon, color: color, size: compact ? 16 : 20),
                ),
                const Spacer(),
                if (onTap != null)
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: compact ? 12 : 14,
                    color: isDark ? Colors.white24 : Colors.black26,
                  ),
              ],
            ),
            if (!compact) const Spacer(),
            if (compact) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: adminDisplayTextStyle(
                    isDark: isDark,
                    fontSize:
                        isFeatured
                            ? 46
                            : compact
                            ? 22
                            : 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                    height: 1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 2 : 4),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: compact ? 11 : 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildActionPill({
  required BuildContext context,
  required IconData icon,
  required String label,
  required Color color,
  required bool isDark,
  required VoidCallback onTap,
  String? disabledMessage,
  bool enabled = true,
}) {
  final effectiveColor =
      enabled ? color : (isDark ? Colors.white38 : Colors.black38);
  return GestureDetector(
    onTap:
        enabled
            ? onTap
            : () {
              AppPopup.info(
                context,
                disabledMessage ?? 'Aksi ini sedang nonaktif.',
              );
            },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color:
            isDark
                ? effectiveColor.withValues(alpha: enabled ? 0.08 : 0.04)
                : effectiveColor.withValues(alpha: enabled ? 0.06 : 0.04),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: effectiveColor.withValues(alpha: isDark ? 0.15 : 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: effectiveColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildQueueCard({
  required BuildContext context,
  required ApprovalRequest request,
  required Color color,
  required bool isDark,
  double? width,
}) {
  return SizedBox(
    width: width,
    child: SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      enableBlur: true,
      blurSigma: 18,
      useRepaintBoundary: true,
      glassVariant: SolariumGlassVariant.card,
      borderRadius: AdminUiTokens.surfaceRadius,
      child: InkWell(
        borderRadius: BorderRadius.circular(AdminUiTokens.surfaceRadius),
        onTap:
            () => _showApprovalRequestDetail(
              context: context,
              request: request,
              isDark: isDark,
              accentColor: color,
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: color.withValues(alpha: 0.1),
                  child: Icon(
                    request.type == ApprovalRequestType.registration
                        ? Icons.person_add_alt_1_rounded
                        : Icons.swap_horiz_rounded,
                    size: 17,
                    color: color,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    request.santriName,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                _buildApprovalChip(request.typeLabel, color, isDark),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              request.type == ApprovalRequestType.transfer
                  ? '${request.fromMentorName ?? 'Belum dibina'} -> ${request.toMentorName ?? 'Mentor tujuan'}'
                  : 'Diajukan oleh ${request.requestedByName}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 13,
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
                const SizedBox(width: 5),
                Text(
                  _requestAgeLabel(request.createdAt),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
                ),
                const Spacer(),
                Text(
                  'Tinjau',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 16, color: color),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildQueueSection({
  required BuildContext context,
  required AdminLoaded state,
  required bool isDesktop,
  required Color accentColor,
  required bool isDark,
}) {
  final pending =
      state.approvalRequests
          .where((request) => request.status == ApprovalRequestStatus.pending)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  if (pending.isEmpty) {
    return SolariumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      glassVariant: SolariumGlassVariant.panel,
      enableBlur: false,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: isDark ? 0.12 : 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_rounded,
              size: 19,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada pengajuan menunggu',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Pendaftaran dan transfer mentor akan muncul di sini.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  final preview = pending.take(isDesktop ? 5 : 3).toList();

  if (!isDesktop) {
    return Column(
      children: [
        _buildQueueSummary(pending, accentColor, isDark),
        const SizedBox(height: 10),
        ...preview.map(
          (request) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildQueueCard(
              context: context,
              request: request,
              color: _approvalTypeColor(request, accentColor),
              isDark: isDark,
            ),
          ),
        ),
      ],
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _buildQueueSummary(pending, accentColor, isDark),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 16.0;
          final columns = constraints.maxWidth >= 1080 ? 3 : 2;
          final itemWidth =
              (constraints.maxWidth - ((columns - 1) * spacing)) / columns;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children:
                preview
                    .map(
                      (request) => _buildQueueCard(
                        context: context,
                        request: request,
                        color: _approvalTypeColor(request, accentColor),
                        isDark: isDark,
                        width: itemWidth,
                      ),
                    )
                    .toList(),
          );
        },
      ),
    ],
  );
}

Widget _buildQueueSummary(
  List<ApprovalRequest> pending,
  Color accentColor,
  bool isDark,
) {
  final registrationCount =
      pending
          .where((request) => request.type == ApprovalRequestType.registration)
          .length;
  final transferCount =
      pending
          .where((request) => request.type == ApprovalRequestType.transfer)
          .length;
  final staleCount =
      pending
          .where(
            (request) =>
                DateTime.now().difference(request.createdAt).inHours >= 24,
          )
          .length;

  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _buildApprovalChip('${pending.length} Menunggu', accentColor, isDark),
      _buildApprovalChip('$registrationCount Pendaftaran', accentColor, isDark),
      _buildApprovalChip('$transferCount Transfer', Colors.orange, isDark),
      if (staleCount > 0)
        _buildApprovalChip('$staleCount > 24 jam', Colors.amber, isDark),
    ],
  );
}

Widget _buildApprovalChip(String label, Color color, bool isDark) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: isDark ? 0.14 : 0.1),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: isDark ? 0.2 : 0.16)),
    ),
    child: Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );
}

Color _approvalTypeColor(ApprovalRequest request, Color accentColor) {
  switch (request.type) {
    case ApprovalRequestType.registration:
      return accentColor;
    case ApprovalRequestType.transfer:
      return Colors.orange;
  }
}

String _requestAgeLabel(DateTime createdAt) {
  final diff = DateTime.now().difference(createdAt);
  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  return '${diff.inDays} hari lalu';
}

void _showApprovalQueueSheet({
  required BuildContext context,
  required bool isDark,
  required Color accentColor,
}) {
  String search = '';
  String filter = 'Menunggu';

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.86,
            minChildSize: 0.5,
            maxChildSize: 0.94,
            expand: false,
            builder: (context, scrollController) {
              return SolariumCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                glassVariant: SolariumGlassVariant.modal,
                enableBlur: true,
                blurSigma: 18,
                borderRadius: 28,
                child: BlocBuilder<AdminCubit, AdminState>(
                  builder: (context, state) {
                    final requests =
                        state is AdminLoaded
                            ? _filteredApprovalRequests(
                              state.approvalRequests,
                              search,
                              filter,
                            )
                            : const <ApprovalRequest>[];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Antrean Persetujuan',
                                    style: adminDisplayTextStyle(
                                      isDark: isDark,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tinjau pendaftaran dan transfer mentor.',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isDark
                                              ? Colors.white54
                                              : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged:
                              (value) => setModalState(() => search = value),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Cari santri, mentor, atau pengaju...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: accentColor,
                            ),
                            filled: true,
                            fillColor: AppColors.surfaceControl(isDark),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(
                                color: AppColors.border(isDark),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(
                                color: AppColors.border(isDark),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide(
                                color: accentColor.withValues(alpha: 0.84),
                                width: 1.4,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              const [
                                'Semua',
                                'Menunggu',
                                'Pendaftaran',
                                'Transfer',
                                'Disetujui',
                                'Ditolak',
                              ].map((option) {
                                final selected = filter == option;
                                return ChoiceChip(
                                  label: Text(option),
                                  selected: selected,
                                  onSelected:
                                      (_) =>
                                          setModalState(() => filter = option),
                                  labelStyle: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        selected
                                            ? AppColors.onAccent(accentColor)
                                            : isDark
                                            ? Colors.white70
                                            : Colors.black54,
                                  ),
                                  selectedColor: accentColor,
                                  backgroundColor: AppColors.surfaceControl(
                                    isDark,
                                  ),
                                  side: BorderSide(
                                    color:
                                        selected
                                            ? accentColor
                                            : AppColors.border(isDark),
                                  ),
                                );
                              }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child:
                              requests.isEmpty
                                  ? Center(
                                    child: Text(
                                      'Tidak ada antrean sesuai filter.',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            isDark
                                                ? Colors.white54
                                                : Colors.black45,
                                      ),
                                    ),
                                  )
                                  : ListView.separated(
                                    controller: scrollController,
                                    itemBuilder: (context, index) {
                                      final request = requests[index];
                                      return _buildQueueCard(
                                        context: context,
                                        request: request,
                                        color: _approvalTypeColor(
                                          request,
                                          accentColor,
                                        ),
                                        isDark: isDark,
                                      );
                                    },
                                    separatorBuilder:
                                        (_, __) => const SizedBox(height: 10),
                                    itemCount: requests.length,
                                  ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          );
        },
      );
    },
  );
}

List<ApprovalRequest> _filteredApprovalRequests(
  List<ApprovalRequest> requests,
  String search,
  String filter,
) {
  final query = search.trim().toLowerCase();
  final filtered =
      requests.where((request) {
          final matchesFilter = switch (filter) {
            'Menunggu' => request.status == ApprovalRequestStatus.pending,
            'Pendaftaran' => request.type == ApprovalRequestType.registration,
            'Transfer' => request.type == ApprovalRequestType.transfer,
            'Disetujui' => request.status == ApprovalRequestStatus.approved,
            'Ditolak' => request.status == ApprovalRequestStatus.rejected,
            _ => true,
          };
          if (!matchesFilter) return false;
          if (query.isEmpty) return true;
          final haystack =
              [
                request.santriName,
                request.requestedByName,
                request.fromMentorName,
                request.toMentorName,
                request.santriId,
                request.typeLabel,
                request.statusLabel,
              ].whereType<String>().join(' ').toLowerCase();
          return haystack.contains(query);
        }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return filtered;
}

void _showApprovalRequestDetail({
  required BuildContext context,
  required ApprovalRequest request,
  required bool isDark,
  required Color accentColor,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
        glassVariant: SolariumGlassVariant.modal,
        enableBlur: true,
        blurSigma: 18,
        borderRadius: 28,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildApprovalChip(request.typeLabel, accentColor, isDark),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                request.santriName,
                style: adminDisplayTextStyle(
                  isDark: isDark,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              _buildRequestDetailLine('Status', request.statusLabel, isDark),
              _buildRequestDetailLine(
                'Pengaju',
                request.requestedByName,
                isDark,
              ),
              if (request.targetSurahName != null)
                _buildRequestDetailLine(
                  'Target Hafalan',
                  request.targetSurahName!,
                  isDark,
                ),
              if (request.type == ApprovalRequestType.transfer)
                _buildRequestDetailLine(
                  'Perpindahan',
                  '${request.fromMentorName ?? 'Belum dibina'} -> ${request.toMentorName ?? 'Mentor tujuan'}',
                  isDark,
                ),
              if (request.reason != null)
                _buildRequestDetailLine('Catatan', request.reason!, isDark),
              _buildRequestDetailLine(
                'Masuk',
                _requestAgeLabel(request.createdAt),
                isDark,
              ),
              if (request.type == ApprovalRequestType.registration) ...[
                const SizedBox(height: 12),
                _buildRegistrationPersonaliaPreview(
                  request: request,
                  isDark: isDark,
                  accentColor: accentColor,
                ),
              ],
              const SizedBox(height: 18),
              if (request.isPending)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            () => _processApprovalDecision(
                              context: context,
                              request: request,
                              approve: false,
                            ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('Tolak'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            () => _processApprovalDecision(
                              context: context,
                              request: request,
                              approve: true,
                            ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Setujui'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: AppColors.onAccent(accentColor),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  request.decidedByName == null
                      ? 'Pengajuan ini sudah diproses.'
                      : 'Diproses oleh ${request.decidedByName}.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildRegistrationPersonaliaPreview({
  required ApprovalRequest request,
  required bool isDark,
  required Color accentColor,
}) {
  final p = request.personalia;
  String value(String key) => p[key]?.trim() ?? '';
  String first(List<String> keys) {
    for (final key in keys) {
      final text = value(key);
      if (text.isNotEmpty) return text;
    }
    return 'Belum diisi';
  }

  final genderValue = value('gender');
  final gender =
      genderValue.isEmpty
          ? 'Belum diisi'
          : genderValue == 'P'
          ? 'Perempuan'
          : 'Laki-laki';
  final birthInfo = '${first(['pob'])} / ${first(['dob'])}';
  return SolariumCard(
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.all(12),
    borderRadius: 16,
    glassVariant: SolariumGlassVariant.panel,
    enableBlur: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Data Inti Santri',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 8),
        _buildRequestDetailLine('Jenis Kelamin', gender, isDark),
        _buildRequestDetailLine('Tempat/Tgl Lahir', birthInfo, isDark),
        _buildRequestDetailLine('No. HP', first(['hp', 'phone']), isDark),
        _buildRequestDetailLine(
          'Wali',
          first(['wali', 'guardianName']),
          isDark,
        ),
        _buildRequestDetailLine(
          'Wilayah',
          '${first(['district'])}, ${first(['regency'])}',
          isDark,
        ),
        _buildRequestDetailLine(
          'Alamat',
          first(['address_detail', 'address', 'alamat']),
          isDark,
        ),
        _buildRequestDetailLine('Tahun Masuk', first(['tahunMasuk']), isDark),
      ],
    ),
  );
}

Widget _buildRequestDetailLine(String label, String value, bool isDark) {
  return Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    ),
  );
}

void _processApprovalDecision({
  required BuildContext context,
  required ApprovalRequest request,
  required bool approve,
}) {
  final cubit = context.read<AdminCubit>();
  final success =
      approve
          ? cubit.approveApprovalRequest(request.id)
          : cubit.rejectApprovalRequest(request.id);
  if (!context.mounted) return;
  NotificationCubit? notificationCubit;
  try {
    notificationCubit = context.read<NotificationCubit>();
  } catch (_) {
    notificationCubit = null;
  }
  Navigator.of(context).pop();
  if (success) {
    notificationCubit?.addNotification(
      type:
          request.type == ApprovalRequestType.registration
              ? 'registration'
              : 'assignment',
      title: _approvalActivityTitle(request, approve),
      body: _approvalActivityBody(request, approve),
    );
    SolariumToast.showSuccess(
      context,
      approve ? 'Pengajuan disetujui' : 'Pengajuan ditolak',
      fromTop: true,
    );
  } else {
    SolariumToast.showError(context, 'Pengajuan gagal diproses.');
  }
}

String _approvalActivityTitle(ApprovalRequest request, bool approved) {
  final action = approved ? 'Disetujui' : 'Ditolak';
  switch (request.type) {
    case ApprovalRequestType.registration:
      return 'Pendaftaran Santri $action';
    case ApprovalRequestType.transfer:
      return 'Transfer Mentor $action';
  }
}

String _approvalActivityBody(ApprovalRequest request, bool approved) {
  final status = approved ? 'disetujui' : 'ditolak';
  switch (request.type) {
    case ApprovalRequestType.registration:
      return 'Pengajuan pendaftaran ${request.santriName} $status oleh Admin.';
    case ApprovalRequestType.transfer:
      final from = request.fromMentorName ?? 'mentor sebelumnya';
      final to = request.toMentorName ?? 'mentor tujuan';
      return 'Transfer ${request.santriName} dari $from ke $to $status oleh Admin.';
  }
}
