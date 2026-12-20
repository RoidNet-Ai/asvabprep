// Store screenshot generator. Run with:
//   STORE_SHOTS=1 flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/<lang>/<name>.png at 1170x2532, the iPhone
// 6.1-inch class, and CI uploads them as the store-screenshots artifact.
//
// NOT part of the default test run: these are generated, not compared, so the
// suite excludes this file and CI runs it on its own.
//
// Two halves. Everything above the "asvabprep" line is generic - fonts, the
// phone surface, the pumping, the seed, the language loop - and belongs in the
// template every app shares. Below it, only the app's own screens and the one
// section the section screen opens on are app-specific.

import 'dart:io';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/config/app_config.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/features/home/home_page.dart';
import 'package:asvabprep/features/onboarding/onboarding_page.dart';
import 'package:asvabprep/features/quiz/quiz_page.dart';
import 'package:asvabprep/features/section/section_page.dart';
import 'package:asvabprep/features/settings/settings_page.dart';
import 'package:asvabprep/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ---------------------------------------------------------------- generic ---

/// The app's own typefaces, loaded from the repo so the frames show the app's
/// text rather than the test runner's placeholder glyphs.
Future<void> loadFonts() async {
  Future<ByteData> bytes(String path) =>
      Future.value(File(path).readAsBytesSync().buffer.asByteData());
  final almarai = FontLoader('Almarai')
    ..addFont(bytes('assets/fonts/Almarai-Regular.ttf'))
    ..addFont(bytes('assets/fonts/Almarai-Bold.ttf'));
  await almarai.load();
  final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final l = FontLoader('MaterialIcons')
      ..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()));
    await l.load();
  }
}

String _lang = 'en';
Brightness _bright = Brightness.light;

void phoneSurface(WidgetTester tester) {
  // 390x844 dp at 3x: the iPhone 6.1-inch class, so a frame shows what a phone
  // shows rather than a tablet layout.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Let the app's async work finish before the frame is taken. Without this a
/// capture shows a loading state - an empty list, a zero count - which is not
/// a screen a user ever sees, and a store frame that shows one is a lie.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
}

Widget _host(SharedPreferences prefs, Widget child) => ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme(_bright),
        locale: Locale(_lang),
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('es')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: child,
      ),
    );

/// One screen on a phone surface, with the app's theme and language.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs, {
  bool wait = true,
}) async {
  phoneSurface(tester);
  await tester.pumpWidget(_host(prefs, child));
  if (wait) await settle(tester);
}

/// The whole app, so a frame that includes the app's own shell (bottom bar,
/// banner) is captured with it rather than around it.
Future<void> pumpApp(
  WidgetTester tester,
  SharedPreferences prefs,
) async {
  phoneSurface(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  await settle(tester);
}

// -------------------------------------------------------------- asvabprep ---

/// The station the section frame opens: a section with questions in it.
const String stationSection = 'Math';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('generate store screenshots', (tester) async {
    await loadFonts();

    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'locale': 'en',
      // Two indexes answered wrong, so the home frame shows a live app with
      // work in it rather than a pristine first run.
      'wrong': <String>['3', '17'],
    });
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

    Future<void> shot(String name) => expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('screenshots/$_lang/$name.png'),
        );

    for (final lang in ['en', 'ar', 'es']) {
      _lang = lang;
      _bright = Brightness.light;

      await pumpApp(tester, prefs);
      await shot('01_home');

      await pumpScreen(
          tester, const SectionPage(section: stationSection), prefs);
      await shot('02_section');

      final indexes = FreeTier.indexesOf(stationSection).take(5).toList();
      await pumpScreen(
          tester,
          QuizPage(args: QuizArgs(indexes: indexes, mock: false)),
          prefs);
      await shot('03_quiz');

      // Answer the first question wrong, so the frame shows the explanation
      // the app gives on a wrong answer - the thing it sells.
      final wrongChoice = (bank[indexes.first].answer + 1) % 4;
      final choices = find.byType(ElevatedButton);
      expect(choices, findsWidgets,
          reason: 'the quiz screen must offer answer buttons');
      await tester.tap(choices.at(wrongChoice));
      await tester.pumpAndSettle();
      await shot('04_quiz_answered');

      await pumpScreen(tester, const SettingsPage(), prefs);
      await shot('05_settings');

      await pumpScreen(tester, const OnboardingPage(), prefs);
      await shot('06_onboarding');
    }

    // The timed mock, in English, last: it runs a periodic timer, so it gets a
    // fixed pump instead of pumpAndSettle, which would wait on that clock.
    _lang = 'en';
    _bright = Brightness.light;
    final mockIndexes = FreeTier.indexesOf('Arithmetic').take(25).toList();
    await pumpScreen(
        tester,
        QuizPage(args: QuizArgs(indexes: mockIndexes, mock: true)),
        prefs,
        wait: false);
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('screenshots/en/07_mock.png'));

    // The numbers a report has to reconcile against the source, printed so a
    // stale set is caught by reading the log rather than by remembering.
    // ignore: avoid_print
    print('SHOTS bank=${bank.length} '
        'station=$stationSection has ${FreeTier.indexesOf(stationSection).length} '
        'free=${FreeTier.freeCount(stationSection)} '
        'mock=${mockIndexes.length}x${AppConfig.mockSecondsPerQuestion}s');
  }, skip: Platform.environment['STORE_SHOTS'] != '1');
}
