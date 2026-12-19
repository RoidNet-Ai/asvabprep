import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/ads/banner_ad_bar.dart';
import 'core/ads/fullscreen_ads.dart';
import 'core/billing/billing.dart';
import 'core/config/app_config.dart';
import 'core/state/app_state.dart';
import 'core/widgets/mission_ui.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'features/quiz/quiz_page.dart';
import 'features/section/section_page.dart';
import 'features/settings/settings_page.dart';
import 'l10n/app_localizations.dart';

/// Military identity: deep navy + olive + earth gold on warm paper,
/// sharp cut-corner plates and stencil tags. Deliberately unlike the
/// soft rounded template of the sibling exam apps.
ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: MissionColors.navy,
    brightness: brightness,
  ).copyWith(
    primary: dark ? MissionColors.goldBright : MissionColors.navy,
    onPrimary: dark ? MissionColors.navy : MissionColors.paper,
    secondary: MissionColors.olive,
    onSecondary: Colors.white,
    tertiary: MissionColors.gold,
    surface: dark ? MissionColors.navySoft : Colors.white,
  );
  final buttonShape = WidgetStatePropertyAll(cutShape(cut: 10));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? MissionColors.navy : MissionColors.paper,
    fontFamily: 'Almarai',
    appBarTheme: const AppBarTheme(
      backgroundColor: MissionColors.navy,
      foregroundColor: MissionColors.paper,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: MissionColors.paper,
        fontSize: 21,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.4,
      ),
    ),
    cardTheme: CardThemeData(
      shape: cutShape(
        side: BorderSide(color: MissionColors.olive.withValues(alpha: 0.45)),
      ),
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: buttonShape,
        backgroundColor: const WidgetStatePropertyAll(MissionColors.oliveDark),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: buttonShape,
        side: const WidgetStatePropertyAll(
          BorderSide(color: MissionColors.olive, width: 1.6),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
      titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
      titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(fontSize: 17),
      bodyMedium: TextStyle(fontSize: 15),
    ),
  );
}

/// Public handle for the screenshot test: it pumps the real app and drives
/// this router, so captures show the real shell, theme and routes.
final appRouterProvider = _routerProvider;

/// Public handle on the app theme, for the same reason as [appRouterProvider].
ThemeData asvabTheme(Brightness brightness) => _theme(brightness);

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
        path: '/section',
        builder: (_, state) => SectionPage(section: state.extra! as String),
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
  const AsvabApp({super.key, this.themeBuilder});

  /// Screenshot tests pass a theme whose text styles all name a real font;
  /// the app itself leaves this null and uses [_theme].
  final ThemeData Function(Brightness)? themeBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final pro = ref.watch(billingProvider).pro;
    FullScreenAds.premium = pro;
    return MaterialApp.router(
      title: AppConfig.appNameEn,
      debugShowCheckedModeBanner: false,
      theme: (themeBuilder ?? _theme)(Brightness.light),
      darkTheme: (themeBuilder ?? _theme)(Brightness.dark),
      locale: Locale(locale),
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('es')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(_routerProvider),
    );
  }
}

/// Slim navy bottom bar (mission map / HQ settings) with the banner
/// directly above it. The banner collapses to nothing until an ad
/// loads, and Pro removes ads.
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
            backgroundColor: MissionColors.navy,
            indicatorColor: MissionColors.gold,
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                color: states.contains(WidgetState.selected)
                    ? MissionColors.goldBright
                    : MissionColors.paper.withValues(alpha: 0.75),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            selectedIndex: index,
            onDestinationSelected: (i) =>
                context.go(i == 0 ? '/' : '/settings'),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.map_outlined,
                    color: MissionColors.paper),
                selectedIcon:
                    const Icon(Icons.map, color: MissionColors.navy),
                label: l.home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.tune_outlined,
                    color: MissionColors.paper),
                selectedIcon:
                    const Icon(Icons.tune, color: MissionColors.navy),
                label: l.settings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
