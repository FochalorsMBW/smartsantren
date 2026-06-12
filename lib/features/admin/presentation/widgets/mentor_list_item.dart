import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smartsantren/core/theme/app_colors.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../../core/widgets/solarium_avatar.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_toast.dart';
import '../../../../core/widgets/solarium_destructive_dialog.dart';
import 'admin_common_widgets.dart';

class MentorListItem extends StatelessWidget {
  final UserModel mentor;
  final int santriCount;
  final bool isDark;
  final Color accentColor;
  final bool isCompact;
  final bool useSlidable;
  final Function(Map<String, String>)? onSave;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onTap;
  final String? deleteBlockedReason;

  const MentorListItem({
    super.key,
    required this.mentor,
    required this.santriCount,
    required this.isDark,
    required this.accentColor,
    this.isCompact = false,
    this.useSlidable = true,
    this.onSave,
    this.onDelete,
    this.onEdit,
    this.onTap,
    this.deleteBlockedReason,
  });

  @override
  Widget build(BuildContext context) {
    // 1. Ultimate UX Refinement: Premium Matte Gradients
    final editGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors:
          isDark
              ? [
                accentColor.withValues(alpha: 0.22),
                accentColor.withValues(alpha: 0.1),
              ]
              : [
                accentColor.withValues(alpha: 0.14),
                accentColor.withValues(alpha: 0.06),
              ],
    );
    final editIconColor = accentColor;

