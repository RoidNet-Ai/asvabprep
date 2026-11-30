// Arabic UI check: language button cycles en, es, ar; Arabic is right-to-left.
// Screenshot (needs Noto fonts): AR_SHOT=1 flutter test test/arabic_rtl_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asvabprep/main.dart';

void main() {
  testWidgets('Arabic switches on and is right-to-left', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final shot = Platform.environment['AR_SHOT'] != null;
    if (shot) {
      final noto = Platform.environment['FONT_DIR'] ?? '/usr/share/fonts/truetype/noto';
      final l = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(File('$noto/NotoKufiArabic-Regular.ttf').readAsBytesSync())))
        ..addFont(Future.value(ByteData.sublistView(File('$noto/NotoSans-Regular.ttf').readAsBytesSync())));
      await l.load();
    }
    tester.view.physicalSize = const Size(1080, 4800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(RepaintBoundary(key: key, child: const ExamApp()));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('ES'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('AR'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('تدريب'), findsWidgets);
    expect(find.textContaining('لم تُراجع من متحدث أصلي'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('تدريب').first));
    expect(dir, TextDirection.rtl);
    if (shot) {
      await tester.runAsync(() async {
        final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/ar_shots/asvabprep.png')..createSync(recursive: true)..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    await tester.tap(find.text('EN'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Practice'), findsWidgets);
  });
}
