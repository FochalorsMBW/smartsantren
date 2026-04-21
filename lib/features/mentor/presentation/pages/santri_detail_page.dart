import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_extensions.dart';
import '../widgets/mentor_progress_dialog.dart';
import '../cubit/mentor_cubit.dart';
import '../cubit/mentor_state.dart';
import 'package:smartsantren/features/santri/presentation/pages/all_surah_progress_page.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';

class SantriDetailPage extends StatelessWidget {
  final SantriModel santri;

  const SantriDetailPage({Key? key, required this.santri}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final deepGreen = const Color(0xFF1B5E20);

    return BlocBuilder<AccessCubit, AccessState>(
      builder: (context, access) {
        return BlocBuilder<MentorCubit, MentorState>(
          builder: (context, state) {
            // Find the latest version of this santri from the cubit state
            SantriModel activeSantri = santri;
            if (state is MentorLoaded) {
              activeSantri = state.santriList.firstWhere(
                (s) => s.id == santri.id,
                orElse: () => santri,
              );
            }
            return Scaffold(
              appBar: AppBar(
                title: const Text('Detail Riwayat Santri'),
                titleTextStyle: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                backgroundColor: deepGreen,
                elevation: 0,
                foregroundColor: Colors.white,
                actions: [
                  if (access.mentorCanEditSantri)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Edit Data Santri',
                      onPressed: () =>
                          _showEditPersonaliaDialog(context, activeSantri),
                    ),
                  if (access.mentorCanDeleteSantri)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      tooltip: 'Hapus Santri',
                      onPressed: () =>
                          _confirmDeleteSantri(context, activeSantri),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
              body: DefaultTabController(
                length: 3,
                child: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: deepGreen,
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(32),
                              bottomRight: Radius.circular(32),
                            ),
                          ),
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundImage: NetworkImage(
                                  activeSantri.photoUrl,
                                ),
                                backgroundColor: Colors.white,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                activeSantri.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Santri Binaan',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              const SizedBox(height: 24),
                              if (activeSantri.progressList.isEmpty)
                                const Text(
                                  'Belum ada target surah',
                                  style: TextStyle(color: Colors.white70),
                                )
                              else ...[
                                // 1. Ongoing Surahs (Progress Bars)
                                ...activeSantri.progressList
                                    .where((p) => !p.isCompleted)
                                    .map((
                                  progress,
                                ) {
                                  final percent = (progress.progress * 100)
                                      .toStringAsFixed(0);
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                progress.surahName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  color: Colors.white
                                                      .withOpacity(0.9),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              progress.formattedProgress,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        LayoutBuilder(
                                          builder: (context, constraints) {
                                            return Container(
                                              height: 20,
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.15,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Stack(
                                                children: [
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 500,
                                                    ),
                                                    width:
                                                        constraints.maxWidth *
                                                            progress.progress,
                                                    height: 20,
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors:
                                                            _getProgressColors(
                                                          progress.progress,
                                                        ),
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                    ),
                                                    child: Stack(
                                                      children: [
                                                        // Liquid Gloss Overlay for Progress Bar
                                                        Positioned.fill(
                                                          child: Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          10),
                                                              gradient:
                                                                  LinearGradient(
                                                                begin: Alignment
                                                                    .topCenter,
                                                                end: Alignment
                                                                    .bottomCenter,
                                                                colors: [
                                                                  Colors.white
                                                                      .withValues(
                                                                          alpha:
                                                                              0.35),
                                                                  Colors
                                                                      .transparent,
                                                                  Colors.black
                                                                      .withValues(
                                                                          alpha:
                                                                              0.1),
                                                                ],
                                                                stops: const [
                                                                  0.0,
                                                                  0.45,
                                                                  1.0
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          alignment: Alignment
                                                              .centerRight,
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                                  right: 8),
                                                          child:
                                                              progress.progress >
                                                                      0.15
                                                                  ? Text(
                                                                      '$percent%',
                                                                      style:
                                                                          const TextStyle(
                                                                        fontSize:
                                                                            10,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                        color: Colors
                                                                            .white,
                                                                      ),
                                                                    )
                                                                  : null,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (progress.progress <=
                                                          0.15 &&
                                                      progress.progress > 0)
                                                    Positioned(
                                                      left: (constraints
                                                                  .maxWidth *
                                                              progress
                                                                  .progress) +
                                                          6,
                                                      top: 0,
                                                      bottom: 0,
                                                      child: Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          '$percent%',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                Colors.white70,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }),

                                // Only See More link
                                const SizedBox(height: 16),
                                Center(
                                  child: SolariumCard(
                                    tintColor: Colors.white.withOpacity(0.15),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 20,
                                    ),
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AllSurahProgressPage(
                                            santri: activeSantri,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Selengkapnya...',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverAppBarDelegate(
                          TabBar(
                            labelColor: deepGreen,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: deepGreen,
                            indicatorWeight: 3,
                            tabs: const [
                              Tab(text: 'Hafalan'),
                              Tab(text: 'Tadarus'),
                              Tab(text: 'Sholat'),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    children: [
                      _buildHafalanTab(deepGreen, activeSantri),
                      _buildTadarusTab(deepGreen, activeSantri),
                      _buildSholatTab(deepGreen, activeSantri),
                    ],
                  ),
                ),
              ),
              floatingActionButton: access.mentorCanInputSetoran
                  ? FloatingActionButton.extended(
                      onPressed: () async {
                        final result = await showDialog<Map<String, dynamic>>(
                          context: context,
                          builder: (_) =>
                              MentorProgressDialog(santri: activeSantri),
                        );

                        if (result != null && context.mounted) {
                          context.read<MentorCubit>().updateSantriProgress(
                                activeSantri.id,
                                result,
                              );
                          HapticFeedback.mediumImpact();
                          SolariumToast.showSuccess(
                            context,
                            'Penilaian untuk ${activeSantri.name} berhasil disimpan',
                            fromTop: true,
                          );
                        }
                      },
                      backgroundColor: deepGreen,
                      icon: const Icon(
                        Icons.add_task_rounded,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Input Penilaian',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : null,
            );
          },
        );
      },
    );
  }

  void _showEditPersonaliaDialog(BuildContext context, SantriModel santri) {
    final controllers = {
      'address': TextEditingController(text: santri.personalia['address']),
      'whatsapp': TextEditingController(text: santri.personalia['whatsapp']),
      'expertise': TextEditingController(text: santri.personalia['expertise']),
    };

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Edit Personalia ${santri.name}',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controllers['address'],
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controllers['whatsapp'],
                decoration: const InputDecoration(labelText: 'WhatsApp'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controllers['expertise'],
                decoration: const InputDecoration(labelText: 'Keahlian'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final updated = {
                          'address': controllers['address']?.text ?? '',
                          'whatsapp': controllers['whatsapp']?.text ?? '',
                          'expertise': controllers['expertise']?.text ?? '',
                        };
                        context.read<MentorCubit>().updateSantriPersonalia(
                              santri.id,
                              updated,
                            );
                        Navigator.pop(ctx);
                        AppPopup.success(context, 'Data personalia diperbarui');
                      },
                      child: const Text('Simpan'),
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

  void _confirmDeleteSantri(BuildContext context, SantriModel santri) {
    AppPopup.destructive(
      context,
      title: 'Hapus Santri',
      content: 'Apakah Anda yakin ingin menghapus ${santri.name} dari sistem?',
      onConfirm: () {
        context.read<MentorCubit>().deleteSantri(santri.id);
        Navigator.pop(context);
        AppPopup.success(context, 'Santri berhasil dihapus');
      },
    );
  }

  Widget _buildHafalanTab(Color deepGreen, SantriModel santri) {
    if (santri.history.isEmpty) {
      return const Center(child: Text('Belum ada riwayat setoran'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      itemCount: santri.history.length,
      itemBuilder: (context, index) {
        final log = santri.history[index];
        final assessment = log.assessment;
        final dateStr = '${log.date.day}/${log.date.month}/${log.date.year}';

        return SolariumCard(
          margin: const EdgeInsets.only(bottom: 16),
          borderRadius: 16,
          padding: const EdgeInsets.all(16),
          isLiquid: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: log.type == 'Ziyadah'
                          ? Colors.green.shade50
                          : const Color(0xFFE8F5E9), // Light Green
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.type,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: log.type == 'Ziyadah'
                            ? Colors.green.shade700
                            : const Color(0xFF1B5E20), // Deep Green
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    dateStr,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Text(
                            '${log.surahName}: ${log.startAyat}-${log.endAyat}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        if (log.notes != null && log.notes!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              log.notes ?? '',
                              style: const TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getGradeColor(log.grade).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      log.grade,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getGradeColor(log.grade),
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildAssessmentRow(assessment),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTadarusTab(Color deepGreen, SantriModel santri) {
    if (santri.tadarusHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1B5E20).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.menu_book_rounded,
                size: 56,
                color: const Color(0xFF1B5E20).withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada riwayat tadarus',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai catat tadarus harian santri',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    // Compute stats
    final history = santri.tadarusHistory;
    final totalAyat = history.fold<int>(0, (sum, e) => sum + e.ayat);
    final uniqueDays = history
        .map((e) => '${e.date.year}-${e.date.month}-${e.date.day}')
        .toSet()
        .length;
    final avgPerDay = uniqueDays > 0 ? (totalAyat / uniqueDays).round() : 0;

    // Group by month
    final Map<String, List<TadarusLog>> byMonth = {};
    for (final log in history) {
      final key =
          '${log.date.year}-${log.date.month.toString().padLeft(2, '0')}';
      byMonth.putIfAbsent(key, () => []).add(log);
    }
    final monthKeys = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));

    final monthNames = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return CustomScrollView(
      slivers: [
        // Stats Header
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _buildTadarusStat(
                    'Total Ayat',
                    totalAyat.toString(),
                    Icons.format_list_numbered,
                    const Color(0xFF1B5E20),
                  ),
                  const SizedBox(width: 12),
                  _buildTadarusStat(
                    'Hari Aktif',
                    uniqueDays.toString(),
                    Icons.calendar_today,
                    Colors.teal,
                  ),
                  const SizedBox(width: 12),
                  _buildTadarusStat(
                    'Rata-rata/Hari',
                    avgPerDay.toString(),
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Timeline grouped by month
        ...monthKeys.map((monthKey) {
          final parts = monthKey.split('-');
          final monthIdx = int.parse(parts[1]) - 1;
          final year = parts[0];
          final logs = byMonth[monthKey]!;
          final monthTotal = logs.fold<int>(0, (s, e) => s + e.ayat);

          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${monthNames[monthIdx]} $year',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$monthTotal ayat',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Log cards within month
                  ...logs.map((log) {
                    final dateStr =
                        '${log.date.day} ${monthNames[log.date.month - 1]} ${log.date.year}';
                    return SolariumCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: EdgeInsets.zero,
                      borderRadius: 14,
                      isLiquid: true,
                      tintColor: const Color(0xFF1B5E20).withOpacity(0.04),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade400,
                                Colors.green.shade700,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          log.surahName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          dateStr,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1B5E20).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${log.ayat} ayat',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1B5E20),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
        const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
      ],
    );
  }

  Widget _buildTadarusStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        borderRadius: 16,
        isLiquid: true,
        tintColor: color.withValues(alpha: 0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSholatTab(Color deepGreen, SantriModel santri) {
    if (santri.sholatRecords.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mosque_rounded,
                size: 56,
                color: Colors.purple.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada data sholat',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rekap sholat harian akan muncul di sini',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    // Aggregate stats
    final records = santri.sholatRecords;
    int totalPerfectDays = 0;
    int totalCompletedWaktu = 0;
    int currentStreak = 0;
    bool streakBroken = false;

    for (final r in records) {
      final count = (r.isSubuh ? 1 : 0) +
          (r.isDzuhur ? 1 : 0) +
          (r.isAshar ? 1 : 0) +
          (r.isMaghrib ? 1 : 0) +
          (r.isIsya ? 1 : 0);
      totalCompletedWaktu += count;
      if (count == 5) totalPerfectDays++;
      if (!streakBroken) {
        if (count == 5)
          currentStreak++;
        else
          streakBroken = true;
      }
    }
    final total5 = records.length * 5;
    final percentage =
        total5 > 0 ? (totalCompletedWaktu / total5 * 100).round() : 0;

    return CustomScrollView(
      slivers: [
        // Summary Stats
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildSholatStat(
                        'Hari Sempurna',
                        totalPerfectDays.toString(),
                        Icons.verified_rounded,
                        Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildSholatStat(
                        'Konsistensi',
                        '$percentage%',
                        Icons.auto_graph,
                        Colors.indigo,
                      ),
                      const SizedBox(width: 12),
                      _buildSholatStat(
                        'Streak',
                        '$currentStreak hr',
                        Icons.local_fire_department,
                        Colors.deepOrange,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Consistency bar
                Text(
                  'Tingkat Kepatuhan Sholat',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percentage / 100,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: percentage >= 80
                                ? [
                                    Colors.green.shade400,
                                    Colors.green.shade700,
                                  ]
                                : percentage >= 60
                                    ? [
                                        Colors.orange.shade400,
                                        Colors.orange.shade700,
                                      ]
                                    : [
                                        Colors.red.shade400,
                                        Colors.red.shade700,
                                      ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Rekap Harian',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Daily Records
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final record = records[index];
              final count = (record.isSubuh ? 1 : 0) +
                  (record.isDzuhur ? 1 : 0) +
                  (record.isAshar ? 1 : 0) +
                  (record.isMaghrib ? 1 : 0) +
                  (record.isIsya ? 1 : 0);

              final Color cardColor = count == 5
                  ? Colors.green
                  : count >= 3
                      ? Colors.orange
                      : Colors.red;

              final List<Map<String, dynamic>> waktuList = [
                {
                  'label': 'Subuh',
                  'done': record.isSubuh,
                  'icon': Icons.wb_twilight,
                },
                {
                  'label': 'Dzuhur',
                  'done': record.isDzuhur,
                  'icon': Icons.wb_sunny,
                },
                {
                  'label': 'Ashar',
                  'done': record.isAshar,
                  'icon': Icons.sunny_snowing,
                },
                {
                  'label': 'Maghrib',
                  'done': record.isMaghrib,
                  'icon': Icons.nights_stay_outlined,
                },
                {'label': 'Isya', 'done': record.isIsya, 'icon': Icons.bedtime},
              ];

              return SolariumCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                borderRadius: 18,
                isLiquid: true,
                tintColor: cardColor.withValues(alpha: 0.04),
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cardColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '$count',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: cardColor,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      '${record.date.day}/${record.date.month}/${record.date.year}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      count == 5
                          ? '✅ Lengkap 5 Waktu'
                          : '$count/5 waktu dikerjakan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: cardColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Icon(
                      count == 5
                          ? Icons.workspace_premium_rounded
                          : Icons.expand_more_rounded,
                      color: cardColor,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: waktuList.map((w) {
                                  final done = w['done'] as bool;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: done
                                                ? Colors.green.withOpacity(
                                                    0.15,
                                                  )
                                                : Colors.grey.withOpacity(
                                                    0.08,
                                                  ),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: done
                                                  ? Colors.green
                                                      .withOpacity(0.4)
                                                  : Colors.grey.withOpacity(
                                                      0.2,
                                                    ),
                                            ),
                                          ),
                                          child: Icon(
                                            done
                                                ? Icons.check_rounded
                                                : Icons.close_rounded,
                                            color: done
                                                ? Colors.green
                                                : Colors.grey.shade400,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          w['label'] as String,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: done
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }, childCount: records.length),
          ),
        ),
      ],
    );
  }

  Widget _buildSholatStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        borderRadius: 16,
        isLiquid: true,
        tintColor: color.withValues(alpha: 0.08),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.greenAccent.shade700;
      case 'C':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Widget _buildAssessmentRow(Map<String, int> assessment) {
    if (assessment.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: assessment.entries.map((e) {
        return Column(
          children: [
            Text(
              e.key.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              e.value.toString(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: e.value >= 85
                    ? Colors.green
                    : (e.value >= 70 ? Colors.orange : Colors.red),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  List<Color> _getProgressColors(double progress) {
    if (progress >= 1.0) {
      return [
        Colors.red,
        Colors.orange,
        Colors.yellow,
        Colors.green,
        Colors.blue,
        const Color(0xFF4B0082), // Indigo
        const Color(0xFF9400D3), // Violet
      ];
    }
    if (progress > 0.75) {
      return [Colors.green.shade400, Colors.green.shade700];
    }
    if (progress > 0.5) {
      return [const Color(0xFF4B0082), Colors.indigo.shade400]; // Nila/Indigo
    }
    if (progress > 0.2) {
      return [Colors.yellow.shade400, Colors.yellow.shade700];
    }
    if (progress > 0) {
      return [Colors.red.shade400, Colors.red.shade700];
    }
    return [Colors.grey.shade400, Colors.grey.shade600];
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
