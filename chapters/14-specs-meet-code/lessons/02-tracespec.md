---
id: 14-02
title: TraceSpec
minutes: 42
track: core
lab: none
recall: [14-01-a, 03-03-b, 05-03-b]
skills: [acceptance, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 14-01 on records the spec has no action for, one from chapter 03 on how `./tla` checks a witness by expecting `~W` to fail, and one from chapter 05 on records. Today the log becomes a sequence of records, and acceptance becomes an invariant you want to fail.

## COMMIT

In 14-01 you ran `KVTrace` and read `./tla`'s verdict. Now look under it. `./tla` turns the log into a TLA+ module, `TraceLog`, whose one definition is the log as a sequence:

```text
Trace == <<
    [op |-> "put", k |-> "b", v |-> 2],
    [op |-> "get", k |-> "a", v |-> 0],
    ...
```

`KVTrace` keeps a counter `l`, the number of records matched so far, which starts at 0. Every matcher ends with `l' = l + 1`. The cfg names one invariant besides `TypeOK`:

```tla src=chapters/14-specs-meet-code/specs/KVTrace.tla
TraceUnfinished == l < Len(Trace)
```

```commit
id: a
kind: choice
prompt: The seed 1 log can be matched to its last record. What does TLC itself report on KVTrace.cfg, before ./tla interprets it?
choice: x | No violation found: every record matched. | misc=violation-means-failure
choice: y | TraceUnfinished is violated, in the state after the last record. | correct
choice: z | A deadlock after the last record: no matcher is enabled. | misc=tlc-checks-only-logic
feedback: x | Look at what TraceUnfinished says: l < Len(Trace). After the last record, l = Len(Trace), so the invariant is false there. The check was written to fail at the goal, the way a witness is checked by expecting ~W to fail.
feedback: z | The invariant fails first. TLC checks invariants on each new state before it looks for that state's successors, and in the state after the last record TraceUnfinished is already false.
```

A teammate's first cfg for the same replay, `specs/KVTrace.deadlock.cfg`, names `INVARIANT TypeOK` and nothing else, and leaves deadlock checking on.

```commit
id: b
kind: choice
prompt: With TypeOK only and deadlock checking on, what does the seed 1 replay report?
choice: x | No violation found: nothing went wrong. | misc=tlc-checks-only-logic
choice: y | A deadlock, in the state after the last record. | correct
choice: z | Trace accepted, as with the full cfg. | misc=acceptance-needs-no-check
feedback: x | TLC adds one check you did not write: deadlock. After the last record, l = Len(Trace), every matcher's Is(...) is false, and no step is possible.
feedback: z | Nothing in the spec says "accepted". Acceptance is a check in the cfg that fails exactly when the whole log is matched. Without it TLC reports what it sees: a state with no successor.
```

## LAB

```sh
./tla check chapters/14-specs-meet-code/specs/KVTrace.cfg
./tla check chapters/14-specs-meet-code/specs/KVTrace.deadlock.cfg
./tla validate --log chapters/14-specs-meet-code/impl/fixtures/kv-seed1.ndjson --emit
```

The third command prints the `TraceLog` module that `./tla` generates from the log, so you can read exactly what TLC reads.

:::expected 14-specs-meet-code/specs/KVTrace.deadlock

:::reveal a
TLC reports `invariant TraceUnfinished violated` with a trace of {{fact 14-specs-meet-code/specs/KVTrace trace_states}} states, and the next line, from `./tla`, says the spec matched all the log's entries: `trace-accepted`. The violation is the acceptance.
:::

:::reveal b
A deadlock, with a trace of {{fact 14-specs-meet-code/specs/KVTrace.deadlock trace_states}} states: the same states as the accepted run. The teammate's run reached the end of the log and then had nothing to say about it. The facts are right and the verdict is in the wrong words.
:::

## REASON

If you picked "no violation found", you expected success to look like silence. In most of this course it does. A TraceSpec turns that around, for a reason worth deriving rather than memorising.

What question are you asking TLC? "Is there a behavior of the spec whose steps line up with every record of this log?" That is a question about the existence of one path. TLC answers existence questions the usual way: you claim the thing is impossible, and it shows you a counterexample if it is not. You used the same trick for witnesses in chapter 03. So you claim "no behavior gets to the end of the log", which is `TraceUnfinished`, and hope to be wrong.

Here is the whole shape, from `specs/KVTrace.tla`:

```tla src=chapters/14-specs-meet-code/specs/KVTrace.tla
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op
```

```tla src=chapters/14-specs-meet-code/specs/KVTrace.tla
MatchPut ==
    /\ Is("put")
    /\ Entry.k \in Keys
    /\ Entry.v \in Vals
    /\ KV!Put(Entry.k, Entry.v)
    /\ l' = l + 1
```

Four pieces, every time:

1. The spec's variables plus `l`. `Init` is the spec's `Init` with `l = 0`.
2. `Entry`, the next record. `Trace[l + 1]` is a function application, and `Trace` has no element past its end.
3. One matcher per record type: "this record is next" (`Is`), "its fields are values the spec knows" (`Entry.k \in Keys`), "the spec takes this step" (`KV!Put(...)`), and "one more record matched" (`l' = l + 1`).
4. `TraceUnfinished`, the acceptance check.

Seen from chapter 11, an accepted replay says that this one run, read through the logging plan, is a behavior of the spec: a refinement check of a single behavior.

:::fold Write something before opening: MatchPut checks Entry.k \in Keys before it calls KV!Put. What would the matcher say, without that line, about a put of key "c", which the model does not know?
It would explain the record with a step that does not do what the record says. In TLA+, `[store EXCEPT !["c"] = 2]` is defined over the domain of `store`, which has no `"c"`, so it equals `store` itself. `KV!Put("c", 2)` becomes a step that changes nothing, and the replay walks past a write that the spec never allowed and never performed. The membership test turns that strange record into what it should be: a rejection at that record, with a depth that points at it. Every field a matcher hands to the spec deserves the same question: is it a value the spec can say something about?
:::

:::tlc src=chapters/14-specs-meet-code/specs/KVTrace.tla
`Is(op)` checks `l < Len(Trace)` before anything reads `Entry`. In the logic, conjunct order does not matter. In TLC it does: TLC evaluates the conjuncts of an action from the top and stops at the first false one. At the end of the log the first conjunct is false, so `Trace[Len(Trace) + 1]` is never evaluated. Swap the two lines, and in the state after the last record TLC would have to evaluate `Trace[Len(Trace) + 1]`, a value that does not exist.
:::

Now the other outcome. Suppose record 6 cannot be matched. What does TLC report?

:::fold Write something before opening: if the log cannot be matched past some record, where is the deepest state TLC finds, and what is l there?
<!-- lint-allow: number reason=a worked example of the level arithmetic, with records 1 to 5 matchable by assumption -->
Every step adds one to `l`, and `Init` sets it to 0, so a state at level `j` of the search (level 1 is the initial state) has `l = j - 1`. If records 1 to 5 can be matched and record 6 cannot, the deepest states have `l = 5` and sit at level 6. TLC finds no violation, because `TraceUnfinished` never fails, and reports a depth of 6. The depth is the number of the first record no behavior can match.
:::

That derivation is the whole of `./tla`'s rejection logic: no violation, so read the depth. It holds because of two choices in the shape: `l` starts at 0, and every step adds exactly one. Change either, and the depth points at the wrong record.

<!-- lint-allow: number reason=k - 1 matched records is the general rule for a trace of k states, derived in the fold above -->
Why is deadlock checking off? Every path TLC explores reaches a state with no successor under `Next`: at the end of the log, or at the first record nothing can match. Both dead ends are verdicts. With deadlock checking on and no acceptance check, an accepted log shows up as a deadlock, as in commit b. With `TraceUnfinished` in the cfg, an accepted log is still reported as its violation, since invariants come first, but a rejected log is reported as a deadlock at the divergence. A TraceSpec has no other way to get stuck, so the switch hides nothing else, and every cfg in this chapter says so in a comment. A trace of k states always means k - 1 records matched.

:::fold Write something before opening: KVTrace.allfire.cfg checks the same log with the witness Matched == l = Len(Trace) instead of TraceUnfinished. What does that buy?
A passing run, so `./tla` can report coverage: which matchers fired. "Accepted" says the whole log was explained. Coverage says which kinds of record were in it. A log with no crash in it says nothing about recovery, however green the verdict. Lesson 14-04 builds on that.
:::

`./tla validate` puts it together for code. It runs `sim.py` for an implementation and a seed (or takes a committed log with `--log`), writes `TraceLog.tla` under `.tla-out/validate/`, finds the trace cfg that declares `@validates:` for that implementation, adds `TraceUnfinished` and a separate module for reading the depth, and prints "trace accepted", or "trace rejected: first divergence at entry k" with the spec's state immediately before it. When the cfg also checks a property and the replay breaks it, it prints "while following the log, the spec reached a state that violates" and the property's name.

:::did-not-show
TLC checked one log against one TraceSpec: whether some behavior of `KVStore` explains its records in order. It did not check the code between records, other logs, or whether `KVTrace` is a faithful reading of `KVStore`. A matcher that forgets to compare a field accepts records the spec would refuse, and the run still says accepted.
:::

:::doesnt-buy
The TraceSpec shape buys a mechanical answer to "does this log fit?". It does not tell you what "fit" should mean. That is in the matchers, which you write. A TraceSpec that compares nothing accepts every log, and TLC will report its acceptance with the same straight face as a careful one.
:::

## IN YOUR EDITOR

The TraceSpec is `chapters/14-specs-meet-code/specs/KVTrace.tla`. Check this lesson's exercises and specs with:

```sh
./tla check 14-02
```

The seed 1 replay again, as a passing run with coverage:

{{output 14-specs-meet-code/specs/KVTrace.allfire}}

To replay a log with whichever trace cfg declares `@validates:` for its implementation, use `./tla validate --log <file>`. With Python 3.10 or newer, `./tla validate kv --seed 7` runs `sim.py` and replays the run it prints; run delegated or AI-written code inside the dev container.

## PRACTICE

**Warm-up.** `MatchGet` with its value check missing. Write the comparison, and watch the course's grader log change its verdict.

**Core.** A turnstile at a ferry pier, and its controller's log. Write the three matchers and the rest of the cfg, so that the morning log is accepted and the evening one is not.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 14-02, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "14-02 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 14-02-a
q: Why is a TraceSpec's acceptance check an invariant that fails, TraceUnfinished == l < Len(Trace)?
a: Acceptance asks whether some behavior reaches the end of the log, an existence question. TLC answers those through a counterexample: claim no behavior gets there, and a violation means one does.
```

```card
id: 14-02-b
q: A replay finds no violation, and TLC's depth is k. Which record is the first divergence, and why?
a: Record k. l starts at 0 and every step adds one, so the deepest states, at level k, have matched records 1 to k - 1, and nothing matches record k.
```
