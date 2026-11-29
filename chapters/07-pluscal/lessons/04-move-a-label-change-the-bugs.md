---
id: 07-04
title: Move a label, change the bugs
minutes: 45
track: core
lab: interleavings
lab_model: 07-pluscal/specs/BoxOfficeCheckThenSell.explore
recall: [07-03-a, 07-02-b, 03-03-b]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 07-03 on what `await` becomes, one from 07-02 on why a loop needs a label, and one from chapter 03 on how `./tla` checks a witness. Today's question is the chapter's hook, so commit before you read the specs closely.

## COMMIT

A box office has one seat left (`Seats = 1`) and two ticket sellers, `s1` and `s2`. Each seller runs the same statements: if a seat is free, record the sale and print the ticket.

```tla
  Check: if sold < Seats then
           sold := sold + 1;
           printed := printed + 1;
         end if;
```

That is version A, `specs/BoxOfficeOneLabel.tla`: one label, so the whole thing is one step. Versions B and C have the same statements and one more label each.

- **B**, `specs/BoxOfficeCheckThenSell.tla`: a label `Sell:` in front of `sold := sold + 1`. Checking for a free seat is one step; recording and printing is the next.
- **C**, `specs/BoxOfficeSellThenPrint.tla`: a label `Print:` in front of `printed := printed + 1`. Checking and recording are one step; printing is the next.

The requirement is `NoOversell`: never more tickets printed than seats.

```commit
id: a
kind: choice
prompt: Same statements, labels in three places. Which versions can print more tickets than there are seats?
choice: x | B and C: each splits a seller's work into two steps, so each has a race. | misc=split-means-race
choice: y | Only B. | correct
choice: z | None: one seller's check and sale are never interleaved with the other's, since each statement is atomic. | misc=assumes-atomic-steps
feedback: x | Both have two steps, but a race needs more than a gap. It needs the other seller to see, during the gap, a value it then acts on. Ask for each version what the other seller sees between the two steps.
feedback: z | Each statement is atomic, but a seller's work is not one statement. Where there is a label, the other seller may run. In B there is a label between the check and the sale.
```

Version C passes `NoOversell`. A teammate adds a second invariant, `Matched == sold = printed`, because every run of C ends with the two equal.

```commit
id: b
kind: choice
prompt: TLC checks Matched (sold = printed) on version C, where every run ends with the two equal. What does it report?
choice: x | No violation: every run ends with sold equal to printed. | misc=invariant-timing
choice: y | A violation, as soon as one seller has recorded a sale. | correct
choice: z | An error: an invariant cannot relate variables that change in different steps. | misc=confuses-error-violation
feedback: x | An invariant is checked in every reachable state, not only at the end of a run. Between a seller's Check step and its Print step, the sale is recorded and the ticket is not printed yet.
feedback: z | Any two variables can appear in an invariant. Nothing is malformed; the claim is false in a state you did not have in mind.
```

## LAB

:::lab interleavings model=07-pluscal/specs/BoxOfficeCheckThenSell.explore caption="What you're looking at: every run of version B, two sellers and one seat, as a tree. TLC marked the leaves with more tickets printed than seats. A and C are not drawn; run them in the terminal below."
:::

Before you open the tree, sketch version A's on paper. It has one step per seller, so it is small: how many runs are there, and what does each leaf hold? Then open B's tree, which has one more step per seller, and find a marked leaf. Read the path to it: who checked when? Then run all three versions, A first:

```sh
./tla check chapters/07-pluscal/specs/BoxOfficeOneLabel.cfg
./tla check chapters/07-pluscal/specs/BoxOfficeCheckThenSell.cfg
./tla check chapters/07-pluscal/specs/BoxOfficeSellThenPrint.cfg
./tla check chapters/07-pluscal/specs/BoxOfficeSellThenPrint.matched.cfg
```

:::expected 07-pluscal/specs/BoxOfficeOneLabel

:::expected 07-pluscal/specs/BoxOfficeCheckThenSell

:::expected 07-pluscal/specs/BoxOfficeSellThenPrint

:::reveal a
Only B. TLC finds no violation in A ({{fact 07-pluscal/specs/BoxOfficeOneLabel distinct}} distinct states) or in C ({{fact 07-pluscal/specs/BoxOfficeSellThenPrint distinct}}). In B, `NoOversell` fails after a trace of {{fact 07-pluscal/specs/BoxOfficeCheckThenSell trace_states}} states: both sellers pass the check before either records the sale.
:::

:::reveal b
A violation, in a trace of {{fact 07-pluscal/specs/BoxOfficeSellThenPrint.matched trace_states}} states: one seller's `Check` step records the sale, and the state right after it has `sold = 1` and `printed = 0`.
:::

## REASON

If you picked "B and C", you counted labels. A label marks where another process may run, and that is necessary for a race but not enough. The question to ask at every label is: **what can the other process see here, and will it act on it?**

Take B. Here is its `Check` action:

```tla
Check(self) == /\ pc[self] = "Check"
               /\ IF sold < Seats
                     THEN /\ pc' = [pc EXCEPT ![self] = "Sell"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << sold, printed >>
```

The step decides, and changes nothing but `pc`. Between `Check` and `Sell`, the seat is promised to this seller, but `sold` does not say so. The other seller reads `sold`, sees a free seat, and decides the same way. Both sell. That is *check-then-act*: a decision made on a value that can change before the action it justifies.

