import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../models/shopping_list.dart';
import '../services/list_pdf.dart';

/// Accent used across the Orodha screen for interactive highlights (icons,
/// toggles, progress). Matches AppColors.primary so this screen reads as part
/// of the same app as the rest of the neumorphic UI.
const Color _accent = Color(0xFF2E7D32);

/// "Orodha Yangu" — a functional shopping list.
///
/// Header with a real PDF export action, an editable budget card,
/// live summary cards and a progress card styled like the budget, then
/// expandable neumorphic category cards. Each category card lets the user
/// tick/untick and delete items (swipe or button, with a confirm dialog) and
/// add new ones through an inline form (name, price, quantity, submit).
/// Everything is local state — no database yet — so the screen is
/// self-contained and fully interactive.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  double _budget = 0;

  /// Empty categories only — the plan is the user's to fill in, so nothing is
  /// pre-populated and the budget starts unset.
  late final List<ShoppingCategory> _categories = _emptyCategories();

  static List<ShoppingCategory> _emptyCategories() => [
    ShoppingCategory(
      name: 'Market',
      icon: Icons.storefront_rounded,
      expanded: true,
    ),
    ShoppingCategory(name: 'School', icon: Icons.school_rounded),
    ShoppingCategory(name: 'Construction', icon: Icons.construction_rounded),
    ShoppingCategory(name: 'Zahanati', icon: Icons.local_pharmacy_rounded),
    ShoppingCategory(name: 'Home Shopping', icon: Icons.chair_outlined),
    ShoppingCategory(
      name: 'Electronics',
      icon: Icons.electrical_services_rounded,
    ),
  ];

  bool get _hasAnyItem => _categories.any((c) => c.items.isNotEmpty);

  /// Empties every category, leaving the category skeleton in place.
  Future<void> _cleanAll() async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Futa orodha yote?',
      message: 'Vitu vyote kwenye kila kategoria vitaondolewa.',
      confirmLabel: 'Futa',
      destructive: true,
    );
    if (confirmed != true) return;
    setState(() {
      for (final c in _categories) {
        c.items.clear();
      }
    });
  }

  /// Empties a single category.
  Future<void> _cleanCategory(ShoppingCategory category) async {
    if (category.items.isEmpty) return;
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Futa ${category.name}?',
      message: 'Vitu vyote vya kategoria hii vitaondolewa.',
      confirmLabel: 'Futa',
      destructive: true,
    );
    if (confirmed != true) return;
    setState(() => category.items.clear());
  }

  int get _totalQuantity =>
      _categories.fold(0, (sum, c) => sum + c.totalQuantity);

  int get _checkedQuantity =>
      _categories.fold(0, (sum, c) => sum + c.checkedQuantity);

  double get _checkedPrice =>
      _categories.fold(0.0, (sum, c) => sum + c.checkedPrice);

  /// Total value of everything on the list — how much of the budget has been
  /// used so far.
  double get _usedPrice =>
      _categories.fold(0.0, (sum, c) => sum + c.totalPrice);

  // No budget set yet means nothing to be "used up", not a full bar.
  double get _progress =>
      _budget <= 0 ? 0 : (_usedPrice / _budget).clamp(0.0, 1.0);

  double get _remaining => (_budget - _usedPrice).clamp(0.0, double.infinity);

  void _toggleItem(ShoppingCategory category, ShoppingItem item) =>
      setState(() => item.checked = !item.checked);

  void _addItem(ShoppingCategory category, ShoppingItem item) =>
      setState(() => category.items.add(item));

  void _deleteItem(ShoppingCategory category, ShoppingItem item) =>
      setState(() => category.items.remove(item));

  /// Lets the user type a new budget via a dialog.
  Future<void> _editBudget() async {
    final value = await showDialog<double>(
      context: context,
      builder: (context) => _BudgetDialog(initialBudget: _budget),
    );
    if (value == null || !mounted) return;
    setState(() => _budget = value);
    _showAlert(context, 'Bajeti imesasishwa.');
  }

  /// Builds the list PDF and hands it to the system share/save sheet.
  Future<void> _exportPdf({required bool asReceipt}) async {
    _showAlert(
      context,
      asReceipt ? 'Inatayarisha risiti…' : 'Inatayarisha PDF…',
      kind: _AlertKind.info,
    );
    try {
      final bytes = await buildListPdf(
        categories: _categories,
        budget: _budget,
        asReceipt: asReceipt,
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: asReceipt ? 'risiti_orodha.pdf' : 'orodha_yangu.pdf',
      );
    } catch (e) {
      if (mounted) {
        _showAlert(
          context,
          'Haikuweza kutengeneza PDF: $e',
          kind: _AlertKind.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _GreenHeader(
            onPdfPressed: () => _exportPdf(asReceipt: false),
            onCleanPressed: _cleanAll,
            canClean: _hasAnyItem,
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _BudgetCard(budget: _budget, onEdit: _editBudget),
                const SizedBox(height: 12),
                _SummaryCards(
                  totalQuantity: _totalQuantity,
                  checkedQuantity: _checkedQuantity,
                  checkedPrice: _checkedPrice,
                ),
                const SizedBox(height: 12),
                _BudgetProgress(
                  progress: _progress,
                  used: _usedPrice,
                  budget: _budget,
                  remaining: _remaining,
                ),
                const SizedBox(height: 24),
                Text(
                  'Kategoria',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bonyeza kategoria kupanua na kuongeza bidhaa.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final category in _categories) ...[
                  _CategoryCard(
                    category: category,
                    onToggle: (item) => _toggleItem(category, item),
                    onAdd: (item) => _addItem(category, item),
                    onDelete: (item) => _deleteItem(category, item),
                    onClean: () => _cleanCategory(category),
                  ),
                  const SizedBox(height: 12),
                ],
                _ActionButtons(
                  onSavePdf: () => _exportPdf(asReceipt: false),
                  onReceipt: () => _exportPdf(asReceipt: true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _AlertKind { success, info, error }

/// Styled floating alert so every message is clearly visible above the
/// content (green success / grey info / red error, with an icon).
void _showAlert(
  BuildContext context,
  String message, {
  _AlertKind kind = _AlertKind.success,
}) {
  final scheme = Theme.of(context).colorScheme;
  final (Color background, Color foreground, IconData icon) = switch (kind) {
    _AlertKind.success => (
      const Color(0xFF2E7D32),
      Colors.white,
      Icons.check_circle_outline_rounded,
    ),
    _AlertKind.info => (
      scheme.inverseSurface,
      scheme.onInverseSurface,
      Icons.info_outline_rounded,
    ),
    _AlertKind.error => (
      scheme.error,
      scheme.onError,
      Icons.error_outline_rounded,
    ),
  };

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: background,
        elevation: 6,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Icon(icon, color: foreground, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Dialog that owns its own controller so the exit animation never touches a
/// disposed [TextEditingController].
class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.initialBudget});

  final double initialBudget;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialBudget.round().toString(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = double.tryParse(_controller.text.trim());
    if (value == null || value <= 0) {
      _showAlert(
        context,
        'Andika kiasi sahihi cha bajeti.',
        kind: _AlertKind.error,
      );
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Badilisha Bajeti'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          prefixText: 'TSh ',
          hintText: 'Kiasi cha bajeti',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Ghairi'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Hifadhi')),
      ],
    );
  }
}

/// Padded dark banner that extends under the status bar, with the page title
/// and a PDF action on the right.
class _GreenHeader extends StatelessWidget {
  const _GreenHeader({
    required this.onPdfPressed,
    required this.onCleanPressed,
    required this.canClean,
  });

  final VoidCallback onPdfPressed;
  final VoidCallback onCleanPressed;

  /// Greyed out while the list is already empty.
  final bool canClean;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Simamia Manunuzi',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Orodha Yangu 🛒',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          _HeaderAction(
            icon: Icons.cleaning_services_rounded,
            label: 'Clean',
            tooltip: 'Futa orodha yote',
            enabled: canClean,
            onPressed: onCleanPressed,
          ),
          const SizedBox(width: 10),
          _HeaderAction(
            icon: Icons.picture_as_pdf_rounded,
            label: 'PDF',
            tooltip: 'Hifadhi PDF',
            enabled: true,
            onPressed: onPdfPressed,
          ),
        ],
      ),
    );
  }
}

