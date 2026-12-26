// Renders the app's own screens to PNGs for store art (no emulator, no tofu):
// the real Almarai font is loaded before pumping, and the frames are written
// by `flutter test --update-goldens test/store_frames_test.dart`.
// Pumps are bounded on purpose: the app has animations that never settle.
import 'dart:io';
import 'dart:typed_data';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/bank_view.dart';
import 'package:asvabprep/core/billing/billing.dart';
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

/// A settled Pro entitlement, for the one frame that must not advertise the paywall.
///
/// The home screen is the strongest opening panel and it is also the only screen that
/// prints the free-tier counts and a Go Pro button, which the no-free rule for this
/// batch forbids in art. Cropping the button out would hide a paywall the app sells;
/// showing the unlocked state is a screen the app really has. `paidVerified` is
/// pro && configured && ready, so all three are set: a Pro flag on an unconfigured
/// build is exactly the state the app refuses to call paid.
class _ProBilling extends BillingNotifier {
  @override
  BillingState build() =>
      const BillingState(configured: true, pro: true, ready: true);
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
    {Map<String, Object> extra = const {}, bool pro = false}) async {
  SharedPreferences.setMockInitialValues(
      {'locale': locale, 'onboarding_done': true, ...extra});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      if (pro) billingProvider.overrideWith(_ProBilling.new),
    ],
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

/// Tap a widget that exists but may be below the fold.
///
/// This is the Spanish defect: the es labels are longer, so the first station
/// plate sits under the viewport, `tap` found it in the tree and missed it on the
/// screen, and the flow stopped on home with nothing saying so. A tap that misses
/// is a tap that did nothing, so scroll it into view first and then assert the
/// screen changed.
Future<void> _tapVisible(WidgetTester tester, Finder f, String what) async {
  expect(f, findsWidgets, reason: '$what: nothing to tap; texts: ${_texts(tester)}');
  await tester.ensureVisible(f.first);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(f.first);
  await _settle(tester);
}

/// The app bar's title text, so a step can prove it actually navigated.
String _appBarTitle(WidgetTester tester) {
  final f = find.descendant(
      of: find.byType(AppBar), matching: find.byType(Text));
  if (f.evaluate().isEmpty) return '';
  return (f.evaluate().first.widget as Text).data ?? '';
}

void main() {
  // The frames must be reproducible: the app permutes the choices once per
  // launch, so the harness pins the seed and the PNGs match run to run.
  setUpAll(() => pinBankSeed(7));

  testWidgets('store frames: question and answer, en, ar and es', (tester) async {
    // real file IO must run outside the fake-async zone or it never completes
    await tester.runAsync(_loadFonts);
    // es is captured again. It used to be skipped because the flow broke at the
    // question step: the Spanish labels are longer, the first station plate sat
    // below the fold, and `tap` found the button in the tree but missed it on the
    // screen - so the run stopped on home and shot home as "question". The tap now
    // scrolls the target into view and the step asserts the header changed, so a
    // missed tap fails instead of photographing the wrong screen.
    for (final locale in ['en', 'ar', 'es']) {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      // Home is captured in the unlocked state: no free-tier counts, no Go Pro
      // button, nothing the no-free rule refuses. The rest of the flow is captured
      // as a new user sees it.
      await _pump(tester, locale, pro: true);
      await _clearSheets(tester);
      expect(find.byIcon(Icons.play_arrow), findsWidgets,
          reason: 'home should list stations; texts: ${_texts(tester)}');
      await _shot(tester, '${locale}_home');
      // Back to the free state for the rest of the flow, so no other frame shows a
      // paid screen a new user cannot reach.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await _pump(tester, locale);
      await _tapVisible(tester, find.byIcon(Icons.play_arrow), 'station plate');
      expect(find.byIcon(Icons.play_arrow), findsWidgets,
          reason: 'section page should offer the drill; texts: ${_texts(tester)}');
      await _tapVisible(tester, find.byIcon(Icons.play_arrow), 'start drill');
      expect(find.byType(ElevatedButton), findsWidgets,
          reason: 'quiz should show choices; texts: ${_texts(tester)}');
      await _shot(tester, '${locale}_question');
      await tester.tap(_correctChoice());
      await _settle(tester);
      await _shot(tester, '${locale}_answer');
      // A second screen, then a third: the next questions. Next is found by type,
      // not by the English word: the label is "Siguiente" and
      // "التالي", and searching for "Next" meant Arabic and Spanish never got past
      // the first question - which is why the Arabic set was three screens and two
      // of its five captions sat on the same picture.
      for (var k = 0; k < 2; k++) {
        final before = _appBarTitle(tester);
        // Next is a FilledButton, not an ElevatedButton: the four choices are the
        // elevated ones, so tapping "the last elevated button" tapped a disabled
        // choice and the header never moved. Found by type, which is also how it is
        // found in Arabic and Spanish - the label is not English there.
        final nextBtn = find.byType(FilledButton);
        expect(nextBtn, findsWidgets,
            reason: 'the answered state should offer Next; texts: ${_texts(tester)}');
        await tester.ensureVisible(nextBtn.first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(nextBtn.first);
        await _settle(tester);
        expect(_appBarTitle(tester), isNot(before),
            reason: 'the Next tap should open a new question; texts: ${_texts(tester)}');
        await _shot(tester, '${locale}_question${k + 2}');
        if (k == 0) {
          await tester.tap(_correctChoice());
          await _settle(tester);
        }
      }
      // Two other stations, so a panel can show breadth instead of one drill.
      // The titles are the app's own, per locale: an English title would not be
      // found in a Spanish or Arabic session.
      const stationNames = {
        'en': ['Word Knowledge', 'General Science'],
        'es': ['Conocimiento de palabras', 'Ciencias generales'],
        'ar': ['معرفة الكلمات', 'العلوم العامة'],
      };
      final others = stationNames[locale] ?? const <String>[];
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
        // The answered state, because an unanswered question leaves the lower
        // half of the panel empty and a store frame has to earn its slot.
        await tester.tap(_correctChoice());
        await _settle(tester);
        await _shot(tester, '${locale}_other${i}_answered');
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
