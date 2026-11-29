---
id: 08-01
title: The network is a set
minutes: 42
track: essentials
lab: trace-theater
lab_model: 08-messages/specs/ConfigPush.latest
recall: [03-02-a, 03-02-b, 06-01-b]
skills: [hostile-env, abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 03-02, on why an invariant's trace stops at the bad state and why the course's traces are shortest ones, and one from 06-01 on what `\E c \in Clients` says about who runs next. Today the same `\E` decides which message arrives next.

## COMMIT

A config service pushes numbered versions of one setting to a replica: version 1, then version 2 (`N = 2`). Each push puts a message into `msgs`, the set of messages in flight. The replica takes any message out of `msgs` and applies it:

```tla
Apply(v) ==
    /\ v \in msgs
    /\ msgs' = msgs \ {v}
    /\ current' = v
    /\ UNCHANGED sent
```

`\` is set difference: `msgs \ {v}` is `msgs` without `v`. Nothing in `specs/ConfigPush.tla` mentions order, delay or reordering. The requirement, `FinalIsLatest`, says that once both versions are pushed and nothing is in flight, the replica holds version 2.

```commit
id: a
kind: choice
prompt: TLC checks FinalIsLatest on ConfigPush with N = 2. What will it report?
choice: x | A violation: the replica ends up holding version 1. | correct
choice: y | No violation: the versions go out in order, and nothing in the spec reorders them. | misc=assumes-fifo
choice: z | An error: Apply could take either message, and TLC needs to know which one comes next. | misc=nondeterminism-is-error
feedback: y | The spec never says the messages stay in order either. A set has no "next": Apply may take any element, and TLC tries every one.
feedback: z | TLC does not need to know. When a step can go several ways, TLC explores every way.
```

```commit
id: b
kind: number
prompt: If TLC finds a violation, how many steps (not states) does its trace take?
answer: {{fact 08-messages/specs/ConfigPush.latest trace_steps}}
band: exact | Right: two pushes and two applies, newest first. No shorter path ends with both versions applied in the wrong order.
band: close | Within 10 %. Count the moves: every push is one step and every apply is one step.
band: low | Under half. A bad end needs both versions pushed and both taken out of the network. Count the steps that requires. | misc=invariant-timing
band: high | More than double. The trace is one path, the shortest one, not a tour of every order. | misc=counts-paths-not-states
band: other | If you said one more than TLC's count, you counted states, not steps: the first state comes before any step. Otherwise, write the shortest bad run as a list of moves and count them. | misc=states-vs-steps
```

## LAB

:::lab trace-theater model=08-messages/specs/ConfigPush.latest caption="What you're looking at: TLC's trace for FinalIsLatest, one card per state, changed variables only. Watch msgs: which version leaves it first?"
:::

Step through the cards. At the first `Apply`, the network holds two versions. Before you go on, say which one you would have taken. Then see which one TLC took, and why that choice is the one that breaks the requirement.

Or in the terminal:

```sh
./tla check chapters/08-messages/specs/ConfigPush.latest.cfg
```

:::expected 08-messages/specs/ConfigPush.latest

:::reveal a
`FinalIsLatest` is violated. The trace has {{fact 08-messages/specs/ConfigPush.latest trace_states}} states. Both versions are pushed, then the replica takes version 2 and applies it, then takes version 1 and applies that. The network is empty and the replica holds the older version.
:::

:::reveal b
The trace has {{fact 08-messages/specs/ConfigPush.latest trace_steps}} steps: two pushes, then two applies with the newer version first. Its {{fact 08-messages/specs/ConfigPush.latest trace_states}} states include the initial one, which comes before any step.
:::

## REASON

If you picked "no violation", you read the spec as a network diagram: an arrow from the service to the replica, and messages travelling along it in single file. The spec has no arrow and no file. It has a set.

Look at what a set is. `{1, 2}` and `{2, 1}` are the same set. There is no first element, no back of the line. When `Apply(v)` says `v \in msgs`, any element of `msgs` qualifies, and TLC tries each one. So the spec allows version 2 to be taken first. Nobody wrote a reorder action. Nobody needed to.

:::fold Write something before opening: how would you write a network that reorders messages, if you had to describe it as a program?
You would need a buffer, a rule for which message leaves next, and a way to make that rule arbitrary: a random index, a shuffle, a priority queue with random priorities. All of that is machinery for producing every order. A set skips the machinery. It states what may happen (any message in flight may arrive next) and leaves out how. TLC then enumerates every possibility, which is what the machinery was trying to imitate.
:::

:::math src=chapters/08-messages/specs/ConfigPush.tla
A step of `Next` is any pair of states that satisfies one of its disjuncts. `\E v \in 1..N : Apply(v)` is satisfied by a step that applies *any* `v` in `msgs`, because `Apply(v)` requires `v \in msgs`. With two versions in flight there are two such steps, and both are behaviors of the spec. Reordering is not something the spec does; it is something the spec fails to forbid.
:::

`\E` is read "there exists". The course quantifies over the constant set `1..N` and puts `v \in msgs` inside `Apply`, the pattern every spec in this chapter uses.

Here is the trace again, as `./tla` prints it:

{{trace 08-messages/specs/ConfigPush.latest}}

Read the `msgs` column. After the two pushes it holds both versions. The first `Apply` takes version 2 out and sets `current` to 2. The second takes version 1 out and sets `current` back to 1. Nothing malfunctioned. Every step did what its action says.

:::fold Write something before opening: TLC printed one shortest trace. Is there another trace with the same number of steps that also breaks FinalIsLatest?
No. To end with version 1 applied and nothing in flight, version 1 must be the last one applied, so version 2 was applied before it. Version 2 can be applied only after it is pushed, and it is pushed only after version 1. So both pushes come first, then version 2, then version 1. There is one way, and TLC found it.
:::

So what is the model of a network, in this course? A variable holding the *set of messages in flight*. Sending is set union: `msgs' = msgs \cup {m}`. Receiving is choosing any element. In this lesson the receiver also takes the message out of the set, so each message arrives at most once. The next lesson asks what happens when it does not.

Two consequences follow, and the rest of the chapter needs both.

First, every protocol you specify this way is checked against every arrival order, for free. If a checked property depends on order, TLC finds an order that breaks it, as it did here. The replica's design relied on it: "apply whatever arrives" is correct only when what arrives last is newest.

Second, the fix has to live where the knowledge lives. The network cannot be told to behave, so whatever the fix is, it goes in the replica.

:::fold Write something before opening: the replica sees the number of every version it takes. What should it do when that number is lower than the one it holds? And should that message still leave the network?
It knows something the network does not: which of two versions is newer. So it can refuse to go backwards. Whether the stale message must still leave the network is the part people get wrong. Look at `Finished` and ask what happens to a message that nothing ever takes. The Core exercise has you write the answer in TLA+, and the hints say what TLC prints if you choose wrong.
:::

A real system does the same with version numbers, timestamps from one clock, or sequence numbers, and each one comes with its own assumption. Version numbers assume one service hands them out in order; timestamps assume one clock, or clocks you trust to agree.

:::fold Write something before opening: in the reveal, the replica briefly held version 2. Why doesn't TLC stop there?
`FinalIsLatest` is an implication. While a message is still in flight, its left side is false and the implication is true, whatever `current` holds. The claim is only about the moment when everything has arrived. TLC stops at the first state where the claim is false, and that is the state after the last `Apply`.
:::

:::did-not-show
One replica and `N = 2`: two versions in flight at once, the fewest that can reorder. No duplicates: the receive step takes the message out of the set, so each version arrives once. Loss appears only as a version that stays in flight forever, and `FinalIsLatest` says nothing while anything is in flight; 08-02 comes back to this. No timing, no clocks, and nothing about how the real transport orders messages. The violation shows that the design depends on order, not how often real reordering happens.
:::

## IN YOUR EDITOR

The spec is `chapters/08-messages/specs/ConfigPush.tla`, with `ConfigPush.latest.cfg` for the requirement and `ConfigPush.cfg` for the passing check of types and witnesses. Check this lesson's exercises with:

```sh
./tla check 08-01
```

The command also runs both spec cfgs. The passing one prints:

{{output 08-messages/specs/ConfigPush}}

Its witness `TwoInFlight` is the evidence that reordering was possible at all: a network that never holds two messages cannot reorder them.

:::fold Write something before opening: ConfigPush.cfg reports its distinct states. Count them by hand from sent, msgs and current.
Group the states by `sent`. With nothing pushed there is one state. With version 1 pushed, it is in flight or applied: two states. With both pushed, the network holds both, or one of them while the replica holds the other, or neither while the replica holds either version. <!-- lint-allow: number reason=hand count derived from N = 2, confirmed by the fact that follows --> That is 1 + 2 + 5, and TLC agrees: {{fact 08-messages/specs/ConfigPush distinct}} distinct states. Notice the state with the network empty and the replica on version 1: it is reachable, and it is the bad one.
:::

## PRACTICE

**Warm-up.** The push forgets to put the version into the network. Complete it and watch the replica wake up.

**Core.** Make the replica ignore stale versions, so that `FinalIsLatest` holds over a network that reorders. Keep the network as it is.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 08-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "08-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 08-01-a
q: Why does a set of messages in flight model a network that reorders, without any reorder action?
a: A set has no order, and the receive step may take any element of it, so every arrival order is a behavior of the spec.
```

```card
id: 08-01-b
q: Over a reordering network, what did the replica need in order to end with the newest version?
a: It compares versions and drops a message older than what it holds, while still taking that message out of the network.
```
