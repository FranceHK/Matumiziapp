import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/enums.dart';
import '../../../core/database/app_database.dart';

part 'wallet_model.freezed.dart';
part 'wallet_model.g.dart';

/// Domain model for a wallet (account).
@freezed
abstract class WalletModel with _$WalletModel {
  const factory WalletModel({
    required String id,
    required String name,
    @Default(WalletType.cash) WalletType type,
    @Default('USD') String currency,
    @Default(0) double balance,
    @Default('#2E7D32') String color,
    @Default('account_balance_wallet') String icon,
    @Default(false) bool isArchived,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _WalletModel;

  const WalletModel._();

  factory WalletModel.fromJson(Map<String, dynamic> json) =>
      _$WalletModelFromJson(json);

  factory WalletModel.fromRow(Wallet row) => WalletModel(
    id: row.id,
    name: row.name,
    type: row.type,
    currency: row.currency,
    balance: row.balance,
    color: row.color,
    icon: row.icon,
    isArchived: row.isArchived,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  /// Compile-time display label.
  String get typeLabel => type.label;

  /// Human-friendly balance.
  String get currencyLabel => currency;
}
