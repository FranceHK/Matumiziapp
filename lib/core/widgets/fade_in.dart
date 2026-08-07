import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Fade + slide entrance for list items and section content.
class FadeIn extends StatelessWidget {
  const FadeIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.12),
    this.duration = AppConstants.medium,
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: AppConstants.easeOut,
      builder: (context, value, childWidget) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: offset * (1 - value),
          child: childWidget,
        ),
      ),
      child: child,
    );
  }
}

/// Subtle press-scale micro-interaction wrapper.
class ScaleTap extends StatefulWidget {
  const ScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool enabled;

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled ? widget.onTap : null,
      onTapDown: widget.enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: widget.enabled
          ? () => setState(() => _pressed = false)
          : null,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: AppConstants.fast,
        curve: AppConstants.easeOut,
        child: widget.child,
      ),
    );
    return child;
  }
}

/// Hero-style avatar used on wallet/goal cards.
class HeroAvatar extends StatelessWidget {
  const HeroAvatar({super.key, required this.child, this.heroTag});

  final Widget child;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    if (heroTag == null) return child;
    return Hero(tag: heroTag!, child: child);
  }
}
