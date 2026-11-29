---
id: 13-03-ex1
tier: warm-up
minutes: 5
lesson: 13-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-03-ex1 · Count the votes

**Tier:** warm-up. **Time:** about 5 minutes.

`LeaderElection.tla` is the lesson's election with the last step missing: candidates collect votes, and nobody ever takes office.

1. Run `./tla check 13-03-ex1`. The starter passes with a coverage gap. `AtMostOneLeaderPerTerm` holds in a cluster that never has a leader. That is the cheapest way to satisfy it.
2. Fill gap g1 in `LeaderElection.tla`: a candidate whose votes come from a majority of the servers becomes the leader of its term. The module already defines `Majority`.
3. Run the check until it passes with full coverage and `LeaderInLastTerm` reached.

Then try the threshold a tired engineer writes at the end of a long day: at least half the servers, rounded down. Predict the trace before you run it.

Hints: `HINTS.md`, under "13-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/03-ex1-count-the-votes/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-03-ex1` prints "goal met: pass".
