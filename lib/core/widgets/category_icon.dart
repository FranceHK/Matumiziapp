import 'package:flutter/material.dart';

import '../utils/color_utils.dart';

/// Round icon avatar tinted with a category/wallet color.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.icon,
    this.color,
    this.size = 44,
    this.backgroundColor,
    this.iconSize,
  });

  final IconData icon;
  final String? color;
  final double size;
  final Color? backgroundColor;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final parsed = color != null ? ColorUtils.fromHex(color!) : null;
    final tint = parsed ?? Theme.of(context).colorScheme.primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: iconSize ?? size * 0.5, color: tint),
    );
  }
}
