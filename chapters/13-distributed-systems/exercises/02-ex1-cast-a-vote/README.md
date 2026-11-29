---
id: 13-02-ex1
tier: warm-up
minutes: 5
lesson: 13-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-02-ex1 · Cast a vote

**Tier:** warm-up. **Time:** about 5 minutes.

`SingleDecree.tla` is the lesson's agreement protocol with the vote taken out. Acceptors promise, leaders propose, and nobody ever votes.

1. Run `./tla check 13-02-ex1`. Both cfgs pass with a coverage gap: `Agreement` holds, because nothing is ever chosen. Why does TLC's verdict alone not tell you that?
2. Fill gap g1: acceptor `a` votes for ballot `b`'s proposal, once `b` has one. It never votes in a ballot older than one it has promised, and voting in `b` counts as joining `b`.
3. Run the check until both cfgs pass with full coverage and `ChosenTwice` reached.

`SingleDecree.grader.cfg` is the course's check of your `Accept`. Beside `Agreement` it checks `VotesFollowProposals`: every vote is for its ballot's proposal, and an acceptor that voted in a ballot has joined it. Leave it as it is. A guard that stops an acceptor voting twice in one ballot is harmless and changes nothing here: `votes` is a set, so a second identical vote adds nothing.

Then delete the guard that compares `promised[a]` with `b`, and run again. Read the trace and find the acceptor that broke its promise.

The lesson's `specs/SingleDecree.tla` has an `Accept` of its own; write yours before you open it.

Hints: `HINTS.md`, under "13-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/02-ex1-cast-a-vote/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-02-ex1` prints "goal met: pass".
