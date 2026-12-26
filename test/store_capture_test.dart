// Shoots the app's own screens for store art, at every size and language the
// store set needs, through the real widget tree. No emulator, no imagined
// screen: what is written here is what `flutter test --update-goldens` renders
// from `lib/`, with the real Almarai and MaterialIcons faces loaded first.
//
//   flutter test --update-goldens test/store_capture_test.dart
//
// Files land in test/frames/ as <pass>_<locale>_<n>_<screen>.png.
//
// Two capture passes, both documented here because the sizes are the pass:
//   play  1170x2080  (0.5625, the ratio the 1080x1920 Play frame is cut at)
//   apple 1170x2900  (the harness window the fleet's Apple sets are shot
//                     through; the shipped Apple frame is 1290x2796)
// A capture size that is not the documented one silently changes the set, so
// the sizes live in PASSES and nowhere else.
//
// AIRPLANE MODE: this harness needs none. flutter_test blocks HTTP, and
// AdsInit.start() is only called from main.dart, which this test never runs -
// so no ad SDK has a network here and no ad can take the screen. The device
// path (tool/raw_captures.sh, driven by .github/workflows/raw_captures.yml)
// is the one that needs airplane mode, and it must assert that it took.
import 'dart:io';
import 'dart:typed_data';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/features/home/home_page.dart' show sectionTitle;
import 'package:asvabprep/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The capture passes. The name is the file prefix; the size is the pass.
const PASSES = <String, Size>{
  'play': Size(1170, 2080),
  'apple': Size(1170, 2900),
  'ipad': Size(2064, 2752),
};

/// Every language the listings carry. A frame whose language is not the
/// listing's language is a defect, so each pass is shot once per language.
const ALL_LOCALES = ['en', 'ar', 'es'];

/// A short iteration loop while a harness is being written: STORE_LOCALES=en
/// and STORE_PASSES=play shoot a subset. Unset, the set is the whole set.
List<String> _envList(String key, List<String> all) {
  final v = Platform.environment[key];
  if (v == null || v.trim().isEmpty) return all;
  return v.split(',').map((e) => e.trim()).where(all.contains).toList();
}

