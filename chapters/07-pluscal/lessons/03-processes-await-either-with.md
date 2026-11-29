---
id: 07-03
title: Processes, await, either, with
minutes: 45
track: core
lab: none
recall: [07-02-a, 07-01-b, 02-03-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 07-02 on what a step is in PlusCal, one from 07-01 on what `Terminating` changes, and one from chapter 02 on what `\/` does inside an action. That last one is today's `either`, in different clothes.

## COMMIT

`specs/PetersonPlusCal.tla` is Peterson's mutual exclusion, which you wrote by hand in chapter 06, now as two PlusCal processes, `0` and `1`:

```tla
process proc \in {0, 1}
begin
  Want:  while TRUE do
           flag[self] := TRUE;
  Yield:   turn := 1 - self;
  Wait:    await flag[1 - self] = FALSE \/ turn = self;
  CS:      skip;
  Leave:   flag[self] := FALSE;
         end while;
end process;
```

`await P` is read "wait until P". With processes named `0` and `1`, the expression `1 - self` is the other process: it turns `0` into `1` and `1` into `0`. Process `0` has reached `Wait`, and `P` is false: process `1` wants in, and the turn is `1`'s.

```commit
id: a
kind: choice
prompt: Process 0 is at Wait and its await condition is false. What can process 0 do in the next step?
choice: x | It takes a Wait step that changes nothing and tries again: it spins. | misc=await-is-busy-wait
choice: y | Nothing. Its Wait step is not enabled, so only process 1 can move. | correct
choice: z | Nothing, and TLC reports a deadlock, because a process is blocked. | misc=blocked-is-deadlock
feedback: x | That is how the code might do it, with a loop. The model has no such step. The translator turns the await into a conjunct of the Wait action, so while it is false the action is not available.
feedback: z | A deadlock is a state where no process at all can move. Here process 1 can: it is the one the turn favours. One blocked process is normal; Peterson relies on it.
```

`specs/Courier.tla` has couriers who take any waiting parcel and then either deliver it or bring it back:

```tla
  Take:    with p \in waiting do
             parcel := p;
             waiting := waiting \ {p};
           end with;
  Deliver: either
             delivered := delivered \cup {parcel};
           or
             returned := returned \cup {parcel};
           end either;
           parcel := NoParcel;
```

`specs/CourierDeadBranch.tla` has one bug: the `or` branch also says `await parcel \in waiting`, which is never true once the courier holds the parcel. Its cfg has `\* @coverage: all`.

```commit
id: b
kind: choice
prompt: In CourierDeadBranch the second branch of Deliver can never run. Its cfg asks for full coverage. What does the coverage line say?
choice: x | A coverage gap: TLC sees that one branch of Deliver never runs. | misc=coverage-counts-branches
choice: y | Every action fired. | correct
choice: z | No coverage line: the run stops with a deadlock, because one branch of Deliver can never run. | misc=branch-await-blocks-label
feedback: x | The coverage line counts actions, and in PlusCal an action is a label. Deliver fires every time a parcel is delivered. That one of its branches never runs is invisible to a per-action count.
feedback: z | A false await inside one branch switches off that branch, not the whole label. The other branch is still possible, so Deliver can still happen, and the couriers finish.
```

## LAB

```sh
./tla check chapters/07-pluscal/specs/PetersonPlusCal.cfg
./tla check chapters/07-pluscal/specs/CourierDeadBranch.cfg
```

For the first run, read the witness lines: they say which situations TLC actually reached. A witness reported as not reached means the model never got there, and `./tla` does not count such a run as met. For the second, compare its distinct count with the working courier's in the reveal below. Then open the raw log, the file named on the second run's `raw log:` line, and search for `CourierDeadBranch: 0`. Each line you find is an expression of the translation that TLC never evaluated: look its line number up in `CourierDeadBranch.tla`.

:::expected 07-pluscal/specs/PetersonPlusCal

:::expected 07-pluscal/specs/CourierDeadBranch

:::reveal a
Process `0` can do nothing; process `1` moves. TLC finds no violation of `MutualExclusion` in {{fact 07-pluscal/specs/PetersonPlusCal distinct}} distinct states, and the witness `BothWaiting` is reached: both processes at `Wait` at once, and neither deadlocks, because exactly one of them has its condition true.
:::

:::reveal b
`coverage: all 3 actions fired`, and a pass. The run is smaller than the working courier's ({{fact 07-pluscal/specs/CourierDeadBranch distinct}} distinct states against {{fact 07-pluscal/specs/Courier distinct}}), and the terminal output does not say why. The raw log does, in small print: the lines that end in `: 0` are the second branch of `Deliver`, the update to `returned` among them. Nothing turns that 0 into a failure.
:::

## REASON

If you picked "it spins", you were picturing the code: `while (!condition) {}`. The model is not the code. Read the translation of `Wait`:

```tla
Wait(self) == /\ pc[self] = "Wait"
              /\ flag[1 - self] = FALSE \/ turn = self
              /\ pc' = [pc EXCEPT ![self] = "CS"]
              /\ UNCHANGED << flag, turn >>
```

The await is a guard, one more conjunct. When it is false, the whole action is false, and no `Wait` step exists for that process. A busy loop would add steps that change nothing; the model leaves them out, and TLC still explores everything the other process does in the meantime.

Look at the step right after it, too. `CS: skip;` becomes an action whose only change is `pc`. The critical section is not an action that does something; it is a place a process can be. `MutualExclusion` says that no two processes are at that place in the same state. `CS` gets a label of its own so that being inside has its own `pc` value for the property to name; without it, a process that had passed `Wait` would be at `"Leave"`, and the property would have to say that instead.

:::fold Write something before opening: Peterson writes `flag[self]` and then `turn`, in two labelled steps. Why would merging them under one label make the check weaker, not stronger?
One label is one atomic step. A real processor does two separate writes, and the other process can run between them. Merging the two removes exactly the interleavings between the writes. For an invariant such as `MutualExclusion`, a pass on the merged model then covers fewer runs than the hardware has. (For deadlock the direction can flip: an `await` merged into one label with the writes before it holds those writes back too, as in 07-01's Core exercise.) The labels give TLC the hard case, the writes split, and in that case it finds no violation of `MutualExclusion`.
:::

Every PlusCal construct translates into something you already know:

| PlusCal | Translation | Read it as |
|---|---|---|
| `process p \in S` | one copy per element of `S`, named by `self` | `\E self \in S : p(self)` in `Next` |
| `process p = "name"` | a single process with that name | `p` in `Next` |
| `await P` | a conjunct `P`, evaluated after any earlier assignments in the same label, so it may mention primed values | the step is possible only when `P` holds |
| `either A or B end either` | `\/` between the branches, inside one action | the step may do `A` or `B` |
| `with x \in S do ... end with` | `\E x \in S :` around the body | the step picks any `x` in `S` |

The two forms of `process` differ only in how many copies there are. `process transfer \in Transfers` makes one copy per element and gives each its name as `self`. `process producer = "producer"` makes exactly one, whose name is the string, so its entry in `pc` is `pc["producer"]`, and its local variables stay plain variables, with no index, because there is only one copy. You will meet both in 07-05.

Here are `Take` and `Deliver`, translated:

```tla
Take(self) == /\ pc[self] = "Take"
              /\ \E p \in waiting:
                   /\ parcel' = [parcel EXCEPT ![self] = p]
                   /\ waiting' = waiting \ {p}
              /\ pc' = [pc EXCEPT ![self] = "Deliver"]
              /\ UNCHANGED << delivered, returned >>
```

`with` is "there exists": TLC tries every waiting parcel, one successor state each. When `waiting` is empty there is no `p`, and the step is not enabled, exactly like a false `await`.

`either` and `with` both make one label produce several successors, and they differ in what is chosen. `with` chooses a value, from a set the current state defines. `either` chooses a branch, from a list you wrote down. Neither chooses at random, and neither picks the likely option: TLC follows every choice, as it followed every order of steps in the previous lesson.

Now read `Deliver` in the broken courier. Its second branch translates to `parcel[self] \in waiting` followed by the update to `returned`, all inside one `\/` of the action. That conjunct is false in every state where a courier holds a parcel, so the second disjunct is false. The first disjunct is still true. The action as a whole stays enabled, and fires on every delivery. An `await` inside a branch switches off that branch, not the label.

:::fold Write something before opening: Deliver contains an either. How many actions does TLC's coverage report count for Deliver, one or two?
One. The translation of `Deliver` is a single operator whose body contains `\/ ... \/ ...` for the two branches, followed by the assignment both branches share. `./tla`'s coverage line reports per operator. So it said "fired" as soon as one delivery succeeded, and the dead branch hid inside a green line; only the raw log's per-expression counts show its zeros.
:::

:::tlc src=chapters/07-pluscal/specs/CourierDeadBranch.cfg
`./tla`'s coverage line counts actions, and in PlusCal those are the labels. TLC's raw log also counts each expression, and the dead branch's update to `returned` shows 0 there. Nothing turns that 0 into a failure, though: full coverage says every label ran at least once, not that every path through it did. A witness that needs the branch is the check that fails.
:::

So how do you catch a dead branch? With the witness rule from 03-03: claim the thing you expect to happen never happens, and demand that TLC refute you. `NeverReturned` claims that no parcel ever comes back.

```sh
./tla check chapters/07-pluscal/specs/Courier.returned.cfg
./tla check chapters/07-pluscal/specs/CourierDeadBranch.returned.cfg
```

On the working courier, TLC refutes it with a trace of {{fact 07-pluscal/specs/Courier.returned trace_states}} states, and the last step is the `or` branch. On the broken one, TLC finds no violation: the claim survives, and that pass is the bug report. In a cfg's header, the same predicate is `\* @witness: SomeReturned`, and `./tla` runs that check for you on every pass.

:::math src=chapters/07-pluscal/specs/Courier.tla
`either` and `with` add no new idea: they are disjunction and existential quantification, written inside one action. A step of `Deliver` is any pair of states that satisfies one branch together with the shared conjuncts. Nondeterminism in PlusCal is the same "or means may" as in chapter 02.
:::

:::did-not-show
Peterson's algorithm was checked for two processes, with every read and write of shared memory atomic, as the labels say. Real processors reorder memory operations unless told not to; this model does not. Nothing was checked about progress: that a waiting process eventually gets in needs fairness, which is chapter 10's subject. The courier model checked two couriers and two parcels.
:::

## IN YOUR EDITOR

The specs are in `chapters/07-pluscal/specs/`. Check this lesson's exercises with:

```sh
./tla check 07-03
```

The working courier, with both witnesses reached:

{{output 07-pluscal/specs/Courier}}

Read every `await` you write as a question: which process makes this true, and in which step? If you cannot name one, you have found a deadlock, or a dead branch, before TLC has. When you add an `either` or a `with` to a model, add a witness for each branch you care about in the same edit. Coverage will not notice a branch that never runs; only a witness that needs that branch will.

## PRACTICE

**Warm-up.** Two packers share a label printer. Write the `await` that makes them take turns.

**Core.** Restaurant hosts seat parties at any table, even a taken one. Change the `with` so that a host picks only among free tables.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 07-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "07-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 07-03-a
q: What does await P become in the translation, and what does a process at a false await do?
a: A conjunct P of the label's action. While P is false the action is not enabled, so the process takes no step at all; it does not spin.
```

```card
id: 07-03-b
q: A branch of an either can never run, and coverage says every action fired. Why, and what catches it?
a: ./tla's coverage line counts actions, and the whole either is inside one label's action. A witness that needs the branch catches it: ./tla reports the witness NOT reached.
```
