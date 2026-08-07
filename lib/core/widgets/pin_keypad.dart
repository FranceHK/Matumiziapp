import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'neumorphic_box.dart';

/// Neumorphic numeric keypad shared by every PIN screen.
///
/// Rounded-square keys in a 3×4 grid: 1–9, then an optional fingerprint key,
/// 0, and backspace. Key size is derived from the available width so the pad
/// never overflows on a narrow phone.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.onBiometric,
    this.maxWidth = 320,
    this.gap = 14,
  });

  final void Function(int digit) onDigit;
  final VoidCallback onDelete;

  /// When null the bottom-left slot is left empty.
  final VoidCallback? onBiometric;

  final double maxWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, maxWidth);
        final keyWidth = (width - gap * 2) / 3;
        final keyHeight = keyWidth * 0.86;

        Widget key(Widget child, VoidCallback? onTap) => _PinKey(
          width: keyWidth,
          height: keyHeight,
          onTap: onTap,
          child: child,
        );

        Widget digit(int value) => key(
          Text(
            '$value',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 30,
            ),
          ),
          () => onDigit(value),
        );

        Widget row(List<Widget> children) => Padding(
          padding: EdgeInsets.only(bottom: gap),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                children[i],
              ],
            ],
          ),
        );

        final scheme = Theme.of(context).colorScheme;
        return SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row([digit(1), digit(2), digit(3)]),
              row([digit(4), digit(5), digit(6)]),
              row([digit(7), digit(8), digit(9)]),
              row([
                if (onBiometric != null)
                  key(
                    Icon(
                      Icons.fingerprint_rounded,
                      size: 30,
                      color: scheme.primary,
                    ),
                    onBiometric,
                  )
                else
                  SizedBox(width: keyWidth, height: keyHeight),
                digit(0),
                key(
                  Icon(
                    Icons.backspace_outlined,
                    size: 26,
                    color: scheme.onSurfaceVariant,
                  ),
                  onDelete,
                ),
              ]),
            ],
          ),
        );
      },
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.width,
    required this.height,
    required this.child,
    required this.onTap,
  });

  final double width;
  final double height;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return SizedBox(width: width, height: height);
    return NeumorphicBox(
      onTap: onTap,
      width: width,
      height: height,
      borderRadius: 22,
      depth: 6,
      padding: EdgeInsets.zero,
      child: Center(child: child),
    );
  }
}
