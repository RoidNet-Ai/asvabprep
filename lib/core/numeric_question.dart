import 'questions.dart';
import 'stem_hash.dart';

/// A computed question whose wrong values are drawn by rank.
///
/// It lives in its own file because both generator families use it and neither
/// should own it: a ladder of options (answer, answer+step, answer-step,
/// answer+2*step) always leaves the answer as the second smallest number on
/// screen, which is as good as printing it, and shuffling that set only hides
/// which slot it sits in.

Q numQ(
  String domain,
  String stem,
  num answer,
  num step,
  String unit,
  String why, {
  String Function(String)? wrap,
  String Function(num answer, List<num> wrong)? explain,
}) {
  String f(num v) =>
      v == v.roundToDouble() ? '${v.toInt()}$unit' : '$v$unit';
  // The wrong values are not a ladder around the answer. A ladder
  // (answer, answer+step, answer-step, answer+2*step) always leaves the answer
  // as the second smallest number on screen, which is as good as printing it,
  // and shuffling that set only hides which slot it sits in.
  //
  // Instead the number of distractors below the answer is drawn first, 0 to 3,
  // so the answer lands in each of the four value ranks equally often. The
  // distractors are wrong-operation results and offsets on both sides, deep
  // enough on the low side that a small answer still has three values under it.
  final below = <num>[
    answer - step,
    answer - 2 * step,
    answer - step * 3,
    answer ~/ 2,
    answer * 0.5,
    answer * 0.75,
    answer * 0.25,
    answer - 10,
    answer - 1,
  ];
  final above = <num>[
    answer + step,
    answer + 2 * step,
    answer + step * 3,
    answer * 2,
    answer + 10,
    answer + 1,
  ];
  final picked = <num>[];
  final seen = <String>{f(answer)};
  void takeFrom(List<num> from, int howMany) {
    for (final i in seededOrder('$stem#${from.length}', from.length)) {
      if (picked.length >= 3 || howMany <= 0) return;
      final v = from[i];
      if (v <= 0 && answer > 0) continue;
      final key = f(v);
      if (seen.contains(key)) continue;
      seen.add(key);
      picked.add(v);
      howMany--;
    }
  }

  takeFrom(below, seededOrder(stem, 4).first);
  takeFrom(above, 3 - picked.length);
  takeFrom(below, 3 - picked.length);
  takeFrom(above, 3 - picked.length);
  var bump = 3;
  while (picked.length < 3) {
    final v = answer + step * bump;
    if (!seen.contains(f(v)) && (v > 0 || answer <= 0)) {
      seen.add(f(v));
      picked.add(v);
    }
    bump++;
  }
  final values = <num>[answer, ...picked];
  final order = seededOrder('$stem#values', values.length);
  final choices = [
    for (final i in order) wrap == null ? f(values[i]) : wrap(f(values[i])),
  ];
  // A family whose wrong values are drawn by rank cannot name them in a fixed
  // string, so the explanation is built from the values that were drawn: every
  // option on screen gets a sentence that accounts for it.
  final text = explain == null
      ? why
      : explain(answer, [for (final v in picked) v]);
  return Q(domain, stem, choices, order.indexOf(0), text);
}
