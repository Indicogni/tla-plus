---
id: 14-04
title: What traces cannot see
minutes: 42
track: core
lab: none
recall: [14-03-a, 12-04-a, 06-01-b]
skills: [evidence, acceptance]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 14-03 on where a replay diverges, one from chapter 12 on wording a claim after a simulation, and one from chapter 06 on what `Next` says about who runs next. All three are about the same gap today: the distance between "this happened" and "this is all that can happen".

## COMMIT

A teammate's TraceSpec, `specs/KVTraceBlind.tla`, is `KVTrace` with one line removed. Its `MatchGet` checks that a read is the next record, that the server is up and that the key is known. It does not compare the value the code returned with the spec's store. You replay the seed 3 log, the one from 14-03 in which `kv.py` lost the value of `b`.

```commit
id: a
kind: choice
prompt: KVTraceBlind replays the seed 3 log. What does ./tla report?
choice: x | Rejected at the same record as in 14-03: the lost value is still in the log. | misc=log-sees-everything
choice: y | Trace accepted. | correct
choice: z | Rejected earlier, at the crash, now that reads are not checked. | misc=divergence-is-the-bug
feedback: x | The value is in the log, and nothing reads it. A record matters only through the matcher that explains it, and this MatchGet never looks at the v field. A field the TraceSpec ignores is a field you did not log.
feedback: z | Removing a check can only make the replay accept more, never less. A crash was allowed before and is allowed now.
```

Now the seed 1 log, which `KVTrace` (the careful one) accepted in 14-01. Look at records 4 to 8:

```text
4  {"op":"put","k":"a","v":2}
5  {"op":"flush","n":2}
6  {"op":"put","k":"a","v":2}
7  {"op":"crash"}
8  {"op":"recover"}
```

`kv.py` acknowledged the put in record 6, and the crash in record 7 emptied the buffer that held it. The same bug as seed 3, on the same code.

```commit
id: b
kind: choice
prompt: KVTrace accepts the seed 1 log even though kv.py lost the put in record 6. How?
choice: x | KVTrace does not check puts, only reads. | misc=blames-missing-check
choice: y | No later record can tell the two states apart: the lost put wrote the value the disk already held. | correct
choice: z | The flush at record 5 made the put in record 6 durable, so nothing was lost. | misc=accepted-means-correct
feedback: x | MatchPut is KVStore's Put with the key and value from the record, so it pins every put. The check is fine. The question is what any record after the crash could have shown.
feedback: z | The flush came before the put, so it cannot have saved it: kv.py did lose record 6 at the crash. But record 4 had already written a = 2, and the flush made that durable. After the recovery the code holds a = 2 and so does the spec. They differ in why, and no record logs why.
```

## LAB

```sh
./tla check chapters/14-specs-meet-code/specs/KVTraceBlind.cfg
./tla check chapters/14-specs-meet-code/specs/KVTrace.cfg
```

:::expected 14-specs-meet-code/specs/KVTraceBlind

:::reveal a
Accepted: the spec matched all {{fact 14-specs-meet-code/specs/KVTraceBlind trace_steps}} records. The trace shows only the variables each step changes. Row 2 sets the spec's `b` to 1, and no row changes it again before row 7, the blind `MatchGet` of record 6, the read in which the code returned 0. The replay walked straight past it.
:::

:::reveal b
Accepted, with {{fact 14-specs-meet-code/specs/KVTrace trace_states}} states. In the replay, the put in record 6 changes only `l`: the spec's store already held `a |-> 2`. The flush at record 5 had written the same value to disk. Losing a put that changes nothing is a real bug that no log of this run can show.
:::

## REASON

If you picked "rejected, the value is in the log", you trusted the log to speak for itself. It cannot. A log is evidence only through the TraceSpec that reads it, and only about the states the records reveal. This lesson is a tour of what that leaves out. There are four blind spots. Every trace validation can have all four; ask about each.

**1. What you logged but did not check.** `KVTraceBlind` drops one conjunct and accepts a run that lost data. Its acceptance is as green as `KVTrace`'s. The habit from chapter 03 applies to TraceSpecs: break each matcher on purpose and confirm that some committed log turns red. The course's grader cfgs exist for that. Each trace exercise in this chapter runs at least one log your TraceSpec must accept and one it must not.

**2. What you did not log.** Suppose `kv.py` logged puts without their values. Then `MatchPut` cannot say which value was written. It has to admit every value the put could have written, and TLC follows every one of them:

