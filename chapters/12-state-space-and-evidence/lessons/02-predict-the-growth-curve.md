---
id: 12-02
title: Predict the growth curve
minutes: 44
track: core
lab: none
recall: [12-01-a, 03-04-b, 03-03-a]
skills: [evidence, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 12-01 on why liveness needs the whole graph, one from 03-04 on what depth measures, and one from 03-03 on what a pass with too few states means. The last one returns in a new costume: a cap that makes a check finish by checking less.

## COMMIT

Here are two points of a curve. `TwoPhaseCommit` with two participants has {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n2 distinct}} distinct states. With three it has {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n3 distinct}}. Nothing else changes between the two cfgs.

```commit
id: a
kind: number
prompt: TwoPhaseCommit.n4.cfg runs the same spec with four participants. How many distinct states will TLC report?
answer: {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n4 distinct}}
band: exact | Right. You saw that each participant multiplies the count by about three and a half, and applied that factor once more.
band: close | Within 10 %. You saw that each participant multiplies the count, and estimated the factor a little off.
band: low | Under by more than half. You probably added the difference between the first two points again. Each participant multiplies the count; it does not add to it. | misc=growth-is-linear
band: high | More than double. You probably multiplied every value each variable could take. Most of those combinations are unreachable: a participant cannot be committed while the coordinator is still collecting. | misc=product-is-reachable
band: other | Between half and double the answer, but more than 10 % off: you had the right shape and the wrong factor. Divide the second count you were given by the first, and apply that factor once more. Growth by a constant factor per participant is what "exponential in N" means. | misc=growth-factor-misjudged
```

`specs/AuditedCommit.tla` runs transactions back to back and keeps an audit log of every event, which nobody in the protocol reads. The log grows for ever, so TLC would never finish. A teammate adds `CONSTRAINT LogCap`, where `LogCap == Len(audit) <= 3`, and keeps the same two invariants.

```commit
id: b
kind: choice
prompt: What does ./tla report for AuditedCommit.capped.cfg?
choice: x | A pass, with every action firing: the cap only makes the check finish. | misc=constraint-is-speedup
choice: y | A pass, with a coverage gap: some action can never fire within three events. | correct
choice: z | It still never finishes: the log can be any of infinitely many sequences. | misc=assumes-impossible
feedback: x | A state constraint tells TLC to stop exploring from any state that breaks it. Every behavior longer than the cap is gone, and with it every action that needs more events than that.
feedback: z | There are only finitely many logs of length three or less over a finite set of events. The cap does make the model finite. The question is what it costs.
```

## LAB

```sh
./tla check chapters/12-state-space-and-evidence/specs/TwoPhaseCommit.n4.cfg
./tla check chapters/12-state-space-and-evidence/specs/AuditedCommit.capped.cfg
./tla check chapters/12-state-space-and-evidence/specs/AuditedCommit.view.cfg
```

:::expected 12-state-space-and-evidence/specs/TwoPhaseCommit.n4

:::expected 12-state-space-and-evidence/specs/AuditedCommit.capped

:::reveal a
TLC reports {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n4 distinct}} distinct states for four participants, with a depth of {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n4 depth}}. The three points are {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n2 distinct}}, {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n3 distinct}} and {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n4 distinct}}: each participant multiplies the count by about three and a half.
:::

:::reveal b
A pass with a coverage gap: `LearnCommit` never fires. A participant can learn of a commit only after every participant has voted and the coordinator has committed, and that is already more events than the cap allows. The check explored {{fact 12-state-space-and-evidence/specs/AuditedCommit.capped distinct}} distinct states and never saw a single commit reach a participant.
:::

## REASON

If you added the difference again, you drew a straight line through two points of a curve. It is the most natural guess and the most expensive one to get wrong.

Look at what a state of `TwoPhaseCommit` is: one local state for each participant, the coordinator's state, and the set of messages sent. Add a participant and every existing state can be combined with each of the new participant's possibilities: still working, ready with its vote on the network, given up, committed, aborted. Not every combination is reachable, but a fixed share of them is, so each participant multiplies the count by roughly the same factor.

<!-- lint-allow: number reason=ratios computed from the three facts quoted in the same paragraph -->
The facts agree: {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n3 distinct}} divided by {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n2 distinct}} is about 3.4, and {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n4 distinct}} divided by {{fact 12-state-space-and-evidence/specs/TwoPhaseCommit.n3 distinct}} is about 3.6. A constant factor per component is exponential growth. It is not a flaw of TLC; it is how many futures a system with independent parts really has. Interleavings do not add to the count, because TLC stores each state once however many orders reach it. The count grows because more combinations are reachable.

:::fold Write something before opening: the depth grows by two with each participant. Why two?
Each extra participant adds exactly two events to the longest shortest path: its vote, and learning the outcome. One farthest state is the happy end, where everyone has committed, and the shortest way there takes one vote and one learn per participant plus the coordinator's commit.
:::

The audit log is a different kind of growth: unbounded. `Restart` begins a new transaction, the log keeps every event, and no two states with different logs are equal. The reachable set is infinite. TLC would run until the disk filled, and you would have learned nothing.

You have two tools to make a model like this finite, and each one changes the question.

