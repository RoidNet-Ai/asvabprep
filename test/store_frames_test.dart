// Renders the app's own screens to PNGs for store art (no emulator, no tofu):
// the real Almarai font is loaded before pumping, and the frames are written
// by `flutter test --update-goldens test/store_frames_test.dart`.
import 'dart:io';
import 'dart:typed_data';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  for (final entry in {
    'Almarai': ['assets/fonts/Almarai-Regular.ttf', 'assets/fonts/Almarai-Bold.ttf'],
  }.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final bytes = await File(path).readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

Future<void> _pump(WidgetTester tester, String locale) async {
  SharedPreferences.setMockInitialValues(
      {'locale': locale, 'onboarding_done': true});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  ));
  await tester.pumpAndSettle();
}

Future<void> _shot(WidgetTester tester, String name) async {
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('frames/$name.png'));
}

void main() {
  testWidgets('store frames: question and answer, en and ar', (tester) async {
    await _loadFonts();
    for (final locale in ['en', 'ar']) {
      await _pump(tester, locale);
      // home -> station (practice) -> start drill -> question
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.play_arrow).first);
      await tester.pumpAndSettle();
      await _shot(tester, '${locale}_question');
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();
      await _shot(tester, '${locale}_answer');
    }
  });
}
