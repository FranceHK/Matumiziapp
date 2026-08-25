import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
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
  late BudgetPeriod _period;
  late DateTime _startDate;
  bool _saving = false;

  static const _suggestedNames = [
    'Chakula na Vinywaji',
    'Usafiri',
    'Kodi',
    'Mawasiliano',
    'Burudani',
    'Afya',
    'Mavazi',
    'Elimu',
    'Maji na Umeme',
    'Bajeti ya Jumla',
  ];

  @override
  void initState() {
    super.initState();
    final b = widget.budget;
    _name = TextEditingController(text: b?.name ?? '');
    _amount = TextEditingController(
      text: b == null ? '' : _amountText(b.amount),
    );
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.tryParse(_amount.text) ?? 0;
    if (amount <= 0) {
      await AppDialogs.showSnack(
        context,
        'Weka kiasi sahihi cha bajeti',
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
          categoryId: null,
          amount: amount,
          period: _period,
          startDate: _startDate,
        );
      } else {
        await repo.update(
          existing.copyWith(
            name: _name.text.trim(),
            categoryId: null,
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
          existing == null ? 'Bajeti imeundwa' : 'Bajeti imesasishwa',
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

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Hariri Bajeti' : 'Bajeti Mpya'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(isEdit ? 'Hifadhi' : 'Unda'),
          ),
        ],
      ),
      floatingActionButton: _saving
          ? null
          : NeumorphicButton.extended(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Hifadhi' : 'Unda'),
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
                labelText: 'Jina la bajeti',
                hintText: 'Chagua au andika jina',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Weka jina la bajeti'
                  : null,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final suggestion in _suggestedNames)
                  NeumorphicBox(
                    onTap: () {
                      setState(() => _name.text = suggestion);
                    },
                    color: _name.text == suggestion
                        ? theme.colorScheme.primary
                        : null,
                    borderRadius: 100,
                    depth: _name.text == suggestion ? 4 : 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      suggestion,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _name.text == suggestion
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            AmountField(
              controller: _amount,
              currencyCode: 'TZS',
              label: 'Kiasi cha bajeti',
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BudgetPeriod>(
              initialValue: _period,
              decoration: const InputDecoration(
                labelText: 'Mzunguko',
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
                    Text('Tarehe ya Kuanza', style: theme.textTheme.bodySmall),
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
