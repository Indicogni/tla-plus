---
id: 07-05
title: Producer and consumer
minutes: 45
track: core
lab: none
recall: [07-04-a, 07-03-b, 00-01-a]
skills: [abstraction, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 07-04 on when a label creates a race, one from 07-03 on what coverage cannot see, and one from chapter 00 on the lost update you met first. The buffer below has no lost updates. It has a different way to go wrong.

## COMMIT

`specs/BoundedBuffer.tla` is a bounded buffer: a producer hands items to a consumer through a buffer with `Capacity = 2` slots. The producer makes `Items = 3` numbered items; the consumer takes them in order and records them in `out`.

```tla
process producer = "producer"
variables next = 1;
begin
  Put:  while next <= Items do
          await Len(buf) < Capacity;
          buf := Append(buf, next);
          next := next + 1;
        end while;
end process;
```

Picture the pass-through window between a kitchen and a dining room, with room for two plates. The cook puts a plate in only when there is a free spot; the waiter takes one only when there is a plate to take. Nobody hands a plate across directly, and nobody needs to know how fast the other is.

The consumer mirrors the producer: `await Len(buf) > 0`, then move the head of `buf` to the end of `out`. It passes `Bounded` (never more than `Capacity` items in the buffer) and `InOrder` (`out` is 1, 2, 3, ... with nothing skipped or doubled).

A real consumer is a service that runs forever. `specs/BoundedBufferForever.tla` says so: its consumer loops `while TRUE` instead of stopping after `Items` items. Nothing else changes, and deadlock checking stays on.

```commit
id: a
kind: choice
prompt: The consumer now loops forever; the producer still stops after Items items. What does TLC report for BoundedBufferForever?
choice: x | No violation: PlusCal's Terminating step covers the end. | misc=pluscal-never-deadlocks
choice: y | A deadlock, once every item has been consumed. | correct
choice: z | An error: once the buffer is empty, the looping consumer evaluates the head of an empty sequence. | misc=ignores-guard
feedback: x | Terminating is enabled only when every process is "Done", and this consumer never is. In fact the translator wrote no Terminating here at all: read the end of the translation.
feedback: z | The consumer keeps its await Len(buf) > 0, so on an empty buffer its step is not enabled and Head is never evaluated. With the producer finished, no process has an enabled step, and that is what TLC calls a deadlock.
```

`specs/BoundedBufferNoWait.tla` goes the other way: the consumer keeps its loop but loses its `await`. It takes `Head(buf)` whether or not there is one.

```commit
id: b
kind: choice
prompt: The consumer's await Len(buf) > 0 is deleted. What does TLC report?
choice: x | A violation of InOrder: the consumer records a garbage item. | misc=error-as-violation
choice: y | An error: TLC cannot compute the head of an empty buffer. | correct
choice: z | A deadlock: with nothing in the buffer, the consumer's step cannot happen. | misc=missing-enabling-condition
feedback: x | TLA+ does not say what the head of an empty sequence is, and TLC will not pick a value for it. It cannot compute the next state, so it stops with an error instead of producing a state to check.
feedback: z | Only an await (or an empty with) disables a step. Without it, the step is enabled and asks for Head of an empty sequence. A missing guard does not make a step fail gracefully.
```

## LAB

```sh
./tla check chapters/07-pluscal/specs/BoundedBuffer.cfg
./tla check chapters/07-pluscal/specs/BoundedBufferForever.cfg
./tla check chapters/07-pluscal/specs/BoundedBufferNoWait.cfg
```

:::expected 07-pluscal/specs/BoundedBufferForever

:::expected 07-pluscal/specs/BoundedBufferNoWait

:::reveal a
A deadlock, after a trace of {{fact 07-pluscal/specs/BoundedBufferForever trace_states}} states. The last state is the same in every such trace: the producer is done, all items are in `out`, the buffer is empty, and the consumer waits at an `await` that can never become true.
:::

:::reveal b
An error, in the initial state: "Attempted to apply Head to the empty sequence." TLC stops while it is computing the initial state's successors, and prints that state.
:::

## REASON

If you picked "no violation", you expected `Terminating` to cover the end. It cannot. Read the last lines of the translation of `BoundedBufferForever`:

```tla
consumer == Take

Next == producer \/ consumer
```

No `Terminating`. `Terminating` is one disjunct for the whole algorithm, not one per process. The translator leaves it out when a process's whole body is a `while TRUE` loop, as the consumer's is: that process can never be `"Done"`. Even if it were there, it would be enabled only when every `pc` is `"Done"`. So the end of this model is a state where no process has an enabled step and not everyone has finished: a deadlock, honestly reported.

Is it a bug? In the system, a consumer idling on an empty queue after the last item is fine. In the model, it is a sign that the model's story ends before the system's does. You have three honest options, and one dishonest one:

- make the consumer stop after the last item, as `BoundedBuffer` does (`while Len(out) < Items`);
- let the producer run forever too, and bound the model another way;
- turn deadlock checking off, with a comment that names the one stuck state you expect;
- turn it off with a comment that explains the stuck state away, as the teammates in the 03 and 06 reviews did.

The first option is usually the best one for a model. It makes the end of the story explicit, keeps the deadlock check fully armed, and costs one loop condition. The third is honest but blunt: from then on TLC is silent about every stuck state, including a consumer stuck with items still in the buffer, which is the stuck state you would most want to hear about. The Core exercise asks you to choose.

:::fold Write something before opening: BoundedBuffer passes with deadlock checking on. Where does its run end, and why is that not a deadlock?
Both processes leave their loops: the producer after the last `Put`, the consumer after `out` holds every item. Both `pc`s become `"Done"`, `Terminating` is enabled, and the final state has a successor: itself. Every action fired, including `Terminating`, and both witnesses were reached: `BufferFull` and `AllDelivered`.
:::

Now the missing `await`. Here is the consumer's step in `BoundedBuffer`:

```tla
Take == /\ pc["consumer"] = "Take"
        /\ IF Len(out) < Items
              THEN /\ Len(buf) > 0
                   /\ out' = Append(out, Head(buf))
                   /\ buf' = Tail(buf)
                   /\ pc' = [pc EXCEPT !["consumer"] = "Take"]
              ELSE /\ pc' = [pc EXCEPT !["consumer"] = "Done"]
                   /\ UNCHANGED << buf, out >>
        /\ next' = next
```

The conjunct `Len(buf) > 0` is the await. TLC evaluates conjuncts in order, so it reaches `Head(buf)` only when the buffer has something in it. Delete the await and nothing protects `Head`: TLC evaluates it in the very first state, where `buf` is empty, and stops.

:::tlc src=chapters/07-pluscal/specs/BoundedBufferNoWait.cfg
When TLC cannot evaluate an expression, such as `Head` of an empty sequence, it stops with an error and the location, not a violation. In the logic, `Head(<<>>)` is some value nobody specified; TLC refuses to pick one. Either way, a step that needs a guard and lacks one is a bug in the spec, and the fix is the guard.
:::

The two `await`s are the whole protocol. The producer's says "only into a slot that is free", and `Bounded` checks it. Delete the producer's `await` and you get the opposite failure to the one above: the step stays enabled and runs, and nothing stops an item from going into a full buffer. The Warm-up is exactly that mistake in a bakery: its starter's oven has `await TRUE`, and TLC reports `FitsOnTray` violated. The consumer's says "only from a buffer that has something", and without it TLC stops with an error at the first state. `InOrder` checks what is left: that the items come out as they went in, with none skipped, doubled or reordered. A lost last item leaves no gap for `InOrder` to see; it shows up as the consumer's deadlock, or as `AllDelivered` not reached.

:::fold Write something before opening: is first-in, first-out order something the model enforces or something it checks?
Both, in different places. The model enforces it by construction: the producer uses `Append`, which adds at the end, and the consumer uses `Head` and `Tail`, which take from the front. `InOrder` checks the result from the outside, end to end. If a teammate later replaced the sequence with a set to "simplify" the model, the construction would no longer promise anything, and `InOrder` is the line that would notice. A property that restates the code catches nothing; one that states what the user sees catches changes to the code.
:::

:::math src=chapters/07-pluscal/specs/BoundedBuffer.tla
`InOrder == \A i \in 1..Len(out) : out[i] = i` is one state predicate that rules out three bugs: a skipped item leaves a gap, a doubled item repeats a number, and a reordering puts a larger number first. Each of them makes some position of `out` hold the wrong number.
:::

The gate builds on this pattern: a job pool is a bounded buffer with two consumers, and a pass needs every one of the checks above.

:::did-not-show
TLC checked one producer, one consumer, two slots and three items, with each label atomic. It did not check that the consumer eventually takes every item; that is a liveness property and needs fairness (chapters 09 and 10). Nothing models a crash, a lost item, or a real queue's delivery semantics, which chapter 08 takes up.
:::

## IN YOUR EDITOR

The specs are in `chapters/07-pluscal/specs/`. Check this lesson's exercises with:

```sh
./tla check 07-05
```

The working buffer, with every action and both witnesses:

{{output 07-pluscal/specs/BoundedBuffer}}

When TLC reports a deadlock in a PlusCal model, look at the `pc` of every process in the last state. A trace prints `pc` as a function, such as `[producer |-> "Put", consumer |-> "Take"]`, one entry per process. Whoever is not `"Done"` is waiting for something: find its label in the algorithm and read its `await` or `with`. That condition, false forever, is the story of the deadlock.

## PRACTICE

**Warm-up.** An oven and a cooling tray. Write the oven's `await` so that it never puts a loaf on a full tray.

**Core.** A coffee bar's runner serves forever, and TLC reports a deadlock at the end of the rush. Make the runner stop when the rush is over, without hiding real deadlocks.

**Stretch.** Readers and writers, from a skeleton: both processes, the exclusion property and the whole cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 07-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "07-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 07-05-a
q: A PlusCal consumer loops forever and the producer stops. Why does TLC report a deadlock, despite PlusCal's Terminating step?
a: Terminating is one disjunct for the whole algorithm, enabled only when every process is "Done", and a while TRUE consumer never is; here the translator leaves Terminating out altogether. At the end, no process has an enabled step: a deadlock.
```

```card
id: 07-05-b
q: Delete the await in front of Head(buf). Does TLC report a violation or an error, and why?
a: An error. Without the guard the step is enabled on an empty buffer, and TLC cannot compute Head of an empty sequence, so it stops instead of producing a state to check.
```
