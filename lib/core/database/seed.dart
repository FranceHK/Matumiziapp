import '../models/enums.dart';

/// Default categories + starter wallet inserted on first database creation.
class DefaultCategory {
  const DefaultCategory({
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  final String name;
  final CategoryType type;
  final String icon;
  final String color;
}

abstract final class SeedData {
  static const String defaultWalletId = 'wallet-default-cash';
  static const String defaultWalletName = 'Cash';

  static const List<DefaultCategory> categories = <DefaultCategory>[
    // Expenses
    DefaultCategory(
      name: 'Food & Dining',
      type: CategoryType.expense,
      icon: 'restaurant',
      color: '#E53935',
    ),
    DefaultCategory(
      name: 'Groceries',
      type: CategoryType.expense,
      icon: 'shopping_cart',
      color: '#2E7D32',
    ),
    DefaultCategory(
      name: 'Transport',
      type: CategoryType.expense,
      icon: 'directions_bus',
      color: '#1976D2',
    ),
    DefaultCategory(
      name: 'Utilities',
      type: CategoryType.expense,
      icon: 'bolt',
      color: '#FFB300',
    ),
    DefaultCategory(
      name: 'Housing & Rent',
      type: CategoryType.expense,
      icon: 'home',
      color: '#8E24AA',
    ),
    DefaultCategory(
      name: 'Health',
      type: CategoryType.expense,
      icon: 'medical_services',
      color: '#E53935',
    ),
    DefaultCategory(
      name: 'Shopping',
      type: CategoryType.expense,
      icon: 'shopping_bag',
      color: '#D81B60',
    ),
    DefaultCategory(
      name: 'Entertainment',
      type: CategoryType.expense,
      icon: 'movie',
      color: '#5C6BC0',
    ),
    DefaultCategory(
      name: 'Education',
      type: CategoryType.expense,
      icon: 'school',
      color: '#00897B',
    ),
    DefaultCategory(
      name: 'Travel',
      type: CategoryType.expense,
      icon: 'flight',
      color: '#FB8C00',
    ),
    DefaultCategory(
      name: 'Personal Care',
      type: CategoryType.expense,
      icon: 'spa',
      color: '#8E24AA',
    ),
    DefaultCategory(
      name: 'Insurance',
      type: CategoryType.expense,
      icon: 'shield',
      color: '#00897B',
    ),
    DefaultCategory(
      name: 'Bills & Fees',
      type: CategoryType.expense,
      icon: 'receipt_long',
      color: '#1976D2',
    ),
    DefaultCategory(
      name: 'Other',
      type: CategoryType.expense,
      icon: 'more_horiz',
      color: '#64748B',
    ),
    // Income
    DefaultCategory(
      name: 'Salary',
      type: CategoryType.income,
      icon: 'payments',
      color: '#2E7D32',
    ),
    DefaultCategory(
      name: 'Business',
      type: CategoryType.income,
      icon: 'storefront',
      color: '#4CAF50',
    ),
    DefaultCategory(
      name: 'Investments',
      type: CategoryType.income,
      icon: 'trending_up',
      color: '#1976D2',
    ),
    DefaultCategory(
      name: 'Gift',
      type: CategoryType.income,
      icon: 'redeem',
      color: '#E91E63',
    ),
    DefaultCategory(
      name: 'Refund',
      type: CategoryType.income,
      icon: 'undo',
      color: '#00897B',
    ),
    DefaultCategory(
      name: 'Allowance',
      type: CategoryType.income,
      icon: 'savings',
      color: '#FFB300',
    ),
    DefaultCategory(
      name: 'Other Income',
      type: CategoryType.income,
      icon: 'attach_money',
      color: '#64748B',
    ),
  ];
}