    final deleteGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors:
          isDark
              ? [const Color(0xFF3D1C1C), const Color(0xFF2D1414)]
              : [const Color(0xFFFFF1F1), const Color(0xFFFFEBEE)],
    );
    final deleteIconColor = isDark ? Colors.redAccent : Colors.red.shade800;
    final statusColor =
        mentor.personalia['status'] == 'Nonaktif' ? Colors.grey : accentColor;
    final itemBody = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 12 : 16,
        vertical: isCompact ? 8 : 10,
      ),
      child: Row(
        children: [
          Container(
            width: isCompact ? 34 : 42,
            height: isCompact ? 34 : 42,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: SolariumAvatar(
              size: isCompact ? 34 : 42,
              name: mentor.name,
              isDark: isDark,
              accentColor: accentColor,
              role: SolariumAvatarRole.mentor,
              gender: SolariumAvatarGenderParser.fromValue(
                mentor.personalia['gender'],
              ),
            ),
          ),
          SizedBox(width: isCompact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  mentor.name,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: isCompact ? 13 : 15,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  '$_mentorDisplayId - $santriCount Santri',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isCompact ? 10 : 12,
                    color: isDark ? Colors.white38 : Colors.black38,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          isCompact
              ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  mentor.personalia['status'] ?? 'Aktif',
                  style: GoogleFonts.plusJakartaSans(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
              : PulseStatusChip(
                isDark: isDark,
                accentColor: statusColor,
                label: mentor.personalia['status'] ?? 'Aktif',
                onTap: () {
                  final lastSeen =
                      mentor.personalia['last_active'] ?? '10 menit yang lalu';
                  showDialog(
                    context: context,
                    barrierColor: Colors.black.withValues(alpha: 0.8),
                    builder: (context) {
                      return Dialog(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: SolariumCard(
                            padding: const EdgeInsets.all(24),
                            enableBlur: true,
                            blurSigma: 18,
                            glassVariant: SolariumGlassVariant.modal,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.watch_later_outlined,
                                  color: accentColor,
                                  size: 40,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Status Mentor',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color:
                                        isDark ? Colors.white : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Mentor: ${mentor.name}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    color:
                                        isDark
                                            ? Colors.white70
                                            : Colors.black54,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Status: ${mentor.personalia['status'] ?? 'Aktif'}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Terakhir aktif: $lastSeen',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentColor,
                                      foregroundColor:
                                          Theme.of(
                                            context,
                                          ).colorScheme.onPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      'OK',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
          if (!useSlidable) ...[
            const SizedBox(width: 4),
            PopupMenuButton<String>(
              tooltip: 'Aksi mentor',
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.more_vert_rounded,
                size: 20,
                color: AppColors.textTertiary(isDark),
              ),
              color: isDark ? const Color(0xFF1F1F1F) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.border(isDark)),
              ),
              onSelected: (action) {
                if (action == 'edit') {
                  HapticFeedback.selectionClick();
                  onEdit?.call();
                }
                if (action == 'delete') {
                  HapticFeedback.selectionClick();
                  _confirmDelete(context);
                }
              },
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      enabled: onEdit != null,
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            size: 17,
                            color:
                                onEdit == null
                                    ? AppColors.textCaption(isDark)
                                    : accentColor,
                          ),
                          const SizedBox(width: 10),
                          const Text('Edit Mentor'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      enabled: onDelete != null || deleteBlockedReason != null,
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                            color:
                                onDelete == null || deleteBlockedReason != null
                                    ? AppColors.textCaption(isDark)
                                    : Colors.redAccent,
                          ),
                          const SizedBox(width: 10),
                          const Text('Hapus Mentor'),
                        ],
                      ),
                    ),
                  ],
            ),
          ],
        ],
      ),
    );
    final contentBody =
        onTap == null
            ? itemBody
            : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: itemBody,
            );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 0 : 24,
        vertical: isCompact ? 0 : 6,
      ),
      child: SolariumCard(
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        borderRadius: isCompact ? 16 : 20,
        enableBlur: false,
        glassVariant: SolariumGlassVariant.panel,
        useRepaintBoundary: true,
        child: Stack(
          children: [
            if (useSlidable)
              Slidable(
                key: ValueKey('mentor-${mentor.id}'),
                startActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: isCompact ? 0.35 : 0.22,
                  dismissible: DismissiblePane(
                    onDismissed: () {
                      HapticFeedback.lightImpact();
                      onEdit?.call();
                    },
                    closeOnCancel: true,
                    confirmDismiss: () async {
                      HapticFeedback.selectionClick();
                      onEdit?.call();
                      return false;
                    },
                  ),
                  children: [
                    CustomSlidableAction(
                      onPressed: (_) => onEdit?.call(),
                      backgroundColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      child: Builder(
                        builder: (context) {
                          final slidable = Slidable.of(context);
                          return AnimatedBuilder(
                            animation: slidable!.animation,
                            builder: (context, child) {
                              final scale = (slidable.animation.value * 1.5)
                                  .clamp(0.8, 1.1);
                              return Container(
                                width: double.infinity,
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: editGradient,
                                ),
                                child: Center(
                                  child: Transform.scale(
                                    scale: scale,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.edit_rounded,
                                          color: editIconColor,
                                          size: isCompact ? 18 : 22,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Edit',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: editIconColor,
                                            fontSize: isCompact ? 8 : 10,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                endActionPane: ActionPane(
                  motion: const DrawerMotion(),
                  extentRatio: isCompact ? 0.35 : 0.22,
                  dismissible: DismissiblePane(
                    onDismissed: () {
                      HapticFeedback.lightImpact();
                      _confirmDelete(context);
                    },
                    closeOnCancel: true,
                    confirmDismiss: () async {
                      HapticFeedback.selectionClick();
                      _confirmDelete(context);
                      return false;
                    },
                  ),
                  children: [
                    CustomSlidableAction(
                      onPressed: (_) {
                        HapticFeedback.lightImpact();
                        _confirmDelete(context);
                      },
                      backgroundColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      child: Builder(
                        builder: (context) {
                          final slidable = Slidable.of(context);
                          return AnimatedBuilder(
                            animation: slidable!.animation,
                            builder: (context, child) {
                              final scale = (slidable.animation.value.abs() *
                                      1.5)
                                  .clamp(0.8, 1.1);
                              return Container(
                                width: double.infinity,
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: deleteGradient,
                                ),
                                child: Center(
                                  child: Transform.scale(
                                    scale: scale,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          color: deleteIconColor,
                                          size: isCompact ? 18 : 22,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Hapus',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: deleteIconColor,
                                            fontSize: isCompact ? 8 : 10,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                child: contentBody,
              )
            else
              contentBody,
            if (useSlidable && !isCompact) ...[
              Positioned(
                right: 2,
                top: 30,
                bottom: 30,
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: 0.1,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Positioned(
                left: 2,
                top: 30,
                bottom: 30,
                child: Container(
                  width: 2,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: 0.1,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String get _mentorDisplayId {
    final explicitCode = mentor.personalia['mentorCode'];
    if (explicitCode != null && explicitCode.trim().isNotEmpty) {
      return explicitCode.trim();
    }
    if (mentor.id.toUpperCase().startsWith('M')) return mentor.id;
    return 'M${mentor.id.padLeft(3, '0')}';
  }

  void _confirmDelete(BuildContext context) {
    final blockedReason = deleteBlockedReason;
    if (blockedReason != null && blockedReason.trim().isNotEmpty) {
      SolariumToast.showInfo(context, blockedReason, fromTop: true);
      return;
    }

    if (onDelete == null) {
      SolariumToast.showInfo(
        context,
        'Aksi hapus mentor belum tersedia.',
        fromTop: true,
      );
      return;
    }

    SolariumDestructiveDialog.show(
      context,
      title: 'Hapus "${mentor.name}"?',
      content:
          santriCount > 0
              ? 'Mentor ini masih membina $santriCount santri. Jika dilanjutkan, akun mentor dihapus dan santri binaannya masuk ke status Belum Dibina agar bisa ditugaskan ulang.'
              : 'Tindakan ini akan menghapus akun mentor secara permanen. Data santri lain tidak akan ikut terhapus.',
      confirmLabel: santriCount > 0 ? 'Hapus & Lepas' : 'Hapus',
      onConfirm: () {
        onDelete!.call();
        HapticFeedback.mediumImpact();
        SolariumToast.showSuccess(
          context,
          santriCount > 0
              ? 'Mentor dihapus; $santriCount santri menjadi Belum Dibina'
              : 'Mentor telah dihapus',
          fromTop: true,
        );
      },
    );
  }
}
