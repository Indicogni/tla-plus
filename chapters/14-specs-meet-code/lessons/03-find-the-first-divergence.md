---
id: 14-03
title: Validate a small key-value store, find the first divergence
minutes: 44
track: core
lab: trace-theater
lab_model: 14-specs-meet-code/specs/MCKVTraceProbe
recall: [14-02-a, 14-01-b, 03-02-a]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 14-02 on why acceptance is an invariant that fails, one from 14-01 on when code should write its record, and one from chapter 03 on why an invariant's trace stops at the bad state. Today the trace stops somewhere else: at the first record the spec cannot explain, which is rarely where the bug is.

## COMMIT

`sim.py` drives `kv.py` with seed 3 and injects a crash. Here are the first eight records of the log, numbered as the replay counts them (`impl/fixtures/kv-seed3.ndjson` has the rest):

```text
1  {"op":"put","k":"b","v":1}
2  {"op":"get","k":"a","v":0}
3  {"op":"put","k":"b","v":1}
4  {"op":"crash"}
5  {"op":"recover"}
6  {"op":"get","k":"b","v":0}
7  {"op":"get","k":"b","v":0}
8  {"op":"put","k":"b","v":2}
```

Record 3 repeats the put in record 1.

```commit
id: a
kind: number
prompt: KVTrace replays the seed 3 log. At which record will ./tla report the first divergence?
answer: {{fact 14-specs-meet-code/specs/KVTrace.seed3 depth}}
band: exact | Right. The loss happened earlier; this is the first record that shows it.
band: close | For an answer this small, within 10 % is the answer itself.
band: low | Under by more than half. The first records are ordinary puts and reads that KVStore allows; nothing had gone wrong yet. | misc=divergence-is-the-bug
band: high | More than double. Something visible goes wrong much earlier than that. Look for the first record whose content contradicts what the spec would hold. | misc=log-sees-everything
band: other | If you said 4 or 5, you pointed at the crash or the recovery, where the value was lost. KVStore allows a crash and a recovery at that point, so both records match. The replay can only diverge at a record that says something the spec cannot. If you said 7, count again from the top: the replay numbers records from 1, skipping the comment line. | misc=divergence-is-the-bug
```

```commit
id: b
kind: choice
prompt: The replay diverges. What does the divergence establish by itself?
choice: x | kv.py has a bug. | misc=code-or-spec-certain
choice: y | That this log and the TraceSpec disagree at that record. The cause may be the code, the contract, the matchers or the logging. | correct
choice: z | That KVStore is too strict for a real store and should allow the loss. | misc=spec-is-negotiable
feedback: x | Probably, here. But the divergence says only that no behavior of KVTrace explains that record. A matcher that is wrong, or a record written at the wrong moment, produces a divergence too. Exercise 14-03-ex1 has one that is the TraceSpec's fault.
feedback: z | That is a decision about requirements, and it belongs to whoever owns the contract, not to whoever is trying to make a check pass. It may even be the right decision (exercise 14-03-ex2). The divergence alone cannot make it for you.
```

## LAB

```sh
./tla check chapters/14-specs-meet-code/specs/KVTrace.seed3.cfg
./tla validate --log chapters/14-specs-meet-code/impl/fixtures/kv-seed3.ndjson
```

The second command replays the same log through `./tla validate`. After the verdict it prints the record it could not match and the spec's state immediately before it.

:::expected 14-specs-meet-code/specs/KVTrace.seed3

:::reveal a
Record {{fact 14-specs-meet-code/specs/KVTrace.seed3 depth}}: the first read of `b` after the recovery. TLC finds no violation in {{fact 14-specs-meet-code/specs/KVTrace.seed3 distinct}} distinct states, and the depth names the record. `./tla validate` shows where the spec stood after the record before it, the recovery: `store = [a |-> 0, b |-> 1]`, server up. The code answered 0.
:::

:::reveal b
The divergence is a disagreement, not a verdict about blame. Here the blame is easy to place, once you read the code with the record in hand. The REASON beat does that.
:::

:::lab trace-theater model=14-specs-meet-code/specs/MCKVTraceProbe caption="What you're looking at: the longest stretch of the seed 3 log that KVStore can follow, one card per state. The last card is the spec's state right before the first record it cannot match."
:::

## REASON

If you said 4, you found the bug and misread the report. The value of `b` was lost at the crash, record 4. But `KVStore` allows a crash there: `Crash` needs only the server to be up. It allows the recovery at record 5 too. Neither record says anything about `b`. The spec, which never loses an acknowledged put, still holds `b = 1`; the code, which did lose it, holds 0; and nothing in the log has mentioned `b` since record 3. The two have parted ways, and nobody has noticed yet.

Record 6 notices. It is a read, and a read is the code showing its state. `MatchGet` compares the value returned with the spec's:

```tla src=chapters/14-specs-meet-code/specs/KVTrace.tla
MatchGet ==
    /\ Is("get")
    /\ up
    /\ Entry.k \in Keys
    /\ store[Entry.k] = Entry.v
    /\ UNCHANGED << store, up >>
    /\ l' = l + 1
```

`store["b"] = 0` is false, so no step matches that read, and the deepest state TLC reaches is the one right after the recovery.

