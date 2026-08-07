import 'package:flutter/material.dart';

/// One product in a shopping category.
class ShoppingItem {
  ShoppingItem({
    required this.name,
    required this.price,
    this.quantity = 1,
    this.checked = false,
  });

  final String name;

  /// Unit price in the active currency.
  final double price;

  int quantity;
  bool checked;

  /// Line total = unit price x quantity.
  double get total => price * quantity;
}

/// An expandable category on the "Orodha Yangu" screen, e.g. Market or
/// School. Holds the items added by the user plus the expanded state of its
/// card.
class ShoppingCategory {
  ShoppingCategory({
    required this.name,
    required this.icon,
    this.expanded = false,
    List<ShoppingItem>? items,
  }) : items = items ?? <ShoppingItem>[];

  final String name;
  final IconData icon;
  bool expanded;

  /// Always growable — a `const []` default would make the category silently
  /// reject every item the user tried to add to it.
  final List<ShoppingItem> items;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  int get checkedQuantity => items
      .where((item) => item.checked)
      .fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => items.fold(0.0, (sum, item) => sum + item.total);

  double get checkedPrice => items
      .where((item) => item.checked)
      .fold(0.0, (sum, item) => sum + item.total);
}
