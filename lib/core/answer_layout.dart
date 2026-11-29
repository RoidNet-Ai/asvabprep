/// Deterministic answer layout: evens out the correct-answer slot across
/// the bank while keeping the question data untouched.
///
/// "All of the above"-style choices are locked: they keep their authored
/// slot (and stay correct when they are the answer).
library;

import 'questions.dart';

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
  /// Returns this question with the correct choice moved to slot
  /// `position % choices.length` (wrapping past locked slots). Wrong
  /// choices keep their authored order. Deterministic per [position], so
  /// every session of the same bank shows the same layout, and the slot
  /// distribution across the bank is even by construction.
  Q laidOut(int position) {
    final n = choices.length;
    if (n < 2 || isLockedChoice(choices[answer])) return this;
    var target = position % n;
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
