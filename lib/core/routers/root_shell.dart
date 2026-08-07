import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../widgets/neumorphic_box.dart';
import '../../features/transactions/screens/transaction_form_screen.dart';

/// Bottom-tab shell hosting the four persistent sections plus a floating
/// center action button.
///
/// Each tab keeps its own navigator state via [StatefulNavigationShell] so
/// scroll positions and pushed sub-pages survive tab switches. The center
/// "Ongeza Matumizi" (add transaction) button is not a tab — it has no
/// persisted screen of its own, it just pushes the add-transaction form.
class RootShell extends StatelessWidget {
  const RootShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double _barHeight = 64;
  static const double _totalHeight = 96;
  static const double _fabDiameter = 56;
  static const double _centerGapWidth = 108;

  static const _destinations = [
    _NavItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItem(
      icon: Icons.track_changes_outlined,
      selectedIcon: Icons.track_changes_rounded,
      label: 'Bajeti',
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
      label: 'Orodha',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? AppColors.neumorphicBaseDark
        : AppColors.neumorphicBaseLight;

    // Gesture-navigation devices draw a home indicator across the bottom of
    // the screen; without this the centre label sits underneath it.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SizedBox(
        height: _totalHeight + bottomInset,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: NeumorphicBox(
                color: baseColor,
                borderRadius: 0,
                padding: EdgeInsets.only(
                  left: 8,
                  right: 8,
                  bottom: bottomInset,
                ),
                child: SizedBox(
                  height: _barHeight,
                  child: Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++) ...[
                        if (i == 2) const SizedBox(width: _centerGapWidth),
                        Expanded(
                          child: _NavButton(
                            item: _destinations[i],
                            selected: navigationShell.currentIndex == i,
                            onTap: () => navigationShell.goBranch(
                              i,
                              initialLocation:
                                  i == navigationShell.currentIndex,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: _barHeight - _fabDiameter / 2 + bottomInset,
              child: NeumorphicFab(
                tooltip: 'Ongeza Matumizi',
                onPressed: () => context.push(TransactionFormScreen.routePath),
                child: const Icon(Icons.add_rounded),
              ),
            ),
            Positioned(
              bottom: 12 + bottomInset,
              child: SizedBox(
                width: _centerGapWidth,
                child: Text(
                  'Ongeza Matumizi',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected ? item.selectedIcon : item.icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
