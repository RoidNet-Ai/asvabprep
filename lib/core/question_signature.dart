/// A question's identity, independent of where it sits in the bank.
///
/// The mistake list used to store bank indexes. An index is a position, not an
/// identity: adding, removing or reordering a question silently repoints every
/// saved answer at and after the change, and the learner's review list then shows
/// questions they never got wrong. A signature survives all three.
///
/// The signature is the stem's hash. That survives a reorder, an insert and a
/// delete, which is what the list needs. It does not survive an edit to a stem, and
/// that is correct: an edited question is a different question. A hash also merges
/// two questions that share a stem, so `bank_quality_test` keeps duplicate stems at
/// zero, and the test beside this file refuses a bank that has any.
library;

import 'questions.dart';
import 'stem_hash.dart';

/// The stable identity of [q]: its stem, hashed to eight hex digits.
String questionSignature(Q q) => stemHash(q.q).toRadixString(16).padLeft(8, '0');

/// Signature to bank index, for turning a saved list back into questions.
final Map<String, int> bankIndexBySignature = () {
  final map = <String, int>{};
  for (var i = 0; i < bank.length; i++) {
    map[questionSignature(bank[i])] = i;
  }
  return map;
}();
