---
id: 09-01-ex2
tier: core
minutes: 8
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-01-ex2 · Split the requirement

**Tier:** core. **Time:** about 8 minutes.

`HelpDesk.tla` models a customer asking up to `Max` questions and a desk answering them. The desk manager's requirement is one sentence: "every question gets an answer, and nobody gets an answer to a question they did not ask." It has a safety half and a liveness half. The liveness half, `EveryQuestionAnswered`, is written for you, with an operator lesson 09-02 takes apart; this exercise is about which half is which, not about how to write liveness.

A product owner wants something TLC can check as an invariant, and offers a deadline instead of "sooner or later": "every question is answered before the customer asks the next one."

1. Run `./tla check 09-01-ex2`. Read the block for `MCHelpDesk.silent.cfg`: which half fails, and what does the desk do in its last state?
2. Fill gap g1, `NoAnswerUnasked`, the safety half: a state predicate over `asked` and `answered`.
3. Fill gap g2, `AnsweredBeforeNext`, the product owner's deadline. Ask the prefix judge's question first: if it were broken, could you point at one state? Then write it as a state predicate.
4. Run the check. Six cfgs run. `HelpDesk.cfg` checks the safety half on the real desk and `HelpDesk.live.cfg` the liveness half; both must pass. `MCHelpDesk.echo.cfg` runs a desk that answers the first question twice; your safety half must fail there. `HelpDesk.deadline.cfg` checks the deadline on the real desk, and `MCHelpDesk.impatient.cfg` on a desk of three questions whose customer waits for the first answer only and then asks freely; your deadline must fail on both. `MCHelpDesk.silent.cfg` runs a desk whose customer waits for each answer before asking again, and which may stop answering; both of your formulas must hold there, so that only the liveness half fails.

Before that second run, predict the verdict of `HelpDesk.deadline.cfg`. The real desk meets the manager's requirement. Does it meet the product owner's? And does the silent desk, which meets the deadline, meet the manager's?

`MCHelpDesk.tla` is the course's check. Leave it as it is.

All six cfgs must meet their goals: "goal met: pass" for `HelpDesk.cfg` and `HelpDesk.live.cfg`, "goal met: violation AnsweredBeforeNext" for `HelpDesk.deadline.cfg` and `MCHelpDesk.impatient.cfg`, "goal met: violation NoAnswerUnasked" for `MCHelpDesk.echo.cfg`, and "goal met: property EveryQuestionAnswered" for `MCHelpDesk.silent.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/01-ex2-split-the-requirement/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-01-ex2` prints "goal met: violation AnsweredBeforeNext".
