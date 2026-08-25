import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/pill_field.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../../onboarding/screens/register_screen.dart';

/// Log in to an existing account (created via [RegisterScreen]).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const String routePath = '/login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      // Check if profile exists locally.
      final profile =
          await ref.read(userProfileRepositoryProvider).getProfile();
      if (profile == null) {
        if (mounted) {
          await AppDialogs.showSnack(
            context,
            'Hakuna akaunti. Tafadhali jiunge kwanza.',
            error: true,
          );
        }
        return;
      }
      if (mounted) {
        ref.read(onboardingControllerProvider.notifier).setComplete();
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.showSnack(
          context,
          'Hitilafu: $e',
          error: true,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppPage(
      scrollable: false,
      appBar: AppBar(title: const Text('Ingia')),
      child: Form(
        key: _formKey,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Karibu Tena',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ingia kwenye akaunti yako ya Matumizi Leo.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                AuthSwitchLink(
                  prompt: "Huna akaunti?",
                  action: 'Jiunge',
                  emphasiseAll: true,
                  onTap: _saving
                      ? null
                      : () => context.push(RegisterScreen.routePath),
                ),
                const SizedBox(height: 20),
                PillButton(
                  label: 'Ingia',
                  icon: Icons.arrow_forward_rounded,
                  busy: _saving,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
