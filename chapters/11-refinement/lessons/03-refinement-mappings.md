---
id: 11-03
title: Refinement mappings
minutes: 44
track: core
lab: none
recall: [11-02-a, 08-04-a, 05-02-a]
skills: [abstraction, intent]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 11-02 on which steps must match the abstract spec, one from chapter 08 on the alternating bit protocol, and one from chapter 05 on counting the functions in `[S -> T]`: each gives a value to every element of `S`, and the Warm-up's mapping must too. Chapter 08's protocol is back, and this time you get to say what it is for.

## COMMIT

Chapter 08's alternating bit protocol sends messages over channels that lose them. Its promise was always "the receiver gets every message once, in order". `specs/ReliableChannel.tla` states that promise as an intent with three variables: `sent`, the messages handed over; `q`, those not yet delivered; `out`, those delivered. `specs/AlternatingBit.tla` has `sent` and `out` too, but no queue. It has a sender that is `busy` waiting for an ack, the sender's bit `sbit`, the receiver's expected bit `rbit`, and two lossy channels.

```commit
id: a
kind: choice
prompt: To check that AlternatingBit implements ReliableChannel, the mapping must give q a value in every state of the protocol. Which works?
choice: x | q <- << >>: the protocol keeps no queue, so the abstract queue is empty. | misc=refinement-mapping-wrong
choice: y | q <- the messages in the data channel: that is what is in transit. | misc=refinement-mapping-wrong
choice: z | q <- the sender's current message while the sender waits and the receiver still expects its bit; otherwise << >>. | correct
choice: w | None: ReliableChannel has a variable the protocol lacks, so no refinement check is possible. | misc=refinement-is-renaming
feedback: x | Then the sender takes a message, sent grows, and the abstract queue stays empty. ReliableChannel's Send grows sent and q together, so that step has no abstract explanation.
feedback: y | Follow the first step, Accept. sent grows, but nothing has been sent on the data channel yet, so the shadow q stays empty, and ReliableChannel's Send grows sent and q together. specs/InFlightABP.cfg runs this mapping.
feedback: w | A mapping is any expression over the protocol's variables, not a variable with the same name. The protocol has no variable called q, but its state still determines which message is in transit.
```

```commit
id: b
kind: choice
prompt: The refinement check MCAlternatingBit.cfg explores the protocol and checks ReliableChannel's spec as a property. Compared with AlternatingBit.cfg alone, how many distinct states does it report?
choice: x | More: TLC also has to explore ReliableChannel's states. | misc=refinement-multiplies-states
choice: y | The same number. | correct
choice: z | Fewer: the abstract spec rules some protocol states out. | misc=refinement-multiplies-states
feedback: x | ReliableChannel contributes no variables of its own here. Every one of its variables is replaced by an expression over the protocol's state, so there is nothing extra to explore.
feedback: z | A property does not prune the search; it is checked on what the search finds. If the abstract spec ruled a reachable state out, you would see a violation, not a smaller count.
```

## LAB

```sh
./tla check chapters/11-refinement/specs/AlternatingBit.cfg
./tla check chapters/11-refinement/specs/MCAlternatingBit.cfg
```

:::expected 11-refinement/specs/MCAlternatingBit

:::reveal a
The working mapping is z. It is `Pending` in `specs/MCAlternatingBit.tla`, and TLC finds no violation of `ChanInit` or `ChanStep`, with the witness `ShadowDone` reached. Mapping y fails at once: `specs/InFlightABP.cfg` reports `ChanStep` violated after a trace of {{fact 11-refinement/specs/InFlightABP trace_states}} states.
:::

:::reveal b
The same: {{fact 11-refinement/specs/AlternatingBit distinct}} distinct states alone, {{fact 11-refinement/specs/MCAlternatingBit distinct}} in the refinement check.
:::

## REASON

