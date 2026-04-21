import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_debounce/easy_debounce.dart';

class SolariumSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final Duration debounceDuration;

  const SolariumSearchBar({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.controller,
    this.debounceDuration = const Duration(milliseconds: 400),
  });

  @override
  State<SolariumSearchBar> createState() => _SolariumSearchBarState();
}

class _SolariumSearchBarState extends State<SolariumSearchBar> {
  late TextEditingController _controller;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    // Cancel any active debounce
    EasyDebounce.cancel('solarium-search-$hashCode');
    super.dispose();
  }

  void _handleChange(String value) {
    if (!_isTyping) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _isTyping = true);
      });
    }
    EasyDebounce.debounce(
      'solarium-search-$hashCode',
      widget.debounceDuration,
      () {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _isTyping = false);
              widget.onChanged(value);
            }
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.greenAccent : const Color(0xFF1B5E20);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade300,
        ),
        boxShadow:
            isDark
                ? []
                : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: _handleChange,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: isDark ? Colors.white : Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: GoogleFonts.plusJakartaSans(
            color: isDark ? Colors.white38 : Colors.black38,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color:
                _isTyping
                    ? primaryColor
                    : (isDark ? Colors.white54 : Colors.grey),
          ),
          suffixIcon:
              _isTyping
                  ? Container(
                    width: 20,
                    height: 20,
                    padding: const EdgeInsets.all(12),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  )
                  : (_controller.text.isNotEmpty
                      ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: isDark ? Colors.white54 : Colors.grey,
                        ),
                        onPressed: () {
                          _controller.clear();
                          _handleChange('');
                        },
                      )
                      : null),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
