import 'package:flutter_localizations/flutter_localizations.dart'
    hide
        GlobalMaterialLocalizations,
        GlobalWidgetsLocalizations,
        GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/banner_ad_bar.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/billing/billing.dart';
import 'core/config/app_config.dart';
import 'core/state/app_state.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/app_localizations.dart';

/// Deep navy + gold identity, distinct from sibling exam apps.
ThemeData _theme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1B2A6B),
    brightness: brightness,
  ).copyWith(secondary: const Color(0xFFF2A900));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Almarai',
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 17),
      bodyMedium: TextStyle(fontSize: 15),
    ),
  );
}

final _routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final done = ref.read(onboardingProvider);
      if (!done && state.matchedLocation != '/onboarding') {
        return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
      ShellRoute(
        builder: (context, state, child) => _Shell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomePage()),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ],
      ),
      GoRoute(
        path: '/quiz',
        builder: (_, state) => QuizPage(args: state.extra! as QuizArgs),
      ),
      GoRoute(
        path: '/paywall',
        builder: (_, state) =>
            PaywallPage(discount: state.extra == 'discount'),
      ),
    ],
  );
});

class AsvabApp extends ConsumerWidget {
  const AsvabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final pro = ref.watch(billingProvider).pro;
    FullScreenAds.premium = pro;
    return MaterialApp.router(
      title: AppConfig.appNameEn,
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      locale: Locale(locale),
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('es')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(_routerProvider),
    );
  }
}

/// Slim bottom bar with the banner directly above it. The banner
/// collapses to nothing until an ad loads, and Pro removes both ads.
class _Shell extends ConsumerWidget {
  const _Shell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).matchedLocation;
    final index = location == '/settings' ? 1 : 0;
    FullScreenAds.canShowAppOpen = () => index == 0;
    return Scaffold(
      body: child,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdBar(),
          NavigationBar(
            height: 60,
            selectedIndex: index,
            onDestinationSelected: (i) =>
                context.go(i == 0 ? '/' : '/settings'),
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home_outlined), label: l.home),
              NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  label: l.settings),
            ],
          ),
        ],
      ),
    );
  }
}
