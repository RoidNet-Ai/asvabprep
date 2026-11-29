// Store screenshots. Run locally with:
//   STORE_SHOTS=1 flutter test test/store_screenshots_test.dart
// Output: build/store_shots/<lang>/<n>.png at 1290x2796. Not part of CI.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asvabprep/main.dart';

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(p).readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  testWidgets(
    'store screenshots',
    skip: Platform.environment['STORE_SHOTS'] == null,
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final noto =
          Platform.environment['FONT_DIR'] ?? '/usr/share/fonts/truetype/noto';
      final sdk =
          Platform.environment['FLUTTER_ROOT'] ??
          '${Platform.environment['HOME']}/flutter';
      await _font('MaterialIcons', [
        '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ]);
      await _font('Roboto', [
        '$noto/NotoSans-Regular.ttf',
        '$noto/NotoSans-Bold.ttf',
      ]);

      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: const ExamApp()),
      );

      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      var n = 0;
      var lang = 'en';
      Future<void> shoot() async {
        n++;
        await settle();
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File('build/store_shots/$lang/$n.png')
            ..createSync(recursive: true);
          file.writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }

      await tester.pump(const Duration(seconds: 1));
      await shoot(); // 1 home
      await tester.tap(find.text('Practice'));
      await settle();
      await shoot(); // 2 quiz question
      await tester.tap(find.byType(ElevatedButton).first);
      await settle();
      await shoot(); // 3 answered
      await tester.tap(find.text('Next'));
      await settle();
      await shoot(); // 4 next question
      await tester.pageBack();
      await settle();
      await tester.tap(find.textContaining('Mock exam'));
      await settle();
      await shoot(); // 5 mock exam
      await tester.pageBack();
      await settle();
      // Spanish pass
      lang = 'es';
      n = 0;
      await tester.tap(find.text('ES'));
      await settle();
      await shoot(); // 1 home
      await tester.tap(find.text('Práctica'));
      await settle();
      await shoot(); // 2 quiz
      await tester.tap(find.byType(ElevatedButton).first);
      await settle();
      await shoot(); // 3 answered
    },
  );
}
