// App Store capture generator (not part of the default test run).
//   flutter test test/store_capture_test.dart --update-goldens
// Writes store_captures/question_<lang>.png at 1170x2532: one bank question
// answered, with its explanation open. Copy to store/ios/captures/<lang>.png.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/l10n/app_localizations.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/features/quiz/quiz_page.dart';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await icons.load();
  // Widgets that build a TextStyle without a family fall back to the engine's
  // default, which in a test is the Ahem placeholder that paints solid blocks.
  // Registering the real face under that name makes those runs render.
  for (final fam in ['Roboto', 'Ahem']) {
    final f = FontLoader(fam)
      ..addFont(
        File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf')
            .readAsBytes()
            .then((b) => ByteData.view(b.buffer)),
      );
    await f.load();
  }
  final ahem = FontLoader('Ahem')
    ..addFont(
      File('assets/fonts/Almarai-Regular.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    );
  await ahem.load();
  for (final w in ['Regular', 'Bold']) {
    final loader = FontLoader('Almarai')
      ..addFont(
        File('assets/fonts/Almarai-$w.ttf')
            .readAsBytes()
            .then((b) => ByteData.view(b.buffer)),
      );
    await loader.load();
  }
}

/// A bank item with no money in it: one arithmetic question is a word problem
/// priced in dollars, and a price has no business in a store image.
int _cleanIndex() {
  for (var i = 0; i < bank.length; i++) {
    final q = bank[i];
    final text = '${q.q} ${q.choices.join(' ')} ${q.why}'.toLowerCase();
    if (!text.contains(r'$') && !text.contains('free')) return i;
  }
  return 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  for (final lang in ['en', 'ar', 'es']) {
    testWidgets('store capture: question $lang', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'onboarding_done': true,
        'locale': lang,
      });
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final idx = _cleanIndex();
      final q = bank[idx];
      final theme = appTheme(Brightness.light);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(
              body: QuizPage(
                args: QuizArgs(indexes: [idx], mock: false),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text(q.choices[q.answer]).first);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('store_captures/question_$lang.png'),
      );
    });
  }
}
