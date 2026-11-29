---
id: 09-01-ex2
tier: core
minutes: 8
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-01-ex2 · Split the requirement

**Tier:** core. **Time:** about 8 minutes.

`HelpDesk.tla` models a customer asking up to `Max` questions and a desk answering them. The desk manager's requirement is one sentence: "every question gets an answer, and nobody gets an answer to a question they did not ask." It has a safety half and a liveness half. You write each one. The liveness half needs `~>`, from lesson 09-02: do this exercise after 09-02.

1. Run `./tla check 09-01-ex2`. Everything passes, because both halves are `TRUE`. Note TLC's warning about a constant-level invariant.
2. Fill gap g1, `NoAnswerUnasked`: a state predicate over `asked` and `answered`.
3. Fill gap g2, `EveryQuestionAnswered`: a temporal formula. It is about every question that is asked, the second as much as the first. It is not a promise that the customer asks all `Max` of them.
4. Run the check. Seven cfgs run. `HelpDesk.cfg` and `HelpDesk.live.cfg` must pass on the real desk. `MCHelpDesk.eager.cfg` runs a desk that answers a question before anyone asks it; your safety half must fail there. `MCHelpDesk.lazy.cfg` runs the real desk with no fairness, and `MCHelpDesk.oneanswer.cfg` a desk that is reliable about the first answer only; your liveness half must fail on both. It must also fail on `MCHelpDesk.batch.cfg`, a desk that answers only once all `Max` questions are in, where the customer may stop after one. `MCHelpDesk.quiet.cfg` runs a desk where the customer may stop asking at any point, and every question asked is answered; your liveness half must pass there.

`MCHelpDesk.tla` is the course's check. Leave it as it is.

All seven cfgs must meet their goals: "goal met: pass" for `HelpDesk.cfg`, `HelpDesk.live.cfg` and `MCHelpDesk.quiet.cfg`, "goal met: violation NoAnswerUnasked" for `MCHelpDesk.eager.cfg`, and "goal met: property EveryQuestionAnswered" for `MCHelpDesk.lazy.cfg`, `MCHelpDesk.oneanswer.cfg` and `MCHelpDesk.batch.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/01-ex2-split-the-requirement/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-01-ex2` prints "goal met: property EveryQuestionAnswered".
