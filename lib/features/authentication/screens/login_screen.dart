import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/pill_field.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../../onboarding/screens/register_screen.dart';
import '../services/local_account_service.dart';

/// Log in to an existing account (created via [RegisterScreen]).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const String routePath = '/login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final email = _email.text.trim();
      final accounts = ref.read(localAccountServiceProvider);
      final account = await accounts.accountByEmail(email);
      if (account == null) {
        if (mounted) {
          await AppDialogs.showSnack(
            context,
            'Hakuna akaunti kwa barua pepe hii. Bonyeza "Sign up" kuanza.',
            error: true,
          );
        }
        return;
      }
      final ok = await accounts.verifyPassword(
        email: email,
        password: _password.text,
      );
      if (!ok) {
        if (mounted) {
          await AppDialogs.showSnack(
            context,
            'Barua pepe au neno la siri si sahihi.',
            error: true,
          );
        }
        return;
      }

      final repo = ref.read(userProfileRepositoryProvider);
      await repo.create(
        id: account.id,
        firstName: account.firstName,
        lastName: account.lastName,
        email: account.email,
        phone: account.phone,
        currencyCode: account.currencyCode,
      );
      await ref.read(settingsProvider.notifier).setCurrency(account.currencyCode);
      ref.read(onboardingControllerProvider.notifier).setComplete();
      if (mounted) {
        context.go('/');
        await AppDialogs.showSnack(context, 'Karibu tena! 👋');
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.showSnack(
          context,
          'Imeshindwa kuingia: $e',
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
      // Not AppPage's own scroll view: the form is centred in whatever height
      // is left, and only scrolls when the keyboard squeezes it.
      scrollable: false,
      appBar: AppBar(title: const Text('Log in')),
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
                  'Welcome back',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Log in to your Smart Spend account.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                PillField(
                  controller: _email,
                  hintText: 'Email',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your email'
                      : null,
                ),
                const SizedBox(height: 18),
                PillField(
                  controller: _password,
                  hintText: 'Password',
                  icon: Icons.lock_outline,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your password' : null,
                ),
                const SizedBox(height: 28),
                AuthSwitchLink(
                  prompt: "Don't have an account?",
                  action: 'Sign up',
                  emphasiseAll: true,
                  onTap: _saving
                      ? null
                      : () => context.push(RegisterScreen.routePath),
                ),
                const SizedBox(height: 20),
                PillButton(
                  label: 'Log in',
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
