---
id: 98-02
title: The second lesson
minutes: 15
track: core
lab: none
recall: [98-01-a, 98-01-b]
skills: [intent]
milestone: 9
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from the previous lesson.

## COMMIT

```commit
id: a
kind: choice
prompt: The timer's Ring action is guarded by `left = 0`. Can the timer ring while it is stopped?
choice: x | Yes, whenever the dial is at zero. | misc=assumes-impossible
choice: y | No: Ring also requires `running`. | correct
feedback: x | Read the whole guard. Ring has two conjuncts before its effect, and `running` is one of them.
```

## LAB

There is no lab in this lesson. Run `./tla check 98-02` instead.

:::reveal a
No. Ring needs both `running` and `left = 0`.
:::

## REASON

A guard is every conjunct without a prime. Ring has two.

:::lying
TLC reports no deadlock for this spec, yet the timer clearly stops. Stopping is not deadlock: from the stopped state, AddMinute is still enabled.
:::

:::doesnt-buy
Reading guards carefully does not replace running TLC. It tells you what to predict.
:::

## IN YOUR EDITOR

```sh
./tla check 98-02
```

## PRACTICE

Change Ring so it no longer checks `running`, and predict what TLC reports before you run it.

## EXPLAIN IT

Write which assumption your answer depends on.

## YOUR SYSTEM

Name one button in a system you work on whose guard you have never written down.

## CARDS

```card
id: 98-02-a
q: What is the guard of an action?
a: The conjuncts that mention no primed variable.
```

```card
id: 98-02-b
q: Is a stopped timer deadlocked?
a: Not while some action, such as AddMinute, is still enabled.
```
