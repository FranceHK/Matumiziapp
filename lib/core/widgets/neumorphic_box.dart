import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Depth direction for a [NeumorphicBox]: extruded out of the background
/// ([raised], used for cards/buttons/icons) or engraved into it ([inset],
/// used for text inputs and selected-track backgrounds).
enum NeumorphicStyle { raised, inset }

/// The building block for Matumizi Leo's soft-UI ("neumorphism") look: a flat
/// surface that reads as extruded or engraved via a paired light/dark shadow
/// instead of a border or a single drop shadow. When [onTap] is set, the box
/// animates from [style] toward [NeumorphicStyle.inset] while pressed —
/// the signature neumorphic "push in" interaction.
class NeumorphicBox extends StatefulWidget {
  const NeumorphicBox({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.borderRadius,
    this.color,
    this.onTap,
    this.style = NeumorphicStyle.raised,
    this.depth = 6,
    this.width,
    this.height,
    this.shape = BoxShape.rectangle,
  });

  final Widget? child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final NeumorphicStyle style;
  final double depth;
  final double? width;
  final double? height;
  final BoxShape shape;

  static const double defaultRadius = 20;

  @override
  State<NeumorphicBox> createState() => _NeumorphicBoxState();
}

class _NeumorphicBoxState extends State<NeumorphicBox> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        widget.color ??
        (isDark ? AppColors.neumorphicBaseDark : AppColors.neumorphicBaseLight);
    final lightShadow = isDark
        ? AppColors.neumorphicLightShadowDark
        : AppColors.neumorphicLightShadowLight;
    final darkShadow = isDark
        ? AppColors.neumorphicDarkShadowDark
        : AppColors.neumorphicDarkShadowLight;

    final effectiveStyle = _pressed ? NeumorphicStyle.inset : widget.style;
    final radius = widget.shape == BoxShape.circle
        ? null
        : BorderRadius.circular(
            widget.borderRadius ?? NeumorphicBox.defaultRadius,
          );

    final isInset = effectiveStyle == NeumorphicStyle.inset;
    final decoration = isInset
        // Recessed fill; the sense of depth comes from the inner shadows
        // painted on top of it (Flutter has no inset boxShadow).
        ? BoxDecoration(
            color: Color.lerp(baseColor, darkShadow, isDark ? 0.16 : 0.05),
            shape: widget.shape,
            borderRadius: radius,
          )
        : BoxDecoration(
            color: baseColor,
            shape: widget.shape,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: darkShadow.withValues(alpha: isDark ? 0.6 : 0.7),
                offset: Offset(widget.depth * 0.55, widget.depth * 0.55),
                blurRadius: widget.depth * 1.7,
              ),
              BoxShadow(
                color: lightShadow.withValues(alpha: isDark ? 0.05 : 0.9),
                offset: Offset(-widget.depth * 0.55, -widget.depth * 0.55),
                blurRadius: widget.depth * 1.7,
              ),
            ],
          );

    Widget? inner = widget.child == null
        ? null
        : Padding(padding: widget.padding, child: widget.child);

    if (isInset) {
      // Painted rather than decorated: an inset needs shadows *inside* the
      // shape, which BoxDecoration cannot express.
      inner = CustomPaint(
        painter: _InsetShadowPainter(
          radius: radius?.topLeft.x ?? 0,
          circle: widget.shape == BoxShape.circle,
          darkShadow: darkShadow.withValues(alpha: isDark ? 0.7 : 0.5),
          lightShadow: lightShadow.withValues(alpha: isDark ? 0.07 : 0.8),
          depth: widget.depth,
        ),
        child: inner ?? const SizedBox.expand(),
      );
    }

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      decoration: decoration,
      child: inner,
    );

    if (widget.onTap == null) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: content,
    );
  }
}

/// Pill-shaped raised button with neumorphic press feedback. Drop-in
/// replacement for [FilledButton]/[ElevatedButton] where a true soft-UI look
/// is wanted (Material's single elevation shadow can't fake the dual
/// highlight/shadow look).
class NeumorphicButton extends StatelessWidget {
  const NeumorphicButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    this.borderRadius = 20,
  });

  /// Icon + label pill, matching `FloatingActionButton.extended`'s call
  /// shape so extended FABs can swap to this mechanically.
  factory NeumorphicButton.extended({
    Key? key,
    required VoidCallback? onPressed,
    required Widget icon,
    required Widget label,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return NeumorphicButton(
      key: key,
      onPressed: onPressed,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [icon, const SizedBox(width: 10), label],
      ),
    );
  }

  final VoidCallback? onPressed;
  final Widget child;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = foregroundColor ?? scheme.onPrimary;

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: NeumorphicBox(
        onTap: onPressed,
        color: backgroundColor ?? scheme.primary,
        padding: padding,
        borderRadius: borderRadius,
        depth: 5,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          child: IconTheme.merge(
            data: IconThemeData(color: fg),
            child: Center(widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

/// Circular raised icon button with neumorphic press feedback. Drop-in
/// replacement for [FloatingActionButton] (same `onPressed`/`child` shape).
class NeumorphicFab extends StatelessWidget {
  const NeumorphicFab({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.backgroundColor,
    this.mini = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final Color? backgroundColor;
  final bool mini;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final diameter = mini ? 44.0 : 56.0;

    Widget button = NeumorphicBox(
      onTap: onPressed,
      color: backgroundColor ?? scheme.primary,
      shape: BoxShape.circle,
      width: diameter,
      height: diameter,
      padding: EdgeInsets.zero,
      depth: 6,
      child: IconTheme.merge(
        data: IconThemeData(color: scheme.onPrimary, size: mini ? 20 : 24),
        child: Center(child: child),
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Draws the two shadows that make a shape read as pressed into the surface.
///
/// Flutter's [BoxShadow] only casts outward, so each inner shadow is built by
/// subtracting the shape (nudged toward the light) from a much larger rect,
/// blurring the result, and clipping it back to the shape — leaving a soft
/// dark band hugging the top-left edge and a bright one on the bottom-right.
class _InsetShadowPainter extends CustomPainter {
  const _InsetShadowPainter({
    required this.radius,
    required this.circle,
    required this.darkShadow,
    required this.lightShadow,
    required this.depth,
  });

  final double radius;
  final bool circle;
  final Color darkShadow;
  final Color lightShadow;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final shape = Path()
      ..addRRect(
        circle
            ? RRect.fromRectXY(bounds, size.shortestSide, size.shortestSide)
            : RRect.fromRectAndRadius(bounds, Radius.circular(radius)),
      );

    canvas.save();
    canvas.clipPath(shape);

    final blur = (depth * 0.7).clamp(3.0, 9.0);
    final shift = (depth * 0.5).clamp(2.0, 6.0);
    final stroke = (depth * 0.9).clamp(3.0, 10.0);

    // A blurred *outline* of the shape, nudged so only one side of it falls
    // inside the clip. Stroking rather than filling keeps the shading on the
    // edge instead of washing over the whole control.
    void band(Offset offset, Color color) {
      canvas.drawPath(
        shape.shift(offset),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    band(Offset(shift, shift), darkShadow);
    band(Offset(-shift, -shift), lightShadow);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetShadowPainter old) =>
      old.radius != radius ||
      old.circle != circle ||
      old.darkShadow != darkShadow ||
      old.lightShadow != lightShadow ||
      old.depth != depth;
}
