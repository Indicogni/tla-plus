<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 02 · Actions are formulas

Three hints per exercise, review and AI item. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula.

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 02-01-ex1 hint 1

The module parsed: SANY said "parse ok". So the trouble is in how TLC computes the next state, not in the text. Look at where `left'` stands in the equation.

### 02-01-ex1 hint 2

TLC gives a primed variable its value only from `left' = e` with `left'` alone on the left, from `left' \in S`, or from `UNCHANGED left`. Anything else that reads `left'` is treated as a test of a value that must already exist.

### 02-01-ex1 hint 3

Keep the same two sides of the equation and swap them, so that `left'` is on the left and the old value minus one is on the right. Compare with `left' = 3` in `Rewind`.

### 02-01-ex2 hint 1

In the first block's trace, the cups hold four lumps after `Swap`. Ask which value the second line of `Swap` copied: the right cup's old value, or something else?

### 02-01-ex2 hint 2

Inside one action, every unprimed variable is its value in the old state, and the old state does not change while you read the action. You never need a temporary variable to remember an old value.

### 02-01-ex2 hint 3

Each new value is the other position's old value: the new `left` is the old `right`, and the new `right` is the old `left`. Neither line should mention a primed variable on its right-hand side.

### 02-02-ex1 hint 1

Read the error: TLC names the variable it has no value for. Then read the last line of the trace, where that variable is `null`.

### 02-02-ex1 hint 2

Opening a door does nothing to its bolt. TLA+ has a keyword for "this variable keeps its value"; the other actions in the file use it.

### 02-02-ex1 hint 3

Replace the `TRUE` placeholder with one `UNCHANGED` line naming the bolt, the way `Close` names it.

### 02-02-ex2 hint 1

Start from the comment above `Pour`. It names one condition outright (the kettle is switched off) and implies a second (there must be a cup to pour), and it names one change. Everything else in the kettle stays as it is.

### 02-02-ex2 hint 2

Write the guards first (the kettle is off; there is a cup to pour), then the change to `water`, then one `UNCHANGED` line with a tuple `<< ... >>` of the other two variables. If TLC says "not completely specified", read which variables it names.

### 02-02-ex2 hint 3

`Pour` has four conjuncts, shaped like `SwitchOn`: two guards (`power` is "off", `water` is above zero), `water'` one less than `water`, and `UNCHANGED` of the two variables it does not change, `power` and `temp`. A guard on `power` reads its old value; it does not say what `power'` is.

### 02-03-ex1 hint 1

A deadlock is a state where no step is possible. Which tile is the robot on in the last state, and which disjunct of `Roll` could take a step from there? The second block fails on tile 1 for a related reason.

### 02-03-ex1 hint 2

The second disjunct has the same shape as the first: a guard that says when this way is possible, then the new tile. Moving back is possible everywhere except on one tile.

### 02-03-ex1 hint 3

Replace `FALSE` with a disjunct made of two conjuncts: the tile is above 0, and the new tile is the old tile minus one. Indent it like the first disjunct.

### 02-03-ex2 hint 1

The error names `delivered`, and the trace shows the branch that lost the message. That branch gives `lost'` a value. What does it say about `delivered'`?

### 02-03-ex2 hint 2

Look at the delivery disjunct: one change and one `UNCHANGED`. The loss disjunct is its mirror image.

### 02-03-ex2 hint 3

Make the loss disjunct a two-line conjunction, indented like the delivery one: `lost'` is one more than `lost`, and `delivered` is unchanged.

### 02-04-ex1 hint 1

Read the two conjuncts as filters. One of them can produce a value for `score'`; the other can only accept or reject a value that already exists.

### 02-04-ex1 hint 2

TLC works through the conjuncts from left to right. The conjunct that produces `score'` has to come before any conjunct that tests it.

### 02-04-ex1 hint 3

Swap the two lines inside the gap, keep both of them, and delete both `\* GAP` markers. The equation goes first; the bound goes second.

### 02-04-ex2 hint 1

The requirement is "whenever the lock is open, ...". Which connective reads "whenever P, Q"?

### 02-04-ex2 hint 2

