import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';

void main() {
  test('bank is balanced across sections', () {
    for (final s in FreeTier.sections) {
      expect(FreeTier.indexesOf(s).length, greaterThanOrEqualTo(70),
          reason: '$s too thin');
    }
    expect(bank.length, greaterThanOrEqualTo(1100));
  });

  test('free tier is 35% per section capped at 100', () {
    for (final s in FreeTier.sections) {
      final total = FreeTier.indexesOf(s).length;
      final free = FreeTier.freeCount(s);
      expect(free, lessThanOrEqualTo(100));
      expect(free, (total * 0.35).floor());
      expect(free, greaterThan(0));
      // Locked content exists in every section for non-Pro.
      expect(FreeTier.openCount(s, 0, false), lessThan(total));
      // Pro opens everything.
      expect(FreeTier.openCount(s, 0, true), total);
      // Rewarded unlock adds exactly 10.
      expect(FreeTier.openCount(s, 10, false), free + 10);
    }
  });

  test('isOpen fails closed beyond the free set', () {
    final section = FreeTier.sections.first;
    final indexes = FreeTier.indexesOf(section);
    expect(FreeTier.isOpen(indexes.first, const {}, false), isTrue);
    expect(FreeTier.isOpen(indexes.last, const {}, false), isFalse);
    expect(FreeTier.isOpen(indexes.last, const {}, true), isTrue);
  });
}
