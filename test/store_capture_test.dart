import 'dart:async';
// Render the app itself, not mock screens. Test data stays in mock preferences.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/state/app_state.dart';
import 'package:asvabprep/l10n/app_localizations.dart';
import 'package:asvabprep/features/home/home_page.dart';
import 'package:asvabprep/features/quiz/quiz_page.dart';
import 'package:asvabprep/features/section/section_page.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  Future<ByteData> data(String path) async =>
      File(path).readAsBytesSync().buffer.asByteData();
  final almarai = FontLoader('Almarai')
    ..addFont(data('assets/fonts/Almarai-Regular.ttf'))
    ..addFont(data('assets/fonts/Almarai-Bold.ttf'));
  await almarai.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      data(
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ),
    );
  await icons.load();
}

// The headless runner has no mobile font fallback. Keep the production
// theme and routes, making its own Almarai font explicit in the three
// styles that otherwise use the platform font.
class _CaptureApp extends ConsumerWidget {
  const _CaptureApp();

  ThemeData _fontFallback(ThemeData theme) {
    ButtonStyle? themed(ButtonStyle? style) => style?.copyWith(
      textStyle: WidgetStateProperty.resolveWith(
        (states) =>
            style.textStyle?.resolve(states)?.copyWith(fontFamily: 'Almarai'),
      ),
    );
    return theme.copyWith(
      appBarTheme: theme.appBarTheme.copyWith(
        titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: 'Almarai',
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: themed(theme.filledButtonTheme.style),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: themed(theme.outlinedButtonTheme.style),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = const AsvabApp().build(context, ref) as MaterialApp;
    return MaterialApp.router(
      title: app.title,
      debugShowCheckedModeBanner: app.debugShowCheckedModeBanner,
      theme: _fontFallback(app.theme!),
      darkTheme: _fontFallback(app.darkTheme!),
      locale: app.locale,
      supportedLocales: app.supportedLocales,
      localizationsDelegates: app.localizationsDelegates,
      routerConfig: app.routerConfig,
    );
  }
}

void main() {
  for (final lang in ['en', 'ar', 'es']) {
    testWidgets(
      'store captures ($lang)',
      (tester) async {
        final layout = Platform.environment['STORE_LAYOUT'] ?? 'phone';
        final (w, h) = switch (layout) {
          'ipad' => (1032.0, 1376.0),
          'play7' => (600.0, 960.0),
          'play10' => (800.0, 1280.0),
          _ => (440.0, 956.0),
        };
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(w * 2, h * 2);
        addTearDown(tester.view.reset);
        await _fonts();
        final capture = GlobalKey();
        final l = lookupAppLocalizations(Locale(lang));

        Future<void> launch({bool onboarded = true}) async {
          await tester.pumpWidget(const SizedBox.shrink());
          SharedPreferences.setMockInitialValues({
            'onboarding_done': onboarded,
            'locale': lang,
            'wrong': <String>['0', '1', '2'],
          });
          final prefs = await SharedPreferences.getInstance();
          await tester.pumpWidget(
            RepaintBoundary(
              key: capture,
              child: ProviderScope(
                overrides: [prefsProvider.overrideWithValue(prefs)],
                child: const _CaptureApp(),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> shot(String name) async {
          final boundary =
              capture.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            try {
              final bytes = (await image.toByteData(
                format: ui.ImageByteFormat.png,
              ))!;
              final file = File('build/store-raw/$layout/$lang/$name.png');
              file.parent.createSync(recursive: true);
              file.writeAsBytesSync(bytes.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
        }

        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        Future<void> science() async {
          final router = GoRouter.of(tester.element(find.byType(HomePage)));
          unawaited(router.push<void>('/section', extra: 'Science'));
          await tester.pumpAndSettle();
          expect(find.byType(SectionPage), findsOneWidget);
          expect(find.text(l.sectionScience), findsWidgets);
          await shot('09_science');
        }

        if (Platform.environment['STORE_ONLY_SCIENCE'] == '1') {
          await launch();
          await science();
          return;
        }

        if (lang != 'en') {
          // Localized store pages show the localized UI, not a wall of
          // English exam questions. These are real mission map positions,
          // all three onboarding steps and an actual completed drill result.
          await launch();
          await shot('01_home');
          final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
          final max = scroll.position.maxScrollExtent;
          for (final (name, fraction) in [
            ('loc_route_start', .13),
            ('loc_route_verbal', .31),
            ('loc_route_science', .52),
            ('loc_route_technical', .72),
            ('loc_route_shop', .99),
          ]) {
            scroll.position.jumpTo(max * fraction);
            await tester.pumpAndSettle();
            await shot(name);
          }
          await launch();
          final router = GoRouter.of(tester.element(find.byType(HomePage)));
          final sample = FreeTier.indexesOf('Arithmetic').take(4).toList();
          unawaited(
            router.push<void>(
              '/quiz',
              extra: QuizArgs(indexes: sample, mock: false),
            ),
          );
          await tester.pumpAndSettle();
          for (var i = 0; i < sample.length; i++) {
            final q = bank[sample[i]].laidOut(sample[i]);
            final pick = i == 1 ? (q.answer + 1) % q.choices.length : q.answer;
            await tap(find.text(q.choices[pick]).first);
            final advance = find.text(
              i == sample.length - 1 ? l.finish : l.next,
            );
            await tester.scrollUntilVisible(advance, 200);
            await tap(advance);
          }
          expect(find.text(l.score), findsOneWidget);
          expect(find.text('3 / 4'), findsOneWidget);
          await shot('loc_score');
          await launch(onboarded: false);
          await shot('10_onboarding');
          await tap(find.text(l.next));
          expect(find.text(l.onboarding2Title), findsOneWidget);
          await shot('loc_onboarding2');
          await tap(find.text(l.next));
          expect(find.text(l.onboarding3Title), findsOneWidget);
          await shot('loc_onboarding3');
          return;
        }

        await launch();
        await shot('01_home');
        await tap(find.textContaining(l.sectionArithmetic).first);
        await shot('02_station');
        final index = FreeTier.indexesOf('Arithmetic').first;
        final question = bank[index].laidOut(index);
        final stem = find.textContaining(bank[index].q).first;
        await tester.scrollUntilVisible(stem, 220);
        await tap(stem);
        await shot('03_drill');
        await tap(find.text(question.choices[question.answer]).first);
        final explanation = find.text(question.why);
        await tester.scrollUntilVisible(explanation, 220);
        await tester.pumpAndSettle();
        await shot('04_explanation');

        await launch();
        final shop = find.textContaining(l.sectionShop);
        await tester.scrollUntilVisible(shop, 450);
        await tester.pumpAndSettle();
        await shot('05_route');
        await tap(shop);
        await shot('06_shop');

        await launch();
        await tap(find.textContaining(l.mockExam).first);
        await shot('07_mock');
        await launch();
        await tap(find.textContaining(l.mistakes).first);
        await shot('08_review');

        await launch();
        await science();

        await launch(onboarded: false);
        await shot('10_onboarding');
      },
      skip:
          Platform.environment['STORE_SHOTS'] != '1' ||
          (Platform.environment['STORE_LANG'] != null &&
              Platform.environment['STORE_LANG'] != lang),
    );
  }
}
