import 'dart:math';

import 'answer_layout.dart';
import 'questions.dart';

/// The bank as this launch shows it: every question's choices permuted once,
/// with a Random seeded at app start.
///
/// One permutation per launch rather than one per question, so a learner who
/// retakes a set sees a different order the second time. The goldens need a
/// fixed layout, so the frames test pins the seed with [pinBankSeed];
/// production never calls it.
List<Q>? _view;

List<Q> get bankView => _view ??= permutedBank(bank, Random());

/// Pins the permutation for a test run. Never called by the app.
void pinBankSeed(int seed) => _view = permutedBank(bank, Random(seed));
