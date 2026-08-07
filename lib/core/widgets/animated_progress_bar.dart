import 'package:flutter/material.dart';

/// Animated linear progress bar with a label showing the percentage.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 10,
    this.duration = const Duration(milliseconds: 700),
  });

  /// 0.0 - 1.0 (values above 1 clamp at 100%).
  final double value;
  final Color? color;
  final double height;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          backgroundColor: scheme.surfaceContainerHighest,
          color: color ?? (value > 1 ? scheme.error : scheme.primary),
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}
