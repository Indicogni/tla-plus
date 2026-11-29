---
id: 08-03
title: Queues versus sets
minutes: 43
track: core
lab: none
recall: [08-02-a, 08-01-b, 03-04-a]
skills: [abstraction, hostile-env]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 08-02 on how a set network duplicates, one from 08-01 on the stale-version fix, and one from 03-04 on generated versus distinct states. You will count states by hand in a few minutes.

## COMMIT

A monitor sends the same message, `"ping"`, twice (`Pings = 2`). A server takes pings out of the network and counts them. The network is a set, as in 08-01:

```tla
Send ==
    /\ sent < Pings
    /\ sent' = sent + 1
    /\ msgs' = msgs \cup {"ping"}
    /\ UNCHANGED received
```

The claim `NoVanishing` says that every ping sent is either counted or still in flight: `sent = received + Cardinality(msgs)`. `Cardinality(S)` is the number of elements of the set `S` (module FiniteSets).

```commit
id: a
kind: choice
prompt: TLC checks NoVanishing on specs/PingSet.tla. What will it report?
choice: x | No violation: each ping is either in flight or counted. | misc=set-holds-copies
choice: y | A violation, right after the second send. | correct
choice: z | A violation, but only after the server has counted a ping. | misc=invariant-timing
feedback: x | Count the elements of msgs after two sends. The second send adds "ping" to a set that already holds "ping", and a set cannot hold it twice.
feedback: z | The claim breaks before the server does anything. Look at what the second send does to msgs, and compare sent with Cardinality(msgs).
```

The same spec with a bag instead of a set, `specs/PingBag.tla`, passes. A *bag*, or multiset, is a collection that remembers how many copies of each element it holds (module Bags).

```commit
id: b
kind: number
prompt: How many distinct states does TLC find in PingBag with Pings = 2? Count them by hand from sent, the copies in flight, and received.
answer: {{fact 08-messages/specs/PingBag distinct}}
band: exact | Right. The variables are tied together by NoVanishing, so for each value of sent, the split between in flight and counted is all that varies.
band: close | Within 10 %. List the states by the value of sent: zero, one and two pings sent. For each, how can the sent pings be split between the bag and the counter?
band: low | Under half. Two is the number of sends, and sends are steps, not states. Even before anything is sent there is one state, and one ping sent already gives two more. Keep counting through two pings sent. | misc=states-vs-steps
band: high | More than double. You probably counted every combination of the three variables. Most combinations break NoVanishing, and no action reaches them. | misc=typeok-is-reachable-set
band: other | If you counted one state per value of sent, look again at one ping sent: it may be in flight or already counted, two different states, and two pings sent split in more ways still. Otherwise, list the states by the value of sent; for each value, every split of the pings between the bag and the counter is one state. | misc=counts-paths-not-states
```

## LAB

There is no lab for this lesson. Run both specs and compare:

```sh
./tla check chapters/08-messages/specs/PingSet.cfg
./tla check chapters/08-messages/specs/PingBag.cfg
```

:::expected 08-messages/specs/PingSet

:::reveal a
`NoVanishing` is violated in a trace of {{fact 08-messages/specs/PingSet trace_states}} states, two sends and nothing else. In the last state `sent` equals `Pings` and `msgs` is still `{"ping"}`. `./tla` shows only `sent` changing in the second step, because `msgs` did not change. That unchanged line is the second ping disappearing.
:::

:::reveal b
TLC finds {{fact 08-messages/specs/PingBag distinct}} distinct states. With no pings sent there is one state. With one sent, the ping is in the bag or counted. With two sent, both are in the bag, one is in each place, or both are counted. <!-- lint-allow: number reason=hand count derived from Pings = 2, confirmed by the fact above --> That is 1 + 2 + 3.
:::

## REASON

If you picked "no violation", you trusted the word "send". In your head, sending twice makes two messages. In the spec, sending is `msgs \cup {"ping"}`, and a set either contains `"ping"` or it does not. The second send changed nothing about the network. A message vanished, and no action for loss was involved. This is the set's blind spot: it cannot tell one copy from two.

Usually that blind spot is harmless, because real messages carry something unique: a version, a sequence number, an ID. `{1, 2}` holds two messages because they differ. The set only bites when two messages that should count separately are equal as values. Then you have three choices: make them differ (add an ID), count copies (a bag), or keep an order (a sequence).

:::fold Write something before opening: give each ping a number, so the monitor sends ping 1 and ping 2. Which container does the spec need now?
A set is enough again. `{1, 2}` has two elements, so the second send adds one, and `NoVanishing` holds with `Cardinality`. The problem was never the set; it was two messages that were equal as values but meant to count twice. Most real messages carry an ID for exactly this reason, and when you model them, keep the ID even if your spec never reads it. It is what keeps the set from merging them.
:::

Each container makes some things expressible and others impossible:

