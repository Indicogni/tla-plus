---
id: 16-03
title: At-most-once side effects
minutes: 45
track: core
lab: state-graph
lab_model: 16-specifying-agentic-systems/specs/ToolEffects
recall: [16-02-a, 08-02-a, 14-04-a]
skills: [hostile-env, intent, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 16-02 on models too small for their bug, one from 08-02 on what a lossy network allows, and one from 14-04 on what traces cannot see. Today the network is honest, nothing is lost, and the agent still charges a card twice.

## COMMIT

The chapter's opening question, in the owner's words: **no payment tool runs twice for one user intent.** `specs/ToolEffects.tla` is one intent carried out by an agent through a payment service. The agent sends a charge request with an *idempotency key*, a value the service uses to recognise a repeat. The service ignores a key it has already processed. A call can time out while its request is still on the wire, and then the agent may retry, up to `MaxAttempts = 2` sends in all. The requirement is `AtMostOnce == charges <= 1`.

Four constants say what the harness does and what the world does: where the agent keeps its key (`KeyStore`), whether the agent can crash (`AgentCrashes`), whether the service deduplicates (`ServiceDedupes`), and `MaxAttempts`.

The naive loop, `ToolEffects.naive.cfg`, makes a new key for every send. The service deduplicates, and the agent cannot crash.

```commit
id: a
kind: choice
prompt: The naive loop retries after a timeout with a new key. Can TLC find a run that charges twice?
choice: x | Yes: the first request can still be charged after the agent has given up on it. | correct
choice: y | No: a timeout means the first request failed, so only the retry charges. | misc=timeout-means-failed
choice: z | No: the agent waits for the first reply before it sends again. | misc=assumes-atomic-steps
feedback: y | A timeout is the agent's opinion about time. It says the reply has not arrived yet, not that the request did nothing. In this model the first request is still on its way when the agent gives up on it.
feedback: z | That is what the agent would like. Timeout exists so that it does not wait forever, and after a timeout it sends again while the first request may still be in flight.
```

An AI teammate proposes a fix (you will review it in `ai/1-dedupe-in-memory`): keep the key in the agent's memory and reuse it on every retry. `ToolEffects.memory.cfg` checks it with no crash, and passes. `ToolEffects.memorycrash.cfg` lets the agent crash and restart; memory is lost in a crash, and the task record that counts attempts is not.

```commit
id: b
kind: choice
prompt: The key lives in memory, the service deduplicates, and now the agent can crash. What does TLC report?
choice: x | No violation: the agent reuses its key, so the service drops the repeat. | misc=memory-survives-crash
choice: y | No violation: two attempts are too few for a crash to matter. | misc=blames-small-model
choice: z | A violation of AtMostOnce, with one crash between the two sends. | correct
feedback: x | It reuses the key it remembers. After a crash it remembers nothing, so the next send carries a key the service has never seen.
feedback: y | One crash between the two sends is enough. Count the steps: send, the service charges, crash, send with a new key, the service charges again.
```

## LAB

:::lab state-graph model=16-specifying-agentic-systems/specs/ToolEffects caption="What you're looking at: every reachable state of ToolEffects. Switch variants to change the key store, crashes, retries and deduplication; states with a second charge are the bug."
:::

The variants are cfgs of the same module. `base` is the fixed design: the key is written to a durable log before the first send, the agent can crash, the service deduplicates, and the agent may send twice. `naive-crash` and `memory-crash` change only where the key lives, `no-dedupe` only the service, and `no-retry` only the number of sends (`MaxAttempts = 1`). `naive` and `memory` are the commits' worlds, which also turn crashes off. Before you switch, predict whether a state with `charges = 2` will appear.

Or in the terminal. `./tla check 16-03` runs the exercises, then each `ToolEffects` cfg whose result this page quotes; these two are the commits' worlds:

```sh
./tla check chapters/16-specifying-agentic-systems/specs/ToolEffects.naive.cfg
./tla check chapters/16-specifying-agentic-systems/specs/ToolEffects.memorycrash.cfg
```

:::expected 16-specifying-agentic-systems/specs/ToolEffects.memorycrash

:::reveal a
Yes. `AtMostOnce` is violated with a trace of {{fact 16-specifying-agentic-systems/specs/ToolEffects.naive trace_states}} states: the agent sends, times out, sends again with a new key, and the service charges for both keys.
:::

:::reveal b
A violation, again with a trace of {{fact 16-specifying-agentic-systems/specs/ToolEffects.memorycrash trace_states}} states. The crash wipes `memKey`, and the next send mints a key the service has never seen. Without crashes, the same design passed in {{fact 16-specifying-agentic-systems/specs/ToolEffects.memory distinct}} distinct states.
:::

## REASON

If you picked "a timeout means it failed", look at what the agent knows when its timer fires. Its request may have been lost (this model has no loss; see below). It may have been processed, with the reply still travelling back. It may still be in a queue somewhere, not yet processed. The agent cannot tell these apart, and two of the three end in a charge. A retry after a timeout is a second request, and only something the service can recognise makes it the *same* request.

That something is the idempotency key. It turns "charge this card" into "charge this card for intent 7". The service keeps a table of keys it has processed, and a request with a known key changes nothing. Now the property depends on two parties keeping a contract: the agent sends the same key for the same intent, every time; the service honours it.

:::fold Write something before opening: the memory fix keeps its half of the contract until what happens?
Until the agent stops being the same process. A crash and restart produces an agent that has the task but not the key, so it mints a new one, and the contract is broken by the side that promised to keep it. The key has to live wherever the intent lives. Here the task record survives a crash, so the key must survive too.
:::

`ToolEffects.cfg` puts the key in a durable log, and passes with crashes on:

```tla
KeyForSend ==
    CASE KeyStore = "log" /\ logKey # 0    -> logKey
      [] KeyStore = "memory" /\ memKey # 0 -> memKey
      [] OTHER                             -> attempts + 1
```

and `Send` writes the key to the log in the same step that sends it. That atomic step is itself a claim about the code: the log write must be durable *before* the request leaves. Code that sends first and logs afterwards has a crash window the spec does not show.

:::fold Write something before opening: why is MaxAttempts = 2 big enough, and is anything smaller?
One send cannot charge twice: there is only one request. Two sends can, and every failure in this lesson needs exactly two: a retry after a timeout, or a send after a crash. So two is the smallest model in which the bug can exist. A third attempt would add states; whether it adds a new way to fail is a question for TLC, one constant away.
:::

:::fold Write something before opening: the agent could ask the service whether its first request went through before it retries. Does that remove the need for deduplication?
Not on its own. Between the answer "not yet" and the retry, the first request can still arrive and be charged: a check followed by an act, with the world free to move in between. A status query helps the agent decide whether a retry is needed. Only help from the side that performs the effect, such as deduplication by key, makes a retry harmless.
:::

`ServiceDedupes` is not the agent's decision; it belongs to whoever runs the payment service. Writing it as a constant forces the question into the open, and `ToolEffects.nodedupe.cfg` gives the answer: with the fixed design and a service that does not deduplicate, `AtMostOnce` is violated in a trace of {{fact 16-specifying-agentic-systems/specs/ToolEffects.nodedupe trace_states}} states. The key is sent faithfully, and nobody reads it.

:::math src=chapters/16-specifying-agentic-systems/specs/ToolEffects.tla
`AtMostOnce` is a property of the agent *and* the service. A constant such as `ServiceDedupes` is how a spec names an assumption about a part it does not control: each cfg fixes one world, and the verdict holds only in that world. A design whose correctness changes with an environment constant has a dependency, and the constant is where the dependency is written down.
:::

:::did-not-show
The models had one intent, `MaxAttempts = 2`, at most one key per attempt, and no message loss: replies are only slow, never lost. They did not model a crash between writing the log and sending, the service's own crashes, a key table that expires old keys, or two intents that collide on one key. Each cfg checked one choice of the four constants.
:::

:::doesnt-buy
Retrying until a reply arrives, over a network that eventually delivers, gives at-least-once. Never retrying gives at-most-once, with or without deduplication: one send is one request, and the service charges a request once. `ToolEffects.noretry.cfg` (the `no-retry` variant) finds no violation in {{fact 16-specifying-agentic-systems/specs/ToolEffects.noretry distinct}} distinct states, and its witness `GaveUpButCharged` is a run in which the agent gives up and tells its user the charge failed while the card was charged. A bounded retry that can give up, like this model's, promises neither. No liveness property was checked here. There is no exactly-once effect without help from the side that performs it: a service that deduplicates by key, or a transaction you can commit together with your record of the intent. `ToolEffects.nodedupe.cfg` shows the agent alone cannot close the gap. The checks also do not show that your payment provider really deduplicates, or for how long. That is a fact about their system, to be read in their contract and tested, not assumed.
:::

## IN YOUR EDITOR

`ToolEffects` and its cfgs are in `chapters/16-specifying-agentic-systems/specs/`. Check this lesson's specs and exercises with:

```sh
./tla check 16-03
```

The fixed design, with crashes on, the service deduplicating, every action firing and both witnesses reached:

{{output 16-specifying-agentic-systems/specs/ToolEffects}}

For your own agent, list every tool with a side effect outside your system: payments, emails, tickets, deployments, and answer the four questions of the optional Practice item below for each. A tool whose other side promises nothing about a repeated key can be at-least-once (retry until a reply) or at-most-once (never retry), and you should choose which on purpose. Do this in `my-system/` (a private repository; see 00-04 before you share any of it).

## PRACTICE

**Warm-up.** A refund agent mints a new key on every send. Make it reuse a key that survives a crash.

**Core.** A payments model whose service ignores its own environment constant. Write the service, and a cfg for each world.

**Mixed.** A lookup tool behind a network that loses messages, and an agent that waits for a reply that never comes.

**Your own agent (optional, self-graded).** For each tool with a side effect in an agent you run or are building, write four lines in `NOTES.md`: where its key lives, what survives a crash of your process, what the other party promises to do with a repeated key, and who could still be acting on a stale approval when the effect lands. Compare with "16-03 your own agent" in `HINTS.md`.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 16-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "16-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 16-03-a
q: An agent keeps its idempotency key in memory and reuses it on every retry. What failure breaks at-most-once anyway?
a: A crash and restart. The new process has the task but not the key, mints a new one, and the service sees a request it has never seen.
```

```card
id: 16-03-b
q: TLC finds no violation of AtMostOnce in ToolEffects.cfg. An AI summary says "the agent charges exactly once". Is it accurate?
a: No. The run shows at most one charge, in a model with one intent, two attempts and a service that deduplicates. It says nothing about exactly once, and the result depends on the service's deduplication, which is an assumption.
```