:::tlc src=chapters/14-specs-meet-code/exercises/04-ex1-unlogged-values/KVTrace.cfg
Exercise 14-04-ex1 replays the seed 1 run, logged without the values of puts. The finished replay is still accepted, but no longer as one path: TLC reports {{fact solutions/14-specs-meet-code/exercises/04-ex1-unlogged-values/KVTrace distinct}} distinct states for a trace of {{fact solutions/14-specs-meet-code/exercises/04-ex1-unlogged-values/KVTrace trace_states}}. Every unlogged value multiplies the behaviors that could explain the log, and each extra behavior is a way for a wrong run to be explained by some right one. Values that a later read reveals still get checked, because a behavior that guessed wrong dies at that read.
:::

**3. Runs that did not happen.** Commit b showed it: the same bug, on the same code, invisible in one run and visible in another. Seed 1 and seed 3 differ only in the choices `sim.py` made: which call, which key, which value, and when to crash. A replay checks the run you have. It says nothing about the run you would have got with a crash one step later. That is why `sim.py` takes a seed, why `./tla validate` says "try other seeds" after every acceptance, and why a team's CI should replay many of them (lesson 14-06 shows the loop).

:::fold Write something before opening: sim.py runs everything on one thread. Which interleavings can a replay of its logs ever check?
Only the ones the scheduler happened to produce, which for a single-threaded driver means one per seed. Exercise 14-04-ex2 makes the point with a counter: Monday's log has every read and write of an increment back to back, and is accepted. Tuesday's has two reads before either write, and the finished replay rejects it at record {{fact solutions/14-specs-meet-code/exercises/04-ex2-one-interleaving/CounterTrace.grader depth}}, the second write. The code is the same; the scheduler was not. A model check of a spec explores every interleaving the spec allows within the model's constants and bounds. A replay explores one.
:::

**4. Faults that were never injected.** A workload with no crash never logs a recovery. Then the replay of every run is green, and recovery has not been tested once. `sim.py` injects crashes, duplicate requests and delays on purpose, at fixed probabilities, so that seeds exercise the paths a quiet day never does. Even so, nothing forces a given seed to hit a given path. The cheapest way to know which paths a log exercised is coverage. `specs/KVTrace.allfire.cfg` replays seed 1 as a passing run, and `./tla` reports whether every matcher fired. A matcher that never fired on any committed log is a clause of the contract with no evidence behind it.

Put the four together and you get the honest sentence after an acceptance. Not "kv.py meets KVStore", but: "The seed 1 run of `kv.py` can be explained step by step by `KVStore`, through a TraceSpec that checks puts and reads, and every matcher fired." The second sentence is longer. Every word of it is true.

:::fold Write something before opening: when would you rather have a model check of the spec, and when a replay of the code?
They answer different questions. A model check covers every behavior of a model, and never touches your code. A replay touches your code, and covers one run. Use the first to find out whether the design is right, and the second to find out whether this code, on this run, followed the design. Neither replaces the other, and neither replaces reading the code.
:::

:::did-not-show
TLC replayed two logs. It checked only what the matchers compare, only the states the records reveal, and only the runs that were logged. It did not check interleavings or faults that `sim.py` did not produce, values the code computed but never logged, or the code between records. An acceptance here is a fact about one run.
:::

:::doesnt-buy
Trace validation buys a check of real code against the real spec, at the cost of one run per log. It does not buy coverage. A store can lose data in a run whose replay is accepted, as seed 1 did, and in every run nobody replayed. Use coverage to see which matchers fired, many seeds to reach more paths, and a model check of the spec for everything else.
:::

## IN YOUR EDITOR

The blind TraceSpec is `chapters/14-specs-meet-code/specs/KVTraceBlind.tla`; `diff` it against `KVTrace.tla` to see the one changed line. Check this lesson's exercises and specs with:

```sh
./tla check 14-04
```

The seed 1 replay with `KVTrace`:

{{output 14-specs-meet-code/specs/KVTrace}}

For your own system, write the four blind spots at the top of your logging plan as questions: which fields do my matchers ignore, which values do I not log, which interleavings can my test driver produce, which faults does it inject?

## PRACTICE

**Warm-up.** The seed 1 run, logged without the values of puts. Write a `MatchPut` that still accepts it, and check that it cannot explain two reads that disagree.

**Core.** A page-view counter, logged as a read and a write per increment. Write a TraceSpec that accepts Monday's log and rejects Tuesday's, and say what Monday's acceptance did not show.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 14-04-a
q: A TraceSpec's MatchGet does not compare the value the code returned. What happens to a log in which the code read a lost value?
a: It is accepted. A field the TraceSpec ignores is as good as unlogged; the replay can only catch what a matcher compares.
```

```card
id: 14-04-b
q: An AI summary says "Trace validation accepted the seed 1 log, so kv.py keeps every acknowledged put." Is the summary accurate?
a: No. The seed 1 run lost an acknowledged put, invisibly, because the lost value equalled the durable one. An acceptance is a fact about one logged run, through what the matchers check.
```
