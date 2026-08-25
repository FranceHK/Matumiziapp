import 'package:flutter/material.dart';

import 'neumorphic_box.dart';

/// Themed, raised neumorphic surface. The default look for all Matumizi Leo
/// cards/panels.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.borderRadius,
    this.color,
    this.margin,
    this.elevation,
  });

  final Widget? child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double? borderRadius;
  final Color? color;
  final EdgeInsetsGeometry? margin;

  /// Unused — kept so existing call sites that pass an explicit elevation
  /// (a holdover from the Material `Card` look) don't need to change.
  final double? elevation;

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      color: color,
      onTap: onTap,
      child: child,
    );
  }
}
