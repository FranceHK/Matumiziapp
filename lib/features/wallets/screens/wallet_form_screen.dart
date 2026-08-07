import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../wallets/models/wallet_model.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../widgets/color_picker.dart';
import '../widgets/icon_picker.dart';

/// Create or edit a wallet.
class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key, this.wallet});

  static const String routePath = '/wallets/edit';
  static String routeFor({String? id}) =>
      id == null ? routePath : '$routePath?id=$id';

  final WalletModel? wallet;

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.wallet?.name ?? '',
  );
  late final TextEditingController _initialBalance = TextEditingController();
  late WalletType _type = widget.wallet?.type ?? WalletType.cash;
  late String _currency = widget.wallet?.currency ?? 'USD';
  late String _color = widget.wallet?.color ?? '#2E7D32';
  late String _icon = widget.wallet?.icon ?? 'account_balance_wallet';
  bool _isArchived = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _initialBalance.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.wallet == null) {
      // Default to the user's preferred currency.
      _currency = ref.read(settingsProvider).currencyCode;
    } else {
      _isArchived = widget.wallet!.isArchived;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(walletRepositoryProvider);
      final wallet = widget.wallet;
      final initialBalance = double.tryParse(_initialBalance.text) ?? 0;
      if (wallet == null) {
        await repo.create(
          name: _name.text.trim(),
          type: _type,
          currency: _currency,
          color: _color,
          icon: _icon,
          initialBalance: initialBalance,
        );
      } else {
        await repo.update(
          wallet.copyWith(
            name: _name.text.trim(),
            type: _type,
            currency: _currency,
            color: _color,
            icon: _icon,
            isArchived: _isArchived,
          ),
        );
      }
      if (mounted) {
        context.pop();
        await AppDialogs.showSnack(
          context,
          widget.wallet == null ? 'Wallet created' : 'Wallet updated',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.wallet != null;
    final controller = ref.read(settingsProvider.notifier);

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit wallet' : 'New wallet'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(isEdit ? 'Save' : 'Create'),
          ),
        ],
      ),
      floatingActionButton: _saving
          ? null
          : NeumorphicButton.extended(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Save' : 'Create'),
            ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            Center(
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: theme.colorScheme.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Wallet name',
                hintText: 'e.g. Main account, Groceries cash',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a wallet name'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<WalletType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'Wallet type',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final type in WalletType.values)
                  DropdownMenuItem(value: type, child: Text(type.label)),
              ],
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _currency,
              decoration: const InputDecoration(
                labelText: 'Currency',
                prefixIcon: Icon(Icons.currency_exchange),
              ),
              items: [
                for (final code in controller.availableCurrencies)
                  DropdownMenuItem(value: code, child: Text(code)),
              ],
              onChanged: (v) => setState(() => _currency = v ?? _currency),
            ),
            if (!isEdit) ...[
              const SizedBox(height: 16),
              AmountField(
                controller: _initialBalance,
                currencyCode: _currency,
                label: 'Initial balance',
                autofocus: false,
              ),
            ],
            const SizedBox(height: 24),
            Text('Color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            ColorPicker(
              selected: _color,
              onSelected: (c) => setState(() => _color = c),
            ),
            const SizedBox(height: 24),
            Text('Icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            IconPicker(
              selected: _icon,
              color: _color,
              onSelected: (i) => setState(() => _icon = i),
            ),
            if (isEdit) ...[
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Archive wallet'),
                subtitle: const Text('Hidden from the active list'),
                value: _isArchived,
                onChanged: (v) => setState(() => _isArchived = v),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
