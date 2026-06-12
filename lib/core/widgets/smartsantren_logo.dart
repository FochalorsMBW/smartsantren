import 'package:flutter/material.dart';

class SmartSantrenLogo extends StatelessWidget {
  const SmartSantrenLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.showWordmark = false,
  });

  static const markAsset = 'assets/branding/smartsantren-logo-mark.png';
  static const lockupAsset = 'assets/branding/smartsantren-logo-lockup.png';

  final double? width;
  final double? height;
  final BoxFit fit;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      showWordmark ? lockupAsset : markAsset,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      isAntiAlias: true,
    );
  }
}
