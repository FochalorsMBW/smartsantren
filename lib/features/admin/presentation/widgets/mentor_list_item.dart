import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../../core/widgets/solarium_card.dart';
import '../../../../core/widgets/solarium_toast.dart';
import 'admin_common_widgets.dart';

class MentorListItem extends StatelessWidget {
  final UserModel mentor;
  final int santriCount;
  final bool isDark;
  final Color accentColor;
  final bool isCompact;
  final Function(Map<String, String>)? onSave;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const MentorListItem({
    super.key,
    required this.mentor,
    required this.santriCount,
    required this.isDark,
    required this.accentColor,
    this.isCompact = false,
    this.onSave,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final initials =
        mentor.name.isNotEmpty
            ? mentor.name
                .split(' ')
                .take(2)
                .map((e) => e[0])
                .join()
                .toUpperCase()
            : '?';

    // 1. Ultimate UX Refinement: Premium Matte Gradients
    final editGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors:
          isDark
              ? [const Color(0xFF1A3A34), const Color(0xFF0F2622)]
              : [const Color(0xFFF1F8E9), const Color(0xFFE8F5E9)],
    );
    final editIconColor = isDark ? Colors.greenAccent : Colors.green.shade800;

    final deleteGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors:
          isDark
              ? [const Color(0xFF3D1C1C), const Color(0xFF2D1414)]
              : [const Color(0xFFFFF1F1), const Color(0xFFFFEBEE)],
    );
    final deleteIconColor = isDark ? Colors.redAccent : Colors.red.shade800;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 0 : 24,
        vertical: isCompact ? 0 : 6,
      ),
      child: SolariumCard(
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        borderRadius: isCompact ? 16 : 20,
        enableBlur: true,
        child: Stack(
          children: [
            Slidable(
              key: ValueKey('mentor-${mentor.id}'),
              // Start action (Edit)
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
                        // 2. Ultimate UX Refinement: Dynamic Scaling Icons
                        final slidable = Slidable.of(context);
                        return AnimatedBuilder(
                          animation: slidable!.animation,
                          builder: (context, child) {
                            final scale = (slidable.animation.value * 1.5)
                                .clamp(0.8, 1.1);
                            return Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(gradient: editGradient),
                              child: Center(
                                child: Transform.scale(
                                  scale: scale,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
              // End action (Delete)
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
                            final scale = (slidable.animation.value.abs() * 1.5)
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
                                    mainAxisAlignment: MainAxisAlignment.center,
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
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isCompact ? 12 : 16,
                  vertical: isCompact ? 10 : 12,
                ),
                child: Row(
                  children: [
                    // Avatar with initials
                    Container(
                      width: isCompact ? 36 : 44,
                      height: isCompact ? 36 : 44,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: GoogleFonts.plusJakartaSans(
                            color: accentColor,
                            fontWeight: FontWeight.w800,
                            fontSize: isCompact ? 12 : 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: isCompact ? 10 : 14),
                    // Name and Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            mentor.name,
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w800,
                              fontSize: isCompact ? 13 : 16,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$santriCount Santri',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isCompact ? 10 : 12,
                              color: isDark ? Colors.white38 : Colors.black38,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Status Badge is more minimal in compact mode
                    isCompact
                        ? Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.greenAccent,
                            shape: BoxShape.circle,
                          ),
                        )
                        : PulseStatusChip(isDark: isDark),
                  ],
                ),
              ),
            ),
            // 3. Ultimate UX Refinement: Swipe Handle Cue
            if (!isCompact) ...[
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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Hapus "${mentor.name}"?'),
            content: const Text(
              'Tindakan ini akan menghapus akun mentor secara permanen.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  onDelete?.call();
                  HapticFeedback.mediumImpact();
                  SolariumToast.showSuccess(
                    context,
                    'Mentor telah dihapus',
                    fromTop: true,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
  }
}
