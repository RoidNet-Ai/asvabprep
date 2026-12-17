import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:asvabprep/app.dart';
import 'package:asvabprep/core/state/app_state.dart';

Future<Widget> _app(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const AsvabApp(),
  );
}

void main() {
  testWidgets('onboarding first, then paywall, close shows discount',
      (tester) async {
    await tester.pumpWidget(await _app({}));
    await tester.pumpAndSettle();
    expect(find.text('Every ASVAB section'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    // One paywall right after onboarding.
    expect(find.text('Go Pro, open everything'), findsOneWidget);
    // Closing it shows the discount offer, not home.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Wait, a special offer'), findsOneWidget);
    // Closing the discount goes home with sections and free counts.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Sections'), findsOneWidget);
    expect(find.textContaining('free'), findsWidgets);
  });

  testWidgets('returning user goes straight home, Arabic is RTL',
      (tester) async {
    await tester.pumpWidget(
        await _app({'onboarding_done': true, 'locale': 'ar'}));
    await tester.pumpAndSettle();
    expect(find.text('الأقسام'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('الأقسام')));
    expect(dir, TextDirection.rtl);
  });
}
