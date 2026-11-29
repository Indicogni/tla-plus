---
id: 13-05-ex1
tier: warm-up
minutes: 5
lesson: 13-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-05-ex1 · The new leader has it all

**Tier:** warm-up. **Time:** about 5 minutes.

`StateMachineSafety` says no two committed entries clash. Raft's argument for it rests on a stronger claim about leaders: once an entry is committed, every later leader already holds it. Write that claim down.

1. Run `./tla check 13-05-ex1`. Every cfg passes: the starter's `LeaderCompleteness` is `TRUE`, and TLC warns that it is a constant-level formula.
2. Fill gap g1 in `RaftLite.tla`: a leader of the newest term holds every committed entry, at its index. `committed` holds pairs `<< index, term >>`.
3. Run the check. `RaftLite.cfg` must pass on the real protocol. The seven `MCRaftLite` cfgs run broken clusters, and on each your claim must fail. The comment at the top of each cfg says what its cluster breaks.

Leave `MCRaftLite.tla` and its cfgs as they are. Before you fill the gap, decide why the claim is about a leader of the newest term, and not about every leader.

Hints: `HINTS.md`, under "13-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/05-ex1-the-new-leader-has-it-all/`; open it after you have a passing answer of your own.

Every cfg must meet its goal: "goal met: pass" for `RaftLite.cfg`, and "goal met: violation LeaderCompleteness" for the seven others. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-05-ex1` prints "8 of 8 checks met their expected outcome".
