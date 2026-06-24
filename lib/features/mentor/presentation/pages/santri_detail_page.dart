import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/access/access_cubit.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import 'package:smartsantren/core/theme/app_typography.dart';
import 'package:smartsantren/core/widgets/solarium_background.dart';
import 'package:smartsantren/core/widgets/solarium_avatar.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../../admin/presentation/widgets/surah_picker_sheet.dart';
import '../../../admin/presentation/widgets/west_sumatra_regions.dart';
import '../../../auth/data/models/user_model.dart';
import '../../data/models/santri_model.dart';
import '../../domain/entities/santri_personalia_form_data.dart';
import '../../domain/entities/santri_extensions.dart';
import '../widgets/mentor_progress_dialog.dart';
import '../cubit/mentor_cubit.dart';
import '../cubit/mentor_state.dart';
import '../../../notifications/presentation/cubit/notification_cubit.dart';
import 'package:smartsantren/features/santri/presentation/pages/all_surah_progress_page.dart';
import 'package:smartsantren/features/santri/presentation/widgets/santri_sholat_dialog.dart';
import 'package:smartsantren/features/santri/presentation/widgets/santri_tadarus_dialog.dart';
import 'package:smartsantren/core/widgets/solarium_card.dart';

class SantriDetailPage extends StatefulWidget {
  final SantriModel santri;

  const SantriDetailPage({super.key, required this.santri});

  @override
  State<SantriDetailPage> createState() => _SantriDetailPageState();
}

