---
id: 13-05-ex2
tier: core
minutes: 8
lesson: 13-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-05-ex2 · Commit on a majority

**Tier:** core. **Time:** about 8 minutes.

`RaftLite.tla` replicates entries and never commits any. `Commit(l, i)` is a placeholder.

1. Run `./tla check 13-05-ex2`. The grader passes with a coverage gap: with nothing committed, `StateMachineSafety` has nothing to compare. Your cfg stops with an error: a constant has no value.
2. Fill gap g1 in `RaftLite.tla`. Leader `l` marks its first `i` entries committed, not only entry `i`. It needs a quorum of servers, each holding `l`'s entry at index `i`. Entry `i` itself must be from `l`'s own term: an older entry is committed only by committing a newer one after it.
3. Fill gap g1 in `RaftLite.cfg`. Its checks are fixed below the gap; you write the model: the behavior spec, three servers, `MaxTerm = 2`, `MaxLog = 2`, and your deadlock setting, with a reason about the system.
4. Run the check until both cfgs pass with full coverage and `CommittedAcrossTerms` reached.

`RaftLite.grader.cfg` is the course's check of your `Commit`. It allows four terms, not two, so a `Commit` without the own-term condition can pass your cfg and still fail there; the stretch, 13-05-ex3, asks why the bigger model matters. It also checks `CommittedIsPrefix`, which a `Commit` that marks only entry `i` breaks. Leave it as it is.

Two conditions you may add change nothing in this model, and the grader cannot tell: that `l` is still a leader, and that each quorum member is in `l`'s term. The lesson's `specs/RaftLite.tla` writes the second one. A follower that holds an entry of `l`'s term got it from `l`, in `l`'s term, so the own-term condition already covers it; real Raft counts the same followers.

Hints: `HINTS.md`, under "13-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/05-ex2-commit-on-a-majority/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-05-ex2` prints "goal met: pass".
