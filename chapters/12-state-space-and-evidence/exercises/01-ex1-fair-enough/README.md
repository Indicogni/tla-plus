---
id: 12-01-ex1
tier: warm-up
minutes: 5
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-01-ex1 · Fair enough

**Tier:** warm-up. **Time:** about 5 minutes.

Two of the folder's cfgs check the same model of `TwoPhaseCommit` with three participants: `TwoPhaseCommit.safety.cfg` checks invariants, and `TwoPhaseCommit.live.cfg` checks `Termination`, "every participant eventually learns the outcome".

1. Before you run anything, write two predictions in `NOTES.md`: will the two runs report the same number of distinct states, and what will the liveness run say?
2. Run `./tla check 12-01-ex1`. Read the liveness run's trace. It ends in a loop: which step repeats, and is anything in the spec forbidding it?
3. Fill gap g1 in `TwoPhaseCommit.tla`: `FairSpec` is `Spec` plus the assumption that a step that stays possible eventually happens.
4. Run the check again. Compare both runs' distinct and generated counts with your prediction.

Only `FairSpec` changes. Leave `Spec` alone: the safety check uses it, and invariants need no fairness.

Hints: `HINTS.md`, under "12-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/01-ex1-fair-enough/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

The safety cfg has no goal and keeps printing "expected outcome met: pass". The liveness cfg is the one that changes. Two more cfgs are the course's checks of your `FairSpec`. `TwoPhaseCommit.grader.cfg` asks whether the coordinator eventually decides, which a `FairSpec` that assumes `<>AllDecided` fails. `TwoPhaseCommit.abort.cfg` expects `EventuallyCommits` to fail, because a fair transaction may still abort; a `FairSpec` that forces a commit, or allows no behavior at all, makes it hold.

The liveness and grader cfgs must each print the line below, and the abort cfg "goal met: property EventuallyCommits".

Done when: `./tla check 12-01-ex1` prints "goal met: pass".
