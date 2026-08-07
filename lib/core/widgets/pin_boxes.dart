import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'neumorphic_box.dart';

/// OTP-style PIN display: one rounded box per digit that fills in as the user
/// types, with the next box highlighted.
///
/// Entered digits are masked with a dot rather than printed — this is an app
/// unlock PIN, so showing it on screen would expose it to anyone nearby.
class PinBoxes extends StatelessWidget {
  const PinBoxes({
    super.key,
    required this.length,
    required this.filledCount,
    this.error = false,
    this.boxSize = 62,
  });

  final int length;
  final int filledCount;
  final bool error;
  final double boxSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: _PinBox(
              size: boxSize,
              filled: i < filledCount,
              active: i == filledCount && !error,
              error: error,
              color: error ? scheme.error : scheme.primary,
            ),
          ),
      ],
    );
  }
}

class _PinBox extends StatelessWidget {
  const _PinBox({
    required this.size,
    required this.filled,
    required this.active,
    required this.error,
    required this.color,
  });

  final double size;
  final bool filled;
  final bool active;
  final bool error;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: filled ? 1 : 0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      builder: (context, t, _) {
        // The whole box gives a small pop as its digit lands, so typing feels
        // physical rather than just a dot appearing.
        final pop = 1 + 0.08 * math.sin(t * math.pi);
        return Transform.scale(
          scale: pop,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Empty boxes stay recessed; filled ones lift out.
                NeumorphicBox(
                  style: filled
                      ? NeumorphicStyle.raised
                      : NeumorphicStyle.inset,
                  borderRadius: 18,
                  depth: 4,
                  width: size,
                  height: size,
                  padding: EdgeInsets.zero,
                  child: const SizedBox.shrink(),
                ),
                if (active) ...[
                  // Highlight ring on the box waiting for the next digit.
                  IgnorePointer(
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: color, width: 2),
                      ),
                    ),
                  ),
                  _BlinkingCursor(color: color, height: size * 0.42),
                ],
                // Masked digit.
                Transform.scale(
                  // The overshoot is wanted here — it is what makes the dot
                  // pop — but Opacity below rejects anything outside 0..1.
                  scale: 0.4 + 0.6 * t,
                  child: Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.45),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Text-caret style blink inside the box awaiting the next digit.
class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor({required this.color, required this.height});

  final Color color;
  final double height;

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: FadeTransition(
        opacity: _controller.drive(Tween(begin: 1.0, end: 0.0)),
        child: Container(
          width: 2,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ),
    );
  }
}
