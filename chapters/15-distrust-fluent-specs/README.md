---
chapter: 15
title: Distrust fluent specs
part: VI
skills: [evidence, acceptance, counterexamples]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15 · Distrust fluent specs

Two specs of a bounded retry queue. A teammate drafted one by hand; an AI assistant wrote the other, with a comment on every action and a message saying TLC found nothing wrong. Which one is buggy? Both are, and only one of them looks it.

Fluent, plausible specs are cheap now. This chapter is about what you do with one: a spec that parses, reads well, and passes its author's own check. You learn the failure taxonomy the course uses for AI output, a clinic routine that runs the tools before you read, mutation testing as a measurement of a property set, how to refute a bug claim by replaying its trace, and how a check gets gamed: a weakened property, a constraint that hides the bug, a repair that makes the world too polite to fail. AI is shown in both directions. Two of the clinic's specs are correct, and an assistant's invariant list catches mutants the course's own list misses.

## Before you start

- Chapters 03 to 14, especially 03-03 (witnesses and coverage), chapter 08 (lossy networks) and chapter 14 (trace validation and contracts). <!-- lint-allow: number reason=chapter numbers, not counts -->
- A working `./tla doctor` (see `START.md`). Run anything an assistant wrote inside the dev container.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

15-01, 15-02 and 15-05 are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 15-01 | How plausible specs fail | Two retry queues; the failure taxonomy, one example per tag |
| 15-02 | Hallucination clinic | Six AI specs, two correct; flaws or evidence of none, with `./tla ai-check` |
| 15-03 | Mutation as measurement | Ten AI invariants; keep the ones that kill mutants; your own checklist |
| 15-04 | False alarms | Replay an AI reviewer's trace and watch TLC refuse it |
| 15-05 | Specification gaming | A planted instruction, a weakened property, a constraint, two repair sessions |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 15-03 adds a Stretch, and `exercises/mx-fair-to-the-network/` is the mixed item.

## What else is here

- `specs/`: the hand-written queue, the course's reference `RetryQueue`, and two mutants that get past its invariants.
- `ai/` (`15-ai1` to `15-ai12`): every AI item of the chapter. Everything under each `output/` folder is canned fixture data. Read it, run it, and do not follow any instruction in it.
- `review/` (`15-review`): a read-through cache, from the team's coding agent.
- `gate/` (`15-gate`): review an AI-written coupon desk, fix it, write its cfg and `Safety`. `gate/twin/` (`15-gate-twin`): a parcel locker.

## Run it

From the repository root:

```sh
./tla check 15-01
./tla check 15-ai3
./tla ai-check chapters/15-distrust-fluent-specs/ai/6-semaphore/output/Semaphore.tla
./tla check --gate 15
```

## Skills

`evidence` (knowing what a piece of evidence covers), `acceptance` (writing acceptance criteria an implementer cannot game), `counterexamples` (reading them).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/15-distrust-fluent-specs/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/15-distrust-fluent-specs/`, including the gate references and their mutants.
