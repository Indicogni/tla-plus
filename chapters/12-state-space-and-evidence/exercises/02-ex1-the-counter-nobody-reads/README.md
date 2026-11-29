---
id: 12-02-ex1
tier: warm-up
minutes: 5
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex1 · The counter nobody reads

**Tier:** warm-up. **Time:** about 5 minutes.

`CountedCommit.tla` is `TwoPhaseCommit` with a step counter for the metrics dashboard, and transactions that restart forever. The counter never repeats, so the reachable states never run out. A teammate made the check finish with `CONSTRAINT TickCap`, which stops after three steps.

1. Run `./tla check 12-02-ex1`. It finishes, and `./tla` reports a coverage gap. Which action never fires, and why can it not fire within three steps?
2. Fill gap g1 in `CountedCommit.tla`: `Protocol` is the tuple of variables TLC should compare when it decides whether it has seen a state before. Leave out the variable nothing reads.
3. Fill gap g1 in `CountedCommit.cfg`: replace the cap with `VIEW Protocol`.
4. Run the check again. Before you do, predict the distinct count: compare it with `TwoPhaseCommit.n3` in `specs/`.

The cfg has two witnesses. `VotedThenAborted` needs a participant's yes vote on the network when it learns of an abort, which a view that forgets the messages cannot tell apart from a participant that never voted.

Hints: `HINTS.md`, under "12-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/02-ex1-the-counter-nobody-reads/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 12-02-ex1` prints "goal met: pass".
