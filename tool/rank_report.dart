// Reports the two tells a numeric bank can carry: the rank of the answer among its
// four values, bank-wide and per family, and the slot it sits in before the
// per-launch permutation.
//
//   dart tool/rank_report.dart
//
// Rank is read only for questions whose four choices each start with a number and
// whose four numbers are distinct; ties make the rank meaningless, so those are
// skipped and counted separately. A family is the stem with its digits replaced by
// '#', which is how one generated family shows up as one line.
import 'dart:io';

import '../lib/core/questions.dart';

void main() {
  final _leadingNumber = RegExp(r'^\$?\s*(-?\d+(?:\.\d+)?)');
  final numRe = RegExp(r'-?\d+(?:\.\d+)?');
  final ranks = [0, 0, 0, 0];
  final slots = [0, 0, 0, 0];
  var numeric = 0, tied = 0, skipped = 0;
  final fam = <String, List<int>>{};

  for (final q in bank) {
    slots[q.answer]++;
    if (q.choices.length != 4) continue;
    final vals = <double>[];
    var ok = true;
    for (final c in q.choices) {
      // Only a choice that starts with a number is a value; a text answer like
      // "x = 3 and x = 4" has no numeric rank, and counting its first number
      // would be measuring the wrong thing.
      final m = _leadingNumber.firstMatch(c.trim());
      if (m == null) {
        ok = false;
        break;
      }
      vals.add(double.parse(m.group(1)!));
    }
    if (!ok) {
      skipped++;
      continue;
    }
    if (vals.toSet().length < 4) {
      tied++;
      continue;
    }
    final sorted = [...vals]..sort();
    final r = sorted.indexOf(vals[q.answer]);
    ranks[r]++;
    numeric++;
    fam.putIfAbsent('${q.domain} | ${q.q.replaceAll(numRe, '#')}', () => []).add(r);
  }

  String pct(int n, int total) => total == 0 ? '-' : '${(100 * n / total).round()}%';

  stdout.writeln('bank: ${bank.length} questions');
  stdout.writeln('numeric (four distinct numbers): $numeric, '
      'tied numbers: $tied, no number in a choice: $skipped');
  stdout.writeln('');
  stdout.writeln('rank of the answer among the four values (uniform is 25% each):');
  for (var r = 0; r < 4; r++) {
    stdout.writeln('  rank $r: ${ranks[r].toString().padLeft(4)}  ${pct(ranks[r], numeric)}');
  }
  stdout.writeln('');
  stdout.writeln('slot before the per-launch permutation (not what a learner sees):');
  final total = slots.reduce((a, b) => a + b);
  for (var s = 0; s < 4; s++) {
    stdout.writeln('  slot $s: ${slots[s].toString().padLeft(4)}  ${pct(slots[s], total)}');
  }
  stdout.writeln('');
  stdout.writeln('families of four or more with one rank holding more than 60%:');
  var flagged = 0;
  for (final e in fam.entries) {
    if (e.value.length < 4) continue;
    final counts = [0, 0, 0, 0];
    for (final r in e.value) {
      counts[r]++;
    }
    final top = counts.reduce((a, b) => a > b ? a : b);
    if (top / e.value.length <= 0.6) continue;
    flagged++;
    stdout.writeln('  ${counts} n=${e.value.length}  ${e.key}');
  }
  if (flagged == 0) stdout.writeln('  none');
}
