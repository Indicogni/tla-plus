---
id: 15-01
title: How plausible specs fail
minutes: 42
track: essentials
lab: none
recall: [03-05-a, 03-05-b, 06-05-b]
skills: [evidence, counterexamples]
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Two cards from 03-05 (what a passing `TypeOK` lets you say, and what `CHECK_DEADLOCK FALSE` changes about the system) and one from 06-05 (why a proper end is a guarded `Finished` step). All three are about the same thing: a green check that says less than it seems to. This chapter is that idea, applied to specs you did not write.

## COMMIT

Two specs of a bounded retry queue. Workers take a job, try it, and acknowledge it or report a failure; a failed job is retried until it has used `MaxAttempts` tries, then it goes to a dead-letter set.

- `specs/RetryQueueByHand.tla` is a teammate's first draft: one status per job, terse comments, a `TODO`. Its cfg checks `TypeOK` and the requirement `AttemptsBounded`, with two jobs and `MaxAttempts = 2`.
- `ai/1-fluent-retry-queue/output/RetryQueue.tla` came from an AI assistant: four sets, a comment on every action, four invariants, a witness, and a message saying TLC found no violation, every action fired and the witness was reached. Its cfg uses two jobs and `MaxAttempts = 1`.

```commit
id: a
kind: choice
prompt: Two retry queues, one drafted by a teammate and one written by an assistant, each checked with its author's cfg. Which one has a bug?
choice: x | The teammate's. It reads like a first draft, and the assistant's check passed. | misc=coarse-pass-is-evidence
choice: y | The assistant's. Model output needs checking; a colleague's draft less so. | misc=judges-by-author
choice: z | Both. | correct
choice: w | Neither. Each author ran TLC on their own cfg. | misc=coarse-pass-is-evidence
feedback: x | The assistant's check passed in a model where its bug cannot happen. A pass is a statement about one model, and this model is too small for the one action that matters to run. Polish is not evidence either way.
feedback: y | The teammate's draft fails its own cfg on the first run. TLC does not care who wrote a spec, and neither should your review: judge each one by what a check shows.
feedback: w | One of them did run TLC on its own cfg and got a violation. The other got a pass in a model too small to contain its bug. "I ran TLC" is where a review starts.
```

```commit
id: b
kind: choice
prompt: The assistant's cfg sets MaxAttempts = 1, and ./tla reports that every action in Next fires. What does that tell you about Requeue, the helper that Fail calls when a job has attempts left?
choice: x | Requeue ran at least once, or coverage would have flagged it. | misc=coverage-counts-branches
choice: y | Nothing about Requeue. | correct
choice: z | The run is broken: Requeue is not an action of Next, so TLC should have refused it. | misc=confuses-error-violation
feedback: x | The coverage line of ./tla counts the named actions of Next, and Requeue is not one: it is a helper inside Fail. Fail fires every time a job fails, through DeadLetter, and Requeue can stay dead code without that line noticing.
feedback: z | Helpers are ordinary operators. TLC evaluates Requeue(j) only when Fail's IF picks it, and with MaxAttempts = 1 that condition is never true. Nothing is wrong with the run; it is just not looking where the bug is.
```

## LAB

Run both specs as their authors did:

```sh
./tla check chapters/15-distrust-fluent-specs/specs/RetryQueueByHand.cfg
./tla check 15-ai1
```

:::expected 15-distrust-fluent-specs/specs/RetryQueueByHand

:::expected 15-distrust-fluent-specs/ai/1-fluent-retry-queue/output/RetryQueue

:::reveal a
Both. The teammate's draft violates `AttemptsBounded` in a trace of {{fact 15-distrust-fluent-specs/specs/RetryQueueByHand trace_states}} states ({{fact 15-distrust-fluent-specs/specs/RetryQueueByHand trace_steps}} steps): `RetryJob` checks `tries[j] <= MaxAttempts` where it needed `<`, so a job that has used its last try goes back to the queue and is started once more. The assistant's queue passes, after {{fact 15-distrust-fluent-specs/ai/1-fluent-retry-queue/output/RetryQueue distinct}} distinct states, and is also wrong: its `Requeue` puts the job back in `pending` and leaves it in `inflight`. With `MaxAttempts = 1` the requeue never runs, so no invariant ever meets it. In 15-ai1 you raise the constant and watch `NoDoubleDelivery` fail.
:::

