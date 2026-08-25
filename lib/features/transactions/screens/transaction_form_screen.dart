import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../wallets/models/wallet_model.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_providers.dart';

/// Create or edit an income/expense transaction.
class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, this.transaction, this.walletId});

  static const String routePath = '/transactions/edit';
  static String routeFor({String? id, String? walletId}) {
    final params = <String>[];
    if (id != null) params.add('id=$id');
    if (walletId != null) params.add('wallet=$walletId');
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    return '$routePath$query';
  }

  final TransactionModel? transaction;
  final String? walletId;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late final TextEditingController _merchant;
  late final TextEditingController _notes;
  String? _categoryId;
  String? _walletId;
  late DateTime _date;
  PaymentMethod? _paymentMethod;
  Recurrence _recurrence = Recurrence.none;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _type = tx?.type ?? TransactionType.expense;
    _amount = TextEditingController(
      text: tx == null ? '' : _amountText(tx.amount),
    );
    _description = TextEditingController(text: tx?.description ?? '');
    _merchant = TextEditingController(text: tx?.merchant ?? '');
    _notes = TextEditingController(text: tx?.notes ?? '');
    _categoryId = tx?.categoryId;
    _date = tx?.date ?? DateTime.now();
    _paymentMethod = tx?.paymentMethod;
    _recurrence = tx?.recurrence ?? Recurrence.none;
    _walletId = tx?.walletId ?? widget.walletId;
    if (_walletId == null) {
      ref.read(defaultWalletProvider.future).then((wallet) {
        if (mounted && _walletId == null) {
          setState(() => _walletId = wallet?.id);
        }
      });
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _merchant.dispose();
    _notes.dispose();
    super.dispose();
  }

  static String _amountText(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickWallet(List<WalletModel> wallets) async {
    final picked = await showModalBottomSheet<WalletModel>(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (context) => _WalletSheet(wallets: wallets, selected: _walletId),
    );
    if (picked != null) setState(() => _walletId = picked.id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0) {
      await AppDialogs.showSnack(context, 'Weka kiasi sahihi', error: true);
      return;
    }
    if (_description.text.trim().isEmpty) {
      await AppDialogs.showSnack(context, 'Weka jina la muamala', error: true);
      return;
    }
    if (_categoryId == null) {
      await AppDialogs.showSnack(context, 'Chagua aina ya muamala', error: true);
      return;
    }
    if (_walletId == null) {
      await AppDialogs.showSnack(context, 'Chagua akaunti', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(transactionRepositoryProvider);
      final existing = widget.transaction;
      if (existing == null) {
        await repo.create(
          TransactionModel(
            id: '',
            type: _type,
            amount: amount,
            categoryId: _categoryId,
            walletId: _walletId!,
            description: _description.text.trim().isEmpty
                ? null
                : _description.text.trim(),
            merchant: _merchant.text.trim().isEmpty
                ? null
                : _merchant.text.trim(),
            date: _date,
            paymentMethod: _paymentMethod,
            recurrence: _recurrence,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
      } else {
        await repo.update(
          existing.copyWith(
            type: _type,
            amount: amount,
            categoryId: _categoryId,
            walletId: _walletId!,
            description: _description.text.trim().isEmpty
                ? null
                : _description.text.trim(),
            merchant: _merchant.text.trim().isEmpty
                ? null
                : _merchant.text.trim(),
            date: _date,
            paymentMethod: _paymentMethod,
            recurrence: _recurrence,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
        );
      }
      // Reminders key off the newest record, and a budget can tip over its
      // limit only when something is saved — so both are refreshed here.
      final reminders = ref.read(reminderControllerProvider.notifier);
      await reminders.sync();
      final alert = await reminders.budgetAlert();

      if (mounted) {
        context.pop();
        await AppDialogs.showSnack(
          context,
          existing == null ? 'Muamala umeongezwa' : 'Muamala umesasishwa',
        );
        if (alert != null && mounted) {
          await AppDialogs.showSnack(context, alert, error: true);
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.transaction != null;
    final walletsAsync = ref.watch(activeWalletsProvider);
    final categoriesAsync = _type.isIncome
        ? ref.watch(incomeCategoriesProvider)
        : ref.watch(expenseCategoriesProvider);
    final categories = categoriesAsync.value ?? const <CategoryModel>[];

    final selectedWallet = walletsAsync.value
        ?.where((w) => w.id == _walletId)
        .firstOrNull;

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Hariri Muamala' : 'Ongeza Matumizi'),
      ),
      floatingActionButton: _saving
          ? null
          : NeumorphicButton.extended(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Hifadhi' : 'Ongeza'),
            ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            // Hero: what kind of record, and how much. Everything else is
            // secondary, so it sits alone at the top of the page.
            NeumorphicBox(
              borderRadius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TypeToggle(
                    type: _type,
                    onChange: (t) => setState(() {
                      _type = t;
                      _categoryId = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                  AmountField(
                    controller: _amount,
                    currencyCode: _walletCurrency(
                      walletsAsync.value,
                      selectedWallet,
                    ),
                    label: _type.isIncome
                        ? 'Kiasi kilichopokelewa'
                        : 'Kiasi kilichotumika',
                    autofocus: !isEdit,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _FormSection(
              icon: Icons.edit_note_rounded,
              title: _type.isIncome ? 'Jina la Mapato' : 'Jina la Matumizi',
              child: _NeumorphicField(
                controller: _description,
                hintText: _type.isIncome
                    ? 'Mfano: Mshahara wa mwezi'
                    : 'Mfano: Chakula cha asubuhi',
                textCapitalization: TextCapitalization.sentences,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Weka jina la muamala'
                    : null,
              ),
            ),
            const SizedBox(height: 16),

            _FormSection(
              icon: Icons.grid_view_rounded,
              title: _type.isIncome ? 'Aina ya Mapato' : 'Aina ya Matumizi',
              child: _CategoryGrid(
                categories: categories,
                selectedId: _categoryId,
                onSelect: (id) => setState(() => _categoryId = id),
              ),
            ),
            const SizedBox(height: 16),

            _FormSection(
              icon: Icons.tune_rounded,
              title: 'Akaunti na Tarehe',
              padded: false,
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Akaunti',
                    value: selectedWallet?.name ?? 'Chagua akaunti',
                    placeholder: selectedWallet == null,
                    onTap: walletsAsync.value == null
                        ? null
                        : () => _pickWallet(walletsAsync.value!),
                  ),
                  const _RowDivider(),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Tarehe',
                    value: Formatters.swahiliFullDate(_date),
                    onTap: _pickDate,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Optional fields stay folded away — most records never need them.
            _ExpandableSection(
              icon: Icons.more_horiz_rounded,
              title: 'Maelezo Zaidi',
              subtitle: 'Muuzaji · malipo · kurudia · maandishi',
              initiallyExpanded: _hasExtras,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(
                    icon: Icons.storefront_outlined,
                    label: 'Muuzaji',
                  ),
                  const SizedBox(height: 8),
                  _NeumorphicField(
                    controller: _merchant,
                    hintText: 'Ulinunulia wapi?',
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(
                    icon: Icons.payment_outlined,
                    label: 'Njia ya malipo',
                  ),
                  const SizedBox(height: 8),
                  _NeumorphicDropdown<PaymentMethod?>(
                    value: _paymentMethod,
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Hakuna'),
                      ),
                      for (final method in PaymentMethod.values)
                        DropdownMenuItem(
                          value: method,
                          child: Text(method.label),
                        ),
                    ],
                    onChanged: (v) => setState(() => _paymentMethod = v),
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(icon: Icons.repeat_rounded, label: 'Kurudia'),
                  const SizedBox(height: 8),
                  _NeumorphicDropdown<Recurrence>(
                    value: _recurrence,
                    items: [
                      for (final r in Recurrence.values)
                        DropdownMenuItem(
                          value: r,
                          child: Text(
                            r == Recurrence.none ? 'Haiirudii' : r.name,
                          ),
                        ),
                    ],
                    onChanged: (v) =>
                        setState(() => _recurrence = v ?? Recurrence.none),
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(
                    icon: Icons.sticky_note_2_outlined,
                    label: 'Maandishi',
                  ),
                  const SizedBox(height: 8),
                  _NeumorphicField(
                    controller: _notes,
                    hintText: 'Ongeza maelezo zaidi…',
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Whether the record already uses any of the optional fields — those get
  /// the extras section opened for them instead of hidden.
  bool get _hasExtras =>
      _merchant.text.isNotEmpty ||
      _notes.text.isNotEmpty ||
      _paymentMethod != null ||
      _recurrence != Recurrence.none;

  String _walletCurrency(List<WalletModel>? wallets, WalletModel? selected) {
    if (selected != null) return selected.currency;
    final first = wallets?.firstOrNull;
    return first?.currency ?? 'USD';
  }
}

class _TypeToggle extends StatelessWidget {
  const _TypeToggle({required this.type, required this.onChange});

  final TransactionType type;
  final ValueChanged<TransactionType> onChange;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 14,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _TypeButton(
              label: 'Matumizi',
              icon: Icons.trending_down_rounded,
              selected: type == TransactionType.expense,
              selectedColor: scheme.error,
              onTap: () => onChange(TransactionType.expense),
            ),
          ),
          Expanded(
            child: _TypeButton(
              label: 'Mapato',
              icon: Icons.trending_up_rounded,
              selected: type == TransactionType.income,
              selectedColor: scheme.primary,
              onTap: () => onChange(TransactionType.income),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: fg),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(color: fg, fontWeight: FontWeight.w600),
        ),
      ],
    );

    // Selected segment "pops out" of the inset track; the unselected one
    // stays flat so only one side reads as raised at a time.
    if (selected) {
      return NeumorphicBox(
        onTap: onTap,
        color: selectedColor,
        borderRadius: 10,
        depth: 3,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: row,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: row,
      ),
    );
  }
}

/// A titled card grouping related inputs, so the form reads as a handful of
/// blocks instead of one long ladder of labels.
class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    required this.child,
    this.padded = true,
  });

  final IconData icon;
  final String title;
  final Widget child;

  /// Set to false when the child draws its own edge-to-edge rows.
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return NeumorphicBox(
      borderRadius: 22,
      padding: EdgeInsets.fromLTRB(padded ? 16 : 0, 14, padded ? 16 : 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padded ? 0 : 16),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.12),
                  ),
                  child: Icon(icon, size: 16, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: padded ? 12 : 6),
          child,
        ],
      ),
    );
  }
}

/// Tappable "label → value ›" row used inside a [_FormSection].
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.placeholder = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  /// Greys the value out when nothing has been chosen yet.
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 19, color: scheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            // Expanded, not Spacer + Flexible: a Spacer would take half the
            // free space and squeeze the value into needless ellipsis.
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: placeholder ? scheme.onSurfaceVariant : null,
                ),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: 16,
    endIndent: 16,
    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
  );
}

/// Card whose body folds away behind a tappable header.
class _ExpandableSection extends StatefulWidget {
  const _ExpandableSection({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.initiallyExpanded = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  late bool _open = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return NeumorphicBox(
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.12),
                  ),
                  child: Icon(widget.icon, size: 16, color: scheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.expand_more_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 180),
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: widget.child,
            ),
            crossFadeState: _open
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
          ),
        ],
      ),
    );
  }
}

