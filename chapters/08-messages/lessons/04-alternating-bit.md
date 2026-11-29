---
id: 08-04
title: Alternating bit
minutes: 45
track: core
lab: trace-theater
lab_model: 08-messages/specs/AlternatingBitOverSet
recall: [08-03-a, 08-02-b, 03-02-b]
skills: [hostile-env, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 08-03 on what a set does to equal messages, one from 08-02 on why loss is free, and one from 03-02 on why traces are shortest. The last one decides how you read today's trace.

## COMMIT

You want to send messages 1, 2, 3, ... over a channel that loses and duplicates. The classic answer is *stop-and-wait*: send message k, resend it until an acknowledgement (ack) comes back, then move on. Resending creates copies, so the receiver must tell a new message from a copy of the last one. The *alternating bit* protocol tags each message with one bit, 0 or 1, flipped for every new message. The receiver delivers a message only if its bit is the one it expects next, then expects the other bit. It acks the bit it saw either way.

`specs/AlternatingBit.tla` runs this over two queues that keep order but lose and duplicate in place (a copy sits right behind its original). TLC finds no violation of `InOrder` (the application gets 1, 2, 3, ... with nothing skipped or repeated) in {{fact 08-messages/specs/AlternatingBit distinct}} distinct states with `N = 3`. `specs/AlternatingBitOverSet.tla` changes one thing: both networks are sets, as in 08-01 and 08-02.

```commit
id: a
kind: choice
prompt: TLC checks InOrder on AlternatingBitOverSet with N = 2: same sender, same receiver, set networks. What will it report?
choice: x | No violation: the bit already handles lost and duplicated messages. | misc=assumes-fifo
choice: y | A violation: the receiver delivers an old message a second time. | correct
choice: z | No violation, because N = 2 is too small for the bit to come back to 0. | misc=model-too-small
feedback: x | Over a queue, the only copies that can arrive are of the current message or the one before it, and the bit tells those two apart. Over a set, a copy of any earlier message can arrive at any time. A bit cannot tell message 3 from message 1, or a stale copy of message 1 from new data.
feedback: z | The receiver's expected bit goes 0, 1, 0 as it delivers messages 1 and 2. After message 2, it expects 0 again, and a copy of message 1, with bit 0, is still in the set.
```

```commit
id: b
kind: number
prompt: How many steps (not states) does TLC's trace take?
answer: {{fact 08-messages/specs/AlternatingBitOverSet trace_steps}}
band: exact | Right. Message 1 makes a full round trip, message 2 is sent and delivered, and then the stale copy of message 1 arrives.
band: close | Within 10 %. Count one step per send, per receive, and per ack the sender takes.
band: low | Under half. The bad delivery needs the receiver to expect bit 0 again, which needs messages 1 and 2 delivered first. | misc=invariant-timing
band: high | More than double. TLC prints a shortest trace. No retransmission is needed: the set keeps every message ever sent. | misc=counts-paths-not-states
band: other | If you said one more than TLC's count, you counted states. Otherwise, write the run as moves: what must happen before the receiver expects bit 0 for the second time? | misc=states-vs-steps
```

## LAB

:::lab trace-theater model=08-messages/specs/AlternatingBitOverSet caption="What you're looking at: TLC's trace for InOrder over set networks. Focus on dataNet and rbit: which message does the last Receive take, and which bit does the receiver expect?"
:::

Before the last card, say what `delivered` should become. Then look at what the receiver delivers, and find where that message entered the network.

Or in the terminal:

```sh
./tla check chapters/08-messages/specs/AlternatingBitOverSet.cfg
```

:::expected 08-messages/specs/AlternatingBitOverSet

:::reveal a
`InOrder` is violated: `delivered` ends as `<<1, 2, 1>>`. Message 1 was sent with bit 0 and delivered; message 2 was sent with bit 1 and delivered. The receiver then expects bit 0 again. The set still holds `<<1, 0>>`, the very first message, and the receiver takes it as new data.
:::

:::reveal b
The trace has {{fact 08-messages/specs/AlternatingBitOverSet trace_steps}} steps and {{fact 08-messages/specs/AlternatingBitOverSet trace_states}} states. The last step takes a message that has been in the set since the first step.
:::

## REASON

If you picked "no violation", you knew what the alternating bit is for: it survives loss and duplication. That is true. It survives them *in order*. Here is the argument the protocol rests on, so you can see where order enters.

Over a queue that keeps order, think about what can be in the data channel while the sender is on message k. The sender sends message k only after an ack for message k − 1, and the receiver acks k − 1 only after it delivered k − 1. So the channel holds copies of message k, and possibly older copies of k − 1 queued in front of them. Nothing older: everything before k − 1 left the queue ahead of those copies. Two candidates, two bits.

The same argument applies to the ack channel. Over a queue, the sender only ever sees acks for k − 1 and k, so a stale ack cannot move it on. The protocol needs both channels to keep order, not only the data channel.

:::fold Write something before opening: where exactly does the argument above use the fact that the channel keeps order?
In "nothing older". In a queue, a copy of message k − 2 was in front of every copy of k − 1, so it was received or lost before the receiver saw k − 1. In a set, nothing is in front of anything. A copy of message 1 can wait while messages 2, 3 and 4 go through, then arrive when its bit happens to match.
:::

:::math src=chapters/08-messages/specs/AlternatingBit.tla
The alternating bit is correct for channels that may lose, and duplicate in place, but keep order. TLC found no violation of `InOrder` or `NoSkip` in the model with `N = 3` and `Cap = 2`, a model in which message 3 carries the same bit as message 1, and in which every lose and duplicate action fires. Over set networks the same sender and receiver fail with `N = 2`. The protocol has not changed; the environment has.
:::

Here is the trace over sets:

{{trace 08-messages/specs/AlternatingBitOverSet}}

Notice the last step. `ackNet` does not change, because 0 is already in it, and `dataNet` does not change, because nothing is ever removed. Only `delivered` and `rbit` move. One step, and the application holds message 1 twice.

What would fix it? The receiver needs to tell message 1 from message 3, which one bit cannot do.

:::fold Write something before opening: every message already carries its number. What should the receiver compare that number with? And what should travel back to the sender, so that a stale ack cannot fool it?
Something that never repeats. The receiver knows how much it has delivered, so it knows which number it needs next, and anything else is an old copy. The sender has the same problem in the other direction: an ack that carries only a bit can be a stale one. The Core exercise has you write both halves, and its hints say what happens if you repair only one.
:::

Numbers work over sets, and they cost a counter instead of a bit, which on a real wire means more header bytes and a counter that must not wrap while old copies can still arrive.

:::fold Write something before opening: the queue model has Cap = 2. Is a queue that holds at most two items an honest model of a network?
It is a bound, and every bound is a choice you must defend. With `Cap = 2`, a resend or a duplicate can sit behind the original, which is the situation the bit exists for. A larger `Cap` would let more copies pile up. In a queue they are all copies of the current or the previous message, so the argument above says nothing new can go wrong; TLC checked only `Cap = 2`. If a real network can delay a packet arbitrarily, that is reordering, and the right model is the set.
:::

:::fold Write something before opening: in the Warm-up's broken sender, message 2 goes out with the old bit, and the sender moves on without it being delivered. Which invariant notices, InOrder or NoSkip, and why not the other?
`NoSkip`. The receiver takes message 2 for a copy of message 1 and drops it, so `delivered` stays `<<1>>`, which is still in order: `InOrder` is happy. What went wrong is on the other side: the sender believes message 2 got through and moves to message 3. Only an invariant that relates the sender's progress to the receiver's notices. A protocol needs a property for each side's beliefs, not only for the output.
:::

The alternating bit was designed for links where order was physical: a wire, a radio channel, a serial line. On such links it is correct and cheap. Over IP with retries across connections, assume it is not.

The numbered version is the ancestor of what you use every day. TCP numbers every byte, and its receiver hands bytes to the application only in order, holding back early arrivals until the gap is filled, so it survives reordering inside the network. It also sends many segments before waiting for acknowledgements, which is why its numbers are large. The idea is the one you write in the Core exercise: when copies can arrive late, a tag must be able to tell any old message from new data, and one bit can only tell two apart.

:::did-not-show
`N = 3` and `Cap = 2` for the queue version, `N = 2` for the set version. Safety only: nothing here checks that every message is eventually delivered, which needs fairness on resending and is chapter 10's business. No timers: resending may happen at any moment. No corruption: a damaged message is assumed to be detected and dropped, which is loss.
:::

## IN YOUR EDITOR

The specs are `chapters/08-messages/specs/AlternatingBit.tla` and `AlternatingBitOverSet.tla`; they differ in the two network variables and the actions that use them. Check this lesson's exercises with:

```sh
./tla check 08-04
```

The queue version prints:

{{output 08-messages/specs/AlternatingBit}}

## PRACTICE

**Warm-up.** The sender moves on to the next message but forgets to flip its bit. Complete the step, and read the trace of what the broken version does first.

**Core.** Repair the protocol over set networks by tagging messages and acks with numbers instead of trusting the bit.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 08-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "08-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 08-04-a
q: Why is one bit enough for stop-and-wait over a channel that keeps order, but not over one that reorders?
a: When both the data and the ack channels keep order, only copies of the current and the previous message, and acks for them, can arrive, and the bit tells those two apart. With reordering, a copy of any older message or ack can arrive, and a bit cannot tell it from a new one.
```

```card
id: 08-04-b
q: Over a network that reorders, what does stop-and-wait need instead of an alternating bit?
a: A sequence number on each message and each ack, compared with the next number the receiver expects and the number the sender is on.
```