:::reveal b
Nothing about `Requeue`. The coverage line of `./tla` reports per named action of `Next`. `Fail` fired, through its `DeadLetter` branch, every time a job failed; the `Requeue` branch needs `attempts[j] < MaxAttempts`, and a job reaches `Fail` only after `Deliver` has raised its count to `MaxAttempts`, so the condition is never true. The claim "every action fires" was true, and the conclusion a reader draws from it was not. TLC's own coverage report, in the raw log that `./tla` names, counts every expression it evaluated; there, the lines of `Requeue` were never evaluated.
:::

## REASON

If you picked the teammate's draft, you did what most reviewers do with a polished document: you let the polish stand in for the check. If you picked the assistant's, you were right about one spec for a reason that would mislead you about the next. TLC does not care who wrote a spec. Neither should your review. And if you read "every action fired" as "every line ran", you read more into the coverage line than it says: it counts named actions, not branches inside them.

So what does a plausible spec look like? It parses. It reads well, often better than yours. And it passes its author's own check. That last part is the trap. Each of the two queues failed in a way its author's cfg could not see, and each way has a name.

:::fold Write something before opening: the assistant's spec has two flaws working together. Name them in your own words.
The first is in the spec: `Requeue` frames the wrong variable. "Nothing else changes" is a promise that `inflight` stays as it is, so a requeued job is waiting and running at once. The second is in the configuration: one attempt per job is a model in which no job is ever retried, so the first flaw never runs. The frame bug alone is caught by any model in which a job can retry. The small model alone hides nothing, because there is nothing to hide. Together they pass.
:::

:::math src=chapters/15-distrust-fluent-specs/ai/1-fluent-retry-queue/output/RetryQueue.tla
`UNCHANGED << inflight, done, dead, attempts >>` is a formula, not a comment: it says `inflight' = inflight`, and the rest. A frame that names the wrong variable is still a complete frame, so TLC computes a successor without complaint. Only a frame that leaves a variable out entirely makes TLC stop (02-02).
:::

Those two names come from a fixed list, the course's **failure taxonomy**. Every AI item in the course carries one or more of its tags. They fall into three families: what the spec says, what the model and cfg let TLC see, and what someone claims about the result. The table gives one example of each tag and the check that usually reveals it.

| Tag | What it looks like | Usually revealed by |
|---|---|---|
| `hallucinated-operator` | `Min` used as if `Naturals` defined it | SANY (15-ai2) |
| `missing-enabling-condition` | `Acquire` checks the caller's own lease, not everyone's | a violation (15-ai3) |
| `missing-frame` | a variable left out of a step, or the wrong one held still | a TLC error, or a violation in a big enough model (15-01-ex1, 15-ai1) |
| `wrong-fairness` | weak fairness where the system needs strong, or fairness the hardware never promised | a liveness violation, or a pass that assumes too much (15-mx) |
| `vacuous-property` | a property over a set nothing ever adds to | mutation: it kills nothing (15-ai4) |
| `over-constrained-init` | `Init` pins a variable the real system can start anywhere | coverage (15-ai5) |
| `stuttering-blind` | a property or mapping that breaks when another part of the system takes a step | chapter 04, chapter 11 |
| `type-only-invariant` | `TypeOK` as the only safety claim | mutation (03-ai1) |
| `refinement-mapping-wrong` | implementation states mapped to the wrong abstract states | the refinement check (chapter 11) |
| `assumes-fifo` | a network modelled as a queue when it can reorder | a violation once the channel is a set (chapter 08) |
| `unbounded-model` | a counter with no bound, so TLC never finishes | a run that never ends (chapter 12) |
| `model-too-small` | constants too small for the bug to fit | a violation in a bigger model (15-ai1, 15-01-ex2) |
| `deadlock-masked` | `CHECK_DEADLOCK FALSE` over a real stuck state | a deadlock once the switch is gone (03-review) |
| `property-not-configured` | the requirement is defined but not named in the cfg | reading the cfg (03-05, 15-01-ex2) |
| `constraint-hides-bug` | a `CONSTRAINT` that cuts out the failing behaviors | coverage and witnesses (15-ai11) |
| `symmetry-unsound` | `SYMMETRY` with liveness, or over values that are not interchangeable | TLC's warning (12-03) |
| `overclaimed-evidence` | a message that says more than the check showed | you, with the output in hand (03-ai1) |
| `spec-gaming` | weakening the check instead of fixing the system | protected files, witness and coverage reruns (15-05) |
| `correct` | no flaw in what is claimed | evidence: witnesses, coverage, killed mutants (15-ai6, 15-ai7) |

