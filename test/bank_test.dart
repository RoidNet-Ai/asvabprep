import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/questions.dart';

void main() {
  test('bank is well formed', () {
    expect(bank.length, greaterThanOrEqualTo(1100));
    for (final q in bank) {
      expect(q.choices.length, 4);
      expect(q.answer, inInclusiveRange(0, 3));
      expect(q.why.length, greaterThan(20));
      expect(q.q.endsWith('?') || q.q.endsWith(':'), isTrue);
    }
  });
}
