import 'dart:async';

import 'package:flutter/material.dart';

import 'solarium_card.dart';
import 'solarium_destructive_dialog.dart';

class SolariumToast {
  SolariumToast._();

  static void showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2200),
    bool fromTop = false,
  }) {
    _show(
      context,
      message,
      duration: duration,
      fromTop: fromTop,
      backgroundColor: Colors.green.withValues(alpha: 0.94),
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2200),
    bool fromTop = false,
  }) {
    _show(
      context,
      message,
      duration: duration,
      fromTop: fromTop,
      backgroundColor: Colors.black.withValues(alpha: 0.90),
      isSuccess: false,
    );
  }

  static void showError(
    BuildContext context,
    String message, {
    Duration duration = const Duration(milliseconds: 2800),
    bool fromTop = true,
  }) {
    _show(
      context,
      message,
      duration: duration,
      fromTop: fromTop,
      backgroundColor: const Color(0xFFD32F2F).withValues(alpha: 0.94),
      isSuccess: false,
      isError: true,
    );
  }

  static void _show(
    BuildContext context,
    String message, {
    required Duration duration,
    required bool fromTop,
    required Color backgroundColor,
    bool isSuccess = true,
    bool isError = false,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (ctx) {
        final media = MediaQuery.of(ctx);
        final bottomInset = media.viewInsets.bottom;

        return IgnorePointer(
          child: Stack(
            children: [
              Positioned(
                left: 16,
                right: 16,
                bottom:
                    fromTop ? null : (bottomInset > 0 ? bottomInset + 24 : 32),
                top: fromTop ? media.padding.top + 16 : null,
                child: _ToastContent(
                  message: message,
                  backgroundColor: backgroundColor,
                  isSuccess: isSuccess,
                  isError: isError,
                ),
              ),
            ],
          ),
        );
      },
    );

    overlay.insert(entry);
    Timer(duration, () {
      entry.remove();
    });
  }
}

class AppPopup {
  AppPopup._();

  static void success(BuildContext context, String message) {
    SolariumToast.showSuccess(context, message, fromTop: true);
  }

  static void info(BuildContext context, String message) {
    SolariumToast.showInfo(context, message, fromTop: true);
  }

  static void error(BuildContext context, String message) {
    SolariumToast.showError(context, message, fromTop: true);
  }

  static Future<T?> sheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: builder(sheetContext),
        );
      },
    );
  }

  static Future<T?> destructive<T>(
    BuildContext context, {
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    return SolariumDestructiveDialog.show<T>(
      context,
      title: title,
      content: content,
      onConfirm: onConfirm,
    );
  }
}

class _ToastContent extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final bool isSuccess;
  final bool isError;

  const _ToastContent({
    required this.message,
    required this.backgroundColor,
    this.isSuccess = true,
    this.isError = false,
  });

  @override
  State<_ToastContent> createState() => _ToastContentState();
}

class _ToastContentState extends State<_ToastContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offset,
      child: FadeTransition(
        opacity: _opacity,
        child: SolariumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 18,
          tintColor: widget.backgroundColor,
          enableBlur: false,
          shadows: const [],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isError
                    ? Icons.error_outline_rounded
                    : widget.isSuccess
                    ? Icons.check_circle_rounded
                    : Icons.info_outline_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
