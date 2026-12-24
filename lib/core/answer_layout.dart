/// Answer layout: the choices of every question are permuted once per launch,
/// so the correct choice's slot is a property of this run and of nothing a
/// learner can read off the app.
///
/// Two earlier layouts failed here. The first put the answer at
/// `bankIndex % choices.length`, which turned the section list's question number
/// into a map to the answer. The second hashed the stem and *swapped* the answer
/// into the hashed slot: even and stable, but a swap moves two choices and
/// leaves the other two in authored order, so a pattern among the wrong values
/// survives it and the swapped-in answer becomes the only value out of sequence.
/// A full permutation moves every choice, so no authored order reaches a screen.
///
/// "All of the above"-style choices are locked: they keep their authored slot
/// (and stay correct when they are the answer).
library;


import 'dart:math';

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
  /// Returns this question with its choices permuted by [rnd] and the answer
  /// index remapped to follow. Locked-choice questions are returned unchanged.
  Q permuted(Random rnd) {
    final n = choices.length;
    if (n < 2 || choices.any(isLockedChoice)) return this;
    final order = List<int>.generate(n, (i) => i)..shuffle(rnd);
    return Q(
      domain,
      q,
      [for (final i in order) choices[i]],
      order.indexOf(answer),
      why,
    );
  }
}

/// [src] with every question's choices permuted by [rnd].
List<Q> permutedBank(List<Q> src, Random rnd) =>
    [for (final q in src) q.permuted(rnd)];
