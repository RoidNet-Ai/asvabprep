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
    expect(find.text('Your route to enlistment'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    // One paywall right after onboarding.
    expect(find.text('Unlock the full mission'), findsOneWidget);
    // Closing it shows the discount offer, not home.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Wait, a special offer'), findsOneWidget);
    // Closing the discount goes home with sections and free counts.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('MISSION: ENLISTMENT'), findsOneWidget);
    await tester.scrollUntilVisible(
        find.text('Your route: 9 sections'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Your route: 9 sections'), findsOneWidget);
    expect(find.textContaining('free'), findsWidgets);
  });

  testWidgets('tapping a station then a free question opens that question',
      (tester) async {
    await tester.pumpWidget(await _app({'onboarding_done': true}));
    await tester.pumpAndSettle();
    // Scroll the first station into view and tap the plate itself.
    await tester.scrollUntilVisible(
        find.textContaining('Arithmetic Reasoning'), 300);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Arithmetic Reasoning').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Station briefing'), findsOneWidget);
    expect(find.textContaining('Tap a free question'), findsOneWidget);
    // Tap the first free question row: it must open the drill.
    await tester.scrollUntilVisible(
        find.textContaining('A recruit buys'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('A recruit buys').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1 of'), findsOneWidget);
    expect(find.textContaining('A recruit buys'), findsOneWidget);
  });

  testWidgets('returning user goes straight home, Arabic is RTL',
      (tester) async {
    await tester.pumpWidget(
        await _app({'onboarding_done': true, 'locale': 'ar'}));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مسارك: 9 أقسام'), 300);
    await tester.pumpAndSettle();
    expect(find.text('مسارك: 9 أقسام'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('مسارك: 9 أقسام')));
    expect(dir, TextDirection.rtl);
  });
}
