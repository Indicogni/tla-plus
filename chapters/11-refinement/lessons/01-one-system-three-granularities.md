---
id: 11-01
title: One system, three granularities
minutes: 43
track: core
lab: none
recall: [04-04-b, 03-04-a, 08-01-a]
skills: [abstraction]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from chapter 04 on the hour hand as the shadow of the minute clock, one on what TLC's distinct count measures, and one from chapter 08 on a network modelled as a set. All three come back today.

## COMMIT

Your team runs a key-value store. A write takes three messages: the client's put to a primary server, the primary's sync to a backup, and the backup's ack to the client. Someone asks: "Is that the same thing as `store' = [store EXCEPT ![k] = v]`?" Before you can answer, you need models at more than one level of detail. Here is the coarsest, `specs/AtomicKV.tla`, with two keys, two values and a model value `NoVal` for "never written":

```tla
Write(k, v) ==
    /\ store' = [store EXCEPT ![k] = v]

Next == \E k \in Keys, v \in Vals : Write(k, v)
```

```commit
id: a
kind: number
prompt: With Keys = {k1, k2} and Vals = {v1, v2}, how many distinct states does TLC report for AtomicKV?
answer: {{fact 11-refinement/specs/AtomicKV distinct}}
band: exact | Right. Each key holds one of three things, NoVal, v1 or v2, and the two keys choose independently.
band: close | For an answer this small, within 10 % is the exact count, so this band only repeats the reveal: three choices per key, multiplied.
band: low | Under by more than half. You probably counted only the values a write can store and forgot the value each key starts with, NoVal. | misc=omits-initial-value
band: high | More than double. You may have counted orders of writes, or behaviors. TLC counts each assignment of values to the variables once, however many paths reach it. | misc=counts-orderings
band: other | If you said six, you added the two keys' choices instead of multiplying them: each choice for k1 can sit next to each choice for k2. Otherwise, write every state out; there are few enough. | misc=adds-independent-choices
```

Three models of the same store sit side by side in this chapter. `AtomicKV`: one step per write, no servers. `TwoCopyKV`, which you build in this lesson's Core exercise: a primary and a backup, a write step and a copy step, no messages and no client. `ReplicatedKV`: the three messages, a client that waits for its ack, and a backup that can crash and come back empty.

```commit
id: b
kind: choice
prompt: Question - can the client be told "done" while the backup holds nothing? Which of the three models can even state that question?
choice: x | All three: they model the same store. | misc=coarse-model-sees-everything
choice: y | TwoCopyKV and ReplicatedKV: both have a backup. | misc=coarse-model-sees-everything
choice: z | Only ReplicatedKV. | correct
feedback: x | A model can only answer questions about things it contains. AtomicKV has no client, no backup and no ack, so "the client was told done" is not a sentence about any of its states.
feedback: y | TwoCopyKV has a backup, but nobody in it is ever told anything. There is no client and no ack, so "told done" has no meaning there.
```

## LAB

Run the coarsest and the finest model:

```sh
./tla check chapters/11-refinement/specs/AtomicKV.cfg
./tla check chapters/11-refinement/specs/ReplicatedKV.cfg
```

:::expected 11-refinement/specs/ReplicatedKV

:::reveal a
TLC reports {{fact 11-refinement/specs/AtomicKV distinct}} distinct states for `AtomicKV`: three choices for `k1` times three for `k2`. The three-message model has {{fact 11-refinement/specs/ReplicatedKV distinct}}, and the reference `TwoCopyKV` from the Core exercise has {{fact solutions/11-refinement/exercises/01-ex2-two-copies/TwoCopyKV distinct}}.
:::

:::reveal b
Only `ReplicatedKV` has a client that is told anything. Its ack message is the "done". `TwoCopyKV` has a backup but no ack, and `AtomicKV` has neither. In the Warm-up you ask `ReplicatedKV` this exact question, and it answers.
:::

## REASON

If you picked "all three", you treated the coarse model as a smaller copy of the real one. It is not a smaller copy. It is a different set of questions. A model can answer a question only if the question is a sentence about the model's variables. `AtomicKV` has one variable, `store`, so every question it can answer is a question about a map from keys to values. "Can a key ever hold a value no client could write?" is such a question. "Was the client told?" is not.

Think of three maps of one city. A subway map shows which stations connect and nothing else: no streets, no distances. A street map shows every street but no traffic. A live traffic map shows every car. Ask the subway map how long the walk is, and it has no answer, not a wrong one. Each map is right about what it shows, and each one costs more to draw than the last.

:::fold Write something before opening: which question can AtomicKV answer that ReplicatedKV answers only with more work?
"Does the store ever change two keys in one step?" In `AtomicKV` the answer is visible in the one action: never. In `ReplicatedKV` you have to look at every action and every message, because the store there is spread over a primary, a backup and the network. The coarse model answers its questions more cheaply, and its answers are easier to trust.
:::

The cost is states. TLC stores every reachable state once, so the distinct count is a fair proxy for the work; "states generated" counts the successors TLC actually computed, duplicates included. Going from `AtomicKV` to `TwoCopyKV` adds a second map; going to `ReplicatedKV` adds a network and a client. The counts in the lab grow by a large factor at each level, because a variable that takes values independently of the others multiplies the count. A variable tied to the others multiplies it by less, and the card further down shows a new action that adds no state at all. Chapter 12 measures that growth. Today, notice what the extra states buy: a question you could not ask before.

:::math src=chapters/11-refinement/specs/MCReplicatedKV.tla
One write in `AtomicKV` is one step. The same write in `ReplicatedKV` is a stretch of steps: a put is sent, the primary applies it, a sync is sent and installed, an ack comes back. Read only the primary's map in that stretch and you see exactly one change, a change to one key. That reading is the mapping `store <- primary`, and it is how this chapter says "the same thing".
:::

Which one would you write first? Usually the coarsest one that can state your question, and for a design review, usually the intent: it is short, everyone in the room can read it, and an argument about it is an argument about what the system is for. The fine model comes second, when someone asks "but what happens if the backup crashes between the sync and the ack?" That question names a backup, a sync and an ack, so only a model with all three can answer it. You will meet the opposite habit often: a first model that copies every class in the code. It answers every question slowly and none of them clearly.

So the models are not rivals. The coarse one states the intent: what the store does, with every mechanism left out. The fine one states the design: how it does it. The chapter's question is whether the design keeps the intent. Lesson 11-02 turns that into a check TLC can run.

:::lying
In the Core exercise you add a crash to `TwoCopyKV`, a whole new kind of failure. TLC's distinct count does not move: {{fact solutions/11-refinement/exercises/01-ex2-two-copies/TwoCopyKV distinct}} states with the crash, {{fact solutions/11-refinement/exercises/01-ex2-two-copies/MCTwoCopyKV distinct}} without. In `ReplicatedKV` the same kind of crash does change the count: {{fact 11-refinement/specs/NoCrashKV distinct}} states without it (`specs/NoCrashKV.tla`), {{fact 11-refinement/specs/ReplicatedKV distinct}} with it. Predict why before you open the fold below.
:::

:::fold Write something before opening: why does the crash add no states to TwoCopyKV?
A crash leaves an empty backup next to whatever the primary holds. In `TwoCopyKV` you reach every such state without crashing, by writing and never copying. The crash reaches no new state; it reaches old states by a new route. It adds behaviors, not states. In `ReplicatedKV` it does reach new states, such as an ack on its way to the client while the backup is empty, which no crash-free run can produce. A distinct count measures states. It does not measure how many different things a system can do.
:::

:::tlc src=chapters/11-refinement/specs/ReplicatedKV.cfg
TLC's work, and the size of the graph it stores, grows with the number of reachable states. Keep every model as coarse as the question allows. Two keys and two values are enough to tell a write to one key from a change to both, and to overwrite a value with a different one; a third value would multiply the count without asking a new question.
:::

:::did-not-show
Each model was checked with two keys and two values. None of them models reads, more than one client, a primary that fails, a network that loses messages, or time. `AtomicKV` cannot be wrong about the backup because it has none; that is a limit of the question, not evidence about the design. A model answers only questions about its own variables.
:::

## IN YOUR EDITOR

The models are in `chapters/11-refinement/specs/`. Check this lesson's exercises with:

```sh
./tla check 11-01
```

The three-message model, with every action firing and its witness reached:

{{output 11-refinement/specs/ReplicatedKV}}

When you choose a granularity for your own system, start from the question, not from the code. Write the question as a sentence, list the variables the sentence mentions, and model those, plus whatever the actions need to change them. If two questions need two very different granularities, write two models. This chapter shows how to check that the finer one keeps the promises of the coarser one.

## PRACTICE

**Warm-up.** Ask `ReplicatedKV` the question from the second COMMIT, as an invariant, and read TLC's answer.

**Core.** Build the middle granularity, `TwoCopyKV`, from a skeleton, and compare its distinct counts with and without the crash.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 11-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "11-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 11-01-a
q: Why can AtomicKV not answer "was the client told the write is done?"
a: The question is not a sentence about AtomicKV's variables. It has a store and nothing else: no client, no backup, no ack. A model answers only questions about what it contains.
```

```card
id: 11-01-b
q: Adding a backup crash to TwoCopyKV leaves its distinct count unchanged. What did the crash add?
a: Behaviors, not states. Every state the crash reaches was already reachable without it; the crash only gives a new path to them.
```
