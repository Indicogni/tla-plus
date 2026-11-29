---
chapter: 08
title: Messages in a world that loses them
part: II
skills: [hostile-env, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08 · Messages in a world that loses them

The network loses messages, delivers some twice, and hands them over in a different order from the one they were sent in. How do you model reordering without writing a single line about it?

With a set. This chapter models a network as the set of messages in flight, and then watches how much that one choice gives you for free: every arrival order, duplicates whenever the receiver leaves a message in the set, and loss whenever it never takes one. You will see where a set is the wrong container, what a queue promises and what it costs you to believe it, why a famous protocol depends on that promise, and how an idempotent receiver turns "at least once" into the effect of "once".

The goals: messages as a set; loss and duplication by not removing; sets, bags and queues, and what each can express; idempotence.

## Before you start

- Chapters 05 to 07: sets, functions and `EXCEPT`, interleaving, and actions with parameters.
- Chapter 03's habits: a witness and full coverage for every pass.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

| ID | Lesson | What you do | Track |
|---|---|---|---|
| 08-01 | The network is a set | A replica ends on an old version; nobody wrote "reorder" | essentials |
| 08-02 | Loss and duplication for free | A ledger credits one top-up twice; why loss is free until chapter 10 | essentials |
| 08-03 | Queues versus sets | A set swallows a message; bags, and what a queue promises | core |
| 08-04 | Alternating bit | A correct protocol fails when its channel stops keeping order | core |
| 08-05 | Idempotent retries | Idempotency keys, the TaskBoard over a network; milestone 3 | essentials |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 08-03 adds a Stretch: a channel that keeps order but loses and duplicates. `exercises/mx-score-feed/` (`08-mx`) mixes this chapter with earlier ones.

## What else is here

- `specs/`: `ConfigPush`, `DepositLink`, `PingSet` and `PingBag`, `AlternatingBit`, `PaymentRetry`, `TaskBoard`, and the variants the lessons run.
- `review/` (`08-review`): a teammate's order-tracking model.
- `ai/1-assumes-fifo/` (`08-ai1`): an agent's pull request on newsletter preferences.
- `ai/2-correct-dedup/` (`08-ai2`): an agent's deduplication of device events. Decide, with evidence, whether its claim holds.
- `gate/` (`08-gate`): notifications, delivered at least once and displayed once; `gate/twin/` (`08-gate-twin`): sensor readings counted once. The skeletons supply the interface; you write everything else.

## Run it

From the repository root:

```sh
./tla check 08-01
./tla check 08-review
./tla check --gate 08
```

## Skills

`hostile-env` (modelling a hostile environment), `abstraction` (choosing the abstraction).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/08-messages/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/08-messages/`, including the gate references and their mutants.
- Further reading: the alternating bit protocol was introduced by K. A. Bartlett, R. A. Scantlebury and P. T. Wilkinson, "A note on reliable full-duplex transmission over half-duplex links", *Communications of the ACM* 12(5), 1969. This chapter's version, names and constants are the course's own.
