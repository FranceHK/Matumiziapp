import 'package:flutter/material.dart';

import 'fade_in.dart';
import 'profile_avatar.dart';

/// Top block shared by every PIN screen: a round badge, the app name and a
/// one-line instruction.
///
/// The badge shows the account holder's own photo when they have set one, so
/// the person unlocking sees whose account this is; otherwise it falls back to
/// the app mark on an accent disc.
class PinHeader extends StatelessWidget {
  const PinHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.avatarPath = '',
    this.name = '',
    this.size = 92,
  });

  final String title;
  final String subtitle;
  final String avatarPath;
  final String name;
  final double size;

  /// Squircle, matching the PIN boxes and keypad keys.
  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasPhoto = ProfileAvatar.hasPhoto(avatarPath);

    return FadeIn(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              boxShadow: [
                // Soft halo so the badge lifts off the neumorphic backdrop.
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.28),
                  blurRadius: 26,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: hasPhoto
                ? ProfileAvatar(
                    name: name,
                    imagePath: avatarPath,
                    size: size,
                    ringWidth: 4,
                    ringColor: scheme.primary,
                    borderRadius: _radius,
                  )
                : Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_radius),
                      color: scheme.primary,
                    ),
                    child: Icon(
                      Icons.savings_rounded,
                      color: scheme.onPrimary,
                      size: size * 0.46,
                    ),
                  ),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
