import 'package:flutter/material.dart';

import '../utils/color_utils.dart';
import 'amount_text.dart';
import 'category_icon.dart';

/// Shared list row for transactions (dashboard, wallets, transactions,
/// search). Takes display primitives so core stays decoupled from models.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.amount,
    required this.currencyCode,
    required this.isIncome,
    this.iconColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showDivider = false,
  });

  final String icon;
  final String title;
  final double amount;
  final String currencyCode;
  final bool isIncome;
  final String? iconColor;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final parsedColor = iconColor != null
        ? ColorUtils.fromHex(iconColor!)
        : null;

    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          children: [
            CategoryIcon(
              icon: ColorUtils.iconFromName(icon),
              color: iconColor,
              backgroundColor: parsedColor?.withValues(alpha: 0.12),
              size: 46,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
            AmountText(
              // `amount` is stored unsigned; expenses must read as negative
              // so the row shows "−TSh12,000" rather than "+TSh12,000".
              isIncome ? amount : -amount,
              currencyCode: currencyCode,
              showSign: true,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              color: isIncome ? scheme.primary : scheme.error,
            ),
          ],
        ),
      ),
    );

    if (!showDivider) return tile;
    return Column(
      children: [
        tile,
        Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ],
    );
  }
}
