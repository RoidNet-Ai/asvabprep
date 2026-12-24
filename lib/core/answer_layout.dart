/// Deterministic answer layout: the correct choice's slot comes from a hash of
/// the question stem, never from the question's position in the bank.
///
/// The first attempt at this used the bank index (`position % choices.length`).
/// That made the distribution even and the answer perfectly predictable: the
/// section list shows the question number, so "tap the letter that matches the
/// question number" beat the app as completely as tapping B ever did. A hash of
/// the stem keeps a question in the same slot every time it is shown and tells
/// a learner nothing about which slot that is.
///
/// "All of the above"-style choices are locked: they keep their authored slot
/// (and stay correct when they are the answer).
library;

import 'questions.dart';
import 'stem_hash.dart';

/// True for choices that must keep their position, like
/// "All of the above" or "None of the above".
bool isLockedChoice(String text) {
  final s = text.trim().toLowerCase();
  const needles = [
    'all of the above',
    'none of the above',
    'both of the above',
    'todas las anteriores',
    'ninguna de las anteriores',
    'toutes les réponses',
    'aucune des réponses',
    'yukarıdakilerin hepsi',
    'hepsi doğrudur',
    'hiçbiri',
    'alle oben genannten',
    'keine der oben genannten',
    'كل ما سبق',
    'جميع ما سبق',
    'لا شيء مما سبق',
    'todas as anteriores',
    'nenhuma das anteriores',
  ];
  return needles.any(s.contains);
}

extension AnswerLayout on Q {
  /// Returns this question with the correct choice moved to the slot chosen by
  /// the stem hash (wrapping past locked slots). Wrong choices keep their
  /// authored order, so the same question always shows the same layout and the
  /// slot carries no information about where the question sits in the bank.
  Q laidOut() {
    final n = choices.length;
    if (n < 2 || isLockedChoice(choices[answer])) return this;
    var target = stemHash(q) % n;
    var guard = 0;
    while (isLockedChoice(choices[target]) && guard < n) {
      target = (target + 1) % n;
      guard++;
    }
    if (target == answer) return this;
    final c = List<String>.of(choices);
    final tmp = c[target];
    c[target] = c[answer];
    c[answer] = tmp;
    return Q(domain, q, c, target, why);
  }
}