/// Round action on the header banner with its label underneath.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Colors.white.withValues(alpha: enabled ? 1 : 0.45);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white.withValues(alpha: enabled ? 0.18 : 0.08),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: tooltip,
            onPressed: enabled ? onPressed : null,
            icon: Icon(icon),
            color: color,
            disabledColor: color,
            iconSize: 24,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: color, fontSize: 10),
        ),
      ],
    );
  }
}

/// Raised card with the "Bajeti" label, the amount and a square check badge.
/// Tapping the card (or the edit icon) lets the user type a new budget.
class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.budget, required this.onEdit});

  final double budget;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NeumorphicBox(
      onTap: onEdit,
      borderRadius: 20,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bajeti',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'TSh ${NumberFormat('#,##0').format(budget)}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Badilisha bajeti',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: scheme.onSurfaceVariant,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three green stat cards: total items, checked items and checked value. The
/// only place on this screen the brand green is used.
class _SummaryCards extends StatelessWidget {
  const _SummaryCards({
    required this.totalQuantity,
    required this.checkedQuantity,
    required this.checkedPrice,
  });

  final int totalQuantity;
  final int checkedQuantity;
  final double checkedPrice;

  static const _gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
  );

  @override
  Widget build(BuildContext context) {
    final stats = [
      (value: '$totalQuantity', label: 'Vitu Vyote'),
      (value: '$checkedQuantity', label: 'Waliochaguliwa'),
      (value: NumberFormat('#,##0').format(checkedPrice), label: 'Jumla'),
    ];

    return Row(
      children: [
        for (final stat in stats) ...[
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
              decoration: BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.35),
                    offset: const Offset(0, 5),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      stat.value,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      stat.label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (stat != stats.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

/// Progress card matching the budget card: how much of the budget has
/// been used by the list, what remains, and a blue progress bar.
class _BudgetProgress extends StatelessWidget {
  const _BudgetProgress({
    required this.progress,
    required this.used,
    required this.budget,
    required this.remaining,
  });

  final double progress;
  final double used;
  final double budget;
  final double remaining;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0');
    final scheme = Theme.of(context).colorScheme;

    return NeumorphicBox(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'Maendeleo ya manunuzi',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(progress * 100).round()}%',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: _accent,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Imetumika: TSh ${fmt.format(used)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Imesalia: TSh ${fmt.format(remaining)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One expandable neumorphic category card: icon, name, count + total, arrow,
/// then the item list and the inline "add item" form when expanded.
class _CategoryCard extends StatefulWidget {
  const _CategoryCard({
    required this.category,
    required this.onToggle,
    required this.onAdd,
    required this.onDelete,
    required this.onClean,
  });

  final ShoppingCategory category;
  final ValueChanged<ShoppingItem> onToggle;
  final ValueChanged<ShoppingItem> onAdd;
  final ValueChanged<ShoppingItem> onDelete;
  final VoidCallback onClean;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  int _quantity = 1;
  late bool _expanded = widget.category.expanded;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    if (name.isEmpty) {
      _message('Andika jina la bidhaa.', _AlertKind.error);
      return;
    }
    if (price == null || price <= 0) {
      _message('Andika bei sahihi ya bidhaa.', _AlertKind.error);
      return;
    }
    widget.onAdd(ShoppingItem(name: name, price: price, quantity: _quantity));
    _nameController.clear();
    _priceController.clear();
    setState(() => _quantity = 1);
    _message('"$name" imeongezwa.');
  }

  Future<bool> _confirmDelete(ShoppingItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Futa bidhaa?'),
        content: Text('Una uhakika unataka kufuta "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ghairi'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Futa'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _deleteWithConfirm(ShoppingItem item) async {
    final ok = await _confirmDelete(item);
    if (!ok || !mounted) return;
    widget.onDelete(item);
    _message('"${item.name}" imefutwa.');
  }

  void _message(String text, [_AlertKind kind = _AlertKind.success]) =>
      _showAlert(context, text, kind: kind);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mutedColor = scheme.onSurfaceVariant;
    final category = widget.category;

    return NeumorphicBox(
      borderRadius: 16,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(category.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${category.totalQuantity} vitu · '
                          'TSh ${NumberFormat('#,##0').format(category.totalPrice)}',
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  if (category.items.isNotEmpty)
                    _CategoryCleanButton(onPressed: widget.onClean),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: const Icon(Icons.expand_more, size: 26),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            sizeCurve: Curves.easeOut,
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  if (category.items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Hakuna bidhaa bado. Ongeza kwanza kwenye fomu.',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: mutedColor),
                      ),
                    )
                  else
                    for (var i = 0; i < category.items.length; i++) ...[
                      Dismissible(
                        key: ObjectKey(category.items[i]),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) =>
                            _confirmDelete(category.items[i]),
                        onDismissed: (_) {
                          widget.onDelete(category.items[i]);
                          _message('"${category.items[i].name}" imefutwa.');
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          decoration: BoxDecoration(
                            color: scheme.error,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: Colors.white,
                          ),
                        ),
                        child: _ItemRow(
                          item: category.items[i],
                          onToggle: () => widget.onToggle(category.items[i]),
                          onDelete: () => _deleteWithConfirm(category.items[i]),
                        ),
                      ),
                      if (i < category.items.length - 1)
                        Divider(
                          height: 1,
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                    ],
                  const SizedBox(height: 8),
                  _AddItemForm(
                    nameController: _nameController,
                    priceController: _priceController,
                    quantity: _quantity,
                    onQuantityChanged: (value) =>
                        setState(() => _quantity = value),
                    onSubmit: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A single shopping item row: checkbox, name + unit price, line total and a
/// styled delete button.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final number = NumberFormat('#,##0');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Checkbox(
              value: item.checked,
              onChanged: (_) => onToggle(),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              visualDensity: VisualDensity.compact,
              activeColor: _accent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    decoration: item.checked
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: scheme.onSurfaceVariant,
                    color: item.checked
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'TSh ${number.format(item.price)} × ${item.quantity}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'TSh ${number.format(item.total)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: _accent,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Futa bidhaa',
            visualDensity: VisualDensity.compact,
            onPressed: onDelete,
            style: IconButton.styleFrom(
              backgroundColor: scheme.error.withValues(alpha: 0.12),
              foregroundColor: scheme.error,
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Inline add-item form: name field, a balanced price field, a quantity
/// stepper and a prominent submit button. The form sits in an inset
/// neumorphic well.
class _AddItemForm extends StatelessWidget {
  const _AddItemForm({
    required this.nameController,
    required this.priceController,
    required this.quantity,
    required this.onQuantityChanged,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final TextEditingController priceController;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 14,
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              // Name takes slightly more space than the price so both read
              // comfortably side by side.
              Expanded(
                flex: 3,
                child: TextField(
                  controller: nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Jina la bidhaa',
                    prefixIcon: Icon(Icons.shopping_basket_outlined, size: 20),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    hintText: 'Bei',
                    prefixText: 'TSh ',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _QuantityStepper(value: quantity, onChanged: onQuantityChanged),
              const Spacer(),
              Tooltip(
                message: 'Ongeza bidhaa',
                child: NeumorphicBox(
                  onTap: onSubmit,
                  color: _accent,
                  shape: BoxShape.circle,
                  width: 44,
                  height: 44,
                  padding: EdgeInsets.zero,
                  depth: 4,
                  child: const Icon(Icons.check_rounded, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pill-shaped [-]  qty  [+] stepper.
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: () => onChanged(value > 1 ? value - 1 : 1),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

/// The two bottom actions: blue neumorphic "Hifadhi PDF" and red "Pata
/// Risiti".
class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.onSavePdf, required this.onReceipt});

  final VoidCallback onSavePdf;
  final VoidCallback onReceipt;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: NeumorphicButton(
            onPressed: onSavePdf,
            backgroundColor: _accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.save_alt_rounded, size: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Hifadhi PDF',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NeumorphicButton(
            onPressed: onReceipt,
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long_rounded, size: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Pata Risiti',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onError),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Small "Clean" action inside a category header that empties just that
/// category. Hidden while the category has nothing in it.
class _CategoryCleanButton extends StatelessWidget {
  const _CategoryCleanButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cleaning_services_rounded,
                size: 18,
                color: scheme.error,
              ),
              const SizedBox(height: 2),
              Text(
                'Clean',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  color: scheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
