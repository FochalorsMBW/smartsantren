import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartsantren/core/settings/settings_cubit.dart';
import 'package:smartsantren/core/widgets/solarium_route.dart';

import '../cubit/notification_cubit.dart';
import '../cubit/notification_state.dart';
import '../pages/notification_center_page.dart';
import 'notification_panel.dart';

class NotificationButton extends StatefulWidget {
  final Color? foregroundColor;
  final String tooltip;

  const NotificationButton({
    super.key,
    this.foregroundColor,
    this.tooltip = 'Notifikasi',
  });

  @override
  State<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<NotificationButton> {
  final OverlayPortalController _overlayController = OverlayPortalController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final notificationsEnabled = _notificationsEnabled(context);
    final activeIconColor =
        widget.foregroundColor ??
        IconTheme.of(context).color ??
        theme.colorScheme.onSurface.withValues(alpha: 0.82);
    final iconColor =
        notificationsEnabled
            ? activeIconColor
            : theme.colorScheme.onSurface.withValues(alpha: 0.38);
    final badgeColor = theme.colorScheme.error;

    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final unread =
            notificationsEnabled && state is NotificationLoaded
                ? state.unreadCount
                : 0;

        return OverlayPortal(
          controller: _overlayController,
          overlayChildBuilder: (BuildContext context) {
            return Positioned(
              top: kToolbarHeight + MediaQuery.of(context).padding.top + 8,
              right: 16,
              child: Material(
                color: Colors.transparent,
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: NotificationPanel(
                  onOpenAll: () {
                    _overlayController.hide();
                    _openActivityCenter(context);
                  },
                ),
              ),
            );
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                tooltip:
                    notificationsEnabled
                        ? widget.tooltip
                        : 'Notifikasi aktivitas nonaktif',
                icon: Icon(
                  notificationsEnabled
                      ? Icons.notifications_outlined
                      : Icons.notifications_off_outlined,
                  color: iconColor,
                ),
                onPressed: () => _openNotifications(context),
              ),
              if (unread > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        unread > 9 ? '9+' : '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  bool _notificationsEnabled(BuildContext context) {
    try {
      return context.watch<SettingsCubit>().state.notificationsEnabled;
    } catch (_) {
      return true;
    }
  }

  void _openNotifications(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 700) {
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black.withValues(alpha: 0.46),
        builder: (sheetContext) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: NotificationPanel(
                  onOpenAll: () {
                    Navigator.of(sheetContext).pop();
                    Future<void>.microtask(() {
                      if (!context.mounted) return;
                      _openActivityCenter(context);
                    });
                  },
                ),
              ),
            ),
          );
        },
      );
      return;
    }

    _overlayController.toggle();
  }

  void _openActivityCenter(BuildContext context) {
    pushSolariumPage(context, const NotificationCenterPage());
  }
}
