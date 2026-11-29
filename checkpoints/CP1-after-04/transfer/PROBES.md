<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 transfer · Two old questions in new clothes

**Time:** about 5 minutes. No tools. Do these first, before any other part of the checkpoint: the other parts touch the same ideas, and a probe answered after them measures what you read a minute ago, not what you kept.

Each probe is a prediction you have already made once, in an earlier chapter, with the surface and the options changed. Commit to an answer and a confidence (60, 75 or 90 %).

**Probe 1.** `Lift` is a spec of a lift. It starts at the ground floor with its doors shut, and its `Next` moves it up or down a floor, or opens or closes its doors. A teammate writes `StuckLift`: the same variables, the same initial state, and one action that leaves every variable as it is. You ask TLC to check `Lift`'s whole spec as a property of `StuckLift`. What does it report?

- w) A deadlock: nothing in `StuckLift` can ever change, so TLC has nowhere to go.
- x) No violation.
- y) A violation on the first step: a lift that never moves is not doing what `Lift` describes.

Your answer: ________  Confidence: 60 / 75 / 90 %

**Probe 2.** A print server counts the jobs in its queue in `jobs`, which starts at 0. Its only action is

```tla
jobs < 3 => jobs' = jobs + 1
```

You run TLC on the spec. What does it report?

- w) It counts up to 3, then stops with an error.
- x) A deadlock at 3: once the left side is false, the action cannot happen.
- y) No violation: when `jobs` reaches 3, the count stays where it is.

Your answer: ________  Confidence: 60 / 75 / 90 %

Answers: `solutions/checkpoints/CP1-after-04/transfer/PROBE-ANSWERS.md`. Open them only after you have answered `classify/QUESTIONS.md`, which tests some of the same ideas.
