import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartspend/core/theme/app_theme.dart';
import 'package:smartspend/core/utils/formatters.dart';
import 'package:smartspend/core/widgets/app_page.dart';
import 'package:smartspend/features/onboarding/screens/onboarding_screen.dart';
import 'package:smartspend/features/onboarding/screens/register_screen.dart';

void main() {
  group('Formatters', () {
    test('formats currency with the correct symbol', () {
      expect(Formatters.currency(1250, 'USD'), r'$1,250.00');
      expect(Formatters.currency(1250, 'NGN'), '₦1,250.00');
    });

    test('formats signed currency with sign and absolute value', () {
      expect(Formatters.signedCurrency(50, 'USD'), r'+$50.00');
      expect(Formatters.signedCurrency(-50, 'USD'), r'−$50.00');
    });

    test('compacts large currency amounts', () {
      expect(Formatters.compactCurrency(12500, 'USD'), r'$12.5K');
    });
  });

  testWidgets('AppTheme light and dark schemes build', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const Scaffold(body: Center(child: Text('MatumiziLeo'))),
      ),
    );
    expect(find.text('MatumiziLeo'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('MatumiziLeo'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('AppPage renders scrollable content with padding', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: child ?? const SizedBox.shrink(),
          breakpoints: const [
            Breakpoint(start: 0, end: 599, name: MOBILE),
            Breakpoint(start: 600, end: 1023, name: TABLET),
            Breakpoint(start: 1024, end: double.infinity, name: DESKTOP),
          ],
        ),
        home: const ResponsiveScope(),
      ),
    );
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders the first slide and Skip', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('Jua pesa yako inaenda wapi'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    // The sign-in escape hatch is on every slide.
    expect(find.textContaining('Una akaunti tayari?'), findsOneWidget);
  });

  testWidgets('RegisterScreen shows profile fields and every currency', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => ResponsiveBreakpoints.builder(
            child: child ?? const SizedBox.shrink(),
            breakpoints: const [
              Breakpoint(start: 0, end: 599, name: MOBILE),
              Breakpoint(start: 600, end: 1023, name: TABLET),
              Breakpoint(start: 1024, end: double.infinity, name: DESKTOP),
            ],
          ),
          home: const RegisterScreen(),
        ),
      ),
    );
    expect(find.text('First name'), findsOneWidget);
    expect(find.text('Last name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);

    // The currency chips sit below the password fields now — scroll them
    // into the built range before asserting.
    await tester.dragUntilVisible(
      find.textContaining('TZS'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    for (final code in const [
      'TZS',
      'USD',
      'JPY',
      'KES',
      'UGX',
      'ZAR',
      'EUR',
      'GBP',
      'CNY',
    ]) {
      expect(find.textContaining(code), findsOneWidget);
    }
  });
}

/// Wraps [AppPage] in the responsive breakpoints it depends on.
class ResponsiveScope extends StatelessWidget {
  const ResponsiveScope({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: AppPage(child: const Text('Hello')));
  }
}
