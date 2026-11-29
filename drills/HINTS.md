<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: idiom reps

Three hints per rep. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. The mastery drills in `mastery/` have no hints: they measure what you can do alone.

### rep-01 hint 1

TLC names two variables and one action. A step of `MoveOn` has to give every variable a value in the next state, and the action gives one to `zone` only.

### rep-01 hint 2

`UNCHANGED x` means `x' = x`. It takes a tuple, so one conjunct can cover several variables.

### rep-01 hint 3

Replace the `TRUE` placeholder with one `UNCHANGED` conjunct over a tuple of the two variables that moving on does not touch. Leave `zone` out of it: its next value is already set.

### rep-02 hint 1

The deadlock is in the first state because the starter's `CheckIn` is `FALSE` and nobody can check out a coat that was never checked in. Read `CheckOut` below the gap: it is the same shape, run backwards.

### rep-02 hint 2

Two guards and two updates. The coat must still be with its owner (what does its stub say then?), and the hook must be free (what does an empty hook hold?).

### rep-02 hint 3

Write the guards on `stub[c]` and `hook[h]` from the values `Init` gives them. Then set `hook'` to `hook` with `EXCEPT` at `h`, and `stub'` to `stub` with `EXCEPT` at `c`, as `CheckOut` does in reverse.

### rep-03 hint 1

`TypeOK` lists, for each variable, the set of values it may take. A function's type is a set of functions: `[Domain -> Range]`.

### rep-03 hint 2

The domain of `parked` is `Platforms`. The range is the counts a rack can hold, from empty to full. `riding` counts the bikes still on the road, so it has a range of its own.

### rep-03 hint 3

One conjunct says `parked` is in the set of functions from `Platforms` to the range `0..` the rack size; the other says `riding` is in `0..` the number of riders. Check the upper ends: one too small fails the grader.

### rep-04 hint 1

Name two trains, `a` and `b`. What has to be true of them if both are on the track?

### rep-04 hint 2

"At most one" allows exactly one. `\A a, b \in Trains` includes the case where `a` and `b` are the same train, and one train on the track is fine.

### rep-04 hint 3

For every pair, if `pos[a]` and `pos[b]` are both `"track"`, then the two names are the same train. Write it as an implication whose conclusion is an equality.

### rep-05 hint 1

`Cardinality({})` is 0, so the guard `Cardinality(Inside) < Seats` is always true in the starter. Every guest who wants in gets in.

### rep-05 hint 2

`{x \in S : P(x)}` keeps the elements of `S` that pass the test. `{e(x) : x \in S}` builds a new set from each element. Which one gives you guests?

### rep-05 hint 3

Filter `Guests` with the test "this guest's `where` is the sauna". The result is a set of guests, and its size is the number inside.

### rep-06 hint 1

The caller who has waited longest went on hold first, so they are at the front of `hold`. `Ring` appends at the back.

### rep-06 hint 2

`Head(s)` is the first element, `Tail(s)` is everything after it, and `Append(s, e)` adds `e` at the end. None of them may be applied to an empty sequence, so the action needs a guard.

### rep-06 hint 3

Guard that `hold` is not empty; append the head of `hold` to `answered`; set `hold'` to the tail of `hold`; and leave `arrivals` alone, because answering a call is not a new arrival.

### rep-07 hint 1

`Hear` waits for a `"clear"` record in `air`, and only `Answer` can put one there. So the starter's `Answer` blocks two actions, not one.

### rep-07 hint 2

The guard is a membership test on a record: is a call to `s` in the air? The update adds one record to the set and removes nothing.

### rep-07 hint 3

Test that the record with `type` `"call"` and `to` `s` is in `air`; set `air'` to `air` with the clear record from `s` added (a union with a one-element set); and keep `ticked` unchanged.

### rep-08 hint 1

`P ~> Q` takes two state predicates. `P` is when the promise starts; `Q` is what must come, then or later.

### rep-08 hint 2

`P` is about the bell, `Q` is about the door. Look at the variables in `Doorbell.tla` for each.

### rep-08 hint 3

Each side of `~>` is a plain state predicate, one about the bell and one about the door. Neither needs `<>` or `[]`: "then or later" is already what `~>` means. In `Doorbell.cfg` it must fail; in the fair cfg it must pass.

### rep-09 hint 1

`WF_vars(Dock)` asks for something only in a behavior where `Dock` is enabled continuously from some point on. The beacon goes dark infinitely often, so no such point exists, and weak fairness asks for nothing.

### rep-09 hint 2

There is a stronger form of fairness for an action that is enabled again and again but never for long. It asks for the action to happen if it is enabled infinitely often.

### rep-09 hint 3

Which kind of fairness still makes a promise about an action that is enabled, then not, then enabled again, for ever? Name it, and let it be the only thing you change in the gap.

### rep-10 hint 1

A cfg has one keyword per line: `SPECIFICATION`, `CONSTANTS`, `INVARIANT`, `SYMMETRY`. The module's `CONSTANTS` line tells you which three names need values.

### rep-10 hint 2

A set of model values is written like a set of names: `{x, y}`. A single model value is a name assigned to itself.

### rep-10 hint 3

Write `SPECIFICATION Spec`; one `CONSTANTS` line giving `Staff` and `Booths` their sets of names and `Free` itself; one `INVARIANT` line per invariant; and `SYMMETRY` followed by the module's operator.

### rep-11 hint 1

The lasso shows the device ticking down while `left` stays put. Stuttering is fine for a while; staying put for ever, while the contract promises to reach zero, is not. The mapping has to move when the display moves.

### rep-11 hint 2

The display shows two digits. How many seconds is `1` then `2`? How many is `0` then `9`?

### rep-11 hint 3

The mapping is the number the two digits spell: the tens digit counts for ten seconds each, plus the ones digit. Write it with `tens` and `ones`, and leave `colon` out: the colon does not change the time.

### rep-12 hint 1

Count the calls to the database in the Python. Each one is a moment when the other till can run. The PlusCal has one label, so it has one step.

### rep-12 hint 2

A label marks where a step begins. Everything from one label to the next happens at once. Where does the second database call start?

### rep-12 hint 3

Add one new label, on its own line, immediately before the assignment to `balance`, inside the `if`. The test and the write then become two steps, as the read and the write are in the code.
