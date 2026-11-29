---
id: 12-04-ex2
tier: core
minutes: 8
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-04-ex2 · Staging passed

**Tier:** core. **Time:** about 8 minutes.

`Election.tla` is one election term: every node casts one vote, and a node with a quorum of votes declares itself leader. The team's quorum rule is "at least half of the cluster". Their check runs the staging cluster's three nodes and passes, and the release notes say "leader election verified". Production will run a different number of nodes.

1. Run `./tla check 12-04-ex2`. It passes, with every action firing and the witness reached.
2. Fill gap g1 in `Election.cfg`: check the cluster sizes the team might really run, one at a time. Before each run, write in `NOTES.md`, under 12-04, which size you chose, why, and what you predict.
3. Read the trace. How many votes did each leader get, and why did both count as a quorum?
4. In `NOTES.md`, write the claim the staging check really supported, in the form 12-04 used, and one sentence on why a model with three nodes could never have shown this bug.

Do not fix `Quorum`. The exercise is about which model shows the bug, and about the claim.

Hints: `HINTS.md`, under "12-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/04-ex2-staging-passed/`.

Done when: `./tla check 12-04-ex2` prints "goal met: violation OneLeader".
