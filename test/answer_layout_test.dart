import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/stem_hash.dart';

void main() {
  test('layout keeps the correct choice correct and the choices intact', () {
    for (final q in bank) {
      final laid = q.laidOut();
      expect(laid.choices[laid.answer], q.choices[q.answer], reason: q.q);
      final a = [...laid.choices]..sort();
      final b = [...q.choices]..sort();
      expect(a, b, reason: q.q);
      expect(laid.why, q.why);
      for (var c = 0; c < q.choices.length; c++) {
        if (isLockedChoice(q.choices[c])) {
          expect(laid.choices[c], q.choices[c], reason: 'locked: ${q.q}');
        }
      }
    }
  });

  test('the same question always lands in the same slot', () {
    for (final q in bank) {
      expect(q.laidOut().answer, q.laidOut().answer, reason: q.q);
      expect(q.laidOut().choices, q.laidOut().choices, reason: q.q);
    }
  });

  test('correct-answer slots are close to even', () {
    final counts = <int, int>{};
    for (final q in bank) {
      final laid = q.laidOut();
      counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
    }
    for (var slot = 0; slot < 4; slot++) {
      final share = (counts[slot] ?? 0) / bank.length;
      expect((share - 0.25).abs(), lessThanOrEqualTo(0.03),
          reason: 'slot $slot holds ${(share * 100).toStringAsFixed(1)}% of '
              '${bank.length} questions: $counts');
      expect(share, lessThan(0.30), reason: 'slot $slot: $counts');
    }
  });

  test('the slot is not a function of the question index', () {
    // The index-mod-4 layout that shipped in November matched every question,
    // which is what let a learner read the answer off the question number.
    // A stem hash matches one question in four by chance.
    var matches = 0;
    for (var k = 0; k < bank.length; k++) {
      if (bank[k].laidOut().answer == k % 4) matches++;
    }
    expect(matches, lessThan(bank.length * 0.35),
        reason: '$matches of ${bank.length} questions answer at (index mod 4)');
  });

  test('no stem or explanation names an option by letter or ordinal', () {
    final letter =
        RegExp(r'\b(option|choice)\s*[A-D]\b', caseSensitive: false);
    final ordinal =
        RegExp(r'\b(first|second|third|fourth|last)\s+(option|choice)\b',
            caseSensitive: false);
    for (final q in bank) {
      expect(letter.hasMatch(q.q) || letter.hasMatch(q.why), isFalse,
          reason: 'names an option by letter: ${q.q}');
      expect(ordinal.hasMatch(q.q) || ordinal.hasMatch(q.why), isFalse,
          reason: 'names an option by position: ${q.q}');
    }
  });

  test('the value order does not make the answer the second smallest', () {
    // The generator used to emit answer, answer+step, answer-step, answer+2*step,
    // which left the answer as the second smallest number in every generated
    // question. The hand-written bank still clusters there, so this asserts a
    // share rather than uniformity; the generated families are even.
    final number = RegExp(r'-?\d+(?:\.\d+)?');
    final ranks = <int, int>{};
    var numeric = 0;
    for (final q in bank) {
      if (q.choices.length != 4) continue;
      final values = <double>[];
      var ok = true;
      for (final c in q.choices) {
        final m = number.firstMatch(c);
        if (m == null) {
          ok = false;
          break;
        }
        values.add(double.parse(m.group(0)!));
      }
      if (!ok) continue;
      final correct = values[q.answer];
      final sorted = [...values]..sort();
      final rank = sorted.indexOf(correct);
      ranks[rank] = (ranks[rank] ?? 0) + 1;
      numeric++;
    }
    expect(numeric, greaterThan(100), reason: 'numeric questions found');
    final secondSmallest = (ranks[1] ?? 0) / numeric;
    expect(secondSmallest, lessThan(0.60),
        reason: 'the answer is the second smallest number in '
            '${(secondSmallest * 100).round()}% of numeric questions: $ranks');
    expect(ranks.keys.length, 4,
        reason: 'the answer only ever sits at ranks ${ranks.keys.toList()}');
  });

  test('a seeded order is stable and a different stem moves it', () {
    final a = seededOrder('A team buys 6 notebooks at \$7 each.', 4);
    final b = seededOrder('A team buys 6 notebooks at \$7 each.', 4);
    expect(a, b);
    expect([...a]..sort(), [0, 1, 2, 3]);
    final firsts = <int, int>{};
    for (var i = 0; i < 200; i++) {
      final o = seededOrder('question $i: what is $i plus ${i * 3}?', 4);
      firsts[o.first] = (firsts[o.first] ?? 0) + 1;
    }
    for (var k = 0; k < 4; k++) {
      expect(firsts[k] ?? 0, greaterThan(20),
          reason: 'the shuffle rarely puts index $k first: $firsts');
    }
  });
}
