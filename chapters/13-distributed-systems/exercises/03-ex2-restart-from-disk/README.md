---
id: 13-03-ex2
tier: core
minutes: 8
lesson: 13-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-03-ex2 · Restart from disk

**Tier:** core. **Time:** about 8 minutes.

Servers crash. `LeaderElection.tla` now has a `Restart(s)` action, a crash followed at once by a restart, and it is a placeholder. The comments on the variables say which ones a server keeps on disk and which ones live only in memory.

1. Run `./tla check 13-03-ex2`. The grader passes with a coverage gap: `Restart` never fires. Your cfg stops with an error: a constant has no value.
2. Fill gap g1 in `LeaderElection.tla`: what a restarted server still knows, and what it has forgotten. It comes back as a follower.
3. Fill gap g1 in `LeaderElection.cfg`. Its checks are fixed below the gap; you write the model: the behavior spec, three servers, two terms, and your deadlock setting, with a comment that gives a reason about the system and says what the setting would also hide.
4. Run the check until both cfgs pass with full coverage and every witness reached.

`LeaderElection.grader.cfg` is the course's check of your `Restart`. Beside `AtMostOneLeaderPerTerm` it checks `FollowersHoldNoVotes`, so a restart that keeps the votes it collected fails there. Leave it as it is. Then make the cheap mistake on purpose: let a restarted server forget whom it voted for. Read the trace and count how many times one server votes in one term.

Hints: `HINTS.md`, under "13-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/03-ex2-restart-from-disk/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-03-ex2` prints "goal met: pass".
