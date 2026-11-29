---
id: 08-05
title: Idempotent retries
minutes: 44
track: essentials
lab: none
recall: [08-04-a, 08-02-a, 06-03-b]
skills: [hostile-env, intent]
milestone: 3
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 08-04 on what one bit can and cannot tell apart, one from 08-02 on how a set network duplicates, and one from 06-03 on how big a step should be. That last one decides what today's pass is worth.

## COMMIT

A checkout pays for orders through a payment API. Requests and replies travel over set networks, so either can arrive twice or never. A client that has no reply sends the request again. Every request carries an *idempotency key*, and the server charges at most once per key: a request with a key it has seen gets the old reply and no new charge.

In `specs/NaiveRetry.tla` the client makes the key inside its retry loop:

```tla
Key(o, t) == << o, t >>
```

so try `t` for order `o` gets the key `<< o, t >>`. The requirement is `NoDoubleCharge`: no order is charged twice. Each order may be tried twice (`MaxTries = 2`).

```commit
id: a
kind: choice
prompt: TLC checks NoDoubleCharge on NaiveRetry. What will it report?
choice: x | No violation: the server never charges the same key twice. | misc=retry-is-new-request
choice: y | A violation: one order, two tries, two keys, two charges. | correct
choice: z | A violation, but only when the network duplicates a request. | misc=faults-need-actions
feedback: x | True, and beside the point. The server deduplicates keys, and the client gave the retry a new key. To the server, the retry is a different payment.
feedback: z | No duplicate is needed. The client's own retry is the second request. A network copy and a retry look the same to the server; here they do not even have the same key.
```

`specs/PaymentRetry.tla` is the same spec with `Key(o, t) == o`: one key per order, reused on every try.

```commit
id: b
kind: choice
prompt: In PaymentRetry, the client retries order o1. Its new request record is exactly the old one. What does the retry step change?
choice: x | requests now holds two copies of the record. | misc=set-holds-copies
choice: y | Only tries: the record is already in requests. | correct
choice: z | Nothing at all, so TLC treats the retry as a stuttering step. | misc=state-is-one-variable
feedback: x | requests is a set. Adding an element it already holds leaves it as it was (08-03).
feedback: z | tries[o1] goes up by one, so the step changes a variable and is not stuttering. Only the network stays the same.
```

## LAB

There is no lab for this lesson. Run both specs:

```sh
./tla check chapters/08-messages/specs/NaiveRetry.cfg
./tla check chapters/08-messages/specs/PaymentRetry.cfg
```

:::expected 08-messages/specs/NaiveRetry

:::reveal a
`NoDoubleCharge` is violated in a trace of {{fact 08-messages/specs/NaiveRetry trace_states}} states. One order is requested twice, once per try, each request with its own key, and the server charges each key once. The deduplication worked exactly as written, and the customer pays twice.
:::

:::reveal b
Only `tries` changes. The retry sends the record `[order |-> o1, key |-> o1]` again, and `requests` already holds it. With one key per order, a retry and a network duplicate are the same thing, and the server's rule, one charge per key, covers both. `PaymentRetry` passes, with {{fact 08-messages/specs/PaymentRetry distinct}} distinct states.
:::

## REASON

If you picked "no violation", you checked the server's rule and found it sound. It is sound. The bug is in what the key identifies. An operation is *idempotent* when doing it twice has the same effect as doing it once. "Charge for key k" is idempotent. "Charge for this attempt" is not, because every attempt is new. The key has to name the thing that must happen once: the payment, not the try.

Why does this matter so much on a network? Because the client can never know whether its request arrived. No reply means one of two things. Either the request was lost or is still in flight, and nothing was charged; or the reply was lost or is still in flight, and the charge happened. The client cannot tell which. Its only safe move is to ask again in a way the server can recognise as the same question, and even that is safe only if the server keeps the key long enough and records it in the same step as the work (the three questions below).

:::fold Write something before opening: the client could avoid retrying altogether. Why is that not a fix?
Then a lost request means an order never paid for, and the client cannot tell that case from a lost reply. Every retry policy picks a side: retry and risk a duplicate, or don't and risk a loss. "At least once" plus an idempotent receiver is how you get the effect of "once" from a network that offers neither. Notice the wording: the effect is once. The messages are not.
:::

:::math src=chapters/08-messages/specs/PaymentRetry.tla
TLC found no violation of `NoDoubleCharge` or `PaidMeansCharged` (the client never believes an order is paid that was never charged) in the model with two orders and `MaxTries = 2`, where every action fires and the witness `PaidAfterRetry`, an order paid after a retry, is reached. The cfg uses two orders so that "one charge per key" cannot be confused with "one charge in total": with a single order, the two rules allow the same behaviors.
:::