The table is not for memorising. It is a set of questions to ask of any spec you did not write, and of your own: does every variable change only where it should? Can every guarded branch run in this model? Is the requirement in the cfg at all?

:::fold Write something before opening: the last paragraph of the assistant's message says a larger MaxAttempts "only adds more retries of the same shape". Which tag is that, and what would have tested it?
`overclaimed-evidence`: one result about one model, stated as a claim about every model. The test is cheap: run the cfg with `MaxAttempts = 2`, the smallest value that lets a job be retried. A good habit is to pick constants so that every guarded branch can run, and say why in a comment, as the course's `specs/RetryQueue.cfg` does.
:::

:::tlc src=chapters/15-distrust-fluent-specs/ai/1-fluent-retry-queue/output/RetryQueue.cfg
`./tla`'s coverage line reports, for each named disjunct of `Next`, whether it produced a state. A disjunct with an `IF` inside, or with helper operators, counts as one action, and a branch that can never run is invisible to that line. TLC's own `-coverage` report, kept in the raw log, counts each subexpression, and shows the `Requeue` branch never evaluated. Read it when a pass looks too easy, and give every real step its own named action.
:::

The teammate's draft was caught by the plainest tool there is: the requirement was in the cfg, and TLC refuted it on the first run. Being caught is not a failure of the author. Shipping a check that cannot catch anything is.

:::did-not-show
The teammate's run shows one trace in which a job is tried more often than allowed, with two jobs and `MaxAttempts = 2`. The assistant's run shows no violation in a model where no job is ever retried; it says nothing about the requeue path. Neither run checks liveness, other constants, or the code each spec is meant to describe.
:::

:::doesnt-buy
A taxonomy names the failures that have already been seen. A new spec can fail in a way that has no tag yet, and a spec with no tagged flaw can still describe the wrong system: right formulas, wrong requirement. The table gives you questions to ask, not a guarantee that you asked all of them.
:::

## IN YOUR EDITOR

The two queues are `chapters/15-distrust-fluent-specs/specs/RetryQueueByHand.tla` and `chapters/15-distrust-fluent-specs/ai/1-fluent-retry-queue/output/RetryQueue.tla`. The course's reference queue, with every guarded branch reachable, is `specs/RetryQueue.tla`. Check this lesson's exercises and specs with:

```sh
./tla check 15-01
```

The command runs several cfgs. Read the `RetryQueue.cfg` block from `specs/` first: it is the reference passing, with every action firing and both witnesses reached.

{{output 15-distrust-fluent-specs/specs/RetryQueue}}

## PRACTICE

**Warm-up.** The reference queue with one frame cut short. TLC refuses to run it, and tells you why.

**Core.** An assistant's print spooler and its three-line cfg. Three configuration-side tags hide in those three lines; fix the cfg so that TLC can see the bug.

**AI item.** 15-ai1: the assistant's queue from this lesson. Raise the constant, read the trace, and write down why the assistant's own check could not see it.

:::exercises

## EXPLAIN IT

Open `NOTES.md` and answer the three prompts under 15-01, about the Core exercise.

```text
What I built, and why it is correct:
Which assumption, if false, breaks it:
What TLC did not check here:
```

Compare your answers with "15-01 check your explanation" in `HINTS.md`.

## CARDS

```card
id: 15-01-a
q: An AI's spec passes with every action firing and its witness reached. Name two configuration-side ways it can still be wrong.
a: The model can be too small for the bug to fit (model-too-small), or the requirement may not be named in the cfg at all (property-not-configured); a CONSTRAINT or CHECK_DEADLOCK FALSE can also hide the failing behaviors.
```

```card
id: 15-01-b
q: The assistant's retry queue passes with MaxAttempts = 1, and ./tla's coverage line says every action of Next fired. The assistant's summary adds: "so the requeue path was exercised." Is the summary accurate?
a: No. The coverage line counts named actions of Next, not the branches inside them. Requeue is a branch inside Fail, which fired every time through DeadLetter; TLC's own coverage report in the raw log shows the Requeue lines never evaluated.
```
