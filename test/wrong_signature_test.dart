// A saved mistake must still point at the same question after the bank moves.
//
// The list used to be bank indexes, so adding, removing or reordering a question
// silently repointed it. These tests hold the replacement to the promise that
// matters: the identity is the question, not its position.
import 'dart:math';

import 'package:asvabprep/core/question_signature.dart';
import 'package:asvabprep/core/questions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('no two questions share a signature', () {
    // A stem hash only identifies a question while stems are unique. The quality
    // test keeps duplicates at zero; this is the same fact stated where the
    // signature depends on it, so a bank that grows a duplicate fails here too.
    final seen = <String, String>{};
    for (final q in bank) {
      final sig = questionSignature(q);
      final previous = seen[sig];
      expect(previous, isNull,
          reason: 'two questions share a signature, so a saved mistake would be '
              'attributed to both: "$previous" and "${q.q}"');
      seen[sig] = q.q;
    }
    expect(seen.length, bank.length);
  });

  test('a signature survives a reordered bank', () {
    final rnd = Random(11);
    final shuffled = [...bank]..shuffle(rnd);
    // Record the mistakes a learner makes against the original order.
    final saved = <String>{};
    for (final i in [0, 7, 130, 431, bank.length - 1]) {
      saved.add(questionSignature(bank[i]));
    }
    // After the reorder, every saved signature still resolves to the same stem.
    final after = <String, String>{
      for (final q in shuffled) questionSignature(q): q.q,
    };
    for (final i in [0, 7, 130, 431, bank.length - 1]) {
      final sig = questionSignature(bank[i]);
      expect(saved.contains(sig), isTrue);
      expect(after[sig], bank[i].q,
          reason: 'the saved mistake no longer points at the question it was '
              'recorded against');
    }
  });

  test('a signature survives an insertion in the middle', () {
    final original = <String, String>{
      for (final q in bank) questionSignature(q): q.q,
    };
    // Simulate a new question appended and one inserted at the front: the indexes
    // of everything after the insertion shift, the signatures do not.
    final moved = [
      const Q('Math', 'What is 2 + 2?', ['4', '3', '5', '22'], 0,
          'Two plus two is four.'),
      ...bank,
      const Q('Math', 'What is 3 + 3?', ['6', '5', '7', '33'], 0,
          'Three plus three is six.'),
    ];
    final after = <String, String>{
      for (final q in moved) questionSignature(q): q.q,
    };
    for (final e in original.entries) {
      expect(after[e.key], e.value,
          reason: 'a saved mistake lost its question when the bank grew');
    }
    // And the index really did move, which is what made the old scheme unsafe.
    expect(moved.indexWhere((q) => q.q == bank[3].q), isNot(3));
  });

  test('the map from signature back to index covers the whole bank', () {
    expect(bankIndexBySignature.length, bank.length);
    for (final e in bankIndexBySignature.entries) {
      expect(questionSignature(bank[e.value]), e.key);
    }
  });
}
