/// Shared builder for computed questions: questions whose correct value is
/// calculated (a total, a speed, a solution for x) rather than authored.
///
/// Two things a learner must not be able to read off the screen: which slot
/// holds the answer, and where the answer sits among the four values. A
/// generator that always emits `answer, answer+step, answer-step,
/// answer+2*step` gives away both, because the key lands in a fixed slot and it
/// is always the second smallest number.
///
/// Here the number of wrong values below the answer is drawn from the stem
/// (0 to 3, so the answer takes each value rank equally often), the wrong
/// values are drawn from a pool that straddles the answer, and the four are
/// ordered by a stem-seeded shuffle. A stem always produces the same question,
/// so reopening a question does not move its choices.
library;

import 'questions.dart';
import 'stem_hash.dart';

/// Renders one value. Whole numbers print without a decimal point, so a money
/// question never shows "$31.5".
String numText(num v) {
  if (v == v.roundToDouble()) return '${v.toInt()}';
  final s = v.toStringAsFixed(2);
  return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
}

/// Builds a question whose answer is [answer] and whose wrong choices come from
/// [wrong].
///
/// [wrong] must offer at least three usable values on each side of [answer];
/// the three shown are drawn from it, so a caller that passes a one-sided pool
/// still gets a valid question but loses the even rank distribution. The test
/// suite asserts the ranks stay even across every family that uses this.
///
/// [wrap] renders a value for display, e.g. `(s) => 'x = $s'`.
Q computedQuestion({
  required String domain,
  required String stem,
  required num answer,
  required List<num> wrong,
  required String why,
  String Function(String)? wrap,
}) {
  String text(num v) => wrap == null ? numText(v) : wrap(numText(v));
  final answerText = numText(answer);

  final below = <num>[];
  final above = <num>[];
  final seen = <String>{answerText};
  for (final v in wrong) {
    final t = numText(v);
    if (seen.contains(t)) continue;
    if (v <= 0 && answer > 0) continue;
    seen.add(t);
    if (v < answer) {
      below.add(v);
    } else if (v > answer) {
      above.add(v);
    }
  }

  List<num> shuffled(List<num> xs, String tag) {
    final order = seededOrder('$stem#$tag', xs.length);
    return [for (final i in order) xs[i]];
  }

  final wantBelow = seededOrder(stem, 4).first;
  final pickBelow = shuffled(below, 'below');
  final pickAbove = shuffled(above, 'above');
  final chosenBelow = <num>[];
  final chosenAbove = <num>[];
  for (var i = 0; i < wantBelow && i < pickBelow.length; i++) {
    chosenBelow.add(pickBelow[i]);
  }
  for (var i = 0; i < 3 - wantBelow && i < pickAbove.length; i++) {
    chosenAbove.add(pickAbove[i]);
  }
  // A pool that is short on one side borrows from the other rather than
  // repeating a value; the rank is then whatever the pool allows.
  for (final v in [...pickBelow, ...pickAbove]) {
    if (chosenBelow.length + chosenAbove.length >= 3) break;
    if (chosenBelow.contains(v) || chosenAbove.contains(v)) continue;
    (v < answer ? chosenBelow : chosenAbove).add(v);
  }
  assert(chosenBelow.length + chosenAbove.length == 3,
      'the pool for "$stem" cannot supply three wrong values');

  final values = <num>[...chosenBelow, answer, ...chosenAbove];
  final answerAt = chosenBelow.length;
  final order = seededOrder('$stem#values', values.length);
  final choices = [for (final i in order) text(values[i])];
  return Q(domain, stem, choices, order.indexOf(answerAt), why);
}
