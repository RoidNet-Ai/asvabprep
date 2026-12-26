import 'package:asvabprep/core/numeric_choices.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pool shape every generator that uses [computedQuestion] passes: three
/// candidate wrong values on each side of the answer.
List<num> poolFor(num answer, num step) => [
      for (var k = 1; k <= 3; k++) ...[answer + step * k, answer - step * k],
    ];

double valueOf(String text) =>
    double.parse(RegExp(r'-?\d+(?:\.\d+)?').firstMatch(text)!.group(0)!);

void main() {
  test('the answer takes each value rank equally often', () {
    // 0 means the answer is the smallest of the four values, 3 the largest.
    // The generator this replaced always produced rank 1 (second smallest),
    // which is a tell a learner can read without solving anything.
    final ranks = <int, int>{0: 0, 1: 0, 2: 0, 3: 0};
    const runs = 2000;
    for (var i = 0; i < runs; i++) {
      final q = computedQuestion(
        domain: 'Arithmetic',
        stem: 'A crew moves ${i * 7} crates in ${2 + i % 9} hours. '
            'How many crates per hour?',
        answer: 60,
        wrong: poolFor(60, 5),
        why: 'Crates per hour = crates / hours.',
      );
      final values = [for (final c in q.choices) valueOf(c)];
      final sorted = [...values]..sort();
      final rank = sorted.indexOf(values[q.answer]);
      ranks[rank] = (ranks[rank] ?? 0) + 1;
    }
    expect(ranks.values.reduce((a, b) => a + b), runs);
    for (var r = 0; r < 4; r++) {
      expect(ranks[r]! / runs, inInclusiveRange(0.20, 0.30),
          reason: 'value rank $r came up ${ranks[r]} of $runs: $ranks');
    }
  });

  test('the key points at the answer value and the four choices are distinct',
      () {
    for (var i = 0; i < 300; i++) {
      final answer = 40 + i;
      final q = computedQuestion(
        domain: 'Arithmetic',
        stem: 'Question $i: what is ${answer} minus ${i % 5} plus ${i % 5}?',
        answer: answer,
        wrong: poolFor(answer, 3),
        why: 'Nothing cancels: the answer is $answer.',
      );
      expect(q.choices.length, 4, reason: q.q);
      expect(q.choices[q.answer], '$answer', reason: q.q);
      expect(q.choices.where((c) => c == '$answer').length, 1, reason: q.q);
      expect(q.choices.toSet().length, 4, reason: 'duplicate choice: ${q.q}');
      expect(q.why, contains('$answer'));
    }
  });

  test('the slot is not fixed and the same stem always lays out the same way',
      () {
    final slots = <int, int>{0: 0, 1: 0, 2: 0, 3: 0};
    const runs = 400;
    for (var i = 0; i < runs; i++) {
      final stem = 'What is $i plus ${i * 2}?';
      final q = computedQuestion(
        domain: 'Arithmetic',
        stem: stem,
        answer: i * 3,
        wrong: poolFor(i * 3, 1),
        why: '$i + ${i * 2} = ${i * 3}.',
      );
      slots[q.answer] = slots[q.answer]! + 1;
      final again = computedQuestion(
        domain: 'Arithmetic',
        stem: stem,
        answer: i * 3,
        wrong: poolFor(i * 3, 1),
        why: '$i + ${i * 2} = ${i * 3}.',
      );
      expect(again.choices, q.choices, reason: stem);
      expect(again.answer, q.answer, reason: stem);
    }
    for (var s = 0; s < 4; s++) {
      expect(slots[s]! / runs, inInclusiveRange(0.15, 0.35),
          reason: 'slot $s held ${slots[s]} of $runs: $slots');
    }
  });

  test('a wrapped value keeps its unit and the answer is still the answer', () {
    final q = computedQuestion(
      domain: 'Math',
      stem: 'Solve for x: 4x + 6 = 30. What is x?',
      answer: 6,
      wrong: poolFor(6, 1),
      why: 'Subtract 6, then divide by 4: x = 6.',
      wrap: (s) => 'x = $s',
    );
    expect(q.choices[q.answer], 'x = 6');
    for (final c in q.choices) {
      expect(c, startsWith('x = '));
    }
    final money = computedQuestion(
      domain: 'Arithmetic',
      stem: 'Three shirts at \$12 each. Total?',
      answer: 36,
      wrong: poolFor(36, 12),
      why: '3 x \$12 = \$36.',
      wrap: (s) => '\$$s',
    );
    expect(money.choices[money.answer], '\$36');
    for (final c in money.choices) {
      expect(c, startsWith('\$'));
    }
  });

  test('a one-sided pool still yields four distinct choices with the right key',
      () {
    final q = computedQuestion(
      domain: 'Arithmetic',
      stem: 'A pool that only offers values above the answer.',
      answer: 10,
      wrong: [11, 12, 13, 14],
      why: 'The answer is 10.',
    );
    expect(q.choices.length, 4);
    expect(q.choices.toSet().length, 4);
    expect(q.choices[q.answer], '10');
  });

  test('no choice is zero or negative when the answer is positive', () {
    for (var i = 1; i <= 40; i++) {
      final q = computedQuestion(
        domain: 'Arithmetic',
        stem: 'Small answer $i with a wide pool.',
        answer: i,
        wrong: [i - 1, i - 2, i - 3, i + 1, i + 2, i + 3],
        why: 'The answer is $i.',
      );
      for (final c in q.choices) {
        expect(valueOf(c), greaterThan(0), reason: 'question about $i: $c');
      }
    }
  });

  test('a decimal value prints without a trailing zero', () {
    expect(numText(12), '12');
    expect(numText(12.0), '12');
    expect(numText(31.5), '31.5');
    expect(numText(31.50), '31.5');
    expect(numText(10.25), '10.25');
  });
}
