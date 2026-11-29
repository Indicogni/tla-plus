---
id: 10-03
title: When WF is not enough
minutes: 43
track: essentials
lab: scheduler
lab_model: 10-fairness/specs/FairLock.live
recall: [10-02-b, 10-01-b, 06-04-a]
skills: [intent, hostile-env]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 10-02 on the word that lets the scheduler starve a process under weak fairness, one from 10-01 on what `WF_vars(Next)` leaves the scheduler, and one from 06-04 on mutual exclusion. Today you take away the scheduler's last trick on `FairLock`, and then ask what that cost.

## COMMIT

Under weak fairness the starving process's `Acquire` is enabled, then disabled, then enabled again, round after round. Weak fairness asks for an action that is enabled *continuously*. Change one word: ask for an action that is enabled *infinitely often*.

```tla
SFSpec ==
    /\ Spec
    /\ \A p \in Procs : SF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))
```

`SF` stands for *strong fairness*. `SF_vars(A)` says: if `<<A>>_vars` is enabled infinitely often, such steps happen infinitely often.

```commit
id: a
kind: choice
prompt: FairLock.sf.live.cfg checks NoStarvation and Progress against SFSpec. What does TLC report?
choice: x | No violation of either. | correct
choice: y | A violation of NoStarvation: the waiting process's Acquire is still disabled whenever the other holds the lock. | misc=fairness-defs-vague
choice: z | A violation of NoStarvation, with a longer lasso: the scheduler still wins, it just has to let the waiting process see a free lock now and then. | misc=fairness-defs-vague
feedback: y | That was the escape under weak fairness. Strong fairness does not care how often the action is disabled, only whether it keeps coming back. Count how often the waiting process's Acquire is enabled in the favourites loop.
feedback: z | Every moment the waiting process sees a free lock is a moment its Acquire is enabled. A loop that does that once has it enabled infinitely often, and strong fairness then demands an Acquire step.
```

```commit
id: b
kind: choice
prompt: Compared with FairLock.live.cfg, which has no fairness, how many distinct states does the SFSpec run report?
choice: x | Fewer: the starving states are gone. | misc=fairness-changes-states
choice: y | The same number. | correct
choice: z | More: TLC has to track which actions were enabled. | misc=fairness-changes-states
feedback: x | Which state would be gone? Every state in the favourites loop is also reached on the way to a fair behavior. Fairness throws out infinite behaviors, not states.
feedback: z | TLC builds the state graph from Init and Next alone, and checks fairness and the property on that graph; the states are the same. What changes is which paths through them count as allowed behaviors.
```

## LAB

:::lab scheduler model=10-fairness/specs/FairLock.live caption="What you're looking at: FairLock's state graph again. Switch between the weak and strong fairness variants and play the favourites trick under each."
:::

Under the strong fairness variant, play the trick from 10-02 and count how many times the waiting process's `Acquire` is shaded in one round of the loop. Then run:

```sh
./tla check chapters/10-fairness/specs/FairLock.sf.live.cfg
```

:::expected 10-fairness/specs/FairLock.sf.live

:::reveal a
No violation of `NoStarvation` or `Progress`, with every action firing and the witness `Contended` reached. The favourites loop enables the waiting process's `Acquire` in every state except the one where the other process holds the lock, so infinitely often; strong fairness then demands that it happen infinitely often, and a single acquire already ends the wait.
:::

:::reveal b
The same: {{fact 10-fairness/specs/FairLock.sf.live distinct}} distinct states with strong fairness, {{fact 10-fairness/specs/FairLock.live distinct}} with none. The loop that starved a process is still in the graph. It is no longer a behavior the spec allows.
:::

## REASON

If you expected the old lasso back, you were still reading fairness as "continuously enabled". Put the two definitions side by side:

| | Hypothesis | Then |
|---|---|---|
| `WF_v(A)` | `<>[](ENABLED <<A>>_v)`: enabled at every moment from some point on | `[]<><<A>>_v` |
| `SF_v(A)` | `[]<>(ENABLED <<A>>_v)`: enabled infinitely often | `[]<><<A>>_v` |

:::math src=chapters/10-fairness/specs/FairLock.tla
`SF_v(A)` is defined as `[]<>(ENABLED <<A>>_v) => []<><<A>>_v`. A behavior in which `A` is continuously enabled from some point on also has it enabled infinitely often, so strong fairness has the weaker hypothesis and implies weak fairness. The converse is not valid in general. The two disagree on a behavior only when `A` flickers, enabled infinitely often but never continuously, and is also taken only finitely often.
:::

You do not have to take the implication on trust. TLC can check a whole spec, fairness included, as a `PROPERTY` of another spec:

:::tlc src=chapters/10-fairness/specs/FairLock.sfwf.cfg
`FairLock.sfwf.cfg` uses `SPECIFICATION SFSpec` and `PROPERTY WFSpec`: TLC checks that every behavior `SFSpec` allows is one `WFSpec` allows, and finds no violation. `FairLock.wfsf.cfg` swaps them, and `SFSpec` is violated, by a lasso of {{fact 10-fairness/specs/FairLock.wfsf trace_states}} states. Checking one spec as a property of another is how the exercises in this chapter test that your fairness does not assume more than it may.
:::

