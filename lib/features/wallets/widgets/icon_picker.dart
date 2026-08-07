import 'package:flutter/material.dart';

import '../../../core/utils/color_utils.dart';

/// Icon name pool shared across wallets, categories and goals.
const List<String> kPresetIcons = [
  'account_balance_wallet',
  'cash',
  'credit_card',
  'savings',
  'account_balance',
  'phone_android',
  'business',
  'wallet',
  'restaurant',
  'shopping_cart',
  'directions_bus',
  'bolt',
  'home',
  'medical_services',
  'shopping_bag',
  'movie',
  'school',
  'flight',
  'spa',
  'shield',
  'receipt_long',
  'trending_up',
  'redeem',
  'pets',
  'fitness_center',
  'laptop',
  'car',
  'beach_access',
  'house',
  'paint',
  'work',
  'celebration',
  'flag',
  'star',
  'more_horiz',
];

/// Grid of selectable icons.
class IconPicker extends StatelessWidget {
  const IconPicker({
    super.key,
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final String selected;
  final String color;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = ColorUtils.fromHex(color);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final name in kPresetIcons)
          GestureDetector(
            onTap: () => onSelected(name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected == name
                    ? tint.withValues(alpha: 0.18)
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
                border: selected == name
                    ? Border.all(color: tint, width: 2)
                    : null,
              ),
              child: Icon(
                ColorUtils.iconFromName(name),
                color: selected == name ? tint : scheme.onSurfaceVariant,
                size: 24,
              ),
            ),
          ),
      ],
    );
  }
}
