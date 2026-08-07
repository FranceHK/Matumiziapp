import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Renders a currency amount with an optional sign and color.
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    super.key,
    required this.currencyCode,
    this.style,
    this.color,
    this.showSign = false,
    this.compact = false,
    this.softWrap = false,
  });

  final double amount;
  final String currencyCode;
  final TextStyle? style;
  final Color? color;
  final bool showSign;
  final bool compact;
  final bool softWrap;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? Theme.of(context).textTheme.titleLarge;
    final effectiveColor = color ?? _defaultColor(context);
    final formatted = compact
        ? Formatters.compactCurrency(amount, currencyCode)
        : (showSign
              ? Formatters.signedCurrency(amount, currencyCode)
              : Formatters.currency(amount, currencyCode));

    return Text(
      formatted,
      softWrap: softWrap,
      maxLines: 1,
      overflow: TextOverflow.fade,
      semanticsLabel: formatted,
      style: textStyle?.copyWith(color: effectiveColor),
    );
  }

  Color _defaultColor(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!showSign) return scheme.onSurface;
    return amount >= 0 ? scheme.primary : scheme.error;
  }
}
