# What gives a generated question away

Written after a pass that took the numeric bank's answer-at-second-smallest count
from 132 of 432 to 105, and after two failed attempts that are worth more than the
successes. Every generator added from here should be checked against this page.

## The tell lives in the values, not the slots

`answer_layout.dart` already permutes the choices of every question once per launch,
so the correct choice's position is not readable. That fixes the *slot* and does
nothing for the *value*: permuting `[answer, answer+step, answer-step, answer+2*step]`
moves the answer to a different letter while leaving it the second smallest number on
screen. A learner who sorts the four numbers and taps the middle one never reads the
question.

So a family is not fixed when its answer moves around. It is fixed when the rank of
the answer among the four values moves around.

One place reads `bank` rather than `bankView`, and it is harmless today:
`features/section/section_page.dart` uses `bank[bankIndex]` for the mission plate's
label, which shows the stem and no choice. The quiz reads `bankView`, so the choices
on screen are always the permuted ones. If that plate ever renders a choice, it has
to switch to `bankView` in the same commit, or that screen shows authored order,
where the answer sits first in two thirds of the bank.

## Draw the wrong values by rank, from a labelled pool

`labelledQ` in `numeric_question.dart` takes a pool of `(value, why it is wrong)` and
draws how many fall below the answer from the stem hash. Two rules for the pool:

1. **Values on both sides, in enough numbers.** The draw asks for up to three values
   below the answer. A pool with one value below it cannot place the answer low, so
   the answer lands at the same rank every time and the family looks unchanged. This
   is how the first slope attempt stayed at rank 1 seven times in ten.
2. **Each entry carries the mistake it represents.** "The answer plus ten" is not why
   a shop total is wrong. "One radio more than the order" is.

## Ten items in one sentence are one draw, not ten

The rank comes from a hash of the whole stem. Ten items built on one sentence that
differ only in their digits produce ten nearly identical hashes, and therefore nearly
identical draws. The rectangle-perimeter family landed five of six at second smallest
with a perfectly balanced pool.

The lever is the wording, not the hash. Sweeping eleven bit offsets of the draw gave
106 at the current offset and 111 to 125 at every other, so the offset was not the
problem and tuning it was not the fix. Giving each item its own subject, or rotating
four phrasings through the family, spread the ranks immediately.

Practical rule: a family of more than four items needs more than one sentence shape,
and the shapes have to differ in words, not only in numbers.

## Fractions and other text answers

A pool of fractions follows the same principle, but the wrong values have to be the
mistakes a learner actually makes: halving where the question doubles, adding
numerators and denominators, inverting the second term. Built from those, the values
differ for real reasons and the spread follows. Three arbitrary other fractions is a
ladder with extra steps.

## The instrument

Count alone is blind to the thing a learner sees. Report both:

- the bank-wide count of questions whose answer sits at second smallest (the blunt
  measure, useful for tracking a pass);
- the per-family spread, meaning how many of a family's items share each rank (the
  measure that catches one sentence repeated ten times).

A family of ten with five items at one rank is worth fixing even when the bank-wide
count does not move, and `72b8718` took the count from 104 to 105 for exactly that
reason.

## Where the bank stands, 24 December

Every family of four or more either draws its wrong values by rank or answers in text
whose position is drawn. `knownLadders` in `tool/rank_check.dart` is empty.

- 1104 questions, 1104 distinct stems.
- 367 numeric questions with four distinct values (a choice counts only when it starts
  with a number, so text answers are not measured as values).
- Rank distribution 17 / 27 / 35 / 21 against uniform 25 each, from 15 / 25 / 42 / 18
  when the pass began, and 132 questions with the answer at second smallest down to
  roughly a quarter of them, which is what uniform looks like.
- Families above 60% at one rank: none.

What is left is not a ladder but a shape: rank 2 at 35% is the highest of the four and
would need the whole bank's pools to be rebalanced, not one family fixed. That is a
different job from the one this page describes, and it starts with measuring which
pools produce it rather than with editing questions.

## A check that cannot fail is not a check

A test whose assertion can never be true is not a weak test. It is a test that has
been reporting on nothing, and it looks exactly like a passing one.

Three instances in this repo, found on 24 December while trying to make a new check
run:

- `test/answer_layout_test.dart` asserted that its own synthetic question contained a
  locked choice. The guard matches "both of the above" and "none of the above"; the
  fixture offered "both" and "neither". It had never been true, and the test had been
  green since it was written.
