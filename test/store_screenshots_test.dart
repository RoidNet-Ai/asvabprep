import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/state/app_state.dart';

/// Capture harness for the store frames.
///
/// The eight Play frames were made by hand and nothing in the repo could draw
/// them, so they could not follow the app. This captures the app's own screens
/// at the size the composer pastes into the template (680x1508, the screen area
/// of the designed frames), and writes them to build/store_shots/ for
/// tool/compose_store_frames.py.
///
/// Every capture proves it is the screen it claims: each one asserts the text
/// that only that screen carries before the frame is written, so a run cannot
/// silently produce six copies of the home page.
Future<void> _loadFonts() async {
  // Almarai is the app's family, and it is also registered as Roboto: any
  // style that names no family (buttons, Material defaults) falls back to
  // Roboto, and with nothing registered under that name the test font draws
  // every glyph as a filled box.
  for (final spec in {
    'Almarai': ['Regular', 'Bold'],
    'Roboto': ['Regular', 'Bold'],
    // A Text with no family resolves to the test font (Ahem), which draws
    // every glyph as a filled box - the onboarding button's label did exactly
    // that. Registering Almarai as Ahem too makes those styles render the
    // app's real type without changing the app.

  }.entries) {
    final loader = FontLoader(spec.key);
    for (final w in spec.value) {
      loader.addFont(
        File('assets/fonts/Almarai-$w.ttf')
            .readAsBytes()
            .then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
  // The app's button themes set a TextStyle with no family (lib/app.dart:
  // filledButtonTheme, outlinedButtonTheme, textButtonTheme all do), so those
  // labels resolve to the platform default - Roboto on Android, the test font
  // in a widget test, where every glyph is a box. Loading Roboto here is the
  // faithful thing to try, because Roboto is what a phone draws; it does not
  // fix it, because a null family in a widget test resolves to Ahem and
  // registering another face under that name does not displace it.
  //
  // So this is an app defect, not a harness one: on a phone the button labels
  // are drawn in a different typeface from the rest of the app, and in a
  // capture they are drawn as boxes. The fix is a family on those styles.
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(
      File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$w.ttf')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await roboto.load();
  final icons = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(icons.readAsBytes().then(ByteData.sublistView));
    await loader.load();
  }
}

Future<Widget> _app(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  );
}

Future<void> _shoot(
  WidgetTester tester,
  GlobalKey key,
  String name,
  List<String> mustShow,
) async {
  for (final needle in mustShow) {
    expect(
      find.textContaining(needle),
      findsWidgets,
      reason: 'frame $name is not the screen it claims: "$needle" is missing',
    );
  }
  final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.745);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('build/store_shots')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  debugPrint('captured $name');
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('store screenshots', (tester) async {
    // The template's screen area is 680x1508 physical pixels. Rendering at a
    // devicePixelRatio of 1 makes the app lay out as a 680x1508 *logical*
    // screen, which is not a phone: the bottom button is pushed off the edge.
    // 1.745 gives a 390x864 logical phone, which is the shape the committed
    // captures were taken at.
    tester.view.physicalSize = const Size(680, 1508);
    tester.view.devicePixelRatio = 1.745;
    addTearDown(tester.view.reset);

    final key = GlobalKey();

    // One app instance for the whole run: SharedPreferences caches its
    // instance, so pumping a second app with different prefs keeps the first
    // one's values and the app stays on onboarding.
    await tester.pumpWidget(RepaintBoundary(key: key, child: await _app({})));
    await tester.pumpAndSettle();
    await _shoot(tester, key, '06_onboarding', ['Your route to enlistment']);

    // Skip onboarding, then close the paywall and the discount it reveals.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    for (final label in ['Unlock the full mission', 'Wait, a special offer']) {
      if (find.text(label).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.close).first);
        await tester.pumpAndSettle();
      }
    }
    // The nav destination carries the settings label; tap its icon so the
    // frame does not depend on the localized string.
    await tester.tap(find.byIcon(Icons.tune_outlined).last);
    await tester.pumpAndSettle();
    await _shoot(tester, key, '08_settings', ['Language']);
  });
}
