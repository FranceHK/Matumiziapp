import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../models/debt_model.dart';
import '../providers/debt_providers.dart';

/// Create or edit a debt record.
class DebtFormScreen extends ConsumerStatefulWidget {
  const DebtFormScreen({super.key, this.debt});

  static const String routePath = '/debts/edit';
  static String routeFor({String? id}) =>
      id == null ? routePath : '$routePath?id=$id';

  final DebtModel? debt;

  @override
  ConsumerState<DebtFormScreen> createState() => _DebtFormScreenState();
}

class _DebtFormScreenState extends ConsumerState<DebtFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _total;
  late final TextEditingController _notes;
  late DebtDirection _direction;
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final d = widget.debt;
    _title = TextEditingController(text: d?.title ?? '');
    _total = TextEditingController(
      text: d == null ? '' : _amountText(d.totalAmount),
    );
    _notes = TextEditingController(text: d?.notes ?? '');
    _direction = d?.direction ?? DebtDirection.borrowed;
    _dueDate = d?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _total.dispose();
    _notes.dispose();
    super.dispose();
  }

  static String _amountText(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final total = double.tryParse(_total.text) ?? 0;
    if (total <= 0) {
      await AppDialogs.showSnack(context, 'Enter a valid amount', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(debtRepositoryProvider);
      final existing = widget.debt;
      if (existing == null) {
        await repo.create(
          title: _title.text.trim(),
          direction: _direction,
          totalAmount: total,
          dueDate: _dueDate,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
      } else {
        await repo.update(
          existing.copyWith(
            title: _title.text.trim(),
            direction: _direction,
            totalAmount: total,
            dueDate: _dueDate,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
        );
      }
      if (mounted) {
        context.pop();
        await AppDialogs.showSnack(
          context,
          existing == null ? 'Debt added' : 'Debt updated',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.debt != null;

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit debt' : 'New debt'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
      floatingActionButton: _saving
          ? null
          : NeumorphicButton.extended(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Save' : 'Add'),
            ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          children: [
            SegmentedButton<DebtDirection>(
              segments: const [
                ButtonSegment(
                  value: DebtDirection.borrowed,
                  label: Text('I owe'),
                  icon: Icon(Icons.arrow_upward),
                ),
                ButtonSegment(
                  value: DebtDirection.lent,
                  label: Text('Owed to me'),
                  icon: Icon(Icons.arrow_downward),
                ),
              ],
              selected: {_direction},
              onSelectionChanged: (s) => setState(() => _direction = s.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Loan to Adaeze, Rent advance',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: _total,
              currencyCode: 'USD',
              label: _direction == DebtDirection.borrowed
                  ? 'Amount I owe'
                  : 'Amount owed to me',
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickDueDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Due date (optional)',
                  prefixIcon: Icon(Icons.event_outlined),
                ),
                child: Text(
                  _dueDate == null
                      ? 'No due date'
                      : Formatters.fullDate(_dueDate!),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.sticky_note_2_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