If you picked "none", you read refinement as renaming: look for the abstract spec's variables inside the implementation and match them up. That works for `AtomicKV`, whose store happens to live in one variable of `ReplicatedKV`. In general, a mapping gives each abstract variable an *expression* over the implementation's variables, whatever the implementation stores and however it stores it. Here is the one that works:

```tla
Pending == IF busy /\ rbit = sbit THEN << Input[sent] >> ELSE << >>

Chan == INSTANCE ReliableChannel WITH q <- Pending
```

`sent` and `out` are not mentioned, because `AlternatingBit` has variables with those names, and `INSTANCE` substitutes same-named variables for you. Only `q` needs a formula. How do you find one? Ask, for each kind of protocol state, which messages a perfect channel would be holding.

:::fold Write something before opening: the sender is not busy. Which messages are in transit?
None. The sender is idle only before the first message or after an ack for the last one it took, and an ack means the receiver already delivered it. So `q` is empty.
:::

:::fold Write something before opening: the sender is busy and rbit = sbit. Has the receiver delivered the current message?
No. The receiver flips `rbit` when it delivers. While its expected bit still equals the bit the sender attaches, the current message, `Input[sent]`, has been handed over and not delivered: exactly one message in transit. Once the receiver delivers and flips, `rbit # sbit`, and `q` is empty again, although the sender still waits for its ack.
:::

Laid out as the table this lesson recommends, the cases are:

| Protocol state | Has the receiver delivered `Input[sent]`? | `q` |
|---|---|---|
| sender idle | yes, or nothing taken yet | `<< >>` |
| sender busy, `rbit = sbit` | no | `<< Input[sent] >>` |
| sender busy, `rbit # sbit` | yes | `<< >>` |

Each row is one branch of the `IF`. If two rows had needed different values while looking the same in the protocol's variables, there would be no `IF` to write. Those cases give `Pending`. Now check the steps against the intent. `Accept` takes the next message: `sent` grows and `Pending` becomes that message, which is ReliableChannel's `Send`. A delivering `RcvData` appends to `out` and flips `rbit`, so `Pending` empties, which is `Deliver`. Every resend, every loss, every stale ack leaves `sent`, `q` and `out` unchanged: stuttering steps of the channel. The protocol's whole machinery is invisible from above, which is what "reliable channel" means.

One convenience deserves a warning. `INSTANCE` fills in every abstract variable you do not mention with the implementation's variable of the same name. Here `sent` means the same thing in both modules, so that is right. If the protocol had used `out` for "messages handed to the network", the default would have mapped the wrong thing without a word, and the check might still pass. Read the abstract module's variable list and say, for each one, where its value comes from. "Same name" is a mapping too, and it deserves the same scrutiny as the one you wrote.

Notice also which way the check runs. It says every behavior of the protocol, seen through `Pending`, is a behavior of a perfect channel. It does not say every behavior of a perfect channel can happen in the protocol. A protocol that delivered nothing at all would pass the safety part too. That is the job of the shadow witness, and, in lesson 11-05, of liveness.

:::math src=chapters/11-refinement/specs/MCAlternatingBit.tla
A refinement mapping substitutes an expression over the implementation's variables for each abstract variable, and refinement is the implication `Spec => Chan!Spec` under that substitution. The expressions may be anything a state determines. When no expression works, because the implementation's state no longer holds what the abstract needs, you add auxiliary variables (lesson 11-05). And the implication covers fairness only if you check fairness too; it does not come along by itself.
:::

:::lying
`specs/LoggedRelay.tla` is a channel through one relay. `specs/MCLoggedRelay.cfg` checks it against `ReliableChannel` with a mapping written only for `q`, and lets `INSTANCE` fill in `sent` and `out` by name. TLC finds no violation of `ChanInit` or `ChanStep`, every action fires, and the shadow witness `ShadowDone` is reached. TLC passed. Is the mapping right?
:::

