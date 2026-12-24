// Every wrong choice must actually be wrong.
//
//   dart tool/choice_check.dart
//
// A generated family computes its answer from the numbers in its own stem, so the
// check can recompute it the same way and hold the four choices to it:
//
//   1. the choice marked correct must equal what the stem says the answer is;
//   2. no other choice may equal it - a wrong option that is actually right tells a
//      learner their correct answer is wrong, which is worse than a guessable one;
//   3. for the root-pair questions, a wrong pair may not contain a real root.
//
// Rule 3 is what caught the worst defect of this pass: an item offered the pair (5, 5)
// beside the correct (4, 5) and explained that 5 does not make the expression zero. It
// does. Reading the generated items found it; this check is what stops the next one.
//
// Families are matched by their stem shape. A stem no family recognises is counted and
// reported, not silently passed: the count is how a new generator gets noticed here.
import 'dart:io';
import 'dart:math' as math;

import '../lib/core/questions.dart';

class Family {
  Family(this.name, this.pattern, this.evaluate);
  final String name;
  final RegExp pattern;
  final num Function(Match m) evaluate;
}

final families = <Family>[
  Family('ratio share',
      RegExp(r'share (\d+) supply kits in the ratio (\d+):(\d+)'),
      (m) => int.parse(m[2]!) * int.parse(m[1]!) ~/ (int.parse(m[2]!) + int.parse(m[3]!))),
  Family('damaged crates',
      RegExp(r'depot has (\d+) crates and (\d+)% are damaged'),
      (m) => int.parse(m[1]!) * int.parse(m[2]!) ~/ 100),
  Family('solve for x',
      RegExp(r'What is x if (\d+)x \+ (\d+) = (\d+)\?'),
      (m) => (int.parse(m[3]!) - int.parse(m[2]!)) ~/ int.parse(m[1]!)),
  Family('rectangle perimeter',
      RegExp(r'rectangular [a-z ]+?(\d+) (?:ft|units) long and (\d+) (?:ft|units) wide\.? What is its perimeter|What is the perimeter, in feet, of a rectangular [a-z ]+?(\d+) ft long and (\d+) ft wide'),
      (m) {
        final l = int.parse((m[1] ?? m[3])!);
        final w = int.parse((m[2] ?? m[4])!);
        return 2 * (l + w);
      }),
  Family('rectangle area',
      RegExp(r'area, in square feet, of a rectangular [a-z ]+?(\d+) ft long and (\d+) ft wide'),
      (m) => int.parse(m[1]!) * int.parse(m[2]!)),
  Family('slope',
      RegExp(r'\((?:-?\d+), (?:-?\d+)\) and \((?:-?\d+), (?:-?\d+)\)'),
      (m) {
        final nums = RegExp(r'-?\d+').allMatches(m[0]!).map((e) => int.parse(e[0]!)).toList();
        return (nums[3] - nums[1]) ~/ (nums[2] - nums[0]);
      }),
  // Only a stem that is nothing but a power, so "3^2 + 4^2 equals:" and
  // "What is 2^2 x 2^1 as a single number?" are not read as this family.
  Family(
      'powers',
      RegExp(r'^(?:What is |What does |Evaluate |What is the value of )?(\d+)\^(\d+)[?:]$'),
      (m) => math.pow(int.parse(m[1]!), int.parse(m[2]!))),
  Family('order of operations', RegExp(r'(\d+)\((\d+) \+ (\d+)\) - (\d+)'),
      (m) => int.parse(m[1]!) * (int.parse(m[2]!) + int.parse(m[3]!)) - int.parse(m[4]!)),
  Family('work rate',
      RegExp(r'(\d+) (?:workers|people).*?(\d+) days.*?(\d+) (?:workers|people)'),
      (m) => int.parse(m[1]!) * int.parse(m[2]!) ~/ int.parse(m[3]!)),
  Family('discount sale price',
      RegExp(r'priced at \$(\d+) is (\d+)% off'),
      (m) {
        final base = int.parse(m[1]!), pct = int.parse(m[2]!);
        return base - base * pct ~/ 100;
      }),
  Family('tax total',
      RegExp(r'bill is \$(\d+) before (\d+)% tax'),
      (m) {
        final base = int.parse(m[1]!), pct = int.parse(m[2]!);
        return base + base * pct ~/ 100;
      }),
  Family('average of a list',
      RegExp(r'[Tt]he average of ([\d,\s]+and \d+) is'),
      (m) {
        final nums = RegExp(r'\d+').allMatches(m[1]!).map((e) => int.parse(e[0]!)).toList();
        return nums.reduce((a, b) => a + b) / nums.length;
      }),
  Family('gallons for a trip',
      RegExp(r'gallon every (\d+) miles.*?(\d+)-mile trip'),
      (m) => int.parse(m[2]!) ~/ int.parse(m[1]!)),
  Family('unit price total',
      RegExp(r'cost \$(\d+) per pair.*?(\d+) pairs cost'),
      (m) => int.parse(m[1]!) * int.parse(m[2]!)),
  Family('convoy time', RegExp(r'(\d+) miles at a steady (\d+) mph'),
      (m) => int.parse(m[1]!) ~/ int.parse(m[2]!)),
  Family('hypotenuse', RegExp(r'legs (?:of |are )?(\d+) and (\d+)'),
      (m) => math.sqrt(math.pow(int.parse(m[1]!), 2) + math.pow(int.parse(m[2]!), 2))),
  // Requires "area": the circumference questions name a radius too.
  Family('circle area over pi',
      RegExp(r'area[^?]*radius (?:of )?(\d+)|radius (?:of )?(\d+)[^?]*area'),
      (m) => math.pow(int.parse((m[1] ?? m[2])!), 2)),
];

