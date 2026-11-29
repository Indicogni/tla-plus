---
id: 15-03-ex1
tier: warm-up
minutes: 5
lesson: 15-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-03-ex1 · Kill the survivor

**Tier:** warm-up. **Time:** about 5 minutes.

A turnstile with a headcount. `MCTurnstile.tla` holds a mutant that survives `TypeOK`: `Push` takes the credit and forgets to count the person. Every counter stays in range, so a type check cannot tell. Your job is a property that can. A second mutant in the same file counts each person at the coin slot instead of at the arm: right by the end, wrong in between.

1. Run `./tla check 15-03-ex1`. All three cfgs pass, the mutants' included, because `Accounted` is `TRUE`.
2. Fill gap g1 in `Turnstile.tla`: one equation between the three counters that every real step keeps true and each mutant's step breaks.
3. Run the check. `Turnstile.cfg` must pass on the real turnstile; `MCTurnstile.cfg` and `MCTurnstile.early.cfg` must each report a violation.

Leave `MCTurnstile.tla` and its cfgs as they are.

Hints: `HINTS.md`, under "15-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/03-ex1-kill-the-survivor/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: pass" for `Turnstile.cfg`, and "goal met: violation Accounted" for `MCTurnstile.cfg` and `MCTurnstile.early.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 15-03-ex1` prints "goal met: violation Accounted".
