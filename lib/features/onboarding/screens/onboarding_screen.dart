import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/pill_field.dart';
import '../../authentication/screens/login_screen.dart';
import 'register_screen.dart';

/// First-launch walkthrough: three illustrated slides that say what changes
/// for the user, not what the app contains.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const String routePath = '/onboarding';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const List<_Slide> _slides = [
    _Slide(
      image: 'assets/onboarding/slide1.png',
      fallbackIcon: Icons.receipt_long_rounded,
      title: 'Jua pesa yako inaenda wapi',
      subtitle:
          'Rekodi kila matumizi kwa sekunde chache — '
          'mwisho wa mwezi hutashangaa.',
    ),
    _Slide(
      image: 'assets/onboarding/slide2.png',
      fallbackIcon: Icons.shopping_basket_rounded,
      title: 'Panga kabla hujatumia',
      subtitle:
          'Weka bajeti na orodha ya manunuzi, kisha nunua ukiwa na uhakika.',
    ),
    _Slide(
      image: 'assets/onboarding/slide3.png',
      fallbackIcon: Icons.savings_rounded,
      title: 'Fikia malengo yako',
      subtitle: 'Lipa madeni, weka akiba, na uone maendeleo yako kila wiki.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToRegister() => context.push(RegisterScreen.routePath);
  void _goToLogin() => context.push(LoginScreen.routePath);

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                child: TextButton(
                  onPressed: _goToRegister,
                  child: Text(
                    'Skip',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) =>
                    _OnboardingSlide(slide: _slides[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
              child: isLast
                  // Final slide swaps the arrow for the real call to action.
                  ? Column(
                      children: [
                        _Dots(count: _slides.length, active: _page),
                        const SizedBox(height: 22),
                        PillButton(
                          label: 'Anza sasa',
                          onPressed: _goToRegister,
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        _Dots(count: _slides.length, active: _page),
                        const Spacer(),
                        NeumorphicBox(
                          onTap: _next,
                          shape: BoxShape.circle,
                          width: 64,
                          height: 64,
                          padding: EdgeInsets.zero,
                          depth: 7,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            color: scheme.primary,
                            size: 26,
                          ),
                        ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: AuthSwitchLink(
                prompt: 'Una akaunti tayari?',
                action: 'Ingia',
                onTap: _goToLogin,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({
    required this.image,
    required this.fallbackIcon,
    required this.title,
    required this.subtitle,
  });

  final String image;

  /// Shown until the exported artwork is dropped into assets/onboarding.
  final IconData fallbackIcon;
  final String title;
  final String subtitle;
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == active ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active
                  ? scheme.primary
                  : scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.slide});

  final _Slide slide;

  /// Warm backdrop the illustrations are drawn on.
  static const Color _canvas = Color(0xFFF7F4EA);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
      child: Column(
        children: [
          NeumorphicBox(
            borderRadius: 30,
            depth: 8,
            padding: const EdgeInsets.all(14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: AspectRatio(
                aspectRatio: 1.12,
                child: ColoredBox(
                  color: _canvas,
                  child: Image.asset(
                    slide.image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, _, _) => Center(
                      child: Icon(
                        slide.fallbackIcon,
                        size: 88,
                        color: scheme.primary.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 34),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