final leading = RegExp(r'^\$?\s*(-?\d+(?:\.\d+)?)');
final quadStem = RegExp(r'x\^2 - (\d+)x \+ (\d+) = 0');
final pairNumbers = RegExp(r'-?\d+');

void main() {
  var checked = 0, unrecognised = 0;
  final problems = <String>[];

  for (final q in bank) {
    final quad = quadStem.firstMatch(q.q);
    if (quad != null) {
      final sum = int.parse(quad[1]!), prod = int.parse(quad[2]!);
      final disc = sum * sum - 4 * prod;
      if (disc < 0 || math.sqrt(disc) != math.sqrt(disc).roundToDouble()) continue;
      final r1 = (sum - math.sqrt(disc)) ~/ 2, r2 = (sum + math.sqrt(disc)) ~/ 2;
      final roots = {r1, r2};
      checked++;
      for (var c = 0; c < q.choices.length; c++) {
        final nums = pairNumbers.allMatches(q.choices[c]).map((e) => int.parse(e[0]!)).toSet();
        if (c == q.answer) {
          if (!nums.containsAll(roots)) {
            problems.add('the marked answer is not the roots: ${q.q} -> ${q.choices[c]}');
          }
          continue;
        }
        final sharesRoot = nums.any(roots.contains);
        if (sharesRoot) {
          problems.add('a wrong pair contains a real root: ${q.q} -> ${q.choices[c]} '
              '(roots $r1 and $r2)');
        }
        if (nums.containsAll(roots)) {
          problems.add('a wrong pair is the roots: ${q.q} -> ${q.choices[c]}');
        }
      }
      continue;
    }

    Family? family;
    Match? match;
    for (final f in families) {
      final m = f.pattern.firstMatch(q.q);
      if (m != null) {
        family = f;
        match = m;
        break;
      }
    }
    if (family == null) {
      unrecognised++;
      continue;
    }
    final expected = family.evaluate(match!);
    checked++;
    for (var c = 0; c < q.choices.length; c++) {
      final m = leading.firstMatch(q.choices[c].trim());
      if (m == null) continue;
      final value = double.parse(m[1]!);
      final isRight = (value - expected).abs() < 1e-9;
      if (c == q.answer && !isRight) {
        problems.add('the marked answer is not what the stem says: ${q.q} -> '
            '${q.choices[c]}, expected $expected');
      }
      if (c != q.answer && isRight) {
        problems.add('a wrong choice equals the answer: ${q.q} -> ${q.choices[c]}');
      }
    }
  }

  stdout.writeln('checked $checked questions against their own arithmetic');
  stdout.writeln('stems no family recognised: $unrecognised');
  if (problems.isEmpty) {
    stdout.writeln('OK: every wrong choice is wrong.');
    return;
  }
  for (final p in problems) {
    stderr.writeln('FAIL: $p');
  }
  exit(1);
}
