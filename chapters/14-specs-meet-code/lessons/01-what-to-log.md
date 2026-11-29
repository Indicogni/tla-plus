---
id: 14-01
title: What to log
minutes: 40
track: core
lab: none
recall: [04-02-a, 11-02-a, 06-03-b]
skills: [acceptance, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from chapter 04 on what makes a step a stuttering step, one from chapter 11 on which implementation steps must match an abstract action and which may stutter, and one from chapter 06 on how big a step should be. All three come back today. A log is the code describing its own steps, and you have to decide which of them the spec has a name for.

## COMMIT

This chapter checks code against its spec one run at a time: the code writes a log, and the spec must explain every line of it.

The code is `impl/kv.py`, a small key-value store. Its contract is `specs/KVStore.tla`: a put is acknowledged and durable in one step, a crash takes the server down, and recovery brings it back with every acknowledged value in place. The store logs one JSON record per event, through five calls: `put`, `get`, `flush`, `crash` and `recover`. `KVStore` has three actions: `Put`, `Crash` and `Recover`.

A teammate writes the first TraceSpec, `specs/KVTraceNoFlush.tla`. Every step must match the next log record with a `KVStore` action. There are matchers for `put`, `get` (a read, checked against the store), `crash` and `recover`. There is none for `flush`, because `KVStore` has no flush.

```commit
id: a
kind: choice
prompt: KVTraceNoFlush replays the seed 1 log, whose fifth record is a flush. What does ./tla report?
choice: x | Trace accepted: the flush records are internal, so the replay skips them. | misc=unlisted-step-allowed
choice: y | Trace rejected at the first flush: no step can match it. | correct
choice: z | An error: the log holds a record type the module never mentions. | misc=confuses-error-violation
feedback: x | Nothing in a TraceSpec skips anything. Every step must match the next record, and a record with no matcher has no step. Only matcher steps advance l; a stuttering step leaves the replay where it is, so it cannot step over a line it has no action for.
feedback: z | TLC never reads the log as text. It evaluates Entry.op = "put", Entry.op = "get" and so on, and on a flush record every one of them is FALSE. FALSE is an answer, not an error: no action is enabled, so no behavior gets past that record.
```

The full TraceSpec, `specs/KVTrace.tla`, adds a matcher for `flush`. It replays all {{fact 14-specs-meet-code/specs/KVTrace trace_steps}} records of the same log.

```commit
id: b
kind: choice
prompt: KVTrace accepts the seed 1 log. How many distinct states will TLC report?
choice: x | One per log record. | misc=states-vs-steps
choice: y | One per log record, plus the initial state. | correct
choice: z | Many more: every state KVStore can reach in that many steps. | misc=product-is-reachable
feedback: x | A trace of k states has k - 1 steps. Each record is matched by one step, so the replay has one more state than the log has records: the state before anything happened.
feedback: z | That would be true of KVStore on its own. In the TraceSpec every step is pinned to a record, and each record allows exactly one successor: a put names its key and value, a crash and a recovery have one outcome each. From every state there is one way forward.
```

## LAB

Run the teammate's TraceSpec, then the full one:

```sh
./tla check chapters/14-specs-meet-code/specs/KVTraceNoFlush.cfg
./tla check chapters/14-specs-meet-code/specs/KVTrace.cfg
```

:::expected 14-specs-meet-code/specs/KVTraceNoFlush

:::reveal a
The replay stops at the first flush. TLC finds no violation in {{fact 14-specs-meet-code/specs/KVTraceNoFlush distinct}} distinct states, and `./tla` reads TLC's depth, {{fact 14-specs-meet-code/specs/KVTraceNoFlush depth}}, as the first record no behavior can match. That record is the flush. Lesson 14-02 shows why the depth is the record number; for now, read the line that starts `trace validation:`.
:::

:::reveal b
{{fact 14-specs-meet-code/specs/KVTrace distinct}} distinct states for {{fact 14-specs-meet-code/specs/KVTrace trace_steps}} records. The trace below the verdict has one row per state, and every row after the first names the matcher that explained that record.
:::

## REASON

If you picked "the replay skips the flush", you read the log the way a person does: skim the lines you recognise, ignore the rest. TLC reads it the way a contract lawyer does. Every line is a claim the code makes about its own behavior, and every claim must be explained by a step of the spec, in order. A line with no explanation ends the story.

So the first question of trace validation is not about TLA+ at all. It is: what should the code write down?

:::fold Write something before opening: a get changes nothing in the store. Why log it at all?
Because a read is the only moment the code shows you its state. A put says "I was told to store 2". A get says "this is what I actually hold". If the store quietly lost a value, no put record would show it. The next read of that key would. Lesson 14-03 finds a real bug exactly there.
:::

Here is the logging plan behind `kv.py`, one row per call. Read it as a table of promises.

| Call | Record | What the spec does with it | Logged when |
|---|---|---|---|
| `put(k, v)` | `{"op":"put","k":"a","v":2}` | `Put(k, v)` | the client is told "ok" |
| `get(k)` | `{"op":"get","k":"a","v":2}` | a stuttering step that checks `store[k] = v` | the value is returned |
| `flush()` | `{"op":"flush","n":2}` | a stuttering step | the buffer is on disk |
| `crash()` | `{"op":"crash"}` | `Crash` | the process stops |
| `recover()` | `{"op":"recover"}` | `Recover` | the process answers again |

Three rules produced that table.

**Log every step the spec has a name for, including the environment's.** `Crash` is not something `kv.py` decides to do; the world does it to `kv.py`. It is still an action of `KVStore`, so the log must record it, or the replay will meet a recovery with the server already up. In a real system the crash record is written by whatever notices the crash: the supervisor that restarts the process, or the process itself on its way up. `sim.py`, the course's seeded scheduler, injects crashes and writes the record for you.

**Log at the moment the effect becomes visible to someone else.** For a put, that is the moment the client hears "ok", after the value is durable, because "ok" is the promise the contract is about. Log earlier, and a crash between the log line and the effect makes the log claim a put that never happened. Log later, and a crash in between hides a put the client was told had succeeded. A record written at "ok" sits inside the operation's interval, from the call to the reply, and its position in the log orders it against every other record. Herlihy and Wing's linearizability asks each operation to appear to take effect at one instant between its call and its reply; that instant is usually called its linearization point. For a single-threaded store like `kv.py`, the "ok" is a safe stand-in for it.

**Log what the step needs, and the outputs you want checked.** `Put(k, v)` has two parameters, so the record carries `k` and `v`. A get has an output, the value returned, so the record carries `v`, and the matcher compares it with the spec. A thread id or a timestamp adds nothing here, because `KVStore` mentions neither. A field the spec never reads is free to log and does nothing for the check.

:::fold Write something before opening: what should a TraceSpec do with a flush, which KVStore cannot express?
Match it with a step that changes none of `KVStore`'s variables, and still count it. Chapter 11 called such a step a stuttering step of the abstract spec: the implementation did real work, and the abstract state did not move. Refusing the record stops the replay, as you saw. Deleting flush records from the log would work too, and it would be a lie of omission that you would forget about by next quarter.
:::

Here is the matcher the full TraceSpec uses. `Is("flush")` checks that the next record is a flush and that there is a next record at all:

```tla src=chapters/14-specs-meet-code/specs/KVTrace.tla
MatchFlush ==
    /\ Is("flush")
    /\ UNCHANGED << store, up >>
    /\ l' = l + 1
```

`l` is the number of records matched so far. Every matcher ends with `l' = l + 1`, so a behavior of `KVTrace` is a walk through the log, one record per step.

:::math src=chapters/14-specs-meet-code/specs/KVTrace.tla
A matcher is an ordinary TLA+ action: the spec's action, conjoined with equations that tie its parameters to the record. `MatchPut` says `KV!Put(Entry.k, Entry.v)`, where `Entry` is the next record. Nothing new happens in the logic. The log only removes choices: `KVStore` allows a put of any key and value; the TraceSpec allows the one the code reported.
:::

Now commit b. Why exactly one state per record? Because every record removes all the choices. In `KVStore`, a state has a successor for every key and value a put could write, and one for a crash. In `KVTrace`, the record says which key, which value, or which event, so each state has one successor or none. TLC's distinct count for such a replay is the number of states on the one path it walked: records matched plus one.

:::did-not-show
TLC checked one run of `kv.py`, the one with seed 1: `KVStore` can explain each of its records, in order, using the record types the TraceSpec matches. It did not check other seeds, other workloads, or the moments between two records. It cannot tell whether `kv.py` logged honestly: a record written at the wrong moment, or not written at all, is invisible here.
:::

:::doesnt-buy
A logging plan buys you a way to ask "did this run follow the spec?" It does not buy you the answer for runs you never logged, and it does not make the log true. If `put` writes its record before the value is durable, as `kv.py` does (lesson 14-03), the replay checks a story the code told, not what the code did. Review the plan as carefully as the spec.
:::

## IN YOUR EDITOR

The specs are in `chapters/14-specs-meet-code/specs/`, the store in `chapters/14-specs-meet-code/impl/kv.py`, and the seed 1 log in `impl/fixtures/kv-seed1.ndjson`. Check this lesson's exercises and specs with:

```sh
./tla check 14-01
```

The full replay of the seed 1 log:

{{output 14-specs-meet-code/specs/KVTrace}}

Open `impl/kv.py` next to the trace. For each row, find the line that wrote the record, and check it against the table above: is the record written at the moment the effect becomes visible? If you have Python 3.10 or newer, `python3 chapters/14-specs-meet-code/impl/sim.py --impl kv --seed 1` prints the same log.

## PRACTICE

**Warm-up.** The starter `KVStore` has no recovery: `Recover == FALSE`. The seed 1 log has two. Write the step that explains them, without explaining too much.

**Core.** `KVTrace` without a flush matcher, and a cfg with no acceptance check. Match the internal event, then finish the cfg so that a fully matched log is reported as accepted.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 14-01-a
q: The code logs an internal event, such as a buffer flush, that the spec has no action for. What should the TraceSpec do with that record?
a: Match it with a step that changes none of the spec's variables and still advances l. A record with no matcher stops the replay there.
```

```card
id: 14-01-b
q: When should code write the log record for an operation, and what should the record carry?
a: At the moment the effect becomes visible to others (for a put, when the client is told "ok"), carrying the parameters the spec's action needs and the outputs you want checked.
```
