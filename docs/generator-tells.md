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

## Still at one rank, as of 24 December

Ten families had every item at the same rank when this page was written. Each needs
the pool treatment above:

- `A rectangle is # units long and # units wide. What is its perimeter?` (10)
- `If x + y = # and x - y = #, what is x?` (10)
- `What are the solutions of x^# - #x + # = #?` (10)
- `A convoy drives # miles at a steady # mph. How many hours does the drive take?` (8)
- `What is #^#?` (6)
- `What is the area, in square feet, of a rectangle # ft long and # ft wide?` (6)
- `What is the value of #(# + #) - #?` (6)
- `A right triangle has legs of # and #. What is the length of the hypotenuse?` (5)
- `# workers finish a job in # days. At the same rate, how long do # workers need?` (5)
- `A circle has a radius of #. What is its area divided by pi?` (4)