:::lying
Look at the two verdicts from the lab. `FairLock.wfstarve.live.cfg` and `FairLock.sf.live.cfg` explore the same {{fact 10-fairness/specs/FairLock.sf.live distinct}} distinct states, the same graph, with the same starving loop in it. One reports starvation, the other reports none. How can the same graph give opposite answers? Predict before reading on.

A liveness verdict is not about the graph. It is about which infinite paths through the graph the spec counts as behaviors. Strong fairness declares the starving loop "not a behavior" because it enables an `Acquire` infinitely often without taking it. TLC still sees the loop. It no longer counts as a counterexample, because your spec says it cannot happen.
:::

Nothing about the lock changed. A process that spins on the lock and finds it taken every time it looks is still possible in any real machine you could build from this design. Strong fairness is a claim that the machine will not let that go on for ever. Who makes that claim true is the subject of the last two lessons. Keep the question with you through the philosophers below: for each fairness conjunct you write, who at the table would have to keep it, and how?

The same shape appears at a dinner table. In `specs/DiningPhilosophers.tla`, each philosopher needs both of its neighbouring forks and picks them up one at a time; philosopher 0 reaches the other way round, which is what keeps the table from deadlocking. Under weak fairness on everything a philosopher does once hungry, `DiningPhilosophers.wf.live.cfg` violates `NoStarvation`:

{{trace 10-fairness/specs/DiningPhilosophers.wf.live}}

:::fold Write something before opening: in that loop, which philosopher starves, and why does weak fairness not save it?
Two starve. Philosopher 0 holds fork 1 throughout the loop and waits for fork 0, which philosopher 2 picks up and puts down every round. Philosopher 0's `TakeSecond` is enabled in every loop state except the one where philosopher 2 holds fork 0. That is the flicker again: enabled infinitely often, never continuously. Philosopher 1 is `"hungry"` and needs fork 1, which philosopher 0 never lets go, so its `TakeFirst` is disabled in every loop state: no fairness on it can help, and it eats only once philosopher 0 does. The Core exercise asks you for the fairness that fixes it, and for no more.
:::

:::fold Write something before opening: SFSpec keeps weak fairness on Release(p). Why is weak enough there?
A process in its critical section can always release. Nothing but its own `Release` changes its `pc`, and nobody else can take the lock while it holds it. So from the moment it enters until it leaves, `Release(p)` is enabled in every state: continuously, which is exactly the hypothesis of weak fairness. Strong fairness there would not change a verdict, but it would claim more than the system needs. A rule of thumb: an action that only its own step can disable needs weak fairness at most. An action that other processes can disable may need strong fairness.
:::

:::fold Write something before opening: under SFSpec, what can the hostile scheduler from 10-01 still do?
Delay. Strong fairness says infinitely often, not soon. The scheduler may let one process go round a thousand times before the other gets in, and that behavior satisfies `SFSpec` and `NoStarvation`. Nothing in this chapter has a clock. If the requirement is "within three rounds", that is a deadline, and chapter 09 showed that a deadline is a safety property, checked with a counter and an invariant. No fairness condition can give it to you.
:::

:::fold Write something before opening: if strong fairness is stronger, why not use it everywhere and stop thinking?
Because a stronger assumption is a bigger promise about the world, and every promise in a spec is one the implementation has to keep. Strong fairness on everything also forces things nobody controls, such as users asking for the lock or philosophers getting hungry. Lesson 10-04 runs exactly that experiment and shows what it hides.
:::

:::did-not-show
TLC checked two processes and one lock under strong fairness on each `Acquire(p)` and weak fairness on each `Release(p)`, and three philosophers under weak fairness. It did not check that any real lock or scheduler provides strong fairness; a plain spin lock does not promise it, because a spinning thread can lose every race. The passes here hold under the stated assumption, in these finite models, and say nothing once the assumption fails.
:::

## IN YOUR EDITOR

Check this lesson's exercises and the specs it uses with:

```sh
./tla check 10-03
```

The weak-fairness philosophers, failing:

{{output 10-fairness/specs/DiningPhilosophers.wf.live}}

To decide between `WF` and `SF` for an action, find the counterexample under `WF` first. Then look at the action in the loop. If it is enabled in some loop states and disabled in others, `SF` on it rules out this loop; rerun, because there may be others. If it is disabled in every loop state, fairness on this action cannot help. Find the action that keeps it disabled (for example the holder's `Release`) and ask whether that action deserves fairness. Only if no honest fairness breaks the loop does the design have a liveness bug.

## PRACTICE

**Warm-up.** A panel with one microphone. One conjunct of its fairness is too weak; change it.

**Core.** Feed the philosophers: write the fairness that makes `NoStarvation` hold, without forcing anyone to get hungry.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 10-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "10-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 10-03-a
q: What is the one difference between the definitions of `WF_v(A)` and `SF_v(A)`?
a: The hypothesis. `WF` needs `ENABLED <<A>>_v` continuously (`<>[]`); `SF` needs it only infinitely often (`[]<>`). Both then demand `<<A>>_v` steps infinitely often.
```

```card
id: 10-03-b
q: FairLock reports the same number of distinct states with no fairness and with strong fairness. Why?
a: Fairness does not change which states are reachable. It only changes which infinite paths through the graph count as behaviors of the spec.
```