| Network as | Reorders | Keeps copies apart | Keeps order | Duplicates |
|---|---|---|---|---|
| set | yes, always | no | no | if receive leaves the message |
| bag | yes, always | yes | no | if receive leaves the copy |
| sequence, read from the front | no | yes | yes | only with an explicit action |
| sequence, read anywhere | yes | yes | no | only with an explicit action |

Read the last two rows twice. A sequence is not a promise of order. *Reading from the front* is. The data structure only stores; the actions decide what the network may do with what it stores. That is why the Core exercise changes one guard in `Apply` and nothing in the variables, and why reading a spec's variable declarations alone never tells you which faults it models. `specs/ConfigPushQueue.tla` is 08-01's spec with the set replaced by a sequence, read with `Head` and `Tail`, and there `FinalIsLatest` holds:

```tla
Apply ==
    /\ chan # << >>
    /\ current' = Head(chan)
    /\ chan' = Tail(chan)
    /\ UNCHANGED sent
```

TLC finds no violation in {{fact 08-messages/specs/ConfigPushQueue distinct}} distinct states, against {{fact 08-messages/specs/ConfigPush distinct}} for the set version. The difference is exactly the reordered states. The set version can reach a state with the older version still in flight while the replica holds the newer one, and a state with the network empty and the replica on the older one. The queue cannot reach either, because the older version always leaves first.

:::fold Write something before opening: the queue made FinalIsLatest pass with no change to the replica. So is the queue the better model?
It is the better model only of a network that really keeps order. That is a fact about the deployment, not about TLA+. One TCP connection keeps order. Two connections, a load balancer in front of several servers, a retry over a new connection, or a broker with several partitions do not. If you choose a queue for a network that reorders, TLC checks a world you do not live in, and a passing check tells you nothing about the real one.
:::

:::tlc src=chapters/08-messages/specs/PingBag.tla
TLC evaluates bags from module Bags: `EmptyBag`, `SetToBag(S)` (one copy of each element of `S`), `B1 (+) B2` and `B1 (-) B2` (add and subtract copies), `CopiesIn(e, B)` and `BagCardinality(B)` (the total number of copies). A bag is a function from elements to positive counts, and TLC prints it as one. In the Warm-up's trace you will see `msgs: <<>> -> [ping |-> 1]`: the empty bag is the function with an empty domain, which prints as `<<>>`, and a function on strings prints like a record.
:::

A bag has its own blind spot: order. It remembers that two pings are in flight, but not which was sent first, so it reorders as freely as a set. If you need copies and order together, you need a sequence.

Which one should you reach for? Start with a set. It gives you reordering, and with removal under your control, duplication and loss, for one variable and very little text. Give messages identities so that the set never merges two you care about. Move to a bag when equal messages must count separately and you cannot give them IDs. Use a sequence when the transport really keeps order and your design depends on it, and write down why you believe it. That sentence is part of the spec.

:::fold Write something before opening: with a queue, how would you model a network that may also lose a message? And duplicate one?
A queue read from the front can only hand over messages in order, and cannot skip one. Losing a message *while later ones still get through* needs an explicit action that removes it from the middle of the queue: `chan' = Drop(chan, i)` for some position `i`, with a `Drop` operator you define (see `specs/AlternatingBit.tla`). So does duplication: an action that inserts a copy. Losing everything from some point on is still free, as it was in 08-02: the receiver stops taking messages. The Stretch exercise builds exactly that channel, and 08-04 runs a protocol over it.
:::

:::did-not-show
`Pings = 2` and `N = 2`: enough to show one merge and one reordering, nothing about long runs. The queue version assumes the network keeps order and never loses or duplicates; TLC checked that assumption's consequences, not the assumption. Which container matches your transport is a question about your deployment. No run in this lesson can answer it.
:::

## IN YOUR EDITOR

The specs are `chapters/08-messages/specs/PingSet.tla`, `PingBag.tla` and `ConfigPushQueue.tla`. Check this lesson's exercises with:

```sh
./tla check 08-03
```

The bag version prints:

{{output 08-messages/specs/PingBag}}

Both of its witnesses matter. `TwoCopies` shows the bag really held two pings at once, the case the set could not express. `AllReceived` shows they were both counted, so the pass is not the server doing nothing. The Stretch, if you take it, builds the channel that 08-04's protocol runs over; its two witnesses play the same role for a loss and a duplicate.

## PRACTICE

**Warm-up.** The bag version's receive step forgets to remove a copy. Complete it with bag subtraction.

**Core.** A teammate's "queue" lets the replica take any version in it. Make it hand over the front one, and see `FinalIsLatest` hold.

**Stretch.** From a skeleton, write a channel that keeps order but may lose and duplicate, including the cfg. 08-04 needs exactly this channel.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 08-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "08-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 08-03-a
q: A sender puts the same value into a set network twice before either is received. What does the set hold?
a: One copy. A set cannot hold an element twice, so the second send changes nothing; use IDs, a bag or a sequence if copies must count.
```

```card
id: 08-03-b
q: Does modelling a channel as a sequence make it first-in, first-out?
a: No. Reading only from the front does. A sequence read at any position reorders as freely as a set.
```
