import 'package:flutter_test/flutter_test.dart';
import 'package:asvabprep/core/questions.dart';

void main() {
  test('correct answer is not the longest choice too often (<=45%)', () {
    var longest = 0;
    for (final q in bank) {
      final len = q.choices[q.answer].length;
      final others = [
        for (var i = 0; i < q.choices.length; i++)
          if (i != q.answer) q.choices[i].length
      ];
      if (others.every((l) => l < len)) longest++;
    }
    expect(longest / bank.length, lessThanOrEqualTo(0.45));
  });

  test('no duplicate stems and no duplicate choices inside a question', () {
    final stems = <String>{};
    for (final q in bank) {
      expect(stems.add(q.q), isTrue, reason: 'duplicate stem: ${q.q}');
      expect(q.choices.toSet().length, q.choices.length, reason: q.q);
    }
  });
}
