---
id: 15-04
title: False alarms
minutes: 40
track: core
lab: none
recall: [03-02-a, 00-03-a, 15-03-a]
skills: [counterexamples, evidence]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

One card from 03-02 (why an invariant's trace stops at the bad state), one from 00-03 (states and steps in a trace), and one from 15-03 (properties that kill nothing). Today the trace comes from a reviewer, not from TLC, and your job is to find out whether TLC agrees with it.

## COMMIT

A teammate's `Counter.tla` adds one to a shared counter under a lock: a worker acquires the lock, reads the counter, writes the value plus one, and releases. Its cfg passes `NoLostUpdate`. An AI reviewer disagrees. Its review, in `ai/9-false-alarm/output/MESSAGE.md`, says that `Release` frees the lock without checking who holds it, and gives a seven-record trace in which `w2` releases the lock `w1` holds, both workers read 0, and the counter ends at 1 after two writes. It suggests a fix.

You write the review's trace as data, one record per step, and make TLC follow it on the real `Counter.tla`, with deadlock checking on.

```commit
id: a
kind: choice
prompt: TLC replays the review's trace on the real Counter, one record per step. What does it report?
choice: x | A violation of NoLostUpdate in the last state, as the review says. | misc=trace-is-evidence
choice: y | A deadlock: the replay reaches a record the spec does not allow, and cannot go on. | correct
choice: z | A deadlock, which means Counter has a deadlock bug the review missed. | misc=deadlock-means-bug
feedback: x | The review is precise, and precision is not evidence. Every record has to be a step the spec allows, from the state the previous records left behind. Check the guard of the action in the third record.
feedback: z | The replay wrapper allows only the scripted steps. When the next record is not possible, nothing is, and TLC calls that a deadlock. It is a statement about the script, not about Counter, which has its own Finished step.
```

```commit
id: b
kind: choice
prompt: The item also replays the same trace on CounterAsClaimed, a copy of the counter whose Release has no guard, as the review describes it. Why?
choice: x | To check the script itself. | correct
choice: y | It is not needed: a stuck replay already refutes the review. | misc=stuck-replay-refutes
choice: z | To confirm that the reviewer's suggested fix works. | misc=trace-is-evidence
feedback: y | A replay gets stuck on any step the spec refuses, including one you mistyped: w1 where the review said w2, Write before Read. Without a run where the claimed behavior is allowed, you cannot tell "the spec refuses the review" from "the spec refuses my typo".
feedback: z | CounterAsClaimed is the counter with the flaw the review describes, not with its fix. The replay must run to the end there. Checking the fix would be a different question, about a bug you have not yet shown exists.
```

## LAB

This lab is 15-ai9. Open `chapters/15-distrust-fluent-specs/ai/9-false-alarm/README.md` and follow its first four numbered instructions: write the review's trace in `ClaimData.tla`, then run

```sh
./tla check 15-ai9
```

and read all three blocks. Before your first run, the teammate's cfg passes, as the review said:

:::expected 15-distrust-fluent-specs/ai/9-false-alarm/Counter

:::reveal a
A deadlock. On `CounterAsClaimed` the script runs to the end, and the last state has two writes and a count of 1, exactly as the review says: that cfg checks it, with `EndsAsReviewed`. On the real counter TLC follows `w1`'s `Acquire` and `Read`, then reaches the record where `w2` releases, and stops: `Release(w)` requires `pc[w] = "written"`, and `w2` has not even acquired. The review read `lock' = NoOne` in `Release` and missed the guard two lines above it.
:::

:::reveal b
To know what the deadlock means. Run on the counter as the review describes it, your script must replay to the end and finish in the review's last state; if it does, your script and the review describe the same behavior. Only then does a stuck replay on the real spec mean "the spec does not allow this behavior" rather than "I typed the trace wrong".
:::

## REASON

If you expected the violation, you treated a detailed trace as a checked one. It had the shape of TLC's output: numbered steps, variables, a final state that breaks the invariant. It had not been near TLC. And if you thought the stuck replay was enough on its own, ask what else gets stuck: a script with one worker's name mistyped does too. The run on `CounterAsClaimed` is what rules that out.

A trace is the most testable claim a reviewer can make. It says: here is a behavior; every step of it is allowed by `Next`; its last state breaks the property. Each part can be checked by machine, and none of it needs you to trust the reviewer, or to out-argue them.

:::fold Write something before opening: how would you settle the review without TLC? What does that cost, and where could you go wrong?
By hand: start from `Init`, apply each record's action, check its guard in the current state, compute the next state, and repeat. It is seven steps here, and you would probably notice `w2`'s missing `"written"`. On a real spec with twenty variables and a forty-step trace, you would make an arithmetic slip somewhere, and you would be most likely to slip exactly where the reviewer did, because you are reading the same lines.
:::

The replay wrapper turns the claim into a spec TLC can check. It adds one variable, `step`, the index of the next record, and allows exactly one kind of step: do what the current record says, and move on.

```tla src=chapters/15-distrust-fluent-specs/ai/9-false-alarm/MCClaimReal.tla
ScriptStep ==
    /\ step <= Len(Claim)
    /\ Do(Claim[step])
    /\ step' = step + 1
```

There are three outcomes, and each one means something different:

- **The script runs out.** `ClaimRunsOut` is violated in the last state: every record was a possible step, so this sequence of actions is possible. Compare its states with the claim's, and check the property in the last one.
- **A property fails on the way.** The behavior exists and breaks the property. The review is right, perhaps earlier than it said.
- **The replay gets stuck.** TLC reports a deadlock: from the state the records so far produced, the next record is not a step the spec allows. The behavior does not exist.

That reading holds here because each record fixes exactly one successor: given the action and the worker, `Counter`'s actions leave nothing to choose. If an action can choose, say a value to write, one choice can get stuck while another runs on, and TLC still reports the deadlock. Then put the claimed values in the record and check them in `Do`. The same goes for the claim's numbers: the records here carry only `a` and `w`, so a script that runs out shows the actions are possible, not that the variables take the values the review wrote down. The cfg for `CounterAsClaimed` checks the review's last state for that reason.

Two of the three outcomes say the behavior exists, and only one says it does not. The replay is not built to find against the claim. It asks one question, whether this behavior exists, and lets TLC answer from `Init` and `Next` alone. Nothing in the wrapper knows what the reviewer feared or what the teammate intended. That is what makes its answer worth sending back to either of them: a verdict neither side could steer is one both sides can accept.

:::math src=chapters/15-distrust-fluent-specs/ai/9-false-alarm/MCClaimReal.tla
A behavior of the wrapper is a behavior of `Counter` in which the `k`-th step is the action named by the `k`-th record. If no state satisfies `Do(Claim[step])` from the current one, `ScriptStep` is not enabled, the wrapper has no successor, and no behavior of `Counter` starts with those records.
:::

:::tlc src=chapters/15-distrust-fluent-specs/ai/9-false-alarm/MCClaimReal.cfg
TLC reports a deadlock when a reachable state has no successor under `Next`. In the replay wrapper that is the signal you want, so the cfg keeps deadlock checking on. With `CHECK_DEADLOCK FALSE`, a stuck replay would end in a pass, and a refuted claim would look like a confirmed one.
:::

Then calibrate. Not every alarm is false. In the Core exercise an AI reviewer says a car park's count can drift, gives a trace, and is right: the replay runs, and `CountMatches` fails on the way. The method does not take sides. It makes the claim and the spec meet, and reports which one gave way.

:::fold Write something before opening: the suggested fix, adding /\ lock = w to Release, is harmless here. Why not apply it anyway, to be safe?
Because "harmless" is a claim too, and a fix is a change someone must review, test and maintain. A fix for a bug that is not there also hides the real lesson: the reviewer misread the spec, so its next review deserves the same check. And in specs, as in code, a guard added "to be safe" can remove behaviors you needed, which an invariant check will never tell you.
:::

This is the trick from chapter 14 with a review instead of a log: trace validation asks whether a recorded run is a behavior of the spec, and so does this. The difference is who wrote the trace.

:::did-not-show
The replay shows that one claimed behavior is not a behavior of `Counter` with two workers. It does not show that `Counter` has no lost update; that is the teammate's cfg, which checks every reachable state of this one model. Neither run says anything about the code the spec describes.
:::

:::doesnt-buy
Refuting a claimed trace refutes that trace, not the reviewer's worry. A real bug may sit one step away from the claimed one. When a replay gets stuck, read why, and ask whether a nearby behavior does what the review feared. The teammate's own passing cfg, with its witnesses and coverage, is what answers that, in this model.
:::

## IN YOUR EDITOR

The replay wrappers are `MCClaimReal.tla` and `MCClaimAsClaimed.tla` in `chapters/15-distrust-fluent-specs/ai/9-false-alarm/`. You can reuse their shape for any claimed trace: a record per step, a `Do` that maps a record to an action, and `ClaimRunsOut`. Check this lesson's exercises with:

```sh
./tla check 15-04
```

The teammate's counter, with its witnesses:

{{output 15-distrust-fluent-specs/ai/9-false-alarm/Counter}}

## PRACTICE

**Warm-up.** A reviewer says a full buffer accepts one more item. Write the claim as a script and replay it.

**Core.** An AI reviewer says a garage's count can drift. Replay the claim. This time, be ready for the review to be right.

**AI item.** 15-ai9: the false alarm from this lesson, and a two-sentence reply to the reviewer.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 15-04, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "15-04 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 15-04-a
q: You replay a claimed trace on a spec. What do "runs out", "a property fails" and "deadlock" each mean?
a: Runs out: this sequence of actions is possible; compare its states with the claim. A property fails: the behavior exists and breaks it. Deadlock: some step is not allowed from the state before it, so the claimed behavior does not exist, when each record fixes exactly one successor.
```

```card
id: 15-04-b
q: Why replay a claimed trace on a model of the system as the claim describes it, as well as on the real spec?
a: To check the script against the claim: there it must run to the end and finish in the claim's last state. A stuck replay means the spec refuses the claim only if the same script gets that far where the claimed behavior is allowed.
```
