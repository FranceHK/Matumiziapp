import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/providers/notification_provider.dart';
import 'core/providers/settings_provider.dart';
import 'core/routers/app_router.dart';
import 'core/services/app_lock_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const MatumiziLeoApp(),
    ),
  );
}

/// Root widget: wires Riverpod, theming and the GoRouter shell.
class MatumiziLeoApp extends ConsumerStatefulWidget {
  const MatumiziLeoApp({super.key});

  @override
  ConsumerState<MatumiziLeoApp> createState() => _MatumiziLeoAppState();
}

class _MatumiziLeoAppState extends ConsumerState<MatumiziLeoApp> {
  @override
  void initState() {
    super.initState();
    // A reminder's text is fixed when it is scheduled, so it is rebuilt from
    // the newest data on every launch. Failures here must never block the UI.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ref.read(reminderControllerProvider.notifier).sync();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsProvider);
    final themeMode = switch (settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return AppLockGate(
      child: MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeMode,
        routerConfig: router,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('fr'),
          Locale('de'),
          Locale('es'),
          Locale('ja'),
          Locale('zh'),
          Locale('hi'),
        ],
        builder: (context, child) => ResponsiveBreakpoints.builder(
          child: child ?? const SizedBox.shrink(),
          breakpoints: const [
            Breakpoint(start: 0, end: 599, name: MOBILE),
            Breakpoint(start: 600, end: 1023, name: TABLET),
            Breakpoint(start: 1024, end: double.infinity, name: DESKTOP),
          ],
        ),
      ),
    );
  }
}
