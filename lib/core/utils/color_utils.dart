import 'package:flutter/material.dart';

/// Color helpers shared across the app.
abstract final class ColorUtils {
  /// Parses `#RRGGBB` or `#RRGGBBAA` into a [Color].
  static Color fromHex(String hex) {
    var value = hex.replaceFirst('#', '');
    if (value.length == 6) value = 'FF$value';
    return Color(int.parse('0x$value'));
  }

  /// Material icon glyph name -> [IconData]. Falls back to [Icons.category].
  static IconData iconFromName(String? name) {
    if (name == null || name.isEmpty) return Icons.category;
    final candidate = _iconLookup[name];
    if (candidate != null) return candidate;
    return Icons.category;
  }
}

// Lookup table for common icon names used in category/wallet metadata.
const Map<String, IconData> _iconLookup = <String, IconData>{
  'category': Icons.category,
  'restaurant': Icons.restaurant,
  'shopping_cart': Icons.shopping_cart,
  'directions_bus': Icons.directions_bus,
  'bolt': Icons.bolt,
  'home': Icons.home,
  'medical_services': Icons.medical_services,
  'shopping_bag': Icons.shopping_bag,
  'movie': Icons.movie,
  'school': Icons.school,
  'flight': Icons.flight,
  'spa': Icons.spa,
  'shield': Icons.shield,
  'receipt_long': Icons.receipt_long,
  'more_horiz': Icons.more_horiz,
  'payments': Icons.payments,
  'storefront': Icons.storefront,
  'trending_up': Icons.trending_up,
  'redeem': Icons.redeem,
  'undo': Icons.undo,
  'savings': Icons.savings,
  'attach_money': Icons.attach_money,
  'flag': Icons.flag,
  'account_balance_wallet': Icons.account_balance_wallet,
  'account_balance': Icons.account_balance,
  'phone_android': Icons.phone_android,
  'business': Icons.business,
  'credit_card': Icons.credit_card,
  'cash': Icons.payments,
  'wallet': Icons.wallet,
  'pets': Icons.pets,
  'fitness_center': Icons.fitness_center,
  'laptop': Icons.laptop,
  'car': Icons.directions_car,
  'beach_access': Icons.beach_access,
  'airplanemode_active': Icons.airplanemode_active,
  'house': Icons.house,
  'paint': Icons.palette,
  'work': Icons.work,
  'celebration': Icons.celebration,
  'star': Icons.star,
};
