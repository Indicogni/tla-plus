---
id: 08-03-ex2
tier: core
minutes: 8
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex2 · Head of the line

**Tier:** core. **Time:** about 8 minutes.

A teammate replaced 08-01's set with a sequence and wrote in the pull request: "a queue, so the replica sees versions in order." `FinalIsLatest` still fails.

1. Run `./tla check 08-03-ex2`. Read the trace: from which position of `chan` does each `Apply` take its version?
2. Change gap g1 so that `Apply` takes only the version at the front of the sequence.
3. Run the check until it passes with both witnesses, `LatestApplied` and `AllDelivered`. If `./tla` says TLC threw an unexpected exception, read the raw log it names: TLC's own explanation is there.

Then write two sentences for the pull request: what made the teammate's sequence reorder, and what your version assumes about the real network.

Hints: `HINTS.md`, under "08-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/03-ex2-head-of-the-line/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-03-ex2` prints "goal met: pass".
