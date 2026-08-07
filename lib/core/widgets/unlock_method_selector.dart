import 'package:flutter/material.dart';

import 'neumorphic_box.dart';

/// Neumorphic segmented control for choosing how the app unlocks:
/// `pin` (PIN only), `biometric` (fingerprint only) or `both`.
class UnlockMethodSelector extends StatelessWidget {
  const UnlockMethodSelector({
    super.key,
    required this.value,
    required this.onChange,
    this.compact = false,
  });

  final String value;
  final ValueChanged<String> onChange;
  final bool compact;

  static const options = <({String value, String label, IconData icon})>[
    (value: 'pin', label: 'PIN', icon: Icons.pin_rounded),
    (
      value: 'biometric',
      label: 'Alama ya mwili',
      icon: Icons.fingerprint_rounded,
    ),
    (value: 'both', label: 'Zote', icon: Icons.lock_open_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 16,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChange(option.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(
                    vertical: compact ? 8 : 10,
                    horizontal: 2,
                  ),
                  decoration: BoxDecoration(
                    color: value == option.value
                        ? scheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        option.icon,
                        size: compact ? 18 : 20,
                        color: value == option.value
                            ? scheme.onPrimary
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 10 : 11,
                          fontWeight: FontWeight.w700,
                          color: value == option.value
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
