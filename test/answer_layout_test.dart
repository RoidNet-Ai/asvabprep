import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/answer_layout.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:asvabprep/core/stem_hash.dart';

void main() {
  // A distribution measured over an empty or shrunken bank is not evidence:
  // this fleet has shipped checks that reported an empty candidate set as
  // clean. Every test that reads the bank proves the bank is there first.
  const minQuestions = 1000;

  void expectBankLoaded() {
    expect(bank.length, greaterThanOrEqualTo(minQuestions),
        reason: 'the bank holds ${bank.length} questions; a distribution over '
            'that few is noise, not a measurement');
  }

  test('layout keeps the correct choice correct and the choices intact', () {
    expectBankLoaded();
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
    expectBankLoaded();
    for (final q in bank) {
      expect(q.laidOut().answer, q.laidOut().answer, reason: q.q);
      expect(q.laidOut().choices, q.laidOut().choices, reason: q.q);
    }
  });

  test('correct-answer slots are close to even', () {
    expectBankLoaded();
    final counts = <int, int>{};
    var counted = 0;
    for (final q in bank) {
      final laid = q.laidOut();
      counts[laid.answer] = (counts[laid.answer] ?? 0) + 1;
      counted++;
    }
    // The counted total has to match the bank, or the shares below describe a
    // subset nobody named.
    expect(counted, bank.length, reason: 'counted $counted of ${bank.length}');
    for (var slot = 0; slot < 4; slot++) {
      final share = (counts[slot] ?? 0) / bank.length;
      expect((share - 0.25).abs(), lessThanOrEqualTo(0.03),
          reason: 'slot $slot holds ${(share * 100).toStringAsFixed(1)}% of '
              '${bank.length} questions: $counts');
      expect(share, lessThan(0.30), reason: 'slot $slot: $counts');
    }
  });

  test('the slot is not a function of the question index', () {
    expectBankLoaded();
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
    expectBankLoaded();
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
    expectBankLoaded();
    // The generators used to emit answer, answer+step, answer-step,
    // answer+2*step, which left the answer as the second smallest of the four
    // values: a learner who sorts the numbers and takes the second one wins
    // without solving anything. Every computed family now draws its ranks from
    // the stem, so this measures the choices as they are shown. The
    // hand-written arithmetic still clusters there (71% of the 78 hand-written
    // arithmetic items before the generators were fixed), which is why this is
    // a bound and not a uniformity assertion.
    final number = RegExp(r'-?\d+(?:\.\d+)?');
    final ranks = <int, int>{};
    final byDomain = <String, List<int>>{};
    var numeric = 0;
    for (final q in bank) {
      final laid = q.laidOut();
      if (laid.choices.length != 4) continue;
      final values = <double>[];
      var ok = true;
      for (final c in laid.choices) {
        final m = number.firstMatch(c);
        if (m == null) {
          ok = false;
          break;
        }
        values.add(double.parse(m.group(0)!));
      }
      if (!ok) continue;
      final correct = values[laid.answer];
      final sorted = [...values]..sort();
      final rank = sorted.indexOf(correct);
      ranks[rank] = (ranks[rank] ?? 0) + 1;
      final per = byDomain.putIfAbsent(laid.domain, () => [0, 0, 0, 0]);
      per[rank] = per[rank] + 1;
      numeric++;
    }
    expect(numeric, greaterThan(300), reason: 'numeric questions found');
    expect(ranks.values.reduce((a, b) => a + b), numeric);
    final secondSmallest = (ranks[1] ?? 0) / numeric;
    expect(secondSmallest, lessThan(0.45),
        reason: 'the answer is the second smallest number in '
            '${(secondSmallest * 100).round()}% of $numeric numeric questions: '
            '$ranks');
    expect(ranks.keys.length, 4,
        reason: 'the answer only ever sits at ranks ${ranks.keys.toList()}');
    // The two sections built mostly from computed items carry the tightest
    // bound, because every one of their generators draws its ranks.
    for (final domain in ['Arithmetic', 'Math']) {
      final per = byDomain[domain]!;
      final total = per.reduce((a, b) => a + b);
      expect(total, greaterThan(100),
          reason: '$domain numeric questions found: $total');
      expect(per[1] / total, lessThan(0.50),
          reason: '$domain answers second-smallest in ${per[1]} of $total: $per');
    }
  });

  test('the hand-written bank does not cluster the answer at one value rank',
      () {
    // Before this pass the hand-written arithmetic put the answer second
    // smallest in 55 of its 78 numeric items (71%), so sorting the four
    // numbers and taking the second one beat the app without solving
    // anything. The generators draw their ranks; this checks the authored
    // bank, and counts what it measured before asserting any share.
    expect(coreBank.length, greaterThanOrEqualTo(200),
        reason: 'the hand-written bank holds ${coreBank.length} questions');
    final number = RegExp(r'-?\d+(?:\.\d+)?');
    final ranks = <int, int>{0: 0, 1: 0, 2: 0, 3: 0};
    var numeric = 0;
    for (final q in coreBank) {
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
      if (!ok || values.toSet().length != 4) continue;
      final correct = values[q.answer];
      final sorted = [...values]..sort();
      final rank = sorted.indexOf(correct);
      ranks[rank] = (ranks[rank] ?? 0) + 1;
      numeric++;
    }
    expect(numeric, greaterThanOrEqualTo(120),
        reason: 'numeric hand-written questions found: $numeric');
    expect(ranks.values.reduce((a, b) => a + b), numeric);
    for (var rank = 0; rank < 4; rank++) {
      final share = ranks[rank]! / numeric;
      expect(share, lessThan(0.45),
          reason: 'value rank $rank holds ${(share * 100).round()}% of '
              '$numeric hand-written numeric questions: $ranks');
    }
  });

  test('a seeded order is stable and a different stem moves it', () {
    expectBankLoaded();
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
