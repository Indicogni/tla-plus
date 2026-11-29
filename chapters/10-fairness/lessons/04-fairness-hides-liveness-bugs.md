---
id: 10-04
title: Fairness hides liveness bugs, never safety bugs
minutes: 43
track: essentials
lab: none
recall: [10-03-b, 09-01-a, 06-05-b]
skills: [hostile-env, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 10-03 on why fairness leaves the state count alone, one from 09-01 on what makes a property safety or liveness, and one from 06-05 on what `CHECK_DEADLOCK FALSE` hides. Today all three meet: an assumption that cannot touch a safety bug, and one that quietly erases a liveness bug.

## COMMIT

A teammate copied the philosophers' table from 10-03 into `specs/SloppyPhilosophers.tla` and changed one line: `TakeSecond` no longer looks whether the second fork is on the table. Their safety check, `EatersHoldForks`, now fails. Their fix was to add strong fairness to every action, `GetHungry` included:

```tla src=chapters/10-fairness/specs/SloppyPhilosophers.tla
SFEverywhereSpec ==
    /\ Spec
    /\ \A p \in Phils : SF_vars(GetHungry(p))
    /\ \A p \in Phils : SF_vars(TakeFirst(p))
    /\ \A p \in Phils : SF_vars(TakeSecond(p))
    /\ \A p \in Phils : SF_vars(PutDown(p))
```

```commit
id: a
kind: choice
prompt: SloppyPhilosophers.sf.cfg checks EatersHoldForks against SFEverywhereSpec. What does TLC report?
choice: x | No violation: strong fairness makes the neighbour put the fork down before anyone else takes it. | misc=fairness-hides-safety
choice: y | The same violation as with no fairness, with a trace of the same length. | correct
choice: z | A violation, but with a longer trace: fairness rules out the shortest one. | misc=fairness-changes-states
feedback: x | Fairness on Next's own actions never stops a step from happening. It only insists that some steps happen eventually. The sloppy TakeSecond is still allowed in exactly the states where it was allowed before.
feedback: z | The shortest trace is a finite prefix. Ask whether a fair scheduler could have produced those same first few steps. Fairness is about what happens in the infinite tail, after the bad state.
```

On the correct table, `SFEverywhereSpec` makes `NoStarvation` pass, where weak fairness failed. The module also defines a property about the people at the table, not the forks:

```tla src=chapters/10-fairness/specs/DiningPhilosophers.tla
HungryAgain == \A p \in Phils : []<>(state[p] = "hungry")
```

```commit
id: b
kind: choice
prompt: DiningPhilosophers.hunger.live.cfg checks HungryAgain, "every philosopher is hungry infinitely often", against SFEverywhereSpec. What does TLC report?
choice: x | A violation: nothing in the spec forces anyone to get hungry. | misc=fairness-is-free
choice: y | No violation: the spec now says every philosopher gets hungry again and again. | correct
choice: z | An error: a property about the environment cannot be checked against a spec. | misc=confuses-error-violation
feedback: x | Look at the first conjunct of SFEverywhereSpec again. GetHungry is enabled whenever a philosopher is thinking, and strong fairness demands that an action enabled infinitely often happens infinitely often.
feedback: z | To TLC, HungryAgain is a temporal formula like any other. It does not know which variables you think of as "the environment". That is your job.
```

## LAB

No browser lab today. Run the two checks from the repository root:

```sh
./tla check chapters/10-fairness/specs/SloppyPhilosophers.sf.cfg
./tla check chapters/10-fairness/specs/DiningPhilosophers.hunger.live.cfg
```

:::expected 10-fairness/specs/SloppyPhilosophers.sf

:::reveal a
The same violation. With strong fairness on everything, TLC reports `EatersHoldForks` violated by a trace of {{fact 10-fairness/specs/SloppyPhilosophers.sf trace_states}} states, after {{fact 10-fairness/specs/SloppyPhilosophers.sf distinct}} distinct states. `SloppyPhilosophers.cfg`, with no fairness at all, reports {{fact 10-fairness/specs/SloppyPhilosophers trace_states}} states and {{fact 10-fairness/specs/SloppyPhilosophers distinct}} distinct states. The fairness changed nothing.
:::

:::reveal b
No violation of `HungryAgain`. Under `SFEverywhereSpec` every philosopher is hungry infinitely often, because the spec says so: `SF_vars(GetHungry(p))`. Under `WFSpec`, which says nothing about getting hungry, `DiningPhilosophers.wfhunger.live.cfg` finds a lasso of {{fact 10-fairness/specs/DiningPhilosophers.wfhunger.live trace_states}} states in which someone thinks for ever.
:::

## REASON

If you picked "no violation" for the first question, you hoped the fairness would make the neighbour wait its turn. Fairness on `Next`'s own actions cannot make anyone wait; the end of the lesson shows why that qualifier matters. Every fairness condition has the shape "if this keeps being possible, it eventually happens". Placed on actions of `Next`, it adds demands about the end of a behavior and never removes a step.

Now ask the question the definition of safety invites. A safety violation is a finite prefix: a few steps, and then a bad state. Take that prefix. Could a fair scheduler have produced it?

:::fold Write something before opening: from the bad state in TLC's trace, can the scheduler carry on in a way that meets every one of the teammate's fairness conditions?
Yes. Each condition asks for steps of one action, and only while that action is enabled. Each of those actions is part of `Next`, so whenever a condition makes a demand, a step that meets it is one the spec allows from that very state. No condition can ever demand the impossible, and a careful scheduler can take turns meeting all of them, from any state, for ever; the callout below names the theorem. So the prefix that ends in the bad state is the beginning of a behavior that `SFEverywhereSpec` allows. The bad state is still reachable, and the invariant still fails.
:::

:::math src=chapters/10-fairness/specs/SloppyPhilosophers.tla
A spec `Init /\ [][Next]_v /\ L` is *machine closed* when every finite prefix that `Init /\ [][Next]_v` allows can be extended to a whole behavior that also satisfies `L`. When `L` is a conjunction of `WF` and `SF` conditions on actions whose every step is a `Next` step, such as the named disjuncts of `Next`, the spec is machine closed. Then the fairness constrains only the infinite tail, and no safety property can tell the difference.
:::

TLC takes a shortcut that agrees with the theorem: when it checks an invariant, it builds the graph from `Init` and `Next` and never uses the fairness conjuncts at all. That is why the counts are identical. Notice that the shortcut is safe only because of the theorem. If fairness could rule out a finite prefix, an invariant checked without it could report a bad state that no behavior of the spec reaches. The end of this lesson builds a spec like that on purpose.

So fairness on subactions of `Next` can never hide a safety bug. It can hide a liveness bug, and the second question shows how. `NoStarvation` passes under `SFEverywhereSpec` and fails under weak fairness, on the same table, with the same {{fact 10-fairness/specs/DiningPhilosophers.sf.live distinct}} distinct states. Nothing about the forks changed. Two promises were added:

| Conjunct | What it promises about the world | Who could keep it |
|---|---|---|
| `SF_vars(TakeFirst(p))` | A philosopher whose fork keeps reappearing eventually wins it | A waiter or a queue that remembers who asked first. Not an ordinary scheduler. |
| `SF_vars(GetHungry(p))` | Every philosopher wants to eat again and again | Nobody. People, clients and users do what they like. |

The first is a design you have not built. The second is the world doing your job for you. Strip both and the starvation from 10-03 is back, because it never left. A pass that rests on a promise nobody keeps is a liveness bug with the alarm turned off.

:::fold Write something before opening: strong fairness on GetHungry did not change NoStarvation's verdict here. Why is it still a bad conjunct?
Because it changes what every other liveness property means. A property such as `\A p : []<>(state[p] = "eating")`, "every philosopher eats again and again", can pass only because philosophers are forced to keep getting hungry, and a property about a server can pass only because clients are forced to keep sending. Fairness on what the environment does turns "the system responds" into "the system responds, provided everyone keeps asking". Put fairness on what your components and infrastructure do, each with a named mechanism, and never on what users or clients do.
:::

That covers fairness on actions inside `Next`. What about an action outside it?

:::lying
`specs/LostAcquire.tla` is `FairLock` after a bad merge: `Acquire` fell out of `Next`, and the fairness conjuncts still name it. Nobody can ever take the lock. `LostAcquire.masked.live.cfg` turns deadlock checking off, as a teammate might, and checks `NoStarvation`. TLC finds no violation, in {{fact 10-fairness/specs/LostAcquire.masked.live distinct}} distinct states. How can a lock nobody can take have no starvation? Predict before reading on.

Follow a process that asks. It waits for ever, the lock stays free, so `Acquire` for it stays enabled: continuously. Weak fairness then demands an `Acquire` step, and no step of the merged `Next` is one. So no behavior in which anyone asks satisfies the spec at all. The only behaviors left are the ones where nobody ever asks, and in those nobody starves. The fairness has forbidden a finite prefix, "A asks", which is exactly what machine closure rules out. The pass is vacuous.
:::

The invariant shortcut now misleads too. Every behavior of `MergedSpec` satisfies `ANeverWaits`, "`A` never waits", because the fairness forbids every behavior in which `A` asks. Yet `LostAcquire.inv.cfg` reports it violated by a trace of {{fact 10-fairness/specs/LostAcquire.inv trace_states}} states: TLC checked it without the fairness that rules that state out.

Two of `./tla`'s checks see through the vacuous pass. The masked run's coverage line reports that `Release` never fires, which is why its outcome is `coverage-gap Release`. And `LostAcquire.live.cfg`, with deadlock checking left on, reports the stuck state where both processes wait:

{{trace 10-fairness/specs/LostAcquire.live}}

Here is the rule this lesson leaves you with. Put fairness only on actions `A` such that every `A` step is a `Next` step, such as the named disjuncts of `Next`, and write each conjunct next to the sentence about the real system that justifies it. Then fairness cannot hide a safety bug, and every liveness pass is as honest as those sentences.

:::did-not-show
TLC checked three philosophers, two processes and one lock, under the fairness each cfg names. It did not check any fairness against a real scheduler, a real lock or real people. The machine-closure argument is a theorem about specs, not something TLC tested here. A vacuous liveness pass prints the same "no violation" as an honest one; only coverage, witnesses and deadlock checking told them apart.
:::

## IN YOUR EDITOR

Check this lesson's exercises and the specs it uses with:

```sh
./tla check 10-04
```

The merged lock, with deadlock checking on:

{{output 10-fairness/specs/LostAcquire.live}}

Before you add a fairness conjunct, write the sentence it stands for about the running system, and the name of what makes the sentence true. Then sort the action into one of three groups. **Your components**, such as the lock, the scheduler or a retry loop: fairness allowed, with the mechanism named. **Infrastructure**, such as the network, timers, the operating system or the power supply: fairness allowed only with a named mechanism and the thing that breaks it. **Users and clients**, anyone who decides whether to ask: never. If the subject of the sentence is a user, a client or a philosopher, delete the conjunct.

## PRACTICE

**Warm-up.** A teammate tried to fix shared forks with strong fairness. Fix the action instead.

**Core.** A polite background job passes `NoStarvation` under strong fairness on everything. Write the fairness the real system has, and watch the starvation come back.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 10-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "10-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 10-04-a
q: A teammate adds strong fairness to every action to make a failing invariant pass. Can it work?
a: No. Fairness on actions of Next only constrains the infinite tail of a behavior; any finite prefix that reaches the bad state can still be continued fairly. TLC does not even use fairness when it checks invariants.
```

```card
id: 10-04-b
q: An AI summary says "with strong fairness on every action, TLC finds no violation of NoStarvation, so the design is starvation-free." What should you check before accepting it?
a: What each fairness conjunct promises and who keeps that promise. SF on a lock or on a user's action is an assumption the real system may not meet; under the fairness a real scheduler gives, the same design may starve.
```
