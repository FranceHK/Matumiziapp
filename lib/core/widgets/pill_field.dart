import 'package:flutter/material.dart';

import 'neumorphic_box.dart';

/// Fully rounded, engraved text field with a leading icon and placeholder
/// text inside it — the input style used on the sign-in and sign-up screens.
///
/// There is no floating label: the hint *is* the label, which is what keeps
/// the pill shape clean.
class PillField extends StatelessWidget {
  const PillField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.obscureText = false,
    this.suffixIcon,
    this.onSuffixTap,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 100,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 2),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        obscureText: obscureText,
        validator: validator,
        onFieldSubmitted: onFieldSubmitted,
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          hintText: hintText,
          hintStyle: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Icon(icon, size: 24, color: scheme.onSurfaceVariant),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          suffixIcon: suffixIcon != null
              ? GestureDetector(
                  onTap: onSuffixTap,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(
                      suffixIcon,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 0),
          // Keep the message clear of the pill's rounded edge.
          errorStyle: TextStyle(color: scheme.error),
        ),
      ),
    );
  }
}

/// Full-width solid accent pill — the single primary action on a screen.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final enabled = onPressed != null && !busy;

    return Opacity(
      opacity: enabled ? 1 : 0.6,
      child: NeumorphicBox(
        onTap: enabled ? onPressed : null,
        color: scheme.primary,
        borderRadius: 100,
        depth: 6,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: scheme.onPrimary,
                ),
              )
            else if (icon != null)
              Icon(icon, color: scheme.onPrimary, size: 22),
            if (busy || icon != null) const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Don't have an account? Sign up" style footer link.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
    this.emphasiseAll = false,
  });

  final String prompt;
  final String action;
  final VoidCallback? onTap;

  /// Colours the whole line in the accent, as on the sign-in screen.
  final bool emphasiseAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final base = theme.textTheme.bodyMedium?.copyWith(
      color: emphasiseAll ? scheme.primary : scheme.onSurfaceVariant,
      fontWeight: emphasiseAll ? FontWeight.w700 : FontWeight.w500,
    );

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Text.rich(
          TextSpan(
            text: '$prompt ',
            style: base,
            children: [
              TextSpan(
                text: action,
                style: base?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  decoration: emphasiseAll ? TextDecoration.underline : null,
                  decorationColor: scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
