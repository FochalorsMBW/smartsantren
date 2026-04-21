import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../mentor/data/models/santri_model.dart';
import '../../../../core/widgets/solarium_card.dart';
import 'admin_common_widgets.dart';

class SantriListItem extends StatelessWidget {
  final SantriModel santri;
  final bool isDark;
  final Color accentColor;
  final bool isCompact;
  final bool showAvatar;
  final String? highlightQuery;
  final bool useSlidable;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const SantriListItem({
    super.key,
    required this.santri,
    required this.isDark,
    required this.accentColor,
    this.isCompact = false,
    this.showAvatar = true,
    this.highlightQuery,
    this.useSlidable = true,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        onTap: onTap,
        child: Stack(
          children: [
            (useSlidable
                    ? Slidable(
              key: ValueKey(santri.id),
              // Start action (Edit)
              startActionPane: ActionPane(
                motion: const DrawerMotion(),
                extentRatio: isCompact ? 0.35 : 0.22,
                dismissible: DismissiblePane(
                  onDismissed: () {
                    HapticFeedback.lightImpact();
                    onEdit();
                  },
                  closeOnCancel: true,
                  confirmDismiss: () async {
                    HapticFeedback.selectionClick();
                    onEdit();
                    return false;
                  },
                ),
                children: [
                  CustomSlidableAction(
                    onPressed: (_) {
                      HapticFeedback.lightImpact();
                      onEdit();
                    },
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
                    onDelete();
                  },
                  closeOnCancel: true,
                  confirmDismiss: () async {
                    HapticFeedback.selectionClick();
                    onDelete();
                    return false;
                  },
                ),
                children: [
                  CustomSlidableAction(
                    onPressed: (_) {
                      HapticFeedback.lightImpact();
                      onDelete();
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
                  horizontal: isCompact ? 8 : 16,
                  vertical: isCompact ? 4 : 12,
                ),
                child: Row(
                  children: [
                    if (showAvatar && !isCompact) ...[
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: accentColor.withValues(alpha: 0.1),
                        backgroundImage:
                            santri.photoUrl.isNotEmpty
                                ? NetworkImage(santri.photoUrl)
                                : null,
                        child:
                            santri.photoUrl.isEmpty
                                ? Icon(Icons.person, size: 20, color: accentColor)
                                : null,
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SantriNameHighlight(
                            name: santri.name,
                            isDark: isDark,
                            isCompact: isCompact,
                            accentColor: accentColor,
                            query: highlightQuery,
                          ),
                          Text(
                            santri.id,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: isCompact ? 8 : 11,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isCompact)
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      PulseStatusChip(isDark: isDark),
                  ],
                ),
              ),
            )
                    : Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 8 : 16,
                          vertical: isCompact ? 4 : 12,
                        ),
                        child: Row(
                          children: [
                            if (showAvatar && !isCompact) ...[
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: accentColor.withValues(alpha: 0.1),
                                backgroundImage:
                                    santri.photoUrl.isNotEmpty
                                        ? NetworkImage(santri.photoUrl)
                                        : null,
                                child:
                                    santri.photoUrl.isEmpty
                                        ? Icon(Icons.person, size: 20, color: accentColor)
                                        : null,
                              ),
                              const SizedBox(width: 14),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _SantriNameHighlight(
                                    name: santri.name,
                                    isDark: isDark,
                                    isCompact: isCompact,
                                    accentColor: accentColor,
                                    query: highlightQuery,
                                  ),
                                  Text(
                                    santri.id,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: isCompact ? 8 : 11,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white38 : Colors.black38,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isCompact)
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  color: Colors.greenAccent,
                                  shape: BoxShape.circle,
                                ),
                              )
                            else
                              PulseStatusChip(isDark: isDark),
                          ],
                        ),
                      )),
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
}

class _SantriNameHighlight extends StatelessWidget {
  final String name;
  final String? query;
  final bool isDark;
  final bool isCompact;
  final Color accentColor;

  const _SantriNameHighlight({
    required this.name,
    required this.isDark,
    required this.isCompact,
    required this.accentColor,
    this.query,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.plusJakartaSans(
      fontSize: isCompact ? 13 : 14,
      fontWeight: FontWeight.w800,
      color: isDark ? Colors.white : Colors.black87,
    );

    final q = query?.trim();
    if (q == null || q.isEmpty) {
      return Text(
        name,
        style: baseStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final lowerName = name.toLowerCase();
    final lowerQuery = q.toLowerCase();
    final matchIndex = lowerName.indexOf(lowerQuery);

    if (matchIndex == -1) {
      return Text(
        name,
        style: baseStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final matchEnd = matchIndex + lowerQuery.length;

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: baseStyle,
        children: [
          if (matchIndex > 0)
            TextSpan(text: name.substring(0, matchIndex)),
          TextSpan(
            text: name.substring(matchIndex, matchEnd),
            style: baseStyle.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (matchEnd < name.length)
            TextSpan(text: name.substring(matchEnd)),
        ],
      ),
    );
  }
}
