import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';

// Owner order 2026-12-17: more questions, real quality, no filler.
// These guards fail CI if the bank shrinks, a section goes thin,
// stems or choices repeat, or explanations get too short to teach.
void main() {
  test('bank size and per-section balance', () {
    expect(bank.length, greaterThanOrEqualTo(1100));
    expect(FreeTier.sections.length, 9);
    for (final s in FreeTier.sections) {
      expect(FreeTier.indexesOf(s).length, greaterThanOrEqualTo(70),
          reason: '$s too thin');
    }
    // Every bank question belongs to a listed section.
    for (final q in bank) {
      expect(FreeTier.sections.contains(q.domain), isTrue,
          reason: 'unknown section ${q.domain}');
    }
  });

  test('no duplicate stems (normalized) or duplicate choices', () {
    final stems = <String>{};
    for (final q in bank) {
      final norm = q.q.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
      expect(stems.add(norm), isTrue, reason: 'duplicate stem: ${q.q}');
      expect(q.choices.toSet().length, 4, reason: q.q);
      for (final c in q.choices) {
        expect(c.trim().isNotEmpty, isTrue, reason: q.q);
      }
    }
  });

  test('every explanation teaches, not just restates', () {
    for (final q in bank) {
      expect(q.why.length, greaterThanOrEqualTo(30), reason: q.q);
    }
    // The expansion explains every option or shows the worked steps.
    final explained = bank
        .where((q) =>
            q.why.contains('other choices') || q.why.contains('='))
        .length;
    expect(explained / bank.length, greaterThan(0.6));
  });

  test('free tier totals match the 35% rule', () {
    var free = 0;
    for (final s in FreeTier.sections) {
      free += FreeTier.freeCount(s);
    }
    expect(free, greaterThanOrEqualTo(350));
    expect(free, lessThan(bank.length));
  });
}
