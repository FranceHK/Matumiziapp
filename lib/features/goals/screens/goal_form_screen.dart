import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../wallets/widgets/color_picker.dart';
import '../../wallets/widgets/icon_picker.dart';
import '../models/goal_model.dart';
import '../providers/goal_providers.dart';

/// Create or edit a savings goal.
class GoalFormScreen extends ConsumerStatefulWidget {
  const GoalFormScreen({super.key, this.goal});

  static const String routePath = '/goals/edit';
  static String routeFor({String? id}) =>
      id == null ? routePath : '$routePath?id=$id';

  final GoalModel? goal;

  @override
  ConsumerState<GoalFormScreen> createState() => _GoalFormScreenState();
}

class _GoalFormScreenState extends ConsumerState<GoalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _target;
  late final TextEditingController _notes;
  DateTime? _deadline;
  late String _icon;
  late String _color;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _name = TextEditingController(text: g?.name ?? '');
    _target = TextEditingController(
      text: g == null ? '' : _amountText(g.targetAmount),
    );
    _notes = TextEditingController(text: g?.notes ?? '');
    _deadline = g?.deadline;
    _icon = g?.icon ?? 'flag';
    _color = g?.color ?? '#2E7D32';
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _notes.dispose();
    super.dispose();
  }

  static String _amountText(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final target = double.tryParse(_target.text) ?? 0;
    if (target <= 0) {
      await AppDialogs.showSnack(
        context,
        'Enter a valid target amount',
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(goalRepositoryProvider);
      final existing = widget.goal;
      if (existing == null) {
        await repo.create(
          name: _name.text.trim(),
          targetAmount: target,
          deadline: _deadline,
          icon: _icon,
          color: _color,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
      } else {
        await repo.update(
          existing.copyWith(
            name: _name.text.trim(),
            targetAmount: target,
            deadline: _deadline,
            icon: _icon,
            color: _color,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          ),
        );
      }
      if (mounted) {
        context.pop();
        await AppDialogs.showSnack(
          context,
          existing == null ? 'Goal created' : 'Goal updated',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.goal != null;

    return AppPage(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit goal' : 'New goal'),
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
                Icons.flag_rounded,
                color: ColorUtils.fromHex(_color),
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Goal name',
                hintText: 'e.g. Emergency fund, Vacation',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a goal name' : null,
            ),
            const SizedBox(height: 16),
            AmountField(
              controller: _target,
              currencyCode: 'USD',
              label: 'Target amount',
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickDeadline,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Deadline (optional)',
                  prefixIcon: Icon(Icons.event_outlined),
                ),
                child: Text(
                  _deadline == null
                      ? 'No deadline'
                      : Formatters.fullDate(_deadline!),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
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
            const SizedBox(height: 24),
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
