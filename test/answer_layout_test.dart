import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/questions.dart';

void main() {
  test('layout keeps the correct choice correct and choices intact', () {
    for (var k = 0; k < bank.length; k++) {
      final q = bank[k];
      final laid = q.laidOut(k);
      expect(laid.choices[laid.answer], q.choices[q.answer], reason: 'q$k');
      final a = [...laid.choices]..sort();
      final b = [...q.choices]..sort();
      expect(a, b, reason: 'q$k');
      expect(laid.why, q.why);
      for (var c = 0; c < q.choices.length; c++) {
        if (isLockedChoice(q.choices[c])) {
          expect(laid.choices[c], q.choices[c], reason: 'locked q$k');
        }
      }
    }
  });

  test('correct-answer slots are evenly distributed', () {
    final counts = <int, int>{};
    for (var k = 0; k < bank.length; k++) {
      final laid = bank[k].laidOut(k);
      counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
    }
    final expected = bank.length / 4;
    for (var slot = 0; slot < 4; slot++) {
      final c = counts[slot] ?? 0;
      expect(c, greaterThan(expected * 0.5), reason: 'slot $slot starved: $counts');
      expect(c, lessThan(expected * 1.5 + 2), reason: 'slot $slot overloaded: $counts');
    }
  });
}
