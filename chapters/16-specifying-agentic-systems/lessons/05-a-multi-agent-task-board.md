---
id: 16-05
title: A multi-agent task board
minutes: 45
track: core
lab: none
recall: [16-03-b, 13-04-a, 11-03-a]
skills: [hostile-env, abstraction, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 16-03 on what an at-most-once pass covers, one from 13-04 on leases without clocks, and one from 11-03 on refinement as substitution plus implication. The `TaskBoard` from chapters 06, 08, 10 and 12 (and 11's Stretch) is back for the last time, with agents for workers.

## COMMIT

`specs/TaskBoard.tla` has worker agents (`Workers = {w1, w2}`) taking tasks (`Tasks = {t1, t2}`) from a shared board under leases. A lease can expire while its holder is still working: the agent paused for a long model call, or lost the network, and did not notice. Unlike chapter 13's countdowns, time is not modelled at all: `Expire(t)` may happen at any step while `t` is leased. That covers every timing, drift included. The store keeps one output per task, and the owner's requirement is that no worker's output replaces another's:

```tla
OneWriter == \A t \in Tasks : writes[t] <= 1
```

A teammate's copy, `specs/ZombieBoard.tla`, has leases and nothing else: the store accepts every write it receives; a later write replaces the earlier output.

```commit
id: a
kind: choice
prompt: ZombieBoard.cfg checks OneWriter. What does TLC report?
choice: x | A violation, with only two workers and one takeover. | correct
choice: y | No violation: a worker writes only while it holds a lease, and a lease is held by one worker. | misc=lease-is-exclusive
choice: z | No violation in this model, but there would be one with three workers. | misc=blames-small-model
feedback: y | A lease is held by one worker as far as the board knows. The worker whose lease expired still believes it holds it, and nothing stops it from writing.
feedback: z | Two workers are enough: one whose lease expires, and one that takes the task over. Ask what each of them does next.
```

The fixed board numbers every lease. The number, a *fencing token*, grows with each new lease on a task, and the store keeps a write only if its token is the task's latest. The workers are interchangeable, so `TaskBoard.symmetry.cfg` adds `SYMMETRY WorkerSymmetry`: TLC then counts states that differ only by swapping the names `w1` and `w2` once. Without it, the board has {{fact 16-specifying-agentic-systems/specs/TaskBoard distinct}} distinct states.

```commit
id: b
kind: number
prompt: With SYMMETRY over two workers, how many distinct states will TLC report?
answer: {{fact 16-specifying-agentic-systems/specs/TaskBoard.symmetry distinct}}
band: exact | Right. Two workers have two orderings, and almost every state has a twin under a swap of their names.
band: close | Within 10 %. Every state but one has exactly one twin under the swap; only the initial state, with both workers idle and nothing written, is its own twin.
band: low | Under by more than half. Two workers have only two orderings, so symmetry can at best halve the count. | misc=counts-orderings
band: high | More than double. Symmetry never adds states: it only merges states that differ by a swap of worker names. | misc=symmetry-changes-behavior
band: other | Close to the full count? Then you ignored the symmetry. Think in pairs: a state where `w1` holds `t1` and `w2` is idle has a twin where `w2` holds `t1` and `w1` is idle, and TLC keeps one of each pair. States that look the same after a swap have no twin to drop, so the answer is a little over half. | misc=symmetry-ignored
```

## LAB

```sh
./tla check chapters/16-specifying-agentic-systems/specs/ZombieBoard.cfg
./tla check chapters/16-specifying-agentic-systems/specs/TaskBoard.cfg
./tla check chapters/16-specifying-agentic-systems/specs/TaskBoard.symmetry.cfg
```

:::expected 16-specifying-agentic-systems/specs/ZombieBoard

:::reveal a
A violation, with a trace of {{fact 16-specifying-agentic-systems/specs/ZombieBoard trace_states}} states. One worker's lease expires, another worker takes the task over, and the store accepts a write from each: `writes` for that task reaches 2.
:::

:::reveal b
{{fact 16-specifying-agentic-systems/specs/TaskBoard.symmetry distinct}} distinct states, against {{fact 16-specifying-agentic-systems/specs/TaskBoard distinct}} without symmetry. The same witnesses are reached and the same invariants hold.
:::

## REASON

If you picked "a lease is held by one worker", you took the board's point of view. The board knows exactly one holder at a time. The expired worker does not know that it is no longer the holder, and it is the one with the pen. A worker that keeps acting on a lease it has lost is called a *zombie*. Nothing about it is malicious. It woke up from a long pause and carried on.

:::fold Write something before opening: the zombie could check its lease before writing. Why does that not fix it?
Because the check and the write are two steps, and the lease can expire between them. That gap is the same one as in chapter 06's lost update: a decision made on a value that may be stale by the time it is acted on. Any fix that lives only in the worker has the gap. The fix has to live where the write lands.
:::

That is what the fencing token does. The worker does not need to know that it is a zombie; the store knows, because once the task has been leased again, the token on the write is smaller than the task's latest. In the spec the whole fix is one comparison, in the operator `Accepts(t, k)` that decides whether the store keeps a write for task `t` carrying token `k`; the Warm-up asks you to write it. A zombie whose task was never leased again still holds the latest token, and its write is kept. That is harmless: nobody else wrote.

The design principle is worth more than the comparison: *the resource enforces the lease, not the lease holder*. A worker's belief about its lease is a cache, and caches go stale.

In real systems the token goes by other names: a version number on a conditional write, a generation number on an object, an entity tag sent back with "only if it still matches". The pattern is always the same. The write carries the number the writer believed in, and the store refuses it if the world has moved on. A store that cannot make that comparison as part of the write cannot fence, and no amount of care in the workers makes up for it.

Now step back from the details. A user of the board does not care about leases or tokens. To them it is a queue: a fixed set of tasks; each finishes at most once, keeping one worker's output. `specs/Queue.tla` is that queue, with two variables, `pending` and `done`. The board *refines* the queue when every behavior of the board, seen through a mapping, is a behavior of the queue:

```tla
Q == INSTANCE Queue WITH pending <- {t \in Tasks : status[t] # "done"},
                         done <- output
Refines == Q!Spec
```

`TaskBoard.cfg` checks `PROPERTY Refines` along with `OneWriter`, and TLC finds no violation. Claims, expiries and refused writes change nothing the queue can see, so they are stuttering steps for it; a write that finishes a task is the queue's `Finish`.

:::fold Write something before opening: Expire reopens a task on the board. Why is that a stuttering step for the queue, and not a step that puts the task back?
The mapping sends `pending` to every task whose status is not `"done"`. A leased task and an open task are both not done, so the task is pending before the expiry and pending after it, and `output` does not change. The queue sees nothing happen. It never knew the task had been taken, so it cannot see it given back. Try the other mapping, `pending` as the open tasks only: then `Claim` removes a task from `pending` without adding anything to `done`, and no step of `Queue` does that.
:::

:::math src=chapters/16-specifying-agentic-systems/specs/Queue.tla
`Queue` has one kind of step, `Finish(w, t)`, which needs `t` to be pending and removes it. It has no step that changes a finished task's entry in `done`. So any board that lets a second write replace a kept output, the zombie board for one, takes a step that maps to no step of `Queue`, and cannot refine it.
:::

:::tlc src=chapters/16-specifying-agentic-systems/specs/TaskBoard.symmetry.cfg
`SYMMETRY` tells TLC that permuting the named model values never changes a verdict, and TLC believes you without checking. If the workers were not interchangeable, say `w1` had priority over `w2`, a symmetric run could skip the very state that breaks an invariant. This cfg checks only the two invariants; `Refines` is checked once, without symmetry, in `TaskBoard.cfg`. Symmetry is also unsound for liveness checking (chapter 12).
:::

:::did-not-show
The models had two workers, two tasks and at most two leases per task, so each task can be taken over once. Time is absent: any leased task may expire at any step. The store is one variable that applies a write atomically; a replicated store, where the token check and the write could disagree, is not modelled. Symmetry was used only for the invariant run. `Queue!Spec` has no fairness, so `Refines` is safety only: a board that finishes nothing refines it too. No liveness was checked.
:::

:::doesnt-buy
Fencing protects the store that checks the token, and nothing else. If the zombie sends an email, calls a payment API or posts a comment while it believes it holds the lease, no token stops it: those side effects need the treatment from 16-03, keyed and deduplicated by the service that performs them. The refinement says the board looks like a queue to its users. It does not say the queue was the right abstraction for them.
:::

## IN YOUR EDITOR

The board, the zombie board and the queue are in `chapters/16-specifying-agentic-systems/specs/`. Check this lesson's specs and exercises with:

```sh
./tla check 16-05
```

The fenced board, with the refinement checked, every action firing and both witnesses reached:

{{output 16-specifying-agentic-systems/specs/TaskBoard}}

When several agents share anything, a file, a branch, a ticket or a budget, ask what each agent believes it holds, and what checks that belief at the moment of the write. If the answer is "the agent checks before writing", you have found a gap like the zombie's. A shared budget is the same problem in a different coat: two agents read what is left, both decide it is enough, and both spend. The Stretch exercise asks you to reserve a unit before you spend it.

## PRACTICE

**Warm-up.** The zombie board, with the store's check left open. Fence the write.

**Core.** One step past the lesson: a board on which a requester can cancel a task nobody has started, and a queue that can withdraw one. Write the mapping, and the cfg that checks it.

**Stretch.** Two agents sharing one budget of model calls, from a blank skeleton, including the cfg.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 16-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "16-05 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 16-05-a
q: Why must the store, not the worker, check the fencing token?
a: The worker's belief that it holds a lease can go stale between its check and its write. The store sees the token on the write at the moment it lands, so it can refuse a write from an expired lease.
```

```card
id: 16-05-b
q: TaskBoard.symmetry.cfg finds no violation. A summary says "with symmetry, the result holds for any number of workers". What is wrong?
a: Symmetry only merged states that differ by swapping the two workers' names, in a model with two workers and two tasks. It made one check cheaper; it says nothing about other sizes.
```