- `flutter analyze` was failing on two warnings, which meant every step after it in
  the workflow was skipped. The branch had not run its tests for however long, and
  nothing said so.
- The store-frames test renders a frame from a fixed index of the bank. Reordering
  the bank moved a different question under that index, and the golden failed, which
  is the check working. The failure to notice is the point: the frames are what a
  buyer sees, and they changed without anything saying so.

The rule that follows: every check needs a positive control, meaning a case where it
refuses, seen once. `tool/rank_check.dart` was made to refuse on purpose twice before
it was committed, once by leaving a real ladder off its list and once by listing a
family that does not exist. A check that has never been seen refusing is a guess about
what it does.

## The family check has a blind spot, on purpose

`tool/rank_check.dart` groups a family by its stem with the digits replaced by `#`.
A family that rotates its phrasing therefore looks like several small families, each
below the four-item threshold, and a ladder inside it escapes the check. The convoy
family does exactly that: four phrasings, eight items, four at one rank, and the
check stays quiet.

The trade is deliberate. Grouping by wording would merge families that share a
sentence but have different maths, and a check that fires on those teaches people to
ignore it. So the wording stays part of the family key, and the instrument is a floor
rather than a ceiling: it catches the family that is one sentence with ten numbers,
which is how every ladder in this bank was built. Anything with rotating wording has
to be looked at by hand, which is why this page keeps a worklist.

## Text answers have no rank, and that is not an escape

The quadratic family answers in text ("x = 3 and x = 4"), and the rank instrument used
to read the first number in each choice, which made a question with no numeric rank look
like a numeric one. The tools now count a choice as a value only when it *starts* with
one, so "3 hours" is a value and "x = 3 and x = 4" is not. That took the measured
population from 403 questions to 367 and left zero families at a single rank.

What replaces the rank for a text family is the slot. The quadratic items used to offer
the roots, the roots with both signs flipped, the sum and the product, and zero beside
the sum, always in that order: the answer was the first choice every time. The wrong
pairs now come from a pool of the mistakes the question invites - both signs flipped, the
sum and the product, one root nudged, zero beside the sum - and which three appear, and
where the right pair sits, are drawn from the stem. A text family is done when its
answer's position moves, not when a rank spreads.

## A clean check does not mean a clean bank

Three things stay true after every family has been fixed, and a reader who takes the empty
worklist as "done" will get them wrong.

**Pools can still be top-heavy.** No family puts every item at one rank, and the bank is
still 17 / 27 / 35 / 21 against uniform 25 each. Ten points on one bucket spread across
pools is not a family defect and cannot be fixed by editing questions; it is rebalancing
measured across the bank, and it starts with finding which pools produce rank 2.

**The rank test is a floor.** It catches a family that is one sentence with ten numbers,
because that is how every ladder in this bank was built. A family that rotates its wording
looks like several small families to it and can hide a ladder inside. A green ratchet means
no obvious ladder, not no tell.

**A generated choice must be evaluated before it is trusted.** `tool/choice_check.dart`
does that for the families it recognises and counts the rest. Add the evaluator with the
family, in the same commit.

## A generated choice must be evaluated before it is trusted

The worst defect of this pass was not a ladder. A quadratic item offered the pair
(5, 5) beside the correct (4, 5) and explained that 5 does not make the expression zero.
It does. A wrong option that is actually right tells a learner their correct answer is
wrong, which is worse than a guessable distractor, and reading the generated items found
it - which is a good habit, not a guard.

`tool/choice_check.dart` is the guard. A generated family computes its answer from the
numbers in its own stem, so the check recomputes it the same way and holds the four
choices to three rules: the choice marked correct must equal what the stem says; no
other choice may equal it; and for the root-pair questions, no wrong pair may contain a
real root. It refused with the adjacent-root defect put back, naming the five affected
items, and passes on the fixed bank.

It covers the families it recognises - 145 questions today - and counts the rest instead
of passing them silently, so a new generator shows up as an unrecognised stem rather
than as silence. When a family is added, add its evaluator in the same commit: the
evaluator is four lines and it is the only thing standing between a plausible-looking
distractor and a wrong answer key.

The filter that came out of this is worth copying: a wrong choice is not made safe by
explaining it well. The quadratic pool is filtered against the roots themselves, because
with adjacent roots any one-step nudge lands on the other root, and a pair holding a
true root is half right however the sentence around it reads.
