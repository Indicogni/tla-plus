---
id: 08-02
title: Loss and duplication for free
minutes: 43
track: essentials
lab: none
recall: [08-01-a, 03-03-a, 05-02-b]
skills: [hostile-env, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 08-01 on why a set reorders, one from 03-03 on what a check with no reachable states shows, and one from 05-02 on why an action updates a function with `EXCEPT`. Today's `Credit` is one of those updates.

## COMMIT

A gift-card app sends top-ups to a ledger, one credit each. `specs/DepositLink.tla` uses a set network, as in 08-01, with one difference: the ledger's receive step leaves the message in the set.

```tla
Credit(d) ==
    /\ d \in msgs
    /\ credits' = [credits EXCEPT ![d] = @ + 1]
    /\ UNCHANGED << sent, msgs >>
```

`credits[d]` counts how often top-up `d` was credited; `[credits EXCEPT ![d] = @ + 1]` is the same function with one more at `d` (chapter 05). The requirement is `NoDoubleCredit`: no top-up is credited more than once. The spec has no action called `Duplicate`.

```commit
id: a
kind: choice
prompt: TLC checks NoDoubleCredit on DepositLink with one top-up (N = 1). What will it report?
choice: x | No violation: nothing in the spec duplicates a message. | misc=faults-need-actions
choice: y | Nothing: credits can grow forever, so TLC never finishes. | misc=unbounded-model
choice: z | A violation: the same top-up is credited twice. | correct
feedback: x | Look at what Credit leaves behind. The top-up is still in msgs after it is credited, so the next step may take it again. No duplicate action is needed; the missing removal is the duplicate.
feedback: y | The model is infinite, but TLC stops at the first violation, and breadth-first search reaches it after a few steps. An infinite model that passes is a different story: there TLC would never run out of states to visit.
```

```commit
id: b
kind: choice
prompt: Which faults can the set network in DepositLink produce, with no extra action written?
choice: x | Duplication only: that is the one thing leaving the message in the set does. | misc=faults-need-actions
choice: y | Duplication, reordering and loss. | correct
choice: z | Duplication and reordering, but losing a message needs a Lose action. | misc=loss-needs-action
feedback: x | Reordering comes from the set itself (08-01): with two top-ups in flight, either may be credited first. Loss comes from the ledger never taking a message, which every spec allows.
feedback: z | A message that stays in the set and is never taken is, to the app and to the ledger, a lost message. REASON says when that is enough.
```

## LAB

There is no lab for this lesson; the trace is short enough to read in the terminal.

```sh
./tla check chapters/08-messages/specs/DepositLink.cfg
```

:::expected 08-messages/specs/DepositLink

:::reveal a
`NoDoubleCredit` is violated in a trace of {{fact 08-messages/specs/DepositLink trace_states}} states: the app sends the top-up, and the ledger credits it twice. Between the two credits, `msgs` does not change. The message was never taken out, so it was still there to be handed over again.
:::

:::reveal b
All three. Duplication: the message stays in the set. Reordering: any message in the set may be taken next. Loss: nothing forces the ledger to take a message, so every behavior in which a top-up sits in the set forever is already a behavior of the spec.
:::

## REASON

If you picked "no violation", you expected the network to misbehave only where the spec says so. A spec works the other way round. It lists what is *allowed*, and anything it does not forbid can happen. `Credit` does not take the message out of `msgs`, so the spec does not forbid taking it again. That is a duplicate.

This is how real networks look from the receiving end. A sender that hears nothing resends. A broker that crashes before recording a delivery redelivers. A load balancer retries on another node. The receiver cannot tell any of these from "the network sent it twice", so one model covers them all: the message stays available.

Now loss. You might expect to need an action like this one, from `specs/LossyFairLink.tla`, which the end of this lesson uses:

```tla src=chapters/08-messages/specs/LossyFairLink.tla
Lose ==
    /\ "hello" \in msgs
    /\ msgs' = msgs \ {"hello"}
    /\ UNCHANGED << sent, got >>
```

:::fold Write something before opening: take any behavior in which a Lose step removes a message. Is there a behavior without Lose that looks the same to the sender and the receiver?
Yes. Delete the `Lose` step and leave the message in the set. Every later step is still allowed, as long as no step of the sender or the receiver needs a message to be *absent*. None of the steps that change the sender's or the receiver's variables does; `Finished`, which waits for an empty network in some specs, only repeats the state. A timeout, where a spec needs one, is a step that may happen at any moment, not a test for an empty inbox. In every state, the sender's and the receiver's variables have the same values as before. Only `msgs` differs: it holds one extra message that nobody ever takes.
:::

:::math src=chapters/08-messages/specs/DepositLink.tla
Provided no action of the sender or the receiver tests that a message is absent, an invariant that mentions only the endpoints' variables has the same truth value in matching states. So if it fails in a behavior with loss, it fails at the same point in the matching behavior without loss. For every safety property that mentions only the endpoints' variables, a lost message is a message that is never taken. A spec with a set network already contains all of them.
:::

Adding `Lose` only adds states in which `msgs` is smaller. That matters for a requirement that mentions `msgs`. `FinalIsLatest` in 08-01 speaks only once every version is pushed and nothing is in flight. With an explicit `Lose`, the fixed replica can apply version 1, lose version 2, and end on version 1 with the network empty. Without `Lose`, version 2 stays in the set and the requirement never speaks. A requirement guarded by "nothing in flight" needs an explicit `Lose` to be tested against loss.

There is one place where this stops being true, and chapter 10 lives there. The question "must the message *eventually* arrive?" is not an invariant. Without any assumption, the answer is no, because the message may sit in the set forever. Chapter 10 adds *fairness*. Its simplest form, weak fairness, assumes that an action which stays enabled from some point on eventually takes a step. Under weak fairness on delivering *each* message (`\A m : WF_vars(Deliver(m))`), a message that stays in the set must eventually be taken, and loss is no longer free. Fairness on "some delivery" is not enough when delivered messages stay in the set or new ones keep arriving: some delivery is then always possible, so one message can wait forever while others are taken.

:::math src=chapters/08-messages/specs/LossyFairLink.tla
Three runs of one message over a set network, each checking `Arrives` ("the message eventually arrives"); a verdict of "property" means TLC found a behavior that breaks it. Without fairness, the verdict is {{fact 08-messages/specs/FairLink.unfair.live verdict}}: the message may sit in the set forever, which is free loss. With weak fairness on sending it and on delivering it (there is only one message, so that is fairness per message), it is {{fact 08-messages/specs/FairLink.live verdict}}: a message that stays deliverable must be delivered. With fairness and an explicit `Lose` action, it is {{fact 08-messages/specs/LossyFairLink.live verdict}} again. Once fairness forbids free loss, a lossy network needs an explicit `Lose`.
:::

You do not need fairness yet. You need the warning: when you add fairness in chapter 10, check that you have not quietly made your network reliable.

:::fold Write something before opening: TLC stopped after a few steps. But credits can grow forever, so the model is infinite. What would a passing run of this spec look like?
It would not finish. TLC explores level by level; in an infinite graph there is always another level. TLC found this violation at depth {{fact 08-messages/specs/DepositLink depth}}, and stopping there is why it finished. The Core exercise makes the ledger idempotent, and the model becomes finite as a side effect: each `credits[d]` stops at one.
:::

:::fold Write something before opening: the app sent the top-up once, and the ledger credited it twice. Whose bug is it: the network's, the app's or the ledger's?
The ledger's. The network did nothing a real network does not do, and the app did nothing wrong. Duplicates are part of the environment, like rain for a roofer: you do not file a bug against the weather. The receiver is the only party that sees every copy, so it is the only place where "this one again" can be recognised. That is the Core exercise, and 08-05 builds the same idea into a payment API.
:::

When should a receive step take its message out of the set, then? When something in the real system makes a second delivery impossible, and you can name it. "We use TCP" is not enough on its own: TCP stops duplicate packets inside one connection, but a client that reconnects and resends, or a server that crashes after receiving and before acting, produces a second delivery that TCP never sees.

So the set network gives you three faults for the price of one variable. Removal on receive is the one switch you control: take the message out, and you have said "this channel never duplicates".

:::did-not-show
One top-up (`N = 1`), so nothing here shows reordering between two top-ups. No acknowledgements, retries or ledger crashes: each would add behaviors, and none can remove the double credit. Loss is free only for invariants about the endpoints. Whether a top-up is eventually credited is a liveness question this lesson does not check, and without fairness its answer is no.
:::

## IN YOUR EDITOR

The spec is `chapters/08-messages/specs/DepositLink.tla`; the fairness demonstration is `FairLink.tla` and `LossyFairLink.tla` in the same folder. Check this lesson's exercises with:

```sh
./tla check 08-02
```

That command also runs every spec cfg this page mentions, including the three fairness runs. Those use `PROPERTY` and `<>` (read "eventually"), which chapter 09 introduces; read only their verdicts for now. The one this lesson starts from:

{{output 08-messages/specs/DepositLink}}

## PRACTICE

**Warm-up.** A ledger whose network hands over each top-up once and then forgets it. Make it honest: leave the message in the set, and watch the requirement fail.

**Core.** Keep the honest network and make the ledger credit each top-up once, however often it arrives.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 08-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "08-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 08-02-a
q: In a spec whose network is a set, how do you allow duplicate delivery?
a: Leave the message in the set when it is received. Nothing then forbids receiving it again.
```

```card
id: 08-02-b
q: Why does adding an explicit Lose action never make an invariant about the sender and receiver fail?
a: Any behavior with a lost message matches one where the message stays in the set and is never taken, with the same endpoint states. Loss matters for a property that mentions the network, and once fairness says messages must arrive.
```
