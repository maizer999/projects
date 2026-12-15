import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Monogram avatar used in member lists. Owner variant uses the brand
/// gradient; member variant uses the warm accent.
class AvatarChip extends StatelessWidget {
  const AvatarChip({
    super.key,
    required this.name,
    this.size = 42,
    this.isOwner = false,
  });

  final String name;
  final double size;
  final bool isOwner;

  String get _initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '؟';
    final first = trimmed.characters.first;
    return first;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final gradient = isOwner
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.primary, c.primaryDark],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.accent, Color.lerp(c.accent, Colors.black, 0.18)!],
          );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
      ),
      child: Text(
        _initial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}
