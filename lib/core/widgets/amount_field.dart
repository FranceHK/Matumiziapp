import 'package:flutter/material.dart';

import '../utils/formatters.dart';
import '../utils/validators.dart';
import 'neumorphic_box.dart';

/// Currency amount input with a currency symbol prefix and quick "clear".
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.currencyCode,
    this.controller,
    this.label = 'Amount',
    this.focusNode,
    this.autofocus = false,
  });

  final String currencyCode;
  final TextEditingController? controller;
  final String label;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final symbol = Formatters.currencyFormatFor(
      currencyCode: widget.currencyCode,
      locale: 'en',
    ).currencySymbol;

    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      child: TextFormField(
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [AppFormatters.amount()],
        validator: Validators.amount,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          labelText: widget.label,
          prefixText: '$symbol ',
          prefixStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => _controller.clear(),
                  ),
          ),
        ),
      ),
    );
  }

  /// Convenience accessor for the current numeric value.
  double get value => double.tryParse(_controller.text) ?? 0;
}
