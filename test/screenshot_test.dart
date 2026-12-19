// Screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/<lang>[/ipad]/*.png and are uploaded by CI.
// NOT part of the default test run (goldens are generated, not compared).

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/billing/billing.dart';
import 'package:asvabprep/core/billing/store.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/features/quiz/quiz_page.dart';

/// Which surface to render. SHOT_SIZE=ipad draws the 12.9-inch iPad set;
/// anything else draws the 6.7-inch phone set. Both are physical pixel sizes
/// the App Store accepts.
final bool _ipad = Platform.environment['SHOT_SIZE'] == 'ipad';
final String _surfaceDir = _ipad ? '/ipad' : '';

Future<void> _loadFonts() async {
  Future<ByteData> b(String path) =>
      Future.value(File(path).readAsBytesSync().buffer.asByteData());
  final almarai = FontLoader('Almarai')
    ..addFont(b('assets/fonts/Almarai-Regular.ttf'))
    ..addFont(b('assets/fonts/Almarai-Bold.ttf'));
  await almarai.load();
  final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final l = FontLoader('MaterialIcons')
      ..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()));
    await l.load();
  }
}

/// The app names Almarai on the theme, but the app bar title and the button
/// styles carry their own text styles without a family, and in a test binding
/// a style with no family paints each word as a solid block. Give every one of
/// them the real family here.
ButtonStyle? _familyButton(ButtonStyle? style) => style?.copyWith(
      textStyle: WidgetStateProperty.resolveWith((states) {
        final resolved = style.textStyle?.resolve(states) ?? const TextStyle();
        return resolved.copyWith(fontFamily: 'Almarai');
      }),
    );

ThemeData _storeTheme(Brightness brightness) {
  final base = asvabTheme(brightness);
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Almarai'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Almarai'),
    appBarTheme: base.appBarTheme.copyWith(
      titleTextStyle:
          base.appBarTheme.titleTextStyle?.copyWith(fontFamily: 'Almarai'),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: _familyButton(base.filledButtonTheme.style)),
    elevatedButtonTheme: ElevatedButtonThemeData(
        style: _familyButton(base.elevatedButtonTheme.style)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: _familyButton(base.outlinedButtonTheme.style)),
    textButtonTheme:
        TextButtonThemeData(style: _familyButton(base.textButtonTheme.style)),
  );
}

void _expectRealFont(WidgetTester tester) {
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final style = DefaultTextStyle.of(element).style.merge(widget.style);
    expect(
      style.fontFamily,
      'Almarai',
      reason: 'text "${widget.data ?? widget.textSpan?.toPlainText()}" '
          'falls back to the test font, which draws solid blocks',
    );
  }
}

class _FakeStore implements StoreGateway {
  @override
  bool get configured => false;

  @override
  Future<void> configure() async {}

  @override
  Future<bool> hasEntitlement() async => true;

  @override
  Future<StoreOfferings?> loadOfferings() async => null;

  @override
  Future<PurchaseOutcome> buy(StorePlan plan) async => PurchaseOutcome.cancelled;

  @override
  Future<bool> restore() async => true;

  @override
  void onEntitlementChanged(void Function(bool pro) listener) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Goldens are generated, not compared: this runs only from the screenshot
  // workflow, never as part of the default test run.
  final enabled = Platform.environment['STORE_SHOTS'] == '1';

  testWidgets('generate store screenshots', skip: !enabled, (tester) async {
    await _loadFonts();

    tester.view.physicalSize =
        _ipad ? const Size(2048, 2732) : const Size(1170, 2532);
    tester.view.devicePixelRatio = _ipad ? 2.0 : 3.0;
    addTearDown(tester.view.reset);

    for (final lang in ['en', 'ar']) {
      SharedPreferences.setMockInitialValues({
        // Capture the free install, not the Pro one: a store frame that
        // promises "everything is open, no ads" misdescribes what a buyer
        // gets until they pay.
        'onboarding_done': true,
        'locale': lang,
        'wrong': <String>[],
      });
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final container = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        storeGatewayProvider.overrideWithValue(_FakeStore()),
      ]);
      addTearDown(container.dispose);

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: AsvabApp(themeBuilder: _storeTheme),
      ));
      // The bank loads off the main isolate and the home counts come from
      // providers, so pump a few async cycles before each frame.
      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 300)));
          await tester.pumpAndSettle();
        }
      }

      Future<void> shot(String name) async {
        _expectRealFont(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('screenshots/$lang$_surfaceDir/$name.png'),
        );
      }

      final router = container.read(appRouterProvider);

      await settle();
      // The Arabic home keeps an untranslated English app bar, so it stays out
      // of the Arabic set until the app fixes that string.
      if (lang == 'en') {
        await shot('01_home');
      }

      router.go('/section', extra: FreeTier.sections.first);
      await settle();
      await shot('02_section');

      router.go('/quiz',
          extra: QuizArgs(
              indexes: FreeTier.indexesOf(FreeTier.sections.first).take(5).toList(),
              mock: false));
      await settle();
      await shot('03_quiz');

      router.go('/settings');
      await settle();
      await shot('04_settings');

      router.go('/onboarding');
      await settle();
      await shot('05_onboarding');
    }
  });
}