A **state constraint** (`CONSTRAINT P` in the cfg) tells TLC not to explore from any state where `P` is false. It does not change the spec; it cuts the search. `LogCap` cut every behavior longer than three events, and the coverage gap told you so. A constraint removes behaviors, and every violation that lived on them goes too. That is the cost of a constraint: it buys speed with coverage, and `./tla`'s coverage and witness checks are how you see the bill.

:::lying
`AuditedCommit.peek.cfg` uses `LogCap` twice: as the constraint and as an invariant. TLC was told never to go past three log entries. It reports that `LogCap` is violated, with a trace whose last state has four. Predict how, before you run it.
:::

```sh
./tla check chapters/12-state-space-and-evidence/specs/AuditedCommit.peek.cfg
```

:::fold Write something before opening: how can a state outside the constraint appear in a trace?
TLC computes every successor of every state it explores and checks the invariants in each one, including a successor that breaks the constraint. The constraint decides only whether that successor is explored further. So TLC looks one step past the cap, never two. The trace has {{fact 12-state-space-and-evidence/specs/AuditedCommit.peek trace_states}} states, and the run had found the same {{fact 12-state-space-and-evidence/specs/AuditedCommit.peek distinct}} distinct states as the capped run, though it stopped before exploring them all. Nothing is wrong with TLC; "stop at three" was never what a constraint means.
:::

A **view** (`VIEW E` in the cfg) changes what TLC fingerprints: the value of the expression `E` instead of the whole state. Two states with the same view count as one. `AuditedCommit` defines `Protocol == << part, coord, sent >>`, everything except the log. Nothing in the protocol reads the log, and the only property that mentions it, `TypeOK`'s conjunct `audit \in Seq(Events)`, is true in every reachable state. So two states that differ only in their logs have exactly the same futures, and no checked property can tell them apart. Dropping the log loses no behavior of the protocol.

:::tlc src=chapters/12-state-space-and-evidence/specs/AuditedCommit.view.cfg
With `VIEW Protocol`, TLC treats two states as the same when `Protocol` has the same value in both, and explores only the first one it meets. A view is safe when the variables it drops cannot affect any enabled action, any later value of the variables it keeps, or any property being checked.
:::

`AuditedCommit.view.cfg` finds no violation in {{fact 12-state-space-and-evidence/specs/AuditedCommit.view distinct}} distinct states, with every action firing and the witness reached. That is the same count as `TwoPhaseCommit.n3`, which is no coincidence: with the log out of the picture, a run of transactions is one transaction, restarted.

:::fold Write something before opening: a third tool filters steps instead of states. `AuditedCommit.happy.cfg` adds `ACTION_CONSTRAINT NobodyGivesUp` to the view. What does TLC still look at?
TLC explores through no `GiveUp` step, so the model is every behavior in which no participant gives up (the coordinator may still abort), {{fact 12-state-space-and-evidence/specs/AuditedCommit.happy distinct}} distinct states, and it answers a smaller question: is the protocol consistent when nobody gives up? But as with `CONSTRAINT`, TLC still checks the invariants in the state a rejected step leads to. `AuditedCommit.offpath.cfg`, with the same action constraint, fails in a trace of {{fact 12-state-space-and-evidence/specs/AuditedCommit.offpath trace_states}} states on an invariant that only `GiveUp` can break. Run both cfgs.
:::

:::fold Write something before opening: you raise the cap in `LogCap` until the coverage gap disappears. Is the capped check now as good as the view?
No. A clean coverage line says that every action fired at least once somewhere in the search. It does not say that every behavior was searched. The cap still cuts every behavior longer than it, so a bug that needs a second transaction after a restart, or a long run of retries, can sit beyond the edge, where nobody looks. The view cut nothing: it merged states whose futures are identical. So the rule of thumb is: when you can argue that a variable is never read, drop it with a view; when you cannot, a constraint is honest only if the claim names the bound, and the bound is chosen for a reason you can write down.
:::

:::did-not-show
Each count belongs to one model: one choice of participants, constraints and view. A growth curve through three points is an observation, not a law. The capped run explored no further than three events; it also checked the invariants in the states one step past the cap, and in nothing beyond them. The view is sound only because nothing reads the log; add a rule that does, and the same view would hide behaviors. The `happy` run says nothing about participants who give up, beyond the one step past a give-up where it still checked the invariants.
:::

## IN YOUR EDITOR

Check this lesson's exercises with:

```sh
./tla check 12-02
```

Before each run, write the distinct count you expect in `NOTES.md`.

## PRACTICE

**Warm-up.** A step counter for a dashboard makes `TwoPhaseCommit` infinite, and a teammate's cap makes it finish by checking almost nothing. Replace the cap with a view.

**Core.** A task board with a reviewer carries two counters. One of them is read by a rule, and the other is not. Write the view, and find out what happens if you drop the wrong one.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 12-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "12-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 12-02-a
q: What is the difference between CONSTRAINT and VIEW in what they cost you?
a: A constraint cuts behaviors: TLC stops exploring from states that break it, so violations further on are never found. A view merges states that agree on an expression; it loses nothing if the dropped variables cannot affect any action or property.
```

```card
id: 12-02-b
q: A model with two participants has a few dozen states and one with three has about a hundred. Why is "a few hundred for four" a better guess than "about a hundred and seventy"?
a: Each participant multiplies the number of reachable combinations by roughly the same factor. Growth per component is multiplicative, not additive.
```