The same shape is everywhere. Look at the running system. In `specs/TaskBoard.tla` a worker asks the board for a task by sending a claim, and claims, like everything on a set network, can arrive twice. "Give me a task" is not idempotent: a board that answers every claim with a fresh task gives one worker two tasks, and the worker only ever works on one. The other task is assigned and abandoned. The fix has to make the claim idempotent.

:::fold Write something before opening: what does the board already know that would let a second copy of the same claim change nothing? And who answers the copy?
The board records who holds which task, so it can tell a worker that already holds one from a worker that holds none. A copy of a claim from the first kind needs no new task, and no new grant either: the grant for the first copy is still in the network, and the network may hand it over as often as it likes. The Core exercise has you write that rule as a guard.
:::

With the rule in place, TLC finds no violation of `OneHolder` or `NoOrphan` in {{fact 08-messages/specs/TaskBoard distinct}} distinct states.

:::fold Write something before opening: in PaymentRetry the server charges and records the key in one step. What does that hide?
A real server does two things: call the card network, then write the key to its database. If it crashes between them, the key is not recorded, and the retry charges again. The spec made those two things one atomic step (chapter 06), so TLC could not see that window. To find it, split `Charge` into two actions and add a crash; you would then need a transaction, or to store the key before charging. A spec only checks the atomicity you wrote down.
:::

The TaskBoard model is small on purpose: each worker takes one task and never asks again. A worker that finishes and claims a second task would send a claim equal to its first one, and the set would merge them. Then the claim needs an ID too, chosen once per claim and reused on every retry of it. That is the payment key again, under another name.

Three questions decide whether a retry is safe. Does every request carry a key that names the operation, not the attempt? Does the server remember keys for at least as long as a retry can arrive? Is "check the key, do the work, record the key" atomic in the real code? The spec assumes the first, and TLC checked what follows from it. The other two are on you, and so is making sure the real client matches the spec.

The client does not have to be a person or a browser. An agent that calls a tool, times out and calls it again is this client exactly: its retry is a second request, and the tool cannot tell it from a network copy. If the tool charges, books, sends or deletes, each operation the agent means once needs its own key, chosen before the first call and reused on every retry. A key chosen per call is `NaiveRetry` with a model in the loop.

:::did-not-show
Two orders, at most two tries each. Keys are remembered forever: no expiry, no eviction, no restart that forgets them. Charging and recording the key are one atomic step. No declines, partial failures or refunds. Liveness is unchecked: nothing here says that a payment eventually succeeds, which needs fairness on the network and on retrying.
:::

## IN YOUR EDITOR

The specs are `chapters/08-messages/specs/NaiveRetry.tla`, `PaymentRetry.tla` and `TaskBoard.tla`. Check this lesson's exercises with:

```sh
./tla check 08-05
```

The idempotent version prints:

{{output 08-messages/specs/PaymentRetry}}

## PRACTICE

**Warm-up.** Give each payment one key for all its tries.

**Core.** Make the TaskBoard's claims idempotent, so that a claim that arrives twice cannot hand one worker two tasks.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 08-05, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "08-05 check your explanation" in `HINTS.md`.

## YOUR SYSTEM

Milestone 3: the network. Your system's messages, and what the network may do to them.

Keep this work in `my-system/`, which Git ignores, and in a private repository. Strip names and identifiers before you share any of it, and do not paste proprietary designs or customer data into third-party AI tools without your organisation's approval.

1. List the messages your system sends between components: requests, replies, events, acknowledgements. For each, write who sends it and who acts on it.
2. For each channel, choose a set, a bag or a queue, and write one sentence on why. A queue needs a named mechanism that keeps order (one connection, one partition). If you cannot name one, use a set.
3. Write one action that sends and one that receives, with the receiver leaving the message in the network. If you take it out, write down the mechanism that stops this channel from ever delivering twice.
4. Write one invariant that must hold however often and in whatever order messages arrive, and check it. Then remove your deduplication on purpose and confirm that TLC catches it.
5. If an agent or an automation calls one of your APIs, list its retries as a channel too, and say which key, if any, makes a retry harmless.

Tick milestone 3 in `my-system/MILESTONES.md` when the check passes with a witness that needs a duplicate or a reordering.

## CARDS

```card
id: 08-05-a
q: Why must an idempotency key be chosen once per operation rather than once per attempt?
a: The server deduplicates by key. A key per attempt makes every retry look like a new operation, so it is performed again.
```

```card
id: 08-05-b
q: The client sent a request and heard nothing back. What can it conclude?
a: Nothing about the server: the request or the reply may have been lost or may still be in flight. A retry is safe only if the server recognises it as the same request, keeps its key for as long as a retry can arrive, and records the key in the same atomic step as the work.
```
