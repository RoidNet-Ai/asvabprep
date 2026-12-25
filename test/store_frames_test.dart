// Renders the app's own screens to PNGs for store art (no emulator, no tofu):
// the real Almarai font is loaded before pumping, and the frames are written
// by `flutter test --update-goldens test/store_frames_test.dart`.
// Pumps are bounded on purpose: the app has animations that never settle.
import 'dart:io';
import 'dart:typed_data';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/bank_view.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/core/question_signature.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The button holding the correct choice of the question on screen.
///
/// The choices are laid out by a hash of the stem, so the correct one is not in
/// a fixed slot. Tapping the first button shot the app's incorrect state the day
/// the layout changed, so this finds the question by its stem and taps the
/// choice the app itself marks correct.
Finder _correctChoice() {
  for (final q in bankView) {
    if (find.text(q.q).evaluate().isEmpty) continue;
    final f = find.ancestor(
        of: find.text(q.choices[q.answer]),
        matching: find.byType(ElevatedButton));
    if (f.evaluate().isNotEmpty) return f.first;
  }
  return find.byType(ElevatedButton).first;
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
    final otf = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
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

Future<void> _pump(WidgetTester tester, String locale,
    {Map<String, Object> extra = const {}}) async {
  SharedPreferences.setMockInitialValues(
      {'locale': locale, 'onboarding_done': true, ...extra});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  await _settle(tester);
}

String _texts(WidgetTester tester) {
  final out = <String>[];
  for (final e in find.byType(Text).evaluate()) {
    final d = (e.widget as Text).data;
    if (d != null && d.isNotEmpty) out.add(d);
  }
  return out.take(40).join(' | ');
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

Future<void> _shot(WidgetTester tester, String name) async {
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('frames/$name.png'));
}

void main() {
  // The frames must be reproducible: the app permutes the choices once per
  // launch, so the harness pins the seed and the PNGs match run to run.
  setUpAll(() => pinBankSeed(7));

  testWidgets('store frames: question and answer, en and ar', (tester) async {
    // real file IO must run outside the fake-async zone or it never completes
    await tester.runAsync(_loadFonts);
    // es is not captured: with locale 'es' the flow breaks at the question step
    // (the tap misses and no ElevatedButton is found), so there is nothing to
    // shoot until the Spanish layout is fixed. Left as its own defect.
    for (final locale in ['en', 'ar']) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await _pump(tester, locale);
      await _clearSheets(tester);
      expect(find.byIcon(Icons.play_arrow), findsWidgets,
          reason: 'home should list stations; texts: ${_texts(tester)}');
      await _shot(tester, '${locale}_home');
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await _settle(tester);
      expect(find.byIcon(Icons.play_arrow), findsWidgets,
          reason: 'section page should offer the drill');
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await _settle(tester);
      await _shot(tester, '${locale}_question');
      expect(find.byType(ElevatedButton), findsWidgets,
          reason: 'quiz should show choices');
      await tester.tap(_correctChoice());
      await _settle(tester);
      await _shot(tester, '${locale}_answer');
      // A third clean screen: the next question. Home is not captured for
      // store art - it carries free-tier counts and a Go Pro button.
      final next = find.text('Next');
      if (next.evaluate().isNotEmpty) {
        await tester.tap(next.first);
        await _settle(tester);
        await _shot(tester, '${locale}_question2');
        // A third, different question, so no two phones in a panel repeat.
        await tester.tap(find.byType(ElevatedButton).first);
        await _settle(tester);
        final next2 = find.text('Next');
        if (next2.evaluate().isNotEmpty) {
          await tester.tap(next2.first);
          await _settle(tester);
          await _shot(tester, '${locale}_question3');
        }
      }
      // Two other stations, so a panel can show breadth instead of one drill.
      // English only: the store set is English, and the Arabic chrome would not
      // find English station titles.
      final others = locale == 'en' ? ['Word Knowledge', 'General Science'] : <String>[];
      for (var i = 0; i < others.length; i++) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await _pump(tester, locale);
        await _clearSheets(tester);
        final plate = find.textContaining(others[i]);
        // Home builds its station plates lazily, so drag until the plate exists.
        final list = find.byType(Scrollable).first;
        for (var k = 0; k < 25 && plate.evaluate().isEmpty; k++) {
          await tester.drag(list, const Offset(0, -380));
          await tester.pump(const Duration(milliseconds: 200));
        }
        expect(plate, findsWidgets, reason: 'home should list ${others[i]}');
        await _settle(tester);
        await tester.tap(plate.first, warnIfMissed: false);
        await _settle(tester);
        final drill = find.byIcon(Icons.play_arrow);
        expect(drill, findsWidgets,
            reason: '${others[i]} briefing should offer the drill');
        await tester.tap(drill.first);
        await _settle(tester);
        await _shot(tester, '${locale}_other$i');
      }
      // The review screen, with two questions the learner got wrong. The list is
      // keyed by question signature rather than by bank index, so the seed is the
      // signatures of two real questions - which is also what keeps this frame
      // pointing at the same questions after the bank changes.
      //
      // This frame is NOT store art yet, and it is kept for a different reason: the
      // header reads "Question 1 of 2", so both signatures resolved to bank indexes
      // and the frame is an end-to-end test of the keying rather than a unit test of
      // it. As art it is a duplicate - the drill's app bar gets the same questionOf
      // string as a practice question (lib/features/quiz/quiz_page.dart:79-81), so a
      // review question is indistinguishable from a practice one. Recorded as a code
      // item in docs/HANDOVER-2026-12-22.md; when that app bar says it is a review,
      // this frame becomes the review frame and can go in the set.
      if (locale == 'en') {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        final sigs = [for (final q in bankView.take(2)) questionSignature(q)];
        await _pump(tester, locale, extra: {'wrong_v2': sigs});
        await _clearSheets(tester);
        // The tile is labelled from the arb: "After-action review • N questions
        // to fix". Finding it by the label the app actually renders, not by an
        // English guess, is what the first run of this frame got wrong.
        final mistakes = find.textContaining('After-action review');
        expect(mistakes, findsWidgets,
            reason: 'home should offer the review drill; texts: ${_texts(tester)}');
        await tester.ensureVisible(mistakes.first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(mistakes.first);
        await _settle(tester);
        expect(find.byType(ElevatedButton), findsWidgets,
            reason: 'the review should show a question; texts: ${_texts(tester)}');
        await _shot(tester, '${locale}_review');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