/// Small bold icon + label above a single input.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 15, color: scheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Engraved text field — the shared borderless/inset look used for
/// Description/Merchant/Notes.
class _NeumorphicField extends StatelessWidget {
  const _NeumorphicField({
    required this.controller,
    this.hintText,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String? hintText;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextFormField(
        controller: controller,
        textCapitalization: textCapitalization,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: hintText,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

/// Engraved dropdown — same inset look as [_NeumorphicField].
class _NeumorphicDropdown<T> extends StatelessWidget {
  const _NeumorphicDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: const InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}

/// Inline category picker — a wrap of pill chips, the selected one raised
/// and tinted with the category's own color.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<CategoryModel> categories;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return Text(
        'Hakuna aina za matumizi bado',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in categories)
          _CategoryChip(
            category: c,
            selected: selectedId == c.id,
            onTap: () => onSelect(c.id),
          ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryModel category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = ColorUtils.fromHex(category.color);
    final fg = selected ? Colors.white : scheme.onSurfaceVariant;
    return NeumorphicBox(
      onTap: onTap,
      color: selected ? tint : null,
      borderRadius: 100,
      depth: selected ? 4 : 2,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ColorUtils.iconFromName(category.icon), size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            category.name,
            style: TextStyle(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _WalletSheet extends StatelessWidget {
  const _WalletSheet({required this.wallets, required this.selected});

  final List<WalletModel> wallets;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Chagua akaunti',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final w in wallets)
                  ListTile(
                    leading: CategoryIcon(
                      icon: ColorUtils.iconFromName(w.icon),
                      color: w.color,
                      size: 40,
                    ),
                    title: Text(w.name),
                    subtitle: Text(w.typeLabel),
                    trailing: selected == w.id
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, w),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