```sh
./tla check chapters/11-refinement/specs/MCLoggedRelay.cfg
```

:::fold Write something before opening: what does the protocol's out mean, and what does ReliableChannel's out mean?
Read the protocol's variable list. Its `out` is the relay's log of what it forwarded; what the receiver delivered is `got`. `INSTANCE` matched the names and never asked what they mean, so the check judged the relay and never looked at the receiver. `specs/MCLoggedRelay.got.cfg` writes the mapping the intent means, `out <- got`, with `q` covering both slots, and TLC reports `GotStep` violated after a trace of {{fact 11-refinement/specs/MCLoggedRelay.got trace_states}} states: the receiver puts each new message in front of the old ones. The default read the wrong variable, and TLC prints no warning for it.
:::

The second COMMIT has a quieter surprise: the refinement check reports exactly as many distinct states as the protocol alone, although you added a second specification. TLC is not skipping `ReliableChannel`. In this check `ReliableChannel` has no state of its own: each of its variables is an expression over the protocol's state. TLC explores the protocol exactly as before, and at each step it evaluates `Chan!Next` on the old and new shadow. Checking a refinement costs time per step, not extra states. The abstract spec is a judge that sits beside the search, not a second search.

:::fold Write something before opening: why does mapping y, "the messages in the data channel", fail at the very first step?
The first step is `Accept`: the sender takes message `a`, so `sent` becomes 1 in both views. Nothing has been sent yet, so the data channel is empty and the shadow `q` stays empty. ReliableChannel's `Send` adds to `sent` and to `q` in the same step, and no other abstract step changes `sent` alone. The data channel is the wrong variable: it holds copies of packets, while `q` holds messages.
:::

:::tlc src=chapters/11-refinement/specs/InFlightABP.cfg
When a refinement fails, TLC prints a trace of the implementation, not of the abstract spec, and names the property that failed. To read it, compute the shadow in each state. The last step is the first one whose shadow change is neither an abstract action nor a stutter.
:::

:::did-not-show
The check used three messages and channels that hold two each. It covered loss, resends and stale acks, but not the network itself duplicating, reordering or corrupting a packet. It checked safety only: that nothing is skipped, duplicated or reordered in what is delivered. It did not check that a message is ever delivered. That needs fairness, in lesson 11-05.
:::

## IN YOUR EDITOR

The protocol, the intent and the check are in `chapters/11-refinement/specs/`. Check this lesson's exercises with:

```sh
./tla check 11-03
```

The refinement check, with its shadow witness:

{{output 11-refinement/specs/MCAlternatingBit}}

To find a mapping for your own system, make a table. One row per kind of implementation state, one column per abstract variable, and in each cell the abstract value a perfect implementation would show. Then write the cells as one `IF ... THEN ... ELSE` or `CASE` expression. If two rows that look identical in the implementation need different abstract values, no expression exists, and you have met lesson 11-05.

Keep the table, as a comment above the mapping. The next person to read the check needs it more than you did, and a reviewer can argue with a table far more easily than with a nested `IF`.

## PRACTICE

**Warm-up.** Two shard servers each hold half the keys. Glue them into one `AtomicKV`.

**Core.** A channel built from two one-slot hops. Write `Pending`, the abstract queue, in the right order.

**Stretch.** The TaskBoard has a status per task and a log, but no queue. Write the queue's intent, the mapping and the cfg yourself.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 11-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "11-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 11-03-a
q: The implementation has no variable that matches an abstract variable. Is refinement still possible?
a: Yes. A refinement mapping gives each abstract variable an expression over the implementation's variables, such as "the current message while the receiver has not delivered it, else empty". It is substitution, not renaming.
```

```card
id: 11-03-b
q: Why does a refinement check report the same distinct count as the implementation alone?
a: The abstract spec has no state of its own in the check: every abstract variable is an expression over the implementation's state. TLC explores the implementation and evaluates the abstract step relation on each step.
```
