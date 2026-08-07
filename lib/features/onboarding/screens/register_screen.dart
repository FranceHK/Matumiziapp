import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/security_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/pill_field.dart';
import '../../authentication/screens/login_screen.dart';
import '../../authentication/services/auth_api_service.dart';
import '../providers/onboarding_providers.dart';

/// Currencies offered at sign-up, laid out three to a row.
const List<({String code, String name, String flag})> signUpCurrencies = [
  (code: 'TZS', name: 'Tanzanian Shilling', flag: '🇹🇿'),
  (code: 'USD', name: 'US Dollar', flag: '🇺🇸'),
  (code: 'JPY', name: 'Japanese Yen', flag: '🇯🇵'),
  (code: 'KES', name: 'Kenyan Shilling', flag: '🇰🇪'),
  (code: 'UGX', name: 'Ugandan Shilling', flag: '🇺🇬'),
  (code: 'ZAR', name: 'South African Rand', flag: '🇿🇦'),
  (code: 'EUR', name: 'Euro', flag: '🇪🇺'),
  (code: 'GBP', name: 'British Pound', flag: '🇬🇧'),
  (code: 'CNY', name: 'Chinese Yuan', flag: '🇨🇳'),
];

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  static const String routePath = '/register';

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  String _currency = 'TZS';
  bool _saving = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final auth = await ref
          .read(authApiServiceProvider)
          .signup(
            email: _email.text.trim(),
            password: _password.text,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
            currencyCode: _currency,
          );
      await ref.read(secureStorageProvider).write('auth_token', auth.token);

      final repo = ref.read(userProfileRepositoryProvider);
      await repo.create(
        id: auth.id,
        firstName: auth.firstName,
        lastName: auth.lastName,
        email: auth.email,
        phone: auth.phone,
        currencyCode: auth.currencyCode,
      );
      await ref.read(settingsProvider.notifier).setCurrency(_currency);
      ref.read(onboardingControllerProvider.notifier).setComplete();
      if (mounted) {
        context.go('/');
        await AppDialogs.showSnack(context, 'Karibu Smart Spend! 🎉');
      }
    } on AuthApiException catch (e) {
      if (mounted) {
        await AppDialogs.showSnack(context, e.message, error: true);
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.showSnack(
          context,
          'Imeshindwa kufungua akaunti: $e',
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
      appBar: AppBar(
        leadingWidth: 72,
        leading: Navigator.of(context).canPop()
            ? Padding(
                padding: const EdgeInsets.only(left: 16),
                child: NeumorphicBox(
                  onTap: () => Navigator.of(context).pop(),
                  shape: BoxShape.circle,
                  width: 44,
                  height: 44,
                  padding: EdgeInsets.zero,
                  depth: 5,
                  child: const Icon(Icons.arrow_back_rounded, size: 22),
                ),
              )
            : null,
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text('Create account'),
        ),
      ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 16, bottom: 32),
          children: [
            PillField(
              controller: _firstName,
              hintText: 'First name',
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter your first name'
                  : null,
            ),
            const SizedBox(height: 16),
            PillField(
              controller: _lastName,
              hintText: 'Last name',
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter your last name'
                  : null,
            ),
            const SizedBox(height: 16),
            PillField(
              controller: _email,
              hintText: 'Email',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Enter your email';
                if (!_emailRegExp.hasMatch(value)) return 'Enter a valid email';
                return null;
              },
            ),
            const SizedBox(height: 16),
            PillField(
              controller: _phone,
              hintText: 'Phone number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 7) return 'Enter a valid phone number';
                return null;
              },
            ),
            const SizedBox(height: 16),
            PillField(
              controller: _password,
              hintText: 'Password',
              icon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.length < 6)
                  ? 'Password must be at least 6 characters'
                  : null,
            ),
            const SizedBox(height: 16),
            PillField(
              controller: _confirmPassword,
              hintText: 'Confirm password',
              icon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  v != _password.text ? 'Passwords do not match' : null,
            ),
            const SizedBox(height: 24),
            AuthSwitchLink(
              prompt: 'Already have an account?',
              action: 'Log in',
              onTap: _saving ? null : () => context.push(LoginScreen.routePath),
            ),
            const SizedBox(height: 28),
            Text(
              'What currency do you use?',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose your main currency to start with.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            _CurrencyGrid(
              selected: _currency,
              onSelect: (code) => setState(() => _currency = code),
            ),
            const SizedBox(height: 28),
            PillButton(
              label: 'Create account',
              icon: Icons.check_rounded,
              busy: _saving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

final _emailRegExp = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

/// Currency picker laid out three to a row, the chosen one filled in accent.
class _CurrencyGrid extends StatelessWidget {
  const _CurrencyGrid({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        for (var row = 0; row * 3 < signUpCurrencies.length; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (var col = 0; col < 3; col++) ...[
                  if (col > 0) const SizedBox(width: 12),
                  Expanded(
                    child: row * 3 + col < signUpCurrencies.length
                        ? Builder(
                            builder: (context) {
                              final c = signUpCurrencies[row * 3 + col];
                              final isSelected = c.code == selected;
                              return NeumorphicBox(
                                onTap: () => onSelect(c.code),
                                color: isSelected ? scheme.primary : null,
                                borderRadius: 100,
                                depth: isSelected ? 5 : 3,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Center(
                                  child: Text(
                                    c.code,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: isSelected
                                          ? scheme.onPrimary
                                          : scheme.onSurface,
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