:::fold Write something before opening: record 3 repeats record 1. Had it been a retried delivery, which `sim.py` also injects (record 13 of seed 1 is one), why could KVTrace still match it with the ordinary put matcher, with no special case?
Because writing a key's current value into it is a `Put` step that leaves `store` as it was. `KVStore` allows it, so the repeat fits the contract, and the replay does not need to know whether it was a retry. That is what makes a put idempotent: doing it twice in a row is indistinguishable from doing it once. An increment is not. A duplicated increment is matched as a second, legitimate increment, and the double count looks correct to the replay, because the log cannot say that the second record was a retry. Catching it needs a request id in the record and in the spec. Even a put is safe to repeat only if no other write to the key comes in between: a retry delivered after a newer put brings the old value back, and the replay accepts it as a fresh put for the same reason. That lost update also needs a request id or a version to catch.
:::

So a first divergence is the first record that the spec cannot explain. The bug is somewhere at or before it, and you find it by reading backwards. Three moments are worth naming separately, because they are three different questions:

| Moment | Record | Question |
|---|---|---|
| The defect is exercised | 1 and 3: puts acknowledged before they are durable | What did the code do wrong? |
| The damage happens | 4: the crash empties the buffer | When did the state go bad? |
| The damage shows | 6: a read returns the old value | When could anyone tell? |

A replay reports the third. A unit test that asserted the store's contents right after the crash would have caught the second. A replay catches the third without anyone thinking of that test, but only because a later record reads the key.

:::fold Write something before opening: which three things could be wrong when a replay diverges, and how would you rule each one out here?
The code, the contract, or the bridge between them (the matchers and the logging). The bridge: `get` logs the value it returns at the moment it returns it, and `MatchGet` compares exactly that, so the record and its reading are honest. The contract: `KVStore` says an acknowledged put survives a crash, and `kv.py`'s docstring names `KVStore` as its contract. That leaves the code: `put` answers "ok" once the value is in memory and the write buffer, and `crash` empties the buffer. The fix is a decision. Flush before acknowledging, or change the contract and tell the clients.
:::

Now read the divergence a second way, inside `./tla check` and the Trace Theater. `specs/MCKVTraceProbe.tla` adds one invariant to `KVTrace`:

```tla src=chapters/14-specs-meet-code/specs/MCKVTraceProbe.tla
StillFollowing == l < Len(Trace) => ENABLED Next
```

"While there are records left, some step is possible." It fails in the state where the replay is stuck before the end, and its counterexample is the path that got there: the longest prefix of the log the spec can follow. That is exact here because every `KVTrace` step is forced by its record. From each state at most one matcher is enabled, so there is one path and one dead end.

:::tlc src=chapters/14-specs-meet-code/specs/MCKVTraceProbe.tla
`ENABLED Next` is true in a state when `Next` has at least one successor from it. TLC evaluates it by trying to compute a successor, so an invariant that mentions `ENABLED` costs more than one that reads only variables. On a replay with one state per record, that cost is negligible.
:::

:::fold Write something before opening: the probe's trace ends with the recovery. Why does it not show the read that failed?
Because no step matches that read. A trace is a sequence of states joined by steps the spec allows, and the failed read is exactly the step that does not exist. The record is in the log; the step is not in the spec.
:::

:::did-not-show
TLC checked the seed 3 log against `KVTrace` and found where it stops fitting. It did not show where the code went wrong, only the first record that could not be explained. It did not check other seeds, and it did not check what `kv.py` did between records. The diagnosis in REASON came from reading the code, not from TLC.
:::

:::doesnt-buy
A first divergence buys you a place to start reading, and a log that reproduces the problem every time. It does not tell you who is wrong, and it points later than the defect, often much later. A crash that loses data nobody reads again produces no divergence at all: lesson 14-04.
:::

## IN YOUR EDITOR

The log is `chapters/14-specs-meet-code/impl/fixtures/kv-seed3.ndjson`; the probe is `specs/MCKVTraceProbe.tla`. Check this lesson's exercises and specs with:

```sh
./tla check 14-03
```

The probe's trace, the replay up to the state before the divergence:

{{output 14-specs-meet-code/specs/MCKVTraceProbe}}

When a replay of your own system diverges, read in this order: the record that failed, the spec's state before it (from `./tla validate`), then backwards through the log to the last record that touched the same data. Only then open the code.

## PRACTICE

**Warm-up.** A teammate's `MatchRecover` and a replay that diverges at the read right after a recovery. Decide whether the code, the contract or the matcher is wrong, and fix that one.

**Core.** Suppose the owner decides that a store which loses unflushed puts is acceptable, if it says so. Write that weaker contract, `BufferedKV`, so that the seed 3 log is accepted and a store that loses flushed data is still rejected.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-03, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-03 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 14-03-a
q: A replay diverges at a read. Is that the record where the bug happened?
a: Rarely. It is the first record the spec cannot explain. The defect and the damage come at or before it; read backwards to the last record that touched the same data.
```

```card
id: 14-03-b
q: A replay diverges. Name the three things that could be wrong.
a: The code, the contract (the spec), or the bridge between them: the TraceSpec's matchers and the logging. The divergence alone does not say which.
```