Future<void> _loadFonts() async {
  for (final family in ['Almarai', 'Roboto', 'Ahem']) {
    final loader = FontLoader(family);
    for (final path in [
      'assets/fonts/Almarai-Regular.ttf',
      'assets/fonts/Almarai-Bold.ttf',
    ]) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
  // icon glyphs come from the SDK's MaterialIcons font, which a test does not
  // load by itself (otherwise every icon draws as a box)
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final otf = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (otf.existsSync()) {
      final loader = FontLoader('MaterialIcons');
      loader.addFont(Future.value(ByteData.sublistView(await otf.readAsBytes())));
      await loader.load();
    }
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Tap a control that home and the briefing build lazily, so it can sit below
/// the fold on the shorter Play window. Scrolling to it first is what makes
/// the same harness work at both capture sizes.
Future<void> _tapOn(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await _settle(tester);
  await tester.tap(f);
  await _settle(tester);
}

/// Drag the page until a lazily built control exists. Home builds its station
/// plates on demand, so a plate below the fold is not in the tree yet.
Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  final list = find.byType(Scrollable).first;
  for (var k = 0; k < 25 && f.evaluate().isEmpty; k++) {
    await tester.drag(list, const Offset(0, -320));
    await tester.pump(const Duration(milliseconds: 200));
  }
  expect(f, findsWidgets, reason: 'the control should exist after scrolling');
  await _settle(tester);
}

Future<void> _pump(WidgetTester tester, String locale, Size size,
    {bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues(
      {'locale': locale, 'onboarding_done': onboarded});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  await _settle(tester);
}

/// Close the paywall and the discount sheet that can stand in front of home.
Future<void> _clearSheets(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    final close = find.byIcon(Icons.close);
    if (close.evaluate().isEmpty) return;
    await tester.tap(close.first);
    await _settle(tester);
  }
}

/// The button holding the correct choice of the question on screen.
///
/// The choices are laid out by the app's own rule for that bank index, so the
/// correct one is not in a fixed slot. Tapping the first button shot the
/// app's incorrect state the day the layout changed, so this finds the
/// question by its stem and taps the choice the app itself marks correct.
Finder _correctChoice() {
  for (var i = 0; i < bank.length; i++) {
    final q = bank[i];
    if (find.text(q.q).evaluate().isEmpty) continue;
    final laid = q.laidOut();
    final f = find.ancestor(
        of: find.text(laid.choices[laid.answer]),
        matching: find.byType(ElevatedButton));
    if (f.evaluate().isNotEmpty) return f.first;
  }
  return find.byType(ElevatedButton).first;
}

String _texts(WidgetTester tester) {
  final out = <String>[];
  for (final e in find.byType(Text).evaluate()) {
    final d = (e.widget as Text).data;
    if (d != null && d.isNotEmpty) out.add(d);
  }
  return out.take(40).join(' | ');
}

void main() {
  testWidgets('store captures: every screen, every language, both passes',
      (tester) async {
    await tester.runAsync(_loadFonts);

    final passes = Map.fromEntries(PASSES.entries
        .where((e) => _envList('STORE_PASSES', PASSES.keys.toList()).contains(e.key)));
    final locales = _envList('STORE_LOCALES', ALL_LOCALES);
    for (final pass in passes.entries) {
      for (final locale in locales) {
        var n = 0;
        Future<void> shot(String screen) async {
          n++;
          await expectLater(find.byType(MaterialApp),
              matchesGoldenFile('frames/${pass.key}_${locale}_${n.toString().padLeft(2, '0')}_$screen.png'));
        }

        // --- onboarding: three pages, the app's own first run -------------
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale, pass.value, onboarded: false);
        expect(find.byType(PageView), findsOneWidget,
            reason: 'onboarding should be a page view; texts: ${_texts(tester)}');
        await shot('onboarding1');
        // The button is the app's own localised string: it advances the page,
        // so the harness never depends on an English label in an Arabic run.
        final advance = find.byType(FilledButton).first;
        await tester.tap(advance);
        await _settle(tester);
        await shot('onboarding2');
        await tester.tap(advance);
        await _settle(tester);
        await shot('onboarding3');

        // --- home ---------------------------------------------------------
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale, pass.value);
        await _clearSheets(tester);
        expect(find.byType(Scrollable), findsWidgets,
            reason: 'home should be a scrollable route; texts: ${_texts(tester)}');
        await shot('home');

        // --- station one: briefing, question, explanation, next question --
        // Spanish home puts the station plates below the fold, so the plate is
        // not in the tree until the list is dragged: scroll, then tap.
        await _scrollTo(tester, find.byIcon(Icons.play_arrow));
        await _tapOn(tester, find.byIcon(Icons.play_arrow).first);
        await shot('briefing1');
        await _tapOn(tester, find.byIcon(Icons.play_arrow).first);
        expect(find.byType(ElevatedButton), findsWidgets,
            reason: 'the drill should show choices; texts: ${_texts(tester)}');
        await shot('question1');
        await _tapOn(tester, _correctChoice());
        await shot('answer1');
        // The app's own advance control: a labelled button, localised.
        final next = find.byType(FilledButton);
        if (next.evaluate().isNotEmpty) {
          await _tapOn(tester, next.first);
          await shot('question2');
          await _tapOn(tester, _correctChoice());
          await shot('answer2');
          final next2 = find.byType(FilledButton);
          if (next2.evaluate().isNotEmpty) {
            await _tapOn(tester, next2.first);
            await shot('question3');
          }
        }

        // --- a second station: its briefing and its first question --------
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale, pass.value);
        await _clearSheets(tester);
        // The second station, named by the app's own localised title so the
        // same line works in every language.
        final l = lookupAppLocalizations(Locale(locale));
        final second = find.textContaining(sectionTitle(l, 'Word knowledge'));
        await _scrollTo(tester, second);
        await _tapOn(tester, second.first);
        await shot('briefing2');
        await _tapOn(tester, find.byIcon(Icons.play_arrow).first);
        await shot('question4');

        // --- a third station, and the app's own wrong-answer state --------
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale, pass.value);
        await _clearSheets(tester);
        final third = find.textContaining(sectionTitle(l, 'Science'));
        await _scrollTo(tester, third);
        await _tapOn(tester, third.first);
        await shot('briefing3');
        await _tapOn(tester, find.byIcon(Icons.play_arrow).first);
        await shot('question5');
        // A choice the app does not mark correct: the explanation panel is the
        // error container, which is a different screen from the correct one.
        final correctEl = _correctChoice().evaluate().first;
        final buttons = find.byType(ElevatedButton);
        Finder? wrong;
        for (var i = 0; i < buttons.evaluate().length; i++) {
          if (!identical(buttons.evaluate().elementAt(i), correctEl)) {
            wrong = buttons.at(i);
            break;
          }
        }
        expect(wrong, isNotNull, reason: 'the drill should offer a wrong choice');
        await _tapOn(tester, wrong!);
        await shot('answerWrong');

        // --- one question from each remaining station --------------------
        // Ten Apple frames need ten different screens, and five question
        // screens from one station would be a thin set even when they are five
        // different questions. Each remaining station is one more screen.
        const rest = ['Paragraph', 'Mechanical', 'Electronics', 'Auto', 'Shop'];
        for (var k = 0; k < rest.length; k++) {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          await _pump(tester, locale, pass.value);
          await _clearSheets(tester);
          final plate = find.textContaining(sectionTitle(l, rest[k]));
          await _scrollTo(tester, plate);
          await _tapOn(tester, plate.first);
          await _tapOn(tester, find.byIcon(Icons.play_arrow).first);
          await shot('question_station${k + 6}');
        }

        // --- the timed mock, which is the app's other entry point ---------
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale, pass.value);
        await _clearSheets(tester);
        final mock = find.byIcon(Icons.timer_outlined);
        expect(mock, findsWidgets,
            reason: 'home should offer the timed mock; texts: ${_texts(tester)}');
        await _tapOn(tester, mock.first);
        await shot('mock1');
      }
    }
  },
      // A capture run writes frames; a plain `flutter test` must not compare
      // them, or the suite goes red every time a screen changes by a pixel.
      // Set STORE_CAPTURE=1 and pass --update-goldens to shoot the set.
      skip: Platform.environment['STORE_CAPTURE'] != '1',
      timeout: const Timeout(Duration(minutes: 10)));
}