class _SantriDetailPageState extends State<SantriDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = theme.colorScheme.primary;

    return BlocBuilder<AccessCubit, AccessState>(
      builder: (context, access) {
        return BlocBuilder<MentorCubit, MentorState>(
          builder: (context, state) {
            // Find the latest version of this santri from the cubit state
            SantriModel activeSantri = widget.santri;
            if (state is MentorLoaded) {
              activeSantri = state.santriList.firstWhere(
                (s) => s.id == widget.santri.id,
                orElse: () => widget.santri,
              );
            }
            final heroProgress = _selectHeroProgress(activeSantri.progressList);
            return Scaffold(
              backgroundColor: AppColors.scaffoldBackground(isDark),
              extendBody: true,
              appBar: AppBar(
                title: const Text('Detail Santri'),
                titleTextStyle: AppTypography.titleLarge(isDark: isDark),
                backgroundColor: AppColors.glassPanel(isDark),
                elevation: 0,
                scrolledUnderElevation: 0,
                surfaceTintColor: Colors.transparent,
                systemOverlayStyle:
                    isDark
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark,
                foregroundColor: AppColors.textPrimary(isDark),
                iconTheme: IconThemeData(color: AppColors.textPrimary(isDark)),
                actionsIconTheme: IconThemeData(
                  color: AppColors.textPrimary(isDark),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.badge_outlined),
                    tooltip: 'Biodata Santri',
                    onPressed:
                        () => _showBiodataSheet(context, activeSantri, access),
                  ),
                  if (access.mentorCanDeleteSantri)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded),
                      tooltip: 'Opsi lainnya',
                      color: AppColors.glassModal(isDark),
                      onSelected: (value) {
                        if (value == 'delete') {
                          _confirmDeleteSantri(context, activeSantri);
                        }
                      },
                      itemBuilder:
                          (context) => [
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Hapus Santri',
                                    style: AppTypography.bodySmall(
                                      isDark: isDark,
                                    ).copyWith(color: Colors.redAccent),
                                  ),
                                ],
                              ),
                            ),
                          ],
                    )
                  else
                    const SizedBox(width: 8),
                ],
              ),
              body: SolariumBackground(
                showOrbs: true,
                animateGradient: false,
                child: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                          child: SolariumCard(
                            margin: EdgeInsets.zero,
                            padding: const EdgeInsets.all(22),
                            borderRadius: 28,
                            glassVariant: SolariumGlassVariant.card,
                            enableBlur: true,
                            useRepaintBoundary: true,
                            child: Column(
                              children: [
                                SolariumAvatar(
                                  size: 80,
                                  name: activeSantri.name,
                                  photoUrl: activeSantri.photoUrl,
                                  isDark: isDark,
                                  accentColor: accentColor,
                                  role: SolariumAvatarRole.santri,
                                  gender: SolariumAvatarGenderParser.fromValue(
                                    activeSantri.personalia['gender'],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  activeSantri.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.displayLarge(
                                    isDark: isDark,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accentColor.withValues(
                                          alpha: isDark ? 0.18 : 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: accentColor.withValues(
                                            alpha: isDark ? 0.28 : 0.16,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'Santri Binaan',
                                        style: AppTypography.labelMedium(
                                          color: accentColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                if (heroProgress == null)
                                  Text(
                                    'Belum ada target surah',
                                    style: AppTypography.bodySmall(
                                      isDark: isDark,
                                    ),
                                  )
                                else ...[
                                  _buildHeroProgressBar(
                                    heroProgress,
                                    accentColor,
                                    isDark,
                                  ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: SolariumCard(
                                      glassVariant:
                                          SolariumGlassVariant.control,
                                      tintColor: accentColor.withValues(
                                        alpha: isDark ? 0.16 : 0.1,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 20,
                                      ),
                                      margin: EdgeInsets.zero,
                                      borderRadius: 18,
                                      onTap: () {
                                        pushSolariumPage(
                                          context,
                                          AllSurahProgressPage(
                                            santri: activeSantri,
                                          ),
                                        );
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Riwayat',
                                            style: AppTypography.bodyBold(
                                              color: accentColor,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.chevron_right_rounded,
                                            color: accentColor,
                                            size: 18,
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
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverAppBarDelegate(
                          TabBar(
                            controller: _tabController,
                            labelColor: accentColor,
                            unselectedLabelColor: AppColors.textSecondary(
                              isDark,
                            ),
                            indicatorColor: accentColor,
                            indicatorWeight: 3,
                            labelStyle: AppTypography.labelMedium(
                              color: accentColor,
                            ),
                            unselectedLabelStyle: AppTypography.labelMedium(
                              isDark: isDark,
                            ),
                            dividerColor: Colors.transparent,
                            tabs: const [
                              Tab(text: 'Hafalan'),
                              Tab(text: 'Tilawah'),
                              Tab(text: 'Sholat'),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildHafalanTab(accentColor, activeSantri),
                      _buildTadarusTab(accentColor, activeSantri),
                      _buildSholatTab(accentColor, activeSantri),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar:
                  access.mentorCanInputSetoran
                      ? AnimatedBuilder(
                        animation: _tabController,
                        builder: (context, _) {
                          final action = _detailActionForTab(
                            _tabController.index,
                          );
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldBackground(isDark),
                            ),
                            child: SafeArea(
                              top: false,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  12,
                                ),
                                child: SolariumCard(
                                  margin: EdgeInsets.zero,
                                  padding: const EdgeInsets.all(10),
                                  borderRadius: 24,
                                  glassVariant: SolariumGlassVariant.ambient,
                                  enableBlur: true,
                                  child: SizedBox(
                                    height: 54,
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed:
                                          () => _handleDetailAction(
                                            context,
                                            activeSantri,
                                            _tabController.index,
                                          ),
                                      icon: Icon(action.icon),
                                      label: Text(action.label),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor: AppColors.onAccent(
                                          accentColor,
                                        ),
                                        textStyle: AppTypography.labelMedium(
                                          color: AppColors.onAccent(
                                            accentColor,
                                          ),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      )
                      : null,
            );
          },
        );
      },
    );
  }

  _DetailAction _detailActionForTab(int tabIndex) {
    return switch (tabIndex) {
      1 => const _DetailAction(Icons.menu_book_rounded, 'Catat Tilawah'),
      2 => const _DetailAction(Icons.fact_check_rounded, 'Catat Sholat'),
      _ => const _DetailAction(Icons.add_task_rounded, 'Input Setoran'),
    };
  }

  Future<void> _handleDetailAction(
    BuildContext context,
    SantriModel santri,
    int tabIndex,
  ) async {
    if (tabIndex == 1) {
      final result = await showDialog<TadarusLog>(
        context: context,
        builder: (_) => SantriTadarusDialog(santri: santri),
      );
      if (result == null || !context.mounted) return;
      final success = await context.read<MentorCubit>().addTadarusLog(
        santri.id,
        result,
      );
      if (!context.mounted) return;
      if (!success) {
        SolariumToast.showError(
          context,
          'Izin input catatan sedang dinonaktifkan.',
        );
        return;
      }
      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(
        context,
        'Catatan tilawah ${santri.name} berhasil disimpan',
        fromTop: true,
      );
      context.read<NotificationCubit>().addNotification(
        type: 'ibadah',
        title: 'Catatan Tilawah Ditambahkan',
        body:
            '${santri.name} membaca ${result.surahName} sampai ayat ${result.ayat}.',
      );
      return;
    }

    if (tabIndex == 2) {
      final result = await showDialog<SholatRecord>(
        context: context,
        builder: (_) => SantriSholatDialog(santri: santri),
      );
      if (result == null || !context.mounted) return;
      final success = await context.read<MentorCubit>().addSholatRecord(
        santri.id,
        result,
      );
      if (!context.mounted) return;
      if (!success) {
        SolariumToast.showError(
          context,
          'Izin input catatan sedang dinonaktifkan.',
        );
        return;
      }
      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(
        context,
        'Catatan sholat ${santri.name} berhasil disimpan',
        fromTop: true,
      );
      context.read<NotificationCubit>().addNotification(
        type: 'ibadah',
        title: 'Catatan Sholat Ditambahkan',
        body: 'Catatan sholat wajib ${santri.name} diperbarui.',
      );
      return;
    }

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => MentorProgressDialog(santri: santri),
    );

    if (result != null && context.mounted) {
      final success = await context.read<MentorCubit>().updateSantriProgress(
        santri.id,
        result,
      );
      if (!context.mounted) return;
      if (!success) {
        SolariumToast.showError(
          context,
          'Izin input setoran sedang dinonaktifkan.',
        );
        return;
      }
      HapticFeedback.mediumImpact();
      SolariumToast.showSuccess(
        context,
        'Penilaian untuk ${santri.name} berhasil disimpan',
        fromTop: true,
      );
      context.read<NotificationCubit>().addNotification(
        type: 'setoran',
        title: 'Setoran Baru Dicatat',
        body: 'Penilaian hafalan ${santri.name} berhasil disimpan.',
      );
    }
  }

  SurahProgress? _selectHeroProgress(List<SurahProgress> progressList) {
    if (progressList.isEmpty) return null;
    for (final progress in progressList) {
      if (!progress.isCompleted) return progress;
    }
    return progressList.last;
  }

  Widget _buildHeroProgressBar(
    SurahProgress progress,
    Color accentColor,
    bool isDark,
  ) {
    final percent = (progress.progress * 100).toStringAsFixed(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                progress.surahName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyBold(isDark: isDark),
              ),
            ),
            Text(
              progress.formattedProgress,
              style: AppTypography.bodyBold(color: accentColor),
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
                color: accentColor.withValues(alpha: isDark ? 0.14 : 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    width: constraints.maxWidth * progress.progress,
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _getProgressColors(progress.progress),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: 0.35),
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: 0.1),
                                ],
                                stops: const [0.0, 0.45, 1.0],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 8),
                          child:
                              progress.progress > 0.15
                                  ? Text(
                                    '$percent%',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  )
                                  : null,
                        ),
                      ],
                    ),
                  ),
                  if (progress.progress <= 0.15 && progress.progress > 0)
                    Positioned(
                      left: (constraints.maxWidth * progress.progress) + 6,
                      top: 0,
                      bottom: 0,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$percent%',
                          style: AppTypography.labelSmall(isDark: isDark),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  void _showBiodataSheet(
    BuildContext context,
    SantriModel santri,
    AccessState access,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Theme.of(context).colorScheme.primary;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (sheetContext) => DraggableScrollableSheet(
            initialChildSize: 0.78,
            minChildSize: 0.48,
            maxChildSize: 0.94,
            expand: false,
            builder:
                (sheetContext, scrollController) => Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  child: SolariumCard(
                    margin: EdgeInsets.zero,
                    padding: EdgeInsets.zero,
                    borderRadius: 28,
                    glassVariant: SolariumGlassVariant.modal,
                    enableBlur: true,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
                          child: Column(
                            children: [
                              Container(
                                width: 42,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AppColors.textTertiary(
                                    isDark,
                                  ).withValues(alpha: 0.42),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: accentColor.withValues(
                                        alpha: isDark ? 0.18 : 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(
                                      Icons.badge_outlined,
                                      color: accentColor,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Biodata Santri',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.titleMedium(
                                            isDark: isDark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          santri.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.bodySmall(
                                            isDark: isDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (access.mentorCanEditSantri)
                                    TextButton.icon(
                                      onPressed: () {
                                        Navigator.of(sheetContext).pop();
                                        if (!mounted) return;
                                        _showEditPersonaliaDialog(
                                          context,
                                          santri,
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                      label: const Text('Edit'),
                                    ),
                                  IconButton(
                                    tooltip: 'Tutup',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed:
                                        () => Navigator.of(sheetContext).pop(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: AppColors.glassBorderSubtle(isDark),
                        ),
                        Expanded(
                          child: _buildBiodataContent(
                            accentColor,
                            santri,
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  void _showEditPersonaliaDialog(BuildContext context, SantriModel santri) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = Theme.of(context).colorScheme.primary;
    final formKey = GlobalKey<FormState>();
    final p = santri.personalia;
    final fieldDecoration = InputDecoration(
      filled: true,
      fillColor: AppColors.surfaceControl(isDark),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.glassBorderSubtle(isDark)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.glassBorderSubtle(isDark)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: accentColor, width: 1.4),
      ),
      labelStyle: AppTypography.labelMedium(isDark: isDark),
    );
    final hpController = TextEditingController(
      text: _firstValue([p['hp'], p['phone'], p['whatsapp']]),
    );
    final waliController = TextEditingController(
      text: _firstValue([p['wali'], p['guardianName']]),
    );
    final addressDetailController = TextEditingController(
      text: p['address_detail'],
    );
    final tahunMasukController = TextEditingController(text: p['tahunMasuk']);
    final targetController = TextEditingController(text: santri.activeTarget);
    String? selectedRegency = p['regency'];
    String? selectedDistrict = p['district'];

    showDialog(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder: (ctx, setDialogState) {
              final districtOptions = westSumatraDistrictsFor(selectedRegency);
              return Dialog(
                backgroundColor: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    maxHeight: MediaQuery.sizeOf(ctx).height * 0.82,
                  ),
                  child: SolariumCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(20),
                    glassVariant: SolariumGlassVariant.modal,
                    enableBlur: true,
                    child: Form(
                      key: formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Edit Biodata ${santri.name}',
                              textAlign: TextAlign.center,
                              style: AppTypography.titleMedium(isDark: isDark),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: targetController,
                              readOnly: true,
                              onTap: () {
                                showModalBottomSheet<void>(
                                  context: ctx,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder:
                                      (_) => SurahPickerSheet(
                                        initialValue: targetController.text,
                                        onSelected:
                                            (value) => setDialogState(
                                              () =>
                                                  targetController.text = value,
                                            ),
                                        accentColor: accentColor,
                                        isDark: isDark,
                                      ),
                                );
                              },
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Target Hafalan',
                                suffixIcon: Icon(
                                  Icons.arrow_drop_down_circle_outlined,
                                  color: accentColor.withValues(alpha: 0.58),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: hpController,
                              keyboardType: TextInputType.phone,
                              decoration: fieldDecoration.copyWith(
                                labelText: 'No. HP',
                              ),
                              validator: (value) {
                                final phone =
                                    SantriPersonaliaFormData.normalizePhone(
                                      value ?? '',
                                    );
                                if (phone.isEmpty) return null;
                                if (phone.length < 10 || phone.length > 15) {
                                  return 'Nomor HP tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: waliController,
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Nama Wali Santri',
                              ),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              initialValue:
                                  westSumatraRegions.any(
                                        (region) =>
                                            region.name == selectedRegency,
                                      )
                                      ? selectedRegency
                                      : null,
                              isExpanded: true,
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Kabupaten/Kota',
                              ),
                              items:
                                  westSumatraRegions
                                      .map(
                                        (region) => DropdownMenuItem(
                                          value: region.name,
                                          child: Text(
                                            region.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedRegency = value;
                                  selectedDistrict = null;
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<String>(
                              initialValue:
                                  districtOptions.contains(selectedDistrict)
                                      ? selectedDistrict
                                      : null,
                              isExpanded: true,
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Kecamatan',
                              ),
                              items:
                                  districtOptions
                                      .map(
                                        (district) => DropdownMenuItem(
                                          value: district,
                                          child: Text(
                                            district,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                              onChanged:
                                  districtOptions.isEmpty
                                      ? null
                                      : (value) {
                                        setDialogState(
                                          () => selectedDistrict = value,
                                        );
                                      },
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: addressDetailController,
                              maxLines: 2,
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Nagari/Kelurahan & Detail Alamat',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: tahunMasukController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              decoration: fieldDecoration.copyWith(
                                labelText: 'Tahun Masuk',
                              ),
                              validator: (value) {
                                final text = (value ?? '').trim();
                                if (text.isEmpty) return null;
                                final year = int.tryParse(text);
                                final currentYear = DateTime.now().year;
                                if (year == null || year < 1900) {
                                  return 'Tahun tidak valid';
                                }
                                if (year > currentYear) {
                                  return 'Tahun masuk maksimal $currentYear';
                                }
                                return null;
                              },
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
                                    onPressed: () async {
                                      if (!(formKey.currentState?.validate() ??
                                          false)) {
                                        return;
                                      }
                                      final formData = SantriPersonaliaFormData(
                                        gender: p['gender'] ?? 'L',
                                        target: targetController.text,
                                        placeOfBirth: p['pob'] ?? '',
                                        dateOfBirth: p['dob'] ?? '',
                                        phone: hpController.text,
                                        regency: selectedRegency,
                                        district: selectedDistrict,
                                        addressDetail:
                                            addressDetailController.text,
                                        guardianName: waliController.text,
                                        entryYear:
                                            tahunMasukController.text
                                                    .trim()
                                                    .isEmpty
                                                ? p['tahunMasuk'] ??
                                                    DateTime.now().year
                                                        .toString()
                                                : tahunMasukController.text,
                                      );
                                      final success = await context
                                          .read<MentorCubit>()
                                          .updateSantriPersonalia(
                                            santri.id,
                                            formData.toPersonalia(
                                              santriId: santri.id,
                                            ),
                                          );
                                      if (!context.mounted || !ctx.mounted) {
                                        return;
                                      }
                                      if (!success) {
                                        AppPopup.error(
                                          context,
                                          'Izin edit data santri sedang dinonaktifkan.',
                                        );
                                        return;
                                      }
                                      Navigator.pop(ctx);
                                      AppPopup.success(
                                        context,
                                        'Biodata santri diperbarui',
                                      );
                                      context
                                          .read<NotificationCubit>()
                                          .addNotification(
                                            type: 'system',
                                            title: 'Biodata Santri Diperbarui',
                                            body:
                                                'Biodata ${santri.name} diperbarui oleh mentor.',
                                          );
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
                  ),
                ),
              );
            },
          ),
    );
  }

  void _confirmDeleteSantri(BuildContext context, SantriModel santri) {
    AppPopup.destructive(
      context,
      title: 'Hapus Santri',
      content: 'Apakah Anda yakin ingin menghapus ${santri.name} dari sistem?',
      onConfirm: () async {
        final success = await context.read<MentorCubit>().deleteSantri(
          santri.id,
        );
        if (!context.mounted) return;
        if (!success) {
          AppPopup.error(context, 'Izin hapus santri sedang dinonaktifkan.');
          return;
        }
        Navigator.pop(context);
        AppPopup.success(context, 'Santri berhasil dihapus');
        context.read<NotificationCubit>().addNotification(
          type: 'system',
          title: 'Data Santri Dihapus',
          body: '${santri.name} dihapus dari sistem.',
        );
      },
    );
  }

  Widget _buildEmptyTabState({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(24),
          borderRadius: 24,
          glassVariant: SolariumGlassVariant.panel,
          child: Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: isDark ? 0.18 : 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 42, color: accentColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMedium(isDark: isDark),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall(isDark: isDark),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBiodataContent(
    Color accentColor,
    SantriModel santri, {
    ScrollController? controller,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(20, 20, 20, 32),
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final p = santri.personalia;
    final id = _value(p['santriId'], fallback: santri.id);
    final mentorName = _mentorNameFor(santri.mentorId);
    final address =
        _value(p['address']).isNotEmpty
            ? _value(p['address'])
            : _value(p['alamat']);

    return ListView(
      controller: controller,
      padding: padding,
      children: [
        SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(18),
          borderRadius: 22,
          glassVariant: SolariumGlassVariant.panel,
          enableBlur: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBiodataHeader(
                'Identitas Santri',
                Icons.badge_outlined,
                accentColor,
                isDark,
              ),
              const SizedBox(height: 14),
              _buildBiodataLine('ID Santri', id, Icons.tag_rounded, isDark),
              _buildBiodataLine(
                'Jenis Kelamin',
                _genderLabel(p['gender']),
                Icons.wc_rounded,
                isDark,
              ),
              _buildBiodataLine(
                'Tempat Lahir',
                _value(p['pob']),
                Icons.location_on_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Tanggal Lahir',
                _value(p['dob']),
                Icons.calendar_today_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Tahun Masuk',
                _value(p['tahunMasuk']),
                Icons.school_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Target Hafalan',
                santri.activeTarget,
                Icons.flag_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Pembimbing',
                mentorName,
                Icons.supervisor_account_outlined,
                isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(18),
          borderRadius: 22,
          glassVariant: SolariumGlassVariant.panel,
          enableBlur: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBiodataHeader(
                'Kontak & Keluarga',
                Icons.contact_phone_outlined,
                accentColor,
                isDark,
              ),
              const SizedBox(height: 14),
              _buildBiodataLine(
                'No. HP',
                _firstValue([p['hp'], p['phone'], p['whatsapp']]),
                Icons.phone_android_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Wali Santri',
                _firstValue([p['wali'], p['guardianName']]),
                Icons.family_restroom_outlined,
                isDark,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(18),
          borderRadius: 22,
          glassVariant: SolariumGlassVariant.panel,
          enableBlur: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBiodataHeader(
                'Alamat',
                Icons.home_outlined,
                accentColor,
                isDark,
              ),
              const SizedBox(height: 14),
              _buildBiodataLine(
                'Kabupaten/Kota',
                _value(p['regency']),
                Icons.location_city_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Kecamatan',
                _value(p['district']),
                Icons.map_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Detail Alamat',
                _value(p['address_detail']),
                Icons.place_outlined,
                isDark,
              ),
              _buildBiodataLine(
                'Alamat Lengkap',
                address,
                Icons.notes_rounded,
                isDark,
                multiline: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBiodataHeader(
    String title,
    IconData icon,
    Color accentColor,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: isDark ? 0.18 : 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: AppTypography.titleSmall(isDark: isDark)),
        ),
      ],
    );
  }

  Widget _buildBiodataLine(
    String label,
    String value,
    IconData icon,
    bool isDark, {
    bool multiline = false,
  }) {
    final displayValue = value.trim().isEmpty ? 'Belum diisi' : value.trim();
    final empty = value.trim().isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment:
            multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color:
                empty
                    ? AppColors.textTertiary(isDark)
                    : AppColors.textSecondary(isDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelSmall(isDark: isDark)),
                const SizedBox(height: 2),
                Text(
                  displayValue,
                  style:
                      empty
                          ? AppTypography.bodySmall(
                            isDark: isDark,
                          ).copyWith(fontStyle: FontStyle.italic)
                          : AppTypography.bodyBold(isDark: isDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _value(String? value, {String fallback = ''}) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String _firstValue(List<String?> values) {
    for (final value in values) {
      final text = value?.trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  String _genderLabel(String? value) {
    final normalized = SantriPersonaliaFormData.normalizeGender(value ?? '');
    return normalized == 'P' ? 'Perempuan' : 'Laki-laki';
  }

  String _mentorNameFor(String? mentorId) {
    if (mentorId == null || mentorId.trim().isEmpty) return 'Belum dibina';
    final repository = context.read<MentorCubit>().repository;
    for (final user in repository.users) {
      if (user.id == mentorId && user.role == UserRole.mentor) {
        return user.name;
      }
    }
    return 'Mentor tidak ditemukan';
  }

  Widget _buildHafalanTab(Color accentColor, SantriModel santri) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (santri.history.isEmpty) {
      return _buildEmptyTabState(
        icon: Icons.add_task_rounded,
        title: 'Belum ada riwayat setoran',
        subtitle: 'Input setoran pertama akan muncul di halaman ini.',
        accentColor: accentColor,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
      itemCount: santri.history.length,
      itemBuilder: (context, index) {
        final log = santri.history[index];
        final assessment = log.assessment;
        final dateStr = '${log.date.day}/${log.date.month}/${log.date.year}';

        return SolariumCard(
          margin: const EdgeInsets.only(bottom: 16),
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          glassVariant: SolariumGlassVariant.panel,
          enableBlur: false,
          useRepaintBoundary: true,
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
                      color: accentColor.withValues(alpha: isDark ? 0.18 : 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      log.type,
                      style: AppTypography.labelSmall(color: accentColor),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    dateStr,
                    style: AppTypography.labelSmall(isDark: isDark),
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
                        Text(
                          '${log.surahName}: ${log.startAyat}-${log.endAyat}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium(isDark: isDark),
                        ),
                        if (log.notes != null && log.notes!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              log.notes ?? '',
                              style: AppTypography.bodySmall(
                                isDark: isDark,
                              ).copyWith(fontStyle: FontStyle.italic),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getGradeColor(log.grade).withValues(alpha: 0.1),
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
              Divider(height: 24, color: AppColors.divider(isDark)),
              _buildAssessmentRow(assessment),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTadarusTab(Color accentColor, SantriModel santri) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (santri.tadarusHistory.isEmpty) {
      return _buildEmptyTabState(
        icon: Icons.menu_book_rounded,
        title: 'Belum ada riwayat tilawah',
        subtitle: 'Catatan tilawah harian santri akan muncul di sini.',
        accentColor: accentColor,
      );
    }

    // Compute stats
    final history = santri.tadarusHistory;
    final totalAyat = history.fold<int>(0, (sum, e) => sum + e.ayat);
    final uniqueDays =
        history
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
            child: Row(
              children: [
                _buildTadarusStat(
                  'Total Ayat',
                  totalAyat.toString(),
                  Icons.format_list_numbered,
                  accentColor,
                ),
                const SizedBox(width: 8),
                _buildTadarusStat(
                  'Hari Aktif',
                  uniqueDays.toString(),
                  Icons.calendar_today,
                  Colors.teal,
                ),
                const SizedBox(width: 8),
                _buildTadarusStat(
                  'Rata/Hari',
                  avgPerDay.toString(),
                  Icons.trending_up,
                  Colors.orange,
                ),
              ],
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
                          color: accentColor.withValues(
                            alpha: isDark ? 0.18 : 0.1,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${monthNames[monthIdx]} $year',
                          style: AppTypography.labelMedium(color: accentColor),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$monthTotal ayat',
                        style: AppTypography.labelSmall(isDark: isDark),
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
                      borderRadius: 18,
                      glassVariant: SolariumGlassVariant.panel,
                      enableBlur: false,
                      useRepaintBoundary: true,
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
                                accentColor.withValues(alpha: 0.72),
                                accentColor,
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
                            color: AppColors.textPrimary(isDark),
                          ),
                        ),
                        subtitle: Text(
                          dateStr,
                          style: AppTypography.labelSmall(isDark: isDark),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.18 : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${log.ayat} ayat',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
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
        const SliverPadding(padding: EdgeInsets.only(bottom: 110)),
      ],
    );
  }

  Widget _buildTadarusStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        borderRadius: 16,
        glassVariant: SolariumGlassVariant.panel,
        enableBlur: false,
        tintColor: color.withValues(alpha: isDark ? 0.16 : 0.08),
        child: SizedBox(
          height: 82,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall(isDark: isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSholatTab(Color accentColor, SantriModel santri) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final records =
        santri.sholatRecords
            .where(
              (record) => record.trackingType == SholatRecord.trackingTypeWajib,
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    if (records.isEmpty) {
      return _buildEmptyTabState(
        icon: Icons.mosque_rounded,
        title: 'Belum ada catatan sholat wajib',
        subtitle: 'Rekap Subuh hingga Isya akan muncul di sini.',
        accentColor: accentColor,
      );
    }

    // Aggregate stats
    int totalPerfectDays = 0;
    int totalCompletedWaktu = 0;
    int currentStreak = 0;
    bool streakBroken = false;

    for (final r in records) {
      final count =
          (r.isSubuh ? 1 : 0) +
          (r.isDzuhur ? 1 : 0) +
          (r.isAshar ? 1 : 0) +
          (r.isMaghrib ? 1 : 0) +
          (r.isIsya ? 1 : 0);
      totalCompletedWaktu += count;
      if (count == 5) {
        totalPerfectDays++;
      }
      if (!streakBroken) {
        if (count == 5) {
          currentStreak++;
        } else {
          streakBroken = true;
        }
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
                Row(
                  children: [
                    _buildSholatStat(
                      'Sempurna',
                      totalPerfectDays.toString(),
                      Icons.verified_rounded,
                      Colors.green,
                    ),
                    const SizedBox(width: 8),
                    _buildSholatStat(
                      'Konsisten',
                      '$percentage%',
                      Icons.auto_graph,
                      Colors.indigo,
                    ),
                    const SizedBox(width: 8),
                    _buildSholatStat(
                      'Streak',
                      '$currentStreak hr',
                      Icons.local_fire_department,
                      Colors.deepOrange,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Consistency bar
                Text(
                  'Kelengkapan Catatan Sholat',
                  style: AppTypography.bodyBold(isDark: isDark),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceControl(isDark),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percentage / 100,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors:
                                percentage >= 80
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
                  style: AppTypography.titleSmall(isDark: isDark),
                ),
              ],
            ),
          ),
        ),
        // Daily Records
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final record = records[index];
              final count =
                  (record.isSubuh ? 1 : 0) +
                  (record.isDzuhur ? 1 : 0) +
                  (record.isAshar ? 1 : 0) +
                  (record.isMaghrib ? 1 : 0) +
                  (record.isIsya ? 1 : 0);

              final Color cardColor =
                  count == 5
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
                glassVariant: SolariumGlassVariant.panel,
                enableBlur: false,
                useRepaintBoundary: true,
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
                        color: cardColor.withValues(alpha: 0.15),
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
                        color: AppColors.textPrimary(isDark),
                      ),
                    ),
                    subtitle: Text(
                      count == 5 ? 'Lengkap 5 Waktu' : '$count/5 waktu dicatat',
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
                            Divider(
                              height: 1,
                              color: AppColors.divider(isDark),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children:
                                  waktuList.map((w) {
                                    final done = w['done'] as bool;
                                    final color =
                                        done
                                            ? Colors.green
                                            : AppColors.textTertiary(isDark);
                                    return Container(
                                      width: 132,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            done
                                                ? Colors.green.withValues(
                                                  alpha: isDark ? 0.16 : 0.1,
                                                )
                                                : AppColors.surfaceControl(
                                                  isDark,
                                                ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color:
                                              done
                                                  ? Colors.green.withValues(
                                                    alpha: isDark ? 0.38 : 0.24,
                                                  )
                                                  : AppColors.borderSubtle(
                                                    isDark,
                                                  ),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            done
                                                ? Icons.check_circle_rounded
                                                : Icons.radio_button_unchecked,
                                            color: color,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  w['label'] as String,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color:
                                                            AppColors.textPrimary(
                                                              isDark,
                                                            ),
                                                      ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  done
                                                      ? 'Dicatat'
                                                      : 'Belum dicatat',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: color,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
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
        const SliverPadding(padding: EdgeInsets.only(bottom: 110)),
      ],
    );
  }

  Widget _buildSholatStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: SolariumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        borderRadius: 16,
        glassVariant: SolariumGlassVariant.panel,
        enableBlur: false,
        tintColor: color.withValues(alpha: isDark ? 0.16 : 0.08),
        child: SizedBox(
          height: 82,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall(isDark: isDark),
              ),
            ],
          ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children:
          assessment.entries.map((e) {
            return Column(
              children: [
                Text(
                  e.key.toUpperCase(),
                  style: AppTypography.labelSmall(isDark: isDark),
                ),
                const SizedBox(height: 2),
                Text(
                  e.value.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color:
                        e.value >= 85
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

class _DetailAction {
  final IconData icon;
  final String label;

  const _DetailAction(this.icon, this.label);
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.glassPanel(isDark),
        border: Border(
          bottom: BorderSide(color: AppColors.glassBorderSubtle(isDark)),
        ),
      ),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}