Use `=>`. Its left side is the condition under which the requirement applies; its right side says all three wheels show their digits of the code. "All three" needs `/\`, not `\/`.

### 02-04-ex2 hint 3

Write an implication whose left side is `open` and whose right side is a parenthesised conjunction of three equations, one per wheel: 2, 0 and 1. Then check that it fails in all three worn locks and passes in the forced lock.

### 02-04-ex3 hint 1

Do one action at a time and run the check after each. For each action, list the guards from the prose first, then write one line per variable: its new value or `UNCHANGED`.

### 02-04-ex3 hint 2

`Arrive` changes only the barrier. `Enter` changes all three variables. `Leave` changes two and leaves the barrier alone. When you write the new sign in `Enter`, remember that a value on the right of `=` must be computed from old values.

### 02-04-ex3 hint 3

In `Enter`, the sign's new value depends on whether the old count plus one equals three; the README names two ways to write that. `Leave` needs the guard that there is a car to leave, and sets the sign to "free".

### 02-review hint 1

Write down the rule from the pull request in your own words, then count by hand the states a junction that follows it can reach. Compare with TLC's number.

### 02-review hint 2

In the graph, look for a state in which neither light shows red. In the terminal, list by hand every pair of colours the six actions can reach from both red, and look for the same thing. Then find the step that leads into it and the action that takes it.

### 02-review hint 3

`NSGo` and `EWGo` should be mirror images. Compare their guards line by line: one of them is missing the condition that the other road has red.

### 02-ai1 hint 1

Sort the eight snippets by who would object: SANY catches text that is not TLA+ (a module that does not exist, an operator nobody defined, syntax from another language). TLC catches formulas it cannot compute. The rest are candidates for "correct".

### 02-ai1 hint 2

The standard modules include Naturals, Integers, Sequences, FiniteSets, TLC and Bags. Naturals has no `Min` or `Max`. TLA+ writes "not equal" as `#` (or `/=`), never `!=`, and has no assignment operator. TLC can try only the elements of a finite set.

### 02-ai1 hint 3

The six flaws are a misspelt module name, an undefined operator, an assignment symbol, a C-style not-equal, an action that forgets a variable, and an initial state drawn from an infinite set. For the two correct ones, work through 11 and 12 by hand in the clock, and check that both new values in the cookie jar are computed from the old `jar`.

### 02-01 check your explanation

**Good answer.** "My `Swap` gives each cup's new value from the other cup's old value, and nothing on a right-hand side is primed. It is correct because an action is one claim about a pair of states, so both lines read the same old state; TLC finds no violation of `NoneLost`, the course's step check `SwapsOrMoves` or its `CanSwap`, both actions fire, and `AllLeft` is reached, which needs at least one swap. It breaks if the second line copies `left'` instead of `left`, as the starter's did: both cups then hold the right cup's old count. TLC checked a tray of three lumps starting at one and two, and one of four starting at one and three; it did not check other totals or other starting splits."

**Weak answer.** "I fixed the swap and TLC passed."

**Why it is weak.** It names no reason the swap is right, no assumption, and no limit of the check. "TLC passed" could describe the starter with its invariant deleted.

### 02-02 check your explanation

**Good answer.** "`Pour` needs the kettle off and at least one cup in it, takes a cup out, and leaves `power` and `temp` unchanged. Each variable gets exactly one line fixing its new value, so TLC can compute every next state; TLC finds no violation of `TypeOK`, `NeverDry`, the course's step check `PourOneCup` or its `CanPour`, every action fires, and `PouredItAll` is reached. If the guard on `power` were missing, you could pour the last cup from a heating kettle and `NeverDry` would fail. TLC checked a two-cup kettle with two temperatures; it did not model spills, temperatures in between, or the mains."

**Weak answer.** "I added `UNCHANGED` so TLC would stop complaining."

**Why it is weak.** It treats the frame as a way to silence TLC rather than as a statement about the kettle. It does not say why those variables stay the same, or what the guards are for.

### 02-03 check your explanation

**Good answer.** "`Send` now says the network may deliver or lose each message: two disjuncts, each with one change and a frame for the counter it does not touch. Both are allowed, so TLC explores both, and the initial state has two successors instead of one. `Accounted` holds in every reachable state, both actions fire, and both witnesses are reached, so batches with every message delivered and with every message lost both happen. It assumes the network never duplicates a message; with duplication `Accounted` would be the wrong claim. TLC checked batches of three messages only."

**Weak answer.** "The `\/` means TLC picks delivery or loss."

**Why it is weak.** "Picks" is the misconception the lesson is about. TLC does not choose a branch; it follows both. The answer also says nothing about frames, witnesses or limits.

### 02-04 check your explanation

**Good answer.** "My `OpenOnlyAtCode` is an implication from `open` to all three wheels at their digits of the code, the three wheel conditions joined by 'and'. It filters states: every shut-lock state passes, and an open state passes only at the code. It holds in the lesson's lock, fails in each worn lock, and rejects every open state of the forced lock, so it is neither too weak nor too strong for these locks. It assumes the code is fixed at 2-0-1; a lock whose code can change needs a variable for the code. TLC checked locks with three digits per wheel, not ten."

**Weak answer.** "I wrote that the lock is open at the code, and it passed."

**Why it is weak.** "The lock is open at the code" is a different claim (it reads like the implication turned around, from the code to an open lock), and passing the lesson's lock alone says nothing: `TRUE` passes it too. The worn and forced locks are the evidence.
