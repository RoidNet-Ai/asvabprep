// A ratchet on the answer-rank tell.
//
//   dart tool/rank_check.dart
//
// Exits 0 when the bank is no worse than the day this was written, and 1 when it is
// worse. Two things are checked:
//
//  1. Bank-wide, no rank may hold more than half of the numeric questions. Uniform
//     is 25% each; the bank sits at 15/25/42/18 today, so rank 2 has room to move
//     and a return to the old authored shape (every family second-smallest) would
//     push it over the line.
//
//  2. Every family of four or more questions may not put more than 60% of its items
//     at one rank, unless the family is named in [knownLadders]. That list is a
//     ratchet: a family is removed when it is fixed, and adding a name to it is the
//     thing this check exists to make visible in review.
//
// A family is the stem with its digits replaced by '#', so one generated family
// shows up as one entry.
import 'dart:io';

import '../lib/core/questions.dart';

/// Families that still carry a fixed rank, measured 24 December 2026. Each needs
/// the pool treatment described in docs/generator-tells.md. Remove a line when its
/// family is fixed; never add one without a reason that belongs in the same commit.
const knownLadders = <String>{
  // Empty on 24 December 2026: every family of four or more either draws its wrong
  // values by rank or answers in text, which this check does not measure. Add a
  // family here only with the reason it cannot be fixed yet, and remove it when it
  // is; the check fails in both directions, so the list cannot rot.
};
void main() {
  final _leadingNumber = RegExp(r'^\$?\s*(-?\d+(?:\.\d+)?)');
  final numRe = RegExp(r'-?\d+(?:\.\d+)?');
  final ranks = [0, 0, 0, 0];
  final fam = <String, List<int>>{};
  var numeric = 0;

  for (final q in bank) {
    if (q.choices.length != 4) continue;
    final vals = <double>[];
    var ok = true;
    for (final c in q.choices) {
      // A choice counts as a value only when it starts with one. "x = 3 and
      // x = 4" is a text answer, and reading its first number as the value being
      // compared would put a rank on a question that has no numeric rank.
      final m = _leadingNumber.firstMatch(c.trim());
      if (m == null) {
        ok = false;
        break;
      }
      vals.add(double.parse(m.group(1)!));
    }
    if (!ok || vals.toSet().length < 4) continue;
    final sorted = [...vals]..sort();
    final r = sorted.indexOf(vals[q.answer]);
    ranks[r]++;
    numeric++;
    fam.putIfAbsent('${q.domain} | ${q.q.replaceAll(numRe, '#')}', () => []).add(r);
  }

  final problems = <String>[];
  for (var r = 0; r < 4; r++) {
    final share = ranks[r] / numeric;
    if (share > 0.5) {
      problems.add('rank $r holds ${(share * 100).round()}% of $numeric numeric '
          'questions (the limit is 50%; uniform is 25%)');
    }
  }

  final ladders = <String>{};
  for (final e in fam.entries) {
    if (e.value.length < 4) continue;
    final counts = [0, 0, 0, 0];
    for (final r in e.value) {
      counts[r]++;
    }
    final top = counts.reduce((a, b) => a > b ? a : b);
    if (top / e.value.length > 0.6) ladders.add(e.key);
  }

  for (final key in ladders.difference(knownLadders)) {
    problems.add('new ladder: ${fam[key]!.length} items, all at one rank. $key');
  }
  for (final key in knownLadders.difference(ladders)) {
    problems.add('fixed and still listed in knownLadders, remove it: $key');
  }

  stdout.writeln('numeric questions with four distinct values: $numeric');
  stdout.writeln('rank distribution: ${ranks.map((c) => '${(100 * c / numeric).round()}%').join(' / ')}');
  stdout.writeln('families still at one rank: ${ladders.length}');

  if (problems.isEmpty) {
    stdout.writeln('OK: no worse than the ratchet.');
    return;
  }
  for (final p in problems) {
    stderr.writeln('FAIL: $p');
  }
  exit(1);
}
