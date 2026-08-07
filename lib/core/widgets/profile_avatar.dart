import 'package:flutter/material.dart';

import '../services/avatar_store.dart';

/// Circular avatar showing the user's photo, or their initials when no photo
/// has been picked. Shared by the Account card and the PIN screens.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    required this.imagePath,
    this.size = 88,
    this.ringWidth = 5,
    this.ringColor,
    this.borderRadius,
  });

  final String name;
  final String imagePath;
  final double size;
  final double ringWidth;

  /// Defaults to the surface colour so the avatar reads as cut out of the
  /// card; PIN screens pass the accent to make it a deliberate ring.
  final Color? ringColor;

  /// Null keeps the classic circle; a value makes it a rounded square.
  final double? borderRadius;

  static String initialsOf(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'S';
    final parts = trimmed.split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return '$first$last'.toUpperCase();
  }

  /// Whether a usable photo exists at [imagePath].
  static bool hasPhoto(String imagePath) =>
      const AvatarStore().exists(imagePath);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const store = AvatarStore();
    final showPhoto = store.exists(imagePath);
    final ring = ringColor ?? scheme.surface;
    final radius = borderRadius;
    // Clip just inside the ring so the photo never bleeds over the border.
    final innerRadius = radius == null
        ? null
        : BorderRadius.circular((radius - ringWidth).clamp(0, radius));

    final photo = showPhoto
        ? Image(
            image: store.provider(imagePath),
            fit: BoxFit.cover,
            width: size,
            height: size,
            // The file can vanish between the check above and the decode.
            errorBuilder: (context, _, _) => _initialsFallback(theme),
          )
        : _initialsFallback(theme);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius),
        color: scheme.surface,
        border: Border.all(color: ring, width: ringWidth),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: radius == null
          ? ClipOval(child: photo)
          : ClipRRect(borderRadius: innerRadius!, child: photo),
    );
  }

  Widget _initialsFallback(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text(
        initialsOf(name),
        style: TextStyle(
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
