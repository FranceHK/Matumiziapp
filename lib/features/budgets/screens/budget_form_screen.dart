import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../models/budget_model.dart';
import '../providers/budget_providers.dart';

/// Create or edit a budget.
class BudgetFormScreen extends ConsumerStatefulWidget {
  const BudgetFormScreen({super.key, this.budget});

  static const String routePath = '/budgets/edit';
  static String routeFor({String? id}) =>
      id == null ? routePath : '$routePath?id=$id';

  final BudgetModel? budget;

  @override
  ConsumerState<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends ConsumerState<BudgetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  String? _categoryId;
  late BudgetPeriod _period;
  late DateTime _startDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final b = widget.budget;
    _name = TextEditingController(text: b?.name ?? '');
    _amount = TextEditingController(
      text: b == null ? '' : _amountText(b.amount),
    );
    _categoryId = b?.categoryId;
    _period = b?.period ?? BudgetPeriod.monthly;
    _startDate = b?.startDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  static String _amountText(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickCategory(List<CategoryModel> categories) async {
    final picked = await showModalBottomSheet<CategoryModel>(
      context: context,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (context) =>
          _CategorySheet(categories: categories, selected: _categoryId),
    );
    if (picked != null) setState(() => _categoryId = picked.id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0) {
      await AppDialogs.showSnack(
        context,
        'Enter a valid budget amount',
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(budgetRepositoryProvider);
      final existing = widget.budget;
      if (existing == null) {
        await repo.create(
          name: _name.text.trim(),
          categoryId: _categoryId,
          amount: amount,
          period: _period,
          startDate: _startDate,
        );
      } else {
        await repo.update(
          existing.copyWith(
            name: _name.text.trim(),
            categoryId: _categoryId,
            amount: amount,
            period: _period,
            startDate: _startDate,
          ),
        );
      }
      if (mounted) {
        context.pop();
        await AppDialogs.showSnack(
          context,
          existing == null ? 'Budget created' : 'Budget updated',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.budget != null;
    final expenseCategories =
        ref.watch(expenseCategoriesProvider).value ?? const [];
    final selected = _categoryId == null
        ? null
        : expenseCategories.where((c) => c.id == _categoryId).firstOrNull;

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit budget' : 'New budget'),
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
                Icons.track_changes,
                color: theme.colorScheme.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Budget name',
                hintText: 'e.g. Groceries, Fun money',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter a budget name'
                  : null,
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: _amount,
              currencyCode: 'USD',
              label: 'Budget amount',
            ),
            const SizedBox(height: 16),
            _CategoryField(
              category: selected,
              onTap: () => _pickCategory(expenseCategories),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BudgetPeriod>(
              initialValue: _period,
              decoration: const InputDecoration(
                labelText: 'Repeats',
                prefixIcon: Icon(Icons.repeat_outlined),
              ),
              items: [
                for (final p in BudgetPeriod.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (v) =>
                  setState(() => _period = v ?? BudgetPeriod.monthly),
            ),
            const SizedBox(height: 16),
            _DateField(date: _startDate, onTap: _pickDate),
          ],
        ),
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.category, required this.onTap});

  final CategoryModel? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              if (category != null) ...[
                CategoryIcon(
                  icon: ColorUtils.iconFromName(category!.icon),
                  color: category!.color,
                  size: 36,
                ),
                const SizedBox(width: 12),
              ] else
                Icon(
                  Icons.category_outlined,
                  size: 20,
                  color: scheme.onSurfaceVariant,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category (optional)',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category?.name ?? 'All categories',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 20,
                color: scheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Start date', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.fullDate(date),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategorySheet extends StatelessWidget {
  const _CategorySheet({required this.categories, required this.selected});

  final List<CategoryModel> categories;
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
              'Category',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  leading: const Icon(Icons.all_inclusive),
                  title: const Text('All categories'),
                  trailing: selected == null
                      ? Icon(
                          Icons.check_circle,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(context),
                ),
                for (final c in categories)
                  ListTile(
                    leading: CategoryIcon(
                      icon: ColorUtils.iconFromName(c.icon),
                      color: c.color,
                      size: 40,
                    ),
                    title: Text(c.name),
                    trailing: selected == c.id
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, c),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
