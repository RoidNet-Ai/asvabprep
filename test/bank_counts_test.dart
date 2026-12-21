import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/monetization/free_tier.dart';
import 'package:asvabprep/core/questions.dart';

/// Prints the numbers the store frames carry, computed from the bank itself.
///
/// The bank is generated (term lists expanded by `_facts`, computed items by
/// `_computed*`), so counting literals in the source undercounts it by a
/// factor of nearly four. This runs the real thing instead of reading it.
///
/// Manual only, via .github/workflows/bank_counts.yml: it is a measurement to
/// run when a frame's number changes, not a step worth paying for on every
/// push.
void main() {
  test('print the bank and free-tier counts', () {
    final total = bank.length;
    var freeTotal = 0;
    print('BANK_COUNTS total=$total');
    for (final section in FreeTier.sections) {
      final sectionTotal = FreeTier.indexesOf(section).length;
      final sectionFree = FreeTier.freeCount(section);
      freeTotal += sectionFree;
      print('BANK_COUNTS section="$section" total=$sectionTotal '
          'free=$sectionFree');
    }
    print('BANK_COUNTS free_total=$freeTotal');
    expect(total, greaterThan(0));
  });
}
