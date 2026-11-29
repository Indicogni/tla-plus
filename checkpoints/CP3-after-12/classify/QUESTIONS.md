<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP3 classify · Ten quick calls

**Time:** about 20 minutes. No tools: answer from what you know, then mark yourself against `solutions/checkpoints/CP3-after-12/classify/ANSWERS.md`.

For each item, write your answer and one line of reason. A reason that would convince a teammate counts; a lucky guess does not. The items are in no particular order, and nothing tells you which chapter each comes from.

**1.** The owner of a print queue writes a requirement: "once a job is queued, it is printed within three turns of the scheduler." Safety or liveness? What would a counterexample look like?

**2.** An upload takes two steps: `Start` moves `pc` from `"idle"` to `"sending"`, and `Finish` moves it from `"sending"` to `"stored"`. Its intent is a one-variable spec, `ClassifyFlag`, whose only action `Store` sets `stored` from `FALSE` to `TRUE`. The upload's module says: <!-- lint-allow: number reason=the question number, not a count -->

```tla
Intent == INSTANCE ClassifyFlag WITH stored <- (pc = "stored")
Refines == Intent!Spec
```

Is `Refines` a state predicate, an action or a temporal formula? Which line of a cfg does it belong on? And if `ClassifyFlag`'s spec also had `WF_stored(Store)`, would the upload's `Spec == Init /\ [][Next]_pc`, with no fairness, still pass?

**3.** A client retries a request until a reply comes, and `Restart` begins a new request after a finished one. Its variable `retries` has no upper bound, so TLC never finishes. You want to limit the search with these two formulas:

```text
(a)  retries <= 2
(b)  phase = "done" => phase' = "done"
```

Which goes on a `CONSTRAINT` line and which on an `ACTION_CONSTRAINT` line? What does each of them cost you?

**4.** A caller keeps redialling a line that other callers keep taking and freeing. While the caller is redialling, `Flip` changes the line between `"free"` and `"busy"`; `Dial` connects the caller, needs the line to be free, and leaves it as it is. With `Spec == Init /\ [][Next]_vars`, the spec is

```tla
WFSpec == Spec /\ WF_vars(Flip) /\ WF_vars(Dial)
```

Which of these holds in every behavior of `WFSpec`: (a) `[]<>(line = "free")`, (b) `<>[](line = "free")`? Say why for each.

**5.** A dial has four positions, 0 to 3, starts at 0, and each step turns it on by two: `pos' = (pos + 2) % 4`. TLC finds no violation of the invariant `NeverThree == pos # 3`. Is `NeverThree` an inductive invariant? How would you find out with TLC? <!-- lint-allow: number reason=the question number and the dial positions it defines, not results -->

**6.** The redialling caller of item 4 again:

```tla
GetsThrough == (caller = "redialling") ~> (caller = "connected")
```

Is this a state predicate, an action or a temporal formula? Safety or liveness? Could you put its name on an `INVARIANT` line?

**7.** A café till shows the last item sold, and its module keeps only that, in one variable, `last`. The café's audit promise is a module of its own, `ClassifyReceipts`, whose one variable `sold` is the set of every item sold so far; its only action adds an item to it. A teammate maps `sold <- {last}` (the empty set before the first sale), and TLC reports the refinement broken. Is there a cleverer expression over the till's variables that would pass? If not, what would you add to the till, and what rule must the addition obey?

**8.** A task board spec has three workers, `w1`, `w2` and `w3`. (a) Should they be strings or model values? (b) The spec says that `w1` is the team lead, and only the lead may reassign a task. May you declare the workers a symmetry set?

**9.** The caller of item 4, with no fairness at all: `Spec == Init /\ [][Next]_vars`. The liveness cfg reports `GetsThrough` violated, and the trace ends with "nothing changes from here on, forever". Has TLC found a bug in the phone system?

**10.** TLC found no violation of your cluster's safety invariant with `N = 3` nodes, a symmetry set over the nodes, and a state constraint that each node sends at most two messages. Production runs five nodes. Write the sentence about this run that you would put in the design document.
