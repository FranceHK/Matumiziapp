import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/profile_banners.dart';
import '../../../core/models/app_settings.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/security_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/avatar_store.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/launch_utils.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/profile_avatar.dart';
import '../../../core/widgets/section_header.dart';
import '../../authentication/biometric_setup.dart';
import '../../authentication/providers/auth_providers.dart';
import '../../authentication/screens/login_screen.dart';
import '../../onboarding/models/user_profile_model.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../wallets/models/wallet_model.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../providers/backup_providers.dart';
import '../widgets/settings_tile.dart';
import 'legal_screen.dart';
import 'security_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickCurrency(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = ref.read(settingsProvider.notifier);
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) =>
          _CurrencySheet(controller: controller, current: current),
    );
    if (selected != null) await controller.setCurrency(selected);
  }

  Future<void> _pickDefaultWallet(BuildContext context, WidgetRef ref) async {
    final wallets = await ref.read(activeWalletsProvider.future);
    if (!context.mounted) return;
    if (wallets.isEmpty) {
      if (context.mounted) {
        await AppDialogs.showSnack(context, 'No money accounts yet');
      }
      return;
    }
    final controller = ref.read(settingsProvider.notifier);
    final selected = await showModalBottomSheet<WalletModel>(
      context: context,
      useSafeArea: true,
      builder: (context) => _WalletSheet(wallets: wallets),
    );
    if (selected != null) await controller.setDefaultWallet(selected.id);
  }

  Future<void> _editProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfileModel? profile,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _EditProfileSheet(profile: profile),
    );
  }

  /// Jumps straight to the cover picker without going through the full form.
  Future<void> _pickBanner(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => const _BannerSheet(),
    );
  }

  /// All day-to-day preferences in one sheet that slides up from the bottom.
  Future<void> _openSettingsSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // A slower, eased glide in and a quicker exit — the sheet is tall, so
      // the default snap made it feel like it appeared out of nowhere.
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        reverseDuration: const Duration(milliseconds: 260),
        reverseCurve: Curves.easeInCubic,
      ),
      builder: (context) => _SettingsSheet(
        onPickCurrency: (code) => _pickCurrency(context, ref, code),
        onPickWallet: () => _pickDefaultWallet(context, ref),
      ),
    );
  }

  Future<void> _onAppLockChanged(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final authState = ref.read(authStateProvider);
    if (enabled && !authState.pinConfigured) {
      // No PIN yet — walk through setup first.
      final created = await context.push<bool>(SecurityScreen.routePath);
      if (created != true) return;
    }
    await ref.read(settingsProvider.notifier).setAppLockEnabled(enabled);
    if (!enabled) {
      // Locking is disabled: also drop the PIN so the app stays unlocked.
      await ref.read(authStateProvider.notifier).disablePin();
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Log out of your account?',
      message:
          'You will return to the sign-in screen. '
          'Your data stays on this phone.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(authStateProvider.notifier).disablePin();
    await ref.read(settingsProvider.notifier).setAppLockEnabled(false);
    if (!context.mounted) return;
    context.go(LoginScreen.routePath);
    await ref.read(onboardingControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final authState = ref.watch(authStateProvider);
    final profile = ref.watch(userProfileProvider).value;
    final lifetime = ref.watch(lifetimeSummaryProvider);
    final totalBalance = ref.watch(totalBalanceProvider).value ?? 0;

    return AppPage(
      appBar: AppBar(title: const Text('My Account')),
      children: [
        const SizedBox(height: 4),
        _ProfileHero(
          profile: profile,
          settings: settings,
          onEdit: () => _editProfile(context, ref, profile),
          onPickBanner: () => _pickBanner(context, ref),
          income: lifetime.income,
          expense: lifetime.expense,
          balance: totalBalance,
        ),

        SectionHeader(title: 'Preferences'),
        AppCard(
          child: SettingsTile(
            icon: Icons.settings_rounded,
            title: 'Settings',
            subtitle: 'Currency · theme · account · reminders',
            onTap: () => _openSettingsSheet(context, ref),
          ),
        ),

        SectionHeader(title: 'Security'),
        AppCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: 'App lock',
                subtitle: authState.pinConfigured ? 'PIN set' : 'Not set',
                trailing: Switch(
                  value: settings.appLockEnabled,
                  onChanged: (v) => _onAppLockChanged(context, ref, v),
                ),
              ),
              if (settings.appLockEnabled)
                SettingsTile(
                  icon: Icons.security_outlined,
                  title: 'Biometric unlock',
                  subtitle: settings.biometricEnabled ? 'On' : 'Off',
                  trailing: Switch(
                    value: settings.biometricEnabled,
                    onChanged: (v) => toggleBiometricUnlock(
                      context,
                      ref,
                      enable: v,
                      currentMethod: settings.unlockMethod,
                    ),
                  ),
                ),
              SettingsTile(
                icon: Icons.fingerprint_rounded,
                title: 'Manage unlock settings',
                subtitle: 'Change PIN · enable biometrics',
                onTap: () => context.push(SecurityScreen.routePath),
              ),
            ],
          ),
        ),

        SectionHeader(title: 'Contact Us'),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: _ContactIcon(
                  icon: Icons.mail_rounded,
                  label: 'Email',
                  color: const Color(0xFFEA4335),
                  onTap: () =>
                      LaunchUtils.email(context, AppConfig.supportEmail),
                ),
              ),
              Expanded(
                child: _ContactIcon(
                  icon: Icons.call_rounded,
                  label: 'Call',
                  color: Colors.blue,
                  onTap: () =>
                      LaunchUtils.call(context, AppConfig.contactPhone),
                ),
              ),
              Expanded(
                child: _ContactIcon(
                  icon: Icons.chat_bubble_rounded,
                  label: 'WhatsApp',
                  color: const Color(0xFF25D366),
                  onTap: () =>
                      LaunchUtils.whatsApp(context, AppConfig.contactPhone),
                ),
              ),
              Expanded(
                child: _ContactIcon(
                  icon: Icons.camera_alt_rounded,
                  label: 'Instagram',
                  color: Colors.pink,
                  onTap: () => LaunchUtils.notConfigured(context),
                ),
              ),
              Expanded(
                child: _ContactIcon(
                  icon: Icons.music_note_rounded,
                  label: 'TikTok',
                  color: Colors.black87,
                  onTap: () => LaunchUtils.notConfigured(context),
                ),
              ),
            ],
          ),
        ),

        SectionHeader(title: 'About'),
        AppCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms of Use',
                onTap: () => context.push(LegalScreen.termsRoutePath),
              ),
              SettingsTile(
                icon: Icons.lock_person_outlined,
                title: 'Privacy Policy',
                onTap: () => context.push(LegalScreen.privacyRoutePath),
              ),
              SettingsTile(
                icon: Icons.code_rounded,
                title: 'Source Code',
                onTap: () => context.push(LegalScreen.sourceRoutePath),
              ),
              SettingsTile(
                icon: Icons.system_update_alt_rounded,
                title: 'Check for Updates',
                subtitle: 'Current version: v${AppConfig.appVersion}',
                onTap: () => AppDialogs.info(
                  context,
                  title: 'Updates',
                  message:
                      'You are on the latest version '
                      '(v${AppConfig.appVersion}). This app does not need an '
                      'internet connection to check for updates.',
                ),
              ),
            ],
          ),
        ),

        SectionHeader(title: 'Account'),
        AppCard(
          child: SettingsTile(
            icon: Icons.logout_rounded,
            title: 'Log out',
            subtitle: 'Return to the sign-in screen',
            isDestructive: true,
            onTap: () => _logout(context, ref),
          ),
        ),
        const SizedBox(height: 24),

        Center(
          child: Column(
            children: [
              Text(
                AppConfig.appName,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                'v${AppConfig.appVersion} · Tanzania 🇹🇿',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

/// Profile card: the user's chosen cover image with an overlapping avatar, an
/// inline Edit pill, their name/email and the four account stats — one block,
/// laid out like the reference design.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.profile,
    required this.settings,
    required this.onEdit,
    required this.onPickBanner,
    required this.income,
    required this.expense,
    required this.balance,
  });

  final UserProfileModel? profile;
  final AppSettings settings;
  final VoidCallback onEdit;
  final VoidCallback onPickBanner;
  final double income;
  final double expense;
  final double balance;

  static const double _coverHeight = 132;
  static const double _avatarSize = 88;

  /// How far the avatar hangs below the cover.
  static const double _avatarOverhang = 46;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = settings.currencyCode;
    final name = profile?.fullName.isNotEmpty == true
        ? profile!.fullName
        : AppConfig.appName;
    final subtitle = profile?.email.isNotEmpty == true
        ? profile!.email
        : '${AppConfig.appName} user';

    return NeumorphicBox(
      padding: const EdgeInsets.all(14),
      borderRadius: 28,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _coverHeight + _avatarOverhang,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    ProfileBanners.assetFor(settings.profileBanner),
                    height: _coverHeight,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: _avatarOverhang + 12,
                  child: _CoverPill(
                    icon: Icons.edit_rounded,
                    label: 'Edit',
                    onTap: onEdit,
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 0,
                  child: ProfileAvatar(
                    name: name,
                    imagePath: settings.avatarPath,
                    size: _avatarSize,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                NeumorphicBox(
                  onTap: onPickBanner,
                  shape: BoxShape.circle,
                  width: 52,
                  height: 52,
                  padding: EdgeInsets.zero,
                  depth: 5,
                  child: Icon(
                    Icons.wallpaper_rounded,
                    size: 22,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          NeumorphicBox(
            style: NeumorphicStyle.inset,
            borderRadius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    icon: Icons.payments_rounded,
                    value: currency,
                    label: 'Currency',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.shopping_bag_rounded,
                    value: Formatters.compactCurrency(expense, currency),
                    label: 'Expenses',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.savings_rounded,
                    value: Formatters.compactCurrency(income, currency),
                    label: 'Income',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.account_balance_wallet_rounded,
                    value: Formatters.compactCurrency(balance, currency),
                    label: 'Balance',
                  ),
                ),
              ],
            ),
          ),
          if (profile != null) ...[
            const SizedBox(height: 12),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_rounded, size: 15, color: scheme.primary),
                  const SizedBox(width: 5),
                  Text(
                    'Member since '
                    '${Formatters.monthYear(profile!.createdAt)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// White pill floating on the cover image (the "Edit" control in the design).
class _CoverPill extends StatelessWidget {
  const _CoverPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: const Color(0xFFF5A524)),
            const SizedBox(width: 7),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One column of the stats strip: raised icon badge over a value and label.
class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        NeumorphicBox(
          shape: BoxShape.circle,
          width: 40,
          height: 40,
          padding: EdgeInsets.zero,
          depth: 4,
          child: Icon(icon, size: 19, color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 9),
        // Amounts vary a lot in length; scale down rather than clip them.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Light/Dark/System segmented control — same inset-track/raised-chip
/// pattern as the income/expense toggle on the transaction form.
class _ThemeModeToggle extends StatelessWidget {
  const _ThemeModeToggle({required this.value, required this.onChange});

  final String value;
  final ValueChanged<String> onChange;

  static const _options = [
    ('light', 'Light', Icons.light_mode_rounded),
    ('dark', 'Dark', Icons.dark_mode_rounded),
    ('system', 'System', Icons.brightness_auto_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      style: NeumorphicStyle.inset,
      borderRadius: 14,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final (mode, label, icon) in _options)
            Expanded(
              child: _ThemeModeButton(
                label: label,
                icon: icon,
                selected: value == mode,
                onTap: () => onChange(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    final content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (selected) {
      return NeumorphicBox(
        onTap: onTap,
        color: scheme.primary,
        borderRadius: 10,
        depth: 3,
        padding: EdgeInsets.zero,
        child: content,
      );
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: content,
    );
  }
}

class _ContactIcon extends StatelessWidget {
  const _ContactIcon({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Five of these share one row, so each one has to stay inside its slice
    // rather than sizing itself to its label.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NeumorphicBox(
          onTap: onTap,
          shape: BoxShape.circle,
          width: 48,
          height: 48,
          padding: EdgeInsets.zero,
          depth: 4,
          child: Center(child: Icon(icon, color: color, size: 21)),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.profile});

  final UserProfileModel? profile;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(
    text: widget.profile?.firstName ?? '',
  );
  late final _lastName = TextEditingController(
    text: widget.profile?.lastName ?? '',
  );
  late final _email = TextEditingController(text: widget.profile?.email ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _changeAvatar() async {
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      useSafeArea: true,
      builder: (context) => _AvatarActionSheet(
        hasPhoto: ref.read(settingsProvider).avatarPath.isNotEmpty,
      ),
    );
    if (action == null || !mounted) return;

    final controller = ref.read(settingsProvider.notifier);
    final previous = ref.read(settingsProvider).avatarPath;

    const store = AvatarStore();

    if (action == _AvatarAction.remove) {
      await controller.setAvatarPath('');
      await store.delete(previous);
      return;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: action == _AvatarAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 85,
      );
      if (picked == null) return;

      final saved = await store.save(await picked.readAsBytes());
      if (saved.isEmpty) return;
      await controller.setAvatarPath(saved);
      await store.delete(previous);
    } catch (_) {
      if (mounted) {
        await AppDialogs.showSnack(
          context,
          'Could not load the photo — check that the app is allowed to use '
          'your photos/camera',
          error: true,
        );
      }
    }
  }

  Future<void> _save() async {
    if (widget.profile == null) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .update(
            widget.profile!.copyWith(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              email: _email.text.trim(),
            ),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final previewName = [
      _firstName.text.trim(),
      _lastName.text.trim(),
    ].where((p) => p.isNotEmpty).join(' ');

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // (No drag handle here — bottomSheetTheme already shows one.)
              Row(
                children: [
                  NeumorphicBox(
                    shape: BoxShape.circle,
                    width: 44,
                    height: 44,
                    padding: EdgeInsets.zero,
                    depth: 4,
                    child: Icon(
                      Icons.edit_rounded,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Profile',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Photo, cover, name and email',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Live preview — the changes below land here immediately.
              _AvatarPreview(
                bannerKey: settings.profileBanner,
                avatarPath: settings.avatarPath,
                name: previewName.isEmpty ? AppConfig.appName : previewName,
                onTapAvatar: _changeAvatar,
              ),
              const SizedBox(height: 18),

              _SheetLabel(
                icon: Icons.wallpaper_rounded,
                label: 'Profile cover',
              ),
              const SizedBox(height: 10),
              BannerPicker(
                selected: settings.profileBanner,
                onSelect: (key) =>
                    ref.read(settingsProvider.notifier).setProfileBanner(key),
              ),
              const SizedBox(height: 20),

              _SheetField(
                label: 'First name',
                icon: Icons.person_outline_rounded,
                controller: _firstName,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 14),
              _SheetField(
                label: 'Last name',
                icon: Icons.badge_outlined,
                controller: _lastName,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 14),
              _SheetField(
                label: 'Email',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: NeumorphicButton(
                  onPressed: _saving || widget.profile == null ? null : _save,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  borderRadius: 18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _saving
                            ? Icons.hourglass_top_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(_saving ? 'Saving…' : 'Save'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Miniature of the profile card shown at the top of the edit sheet, so photo
/// and cover changes are visible before saving.
class _AvatarPreview extends StatelessWidget {
  const _AvatarPreview({
    required this.bannerKey,
    required this.avatarPath,
    required this.name,
    required this.onTapAvatar,
  });

  final String bannerKey;
  final String avatarPath;
  final String name;
  final VoidCallback onTapAvatar;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      // 52 + 86 avatar + room for the camera badge to sit proud of the ring.
      height: 146,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              ProfileBanners.assetFor(bannerKey),
              height: 96,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 52,
            child: GestureDetector(
              onTap: onTapAvatar,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  ProfileAvatar(name: name, imagePath: avatarPath, size: 86),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary,
                        border: Border.all(color: scheme.surface, width: 2.5),
                      ),
                      child: Icon(
                        Icons.photo_camera_rounded,
                        size: 15,
                        color: scheme.onPrimary,
                      ),
                    ),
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

/// Horizontal strip of the bundled cover images.
class BannerPicker extends StatelessWidget {
  const BannerPicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ProfileBanners.options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final (key, label) = ProfileBanners.options[index];
          final isSelected = key == selected;
          return GestureDetector(
            onTap: () => onSelect(key),
            child: Semantics(
              label: label,
              selected: isSelected,
              button: true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 104,
                padding: EdgeInsets.all(isSelected ? 3 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? scheme.primary : Colors.transparent,
                    width: isSelected ? 2.5 : 0,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        ProfileBanners.assetFor(key),
                        fit: BoxFit.cover,
                      ),
                      if (isSelected)
                        Container(
                          alignment: Alignment.center,
                          color: Colors.black.withValues(alpha: 0.28),
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: scheme.onPrimary,
                            size: 26,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _AvatarAction { camera, gallery, remove }

class _AvatarActionSheet extends StatelessWidget {
  const _AvatarActionSheet({required this.hasPhoto});

  final bool hasPhoto;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Profile photo',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.photo_library_rounded, color: scheme.primary),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.pop(context, _AvatarAction.gallery),
          ),
          ListTile(
            leading: Icon(Icons.photo_camera_rounded, color: scheme.primary),
            title: const Text('Take a photo'),
            onTap: () => Navigator.pop(context, _AvatarAction.camera),
          ),
          if (hasPhoto)
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: scheme.error),
              title: Text(
                'Remove photo',
                style: TextStyle(color: scheme.error),
              ),
              onTap: () => Navigator.pop(context, _AvatarAction.remove),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Applies a reminder switch: asks the OS for permission the first time it is
/// turned on, and refuses to leave the switch on if the user says no.
Future<void> _setReminder(
  BuildContext context,
  WidgetRef ref,
  bool enable,
  Future<void> Function(bool) persist,
) async {
  if (enable) {
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    if (!granted) {
      if (context.mounted) {
        await AppDialogs.showSnack(
          context,
          'Notifications are blocked — allow them in your phone settings',
          error: true,
        );
      }
      return;
    }
  }
  await persist(enable);
  await ref.read(reminderControllerProvider.notifier).sync();
}

/// Every day-to-day preference in one place: currency, theme, default wallet
/// and the reminder switches. Reached from the single "Setting" row so the
/// Account screen stays short.
class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet({
    required this.onPickCurrency,
    required this.onPickWallet,
  });

  final void Function(String currentCode) onPickCurrency;
  final VoidCallback onPickWallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final wallets = ref.watch(activeWalletsProvider).value ?? const [];
    final defaultWallet = wallets
        .where((w) => w.id == settings.defaultWalletId)
        .firstOrNull;

    return SizedBox(
      // Tall enough to feel like a page, short enough to still read as a
      // sheet the user can swipe away.
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              children: [
                NeumorphicBox(
                  shape: BoxShape.circle,
                  width: 44,
                  height: 44,
                  padding: EdgeInsets.zero,
                  depth: 4,
                  child: Icon(
                    Icons.settings_rounded,
                    size: 21,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Settings',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Change how the app behaves',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                SectionHeader(
                  title: 'General',
                  padding: const EdgeInsets.only(bottom: 10),
                ),
                AppCard(
                  child: Column(
                    children: [
                      SettingsTile(
                        icon: Icons.currency_exchange_rounded,
                        title: 'Currency',
                        subtitle:
                            '${settings.currencyCode} · '
                            '${controller.currencyLabel(settings.currencyCode)}',
                        onTap: () => onPickCurrency(settings.currencyCode),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Theme'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: _ThemeModeToggle(
                          value: settings.themeMode,
                          onChange: controller.setThemeMode,
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Default account',
                        subtitle:
                            defaultWallet?.name ?? 'First one (automatic)',
                        onTap: onPickWallet,
                      ),
                    ],
                  ),
                ),
                SectionHeader(title: 'Notifications & Reminders'),
                AppCard(
                  child: Column(
                    children: [
                      SettingsTile(
                        icon: Icons.notifications_active_outlined,
                        title: 'Inactivity Reminder',
                        subtitle: 'If you have not recorded for 8 hours',
                        trailing: Switch(
                          value: settings.recordReminderEnabled,
                          onChanged: (v) => _setReminder(
                            context,
                            ref,
                            v,
                            controller.setRecordReminderEnabled,
                          ),
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Daily Reminder',
                        subtitle: 'Every day at 8pm',
                        trailing: Switch(
                          value: settings.dailyReminderEnabled,
                          onChanged: (v) => _setReminder(
                            context,
                            ref,
                            v,
                            controller.setDailyReminderEnabled,
                          ),
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.calendar_today_outlined,
                        title: 'Weekly Summary',
                        subtitle: 'Every Sunday morning',
                        trailing: Switch(
                          value: settings.weeklySummaryEnabled,
                          onChanged: (v) => _setReminder(
                            context,
                            ref,
                            v,
                            controller.setWeeklySummaryEnabled,
                          ),
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.warning_amber_rounded,
                        title: 'Budget Alert',
                        subtitle: 'When you spend over 80% of a budget',
                        trailing: Switch(
                          value: settings.budgetAlertEnabled,
                          onChanged: controller.setBudgetAlertEnabled,
                        ),
                      ),
                    ],
                  ),
                ),
                SectionHeader(title: 'Backup'),
                const AppCard(child: _BackupSection()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Standalone cover picker, reached from the profile card shortcut.
class _BannerSheet extends ConsumerWidget {
  const _BannerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider).profileBanner;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile cover',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick the image you like',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                ProfileBanners.assetFor(selected),
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            BannerPicker(
              selected: selected,
              onSelect: (key) =>
                  ref.read(settingsProvider.notifier).setProfileBanner(key),
            ),
          ],
        ),
      ),
    );
  }
}

/// Icon + label heading used above a control inside the edit sheet.
class _SheetLabel extends StatelessWidget {
  const _SheetLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Labelled, engraved input used inside the edit-profile sheet.
class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.onChanged,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        NeumorphicBox(
          style: NeumorphicStyle.inset,
          borderRadius: 14,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            validator: validator,
            onChanged: onChanged,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _CurrencySheet extends ConsumerWidget {
  const _CurrencySheet({required this.controller, required this.current});

  final SettingsController controller;
  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Currency',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final code in controller.availableCurrencies)
                  ListTile(
                    title: Text('$code · ${controller.currencyLabel(code)}'),
                    trailing: current == code
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, code),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletSheet extends StatelessWidget {
  const _WalletSheet({required this.wallets});

  final List<WalletModel> wallets;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Default account',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  title: const Text('Automatic (first account)'),
                  onTap: () => Navigator.pop(context),
                ),
                for (final w in wallets)
                  ListTile(
                    title: Text(w.name),
                    subtitle: Text(w.typeLabel),
                    onTap: () => Navigator.pop(context, w),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Local backup controls (export/import JSON files).
class _BackupSection extends ConsumerWidget {
  const _BackupSection();

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<String> Function() action,
  ) async {
    try {
      final message = await action();
      if (context.mounted) await AppDialogs.showSnack(context, message);
    } catch (e) {
      if (context.mounted) {
        await AppDialogs.showSnack(context, '$e', error: true);
      }
    }
  }

  Future<void> _confirmRestore(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Rejesha nakala?',
      message:
          'Data yote kwenye simu hii itabadilishwa na nakala. '
          'Hii haiwezi kutenduliwa.',
      confirmLabel: 'Rejesha',
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return;
    if (!context.mounted) return;

    final file = result.files.first;
    if (file.path == null) return;
    final json = jsonDecode(await File(file.path!).readAsString());
    if (json is! Map<String, dynamic>) {
      await AppDialogs.showSnack(context, 'Faili si nakala sahihi.', error: true);
      return;
    }

    await _run(
      context,
      ref,
      () => ref.read(backupControllerProvider.notifier).restoreFromJson(json),
    );
  }

  Widget _trailing(bool spinning) => spinning
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : const Icon(Icons.chevron_right, size: 20);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(backupControllerProvider);

    return Column(
      children: [
        SettingsTile(
          icon: Icons.share_outlined,
          title: 'Hamisha nakala',
          subtitle: 'Hifadhi data kwenye faili JSON',
          trailing: _trailing(progress.action == 'backup'),
          onTap: progress.busy
              ? null
              : () => _run(
                  context,
                  ref,
                  () => ref.read(backupControllerProvider.notifier).backUp(),
                ),
        ),
        SettingsTile(
          icon: Icons.file_download_outlined,
          title: 'Rejesha nakala',
          subtitle: 'Badilisha data na faili la JSON',
          trailing: _trailing(progress.action == 'restore'),
          onTap: progress.busy ? null : () => _confirmRestore(context, ref),
        ),
      ],
    );
  }
}
