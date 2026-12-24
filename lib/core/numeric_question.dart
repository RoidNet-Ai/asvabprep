import 'questions.dart';
import 'stem_hash.dart';

/// A computed question whose wrong values are drawn by rank.
///
/// It lives in its own file because both generator families use it and neither
/// should own it: a ladder of options (answer, answer+step, answer-step,
/// answer+2*step) always leaves the answer as the second smallest number on
/// screen, which is as good as printing it, and shuffling that set only hides
/// which slot it sits in.

/// A wrong value together with the reason it is wrong.
typedef WrongChoice = (num, String);

String fmtValue(num v, String unit, {bool money = false}) {
  final s = v == v.roundToDouble() ? '${v.toInt()}' : '$v';
  return money ? '\$$s' : '$s$unit';
}

/// A question whose wrong values come from a labelled pool, drawn so that the
/// answer's rank among the four values is spread instead of fixed.
///
/// Two tells have to be avoided at once. A fixed ladder leaves the answer at the
/// same rank in every instance of a family, and a generic offset pool explains
/// the wrong values badly, because "the answer plus ten" is not why a shop total
/// is wrong. So the pool is written per family, each entry carrying the sentence
/// that accounts for it, and only which three are used is drawn.
Q labelledQ(
  String domain,
  String stem,
  num answer,
  List<WrongChoice> pool,
  String unit, {
  bool money = false,
  String lead = '',
  String Function(num)? format,
}) {
  final f = format ?? (num v) => fmtValue(v, unit, money: money);
  final seen = <String>{f(answer)};
  final below = <WrongChoice>[];
  final above = <WrongChoice>[];
  for (final w in pool) {
    if (!seen.add(f(w.$1))) continue;
    (w.$1 < answer ? below : above).add(w);
  }
  // The high bits of the hash, not the low ones: the shuffle's first draw is an
  // xorshift output, whose low bits barely move between stems that differ by one
  // digit, so the rank came out the same for whole families.
  final wantBelow = (stemHash('$stem#rank') >> 8) & 3;
  final picked = <WrongChoice>[];
  for (final i in seededOrder('$stem#below', below.length)) {
    if (picked.length >= wantBelow) break;
    picked.add(below[i]);
  }
  for (final i in seededOrder('$stem#above', above.length)) {
    if (picked.length >= 3) break;
    picked.add(above[i]);
  }
  for (final i in seededOrder('$stem#fill', below.length)) {
    if (picked.length >= 3) break;
    if (picked.contains(below[i])) continue;
    picked.add(below[i]);
  }
  final values = <num>[answer, for (final w in picked) w.$1];
  final order = seededOrder('$stem#values', values.length);
  final choices = [for (final i in order) f(values[i])];
  final why = [
    if (lead.isNotEmpty) lead,
    for (final w in picked) w.$2,
  ].join(' ');
  return Q(domain, stem, choices, order.indexOf(0), why);
}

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

  // The high bits of the hash, not the first element of seededOrder: that is an
  // xorshift output whose low bits barely move between stems that differ by one
  // digit, so a whole family drew the same rank and the ladder came back.
  final wantBelow = (stemHash('$stem#rank') >> 8) & 3;
  takeFrom(below, wantBelow);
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
