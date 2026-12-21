// Store-art screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/<locale>_<screen>.png.
// Not part of the default test run (goldens are generated, not compared).
//
// These are the app's real screens: the same widgets, theme and router the
// shipped app builds, pumped at phone size (390x844 dp at 3x) in each store
// language. Nothing is drawn by hand and no screen is edited afterwards.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/features/home/home_page.dart';
import 'package:asvabprep/features/quiz/quiz_page.dart';

Future<void> _loadFonts() async {
  Future<ByteData> b(String path) async =>
      ByteData.sublistView(File(path).readAsBytesSync());

  // The app ships Almarai for both Latin and Arabic.
  final almarai = FontLoader('Almarai')
    ..addFont(b('assets/fonts/Almarai-Regular.ttf'))
    ..addFont(b('assets/fonts/Almarai-Bold.ttf'));
  await almarai.load();

  // A missing icon font is fatal, not skipped: without it every icon in every
  // frame is an empty box and the capture still passes.
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = root == null || root.isEmpty
      ? null
      : File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons == null || !icons.existsSync()) {
    throw StateError('MaterialIcons font not found under FLUTTER_ROOT: $root');
  }
  final l = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
  await l.load();
}

Future<void> _pumpApp(WidgetTester tester, String locale) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_done': true,
    'locale': locale,
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1170, 2532); // 390x844 dp at 3x
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  for (final locale in ['en', 'ar']) {
    testWidgets('$locale home', (tester) async {
      await _pumpApp(tester, locale);
      // Bring the station list into frame: that is the screen that shows
      // progress per section.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
      await tester.pumpAndSettle();
      await expectLater(find.byType(AsvabApp),
          matchesGoldenFile('screenshots/${locale}_home.png'));
    });

    testWidgets('$locale quiz', (tester) async {
      await _pumpApp(tester, locale);
      final index = FreeTier.indexesOf('Word knowledge').first;
      final ctx = tester.element(find.byType(HomePage));
      GoRouter.of(ctx).push('/quiz', extra: QuizArgs(indexes: [index], mock: false));
      await tester.pumpAndSettle();
      // Answer it so the explanation plate is on screen.
      await tester.tap(find.byType(ElevatedButton).at(bank[index].answer));
      await tester.pumpAndSettle();
      await expectLater(find.byType(AsvabApp),
          matchesGoldenFile('screenshots/${locale}_quiz.png'));
    });
  }
}
