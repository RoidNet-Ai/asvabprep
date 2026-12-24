import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/stem_hash.dart';

void main() {
  test('a permutation keeps the correct choice correct and the set intact', () {
    for (var seed = 1; seed <= 5; seed++) {
      final rnd = Random(seed);
      for (final q in bank) {
        final laid = q.permuted(rnd);
        expect(laid.choices[laid.answer], q.choices[q.answer], reason: q.q);
        expect([...laid.choices]..sort(), [...q.choices]..sort(), reason: q.q);
        expect(laid.why, q.why, reason: q.q);
        expect(laid.choices.length, q.choices.length, reason: q.q);
      }
    }
  });

  test('locked choices keep their authored position', () {
    // No question in today's bank has a locked choice, so looping over the bank
    // would pass without testing anything. The guard is exercised on a synthetic
    // question instead: the day a bank adds "all of the above", this test is
    // already refusing to permute it.
    const locked = Q('Arithmetic', 'Which is true?', [
      'A number is even',
      'A number is odd',
      'both of the above',
      'none of the above',
    ], 2, 'Both can be true of different numbers.');
    expect(locked.choices.any(isLockedChoice), isTrue);
    final rnd = Random(3);
    final laid = locked.permuted(rnd);
    expect(laid.choices, locked.choices);
    expect(laid.answer, locked.answer);
    // A question without a locked choice still moves under the same seed.
    const free = Q('Arithmetic', 'What is 2 + 2?', ['4', '3', '5', '22'], 0, 'x');
    expect(free.permuted(rnd).choices, isNot(free.choices));
  });

  test('the permutation moves every choice, not just the answer', () {
    // The previous mechanism swapped the answer into a hashed slot and left the
    // other choices in authored order, so a pattern among the wrong values
    // survived it. A permutation must displace the wrong choices too: across
    // two seeds the whole order has to differ for the overwhelming majority.
    final a = Random(1), b = Random(2);
    var same = 0, moved = 0;
    for (final q in bank) {
      final x = q.permuted(a), y = q.permuted(b);
      if (x.choices.length < 3) continue;
      moved++;
      if (x.choices.join('|') == y.choices.join('|')) same++;
    }
    expect(moved, greaterThan(100));
    expect(same / moved, lessThan(0.25),
        reason: '$same of $moved questions showed the same order under two '
            'seeds, which is what a swap leaves behind');
  });

  test('correct-answer slots are close to even', () {
    final counts = <int, int>{};
    final rnd = Random(11);
    var total = 0;
    for (var pass = 0; pass < 8; pass++) {
      for (final q in bank) {
        final laid = q.permuted(rnd);
        counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
        total++;
      }
    }
    for (var slot = 0; slot < 4; slot++) {
      final share = (counts[slot] ?? 0) / total;
      expect((share - 0.25).abs(), lessThanOrEqualTo(0.02),
          reason: 'slot $slot holds ${(share * 100).toStringAsFixed(1)}%: '
              '$counts');
    }
  });

  test('the slot is not a function of the question index', () {
    final rnd = Random(13);
    final laidBank = permutedBank(bank, rnd);
    var matches = 0;
    for (var k = 0; k < laidBank.length; k++) {
      if (laidBank[k].answer == k % 4) matches++;
    }
    expect(matches, lessThan(bank.length * 0.35),
        reason: '$matches of ${bank.length} answer at (index mod 4)');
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
