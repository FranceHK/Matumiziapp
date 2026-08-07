import 'package:flutter/material.dart';

import '../../../core/utils/color_utils.dart';

/// Preset palette used by wallet / category / goal pickers.
const List<String> kPresetColors = [
  '#2E7D32',
  '#4CAF50',
  '#FFB300',
  '#F4511E',
  '#8E24AA',
  '#1E88E5',
  '#00ACC1',
  '#3949AB',
  '#D81B60',
  '#6D4C41',
  '#546E7A',
  '#7CB342',
  '#FB8C00',
  '#5E35B1',
  '#00897B',
];

/// Grid of selectable color swatches.
class ColorPicker extends StatelessWidget {
  const ColorPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final hex in kPresetColors)
          GestureDetector(
            onTap: () => onSelected(hex),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ColorUtils.fromHex(hex),
                shape: BoxShape.circle,
                border: selected == hex
                    ? Border.all(
                        color: Theme.of(context).colorScheme.onSurface,
                        width: 3,
                      )
                    : null,
              ),
              child: selected == hex
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          ),
      ],
    );
  }
}
