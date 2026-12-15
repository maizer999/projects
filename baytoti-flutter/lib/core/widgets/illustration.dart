import 'package:flutter/material.dart';

/// Thin wrapper around Image.asset for 3D illustrations: enforces a
/// semantic label for accessibility, handles height constraints, and
/// clips the transparent matte into a soft rounded rectangle to match
/// the clay aesthetic.
class Illustration extends StatelessWidget {
  const Illustration({
    super.key,
    required this.asset,
    required this.semanticLabel,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
  });

  final String asset;
  final String semanticLabel;
  final double? height;
  final double? width;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      width: width,
      fit: fit,
      semanticLabel: semanticLabel,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// Illustration asset paths. Keep paths in one place so renames propagate.
class AppIllustrations {
  const AppIllustrations._();

  static const String sharingHero =
      'assets/illustrations/sharing_hero.png';
  static const String key3d = 'assets/illustrations/key_3d.png';
  static const String success3d = 'assets/illustrations/success_3d.png';
  static const String appMark3d = 'assets/illustrations/app_mark_3d.png';
}