Now C. Its `Check` step records the sale in the same step as the decision. Between `Check` and `Print`, the other seller sees `sold = Seats` and correctly goes home. The gap only delays the printing of a ticket that is already accounted for. Moving the label from before the sale to after it moved the gap from a place where it matters to a place where it does not.

There are two ways to fix B, and they are the same fix. You can move the label, which gives you C. Or you can keep the label and make the database do the check and the sale in one call, a conditional update that says "add one to `sold`, but only if `sold < Seats`". In the model, that call is one step, so the check and the sale share a label again. Either way the rule is the same: the decision and the record of the decision happen in one atomic step.

:::fold Write something before opening: version A passes, and it has the fewest steps. Is it the right model of the box office?
Only if the real box office checks, sells and prints in one transaction. A has one label, so it claims that nothing can happen between the check and the print. If the real system makes three calls with no transaction around them, A's pass is a pass for a system you do not have. A pass is evidence about the model you wrote. Whether the model is the system is a question about labels, and TLC cannot answer it.
:::

:::fold Write something before opening: B oversells with one seat. Does it still oversell with two seats and two sellers?
No. `BoxOfficeCheckThenSell.twoseats.cfg` finds no violation in {{fact 07-pluscal/specs/BoxOfficeCheckThenSell.twoseats distinct}} distinct states: two sellers can sell at most two tickets, and there are two seats. The race is still in the algorithm; this model is too small to show it. Before you trust a pass, ask whether the constants leave room for the bug: here, more sellers than seats left.
:::

The second question is about the other side of the same coin. An invariant is checked in every reachable state, and with labels, the reachable states include the ones in the middle of a process's work. `Matched` describes a seller at rest. In C, a seller between `Check` and `Print` is not at rest, and TLC finds that state at once.

:::math src=chapters/07-pluscal/specs/BoxOfficeSellThenPrint.tla
An invariant must hold in every reachable state, and every label adds reachable states. A claim that is meant only between operations has to say so. For C, either weaken it (`PrintedWithinSold == printed <= sold`) or guard it (`MatchedAtRest`: when no seller is at `Print`, `sold = printed`). `BoxOfficeSellThenPrint.atrest.cfg` checks both: {{fact 07-pluscal/specs/BoxOfficeSellThenPrint.atrest distinct}} distinct states, no violation.
:::

:::tlc src=chapters/07-pluscal/specs/BoxOfficeSellThenPrint.matched.cfg
TLC checks every `INVARIANT` in the initial states and after every step, and in PlusCal a step ends at each label. The trace for `Matched` ends at the first state where the claim is false, which here is the state right after one seller's first step.
:::

So labels do two jobs at once, and moving one changes both. They decide which interleavings exist, and therefore which races TLC can find. And they decide which intermediate states exist, and therefore which invariants hold. Too few labels, and the model hides races the code has. Too many, and you claim the code can be interrupted where it cannot, and chase bugs it does not have. The right place for a label is wherever the real system can be interrupted: a database call, a message, a lock you release.

A recipe, for your own models. Start with one label per call to something shared: the database, a queue, another process's memory. Let purely local computation join the step it belongs to. Then walk the labels one at a time and ask this lesson's question at each: what can the other process see here, and will it act on it? Where the answer is "a decision that is not recorded yet", you have a check-then-act race, and TLC will find it for you, provided your constants leave room for it.

:::fold Write something before opening: an assistant hands you a PlusCal model of your service. Which question do you ask at each of its labels?
The same two this lesson asks, plus one: which real call does this label stand for, and does the service make that call in one atomic step? What can another process see between this label and the next, and will it act on it? A model with too few labels passes for a system you do not have, and nothing in TLC's output says so. The AI item, `07-ai1`, is exactly that case.
:::

:::did-not-show
TLC checked one seat and two sellers, plus a two-seat model of B that is too small to oversell. It assumed each label is one atomic operation, which a real box office gets only from a lock, a conditional update (`UPDATE ... WHERE seats > 0`), or a transaction at an isolation level that forbids this race (for example SERIALIZABLE, or a row lock taken with `SELECT ... FOR UPDATE`). A transaction at a common default level, such as READ COMMITTED, can still read, decide and oversell. Nothing here models a seller crashing between steps, payments, or refunds.
:::

## IN YOUR EDITOR

The three versions are in `chapters/07-pluscal/specs/`. Check this lesson's exercises with:

```sh
./tla check 07-04
```

The racy version, B:

{{output 07-pluscal/specs/BoxOfficeCheckThenSell}}

Before you place a label in your own model, name the real operation it stands for. If you cannot, the label is probably in the wrong place, or should not be there at all. And after you move one, rerun every invariant, not only the one you were thinking about: moving a label can break a claim about states that did not exist before.

## PRACTICE

**Warm-up.** A parking office whose clerks check and issue a permit in one step. Add one label so that two clerks can both issue the last permit, and watch TLC find it.

**Core.** Two top-ups from a gift card race and lose money. The card service can subtract an amount in one call. Rewrite the steps so that there are exactly two, and none of them loses money.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 07-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "07-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 07-04-a
q: Two processes, and one more label in each. When does that label create a race?
a: When the other process can see, between the two steps, a value that it then acts on, such as a check whose result is not yet recorded. A label after the decision is recorded only delays the rest.
```

```card
id: 07-04-b
q: Every run of a PlusCal model ends with sold = printed, but TLC reports the invariant violated. How?
a: Invariants are checked in every reachable state, including states between two labels of a process. There the sale is recorded and the ticket not yet printed.
```
