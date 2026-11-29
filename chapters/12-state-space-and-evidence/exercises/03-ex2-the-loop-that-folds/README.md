---
id: 12-03-ex2
tier: core
minutes: 8
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-03-ex2 · The loop that folds

**Tier:** core. **Time:** about 8 minutes.

`Failover.tla` models a client's write waiting for a leader among three replicas. The leader may apply it; any other replica may take over the lead first. Every replica is weakly fair. A teammate wrote the liveness cfg by copying the safety cfg, `SYMMETRY` line and all.

1. Run `./tla check 12-03-ex2`. Three cfgs run, and all pass, because `WriteLands` is `<>TRUE` for now.
2. Fill gap g1 in `Failover.tla`: the client's requirement, "the write is applied, sooner or later".
3. Run again, and read TLC's warning on `MCFailover.live.cfg`. Then decide about gap g1 in `MCFailover.live.cfg`: does the `SYMMETRY` line belong in a liveness check?
4. Run again and read the lasso. Which replicas take part in the loop?

The course's `Failover.grader.cfg` checks your `WriteLands` on a repaired design in which no takeover happens, where it must pass. A property that cannot be satisfied fails there. Leave the grader and `MCFailover.cfg` as they are.

Hints: `HINTS.md`, under "12-03-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/03-ex2-the-loop-that-folds/`.

All three cfgs must meet their goals: "goal met: property WriteLands" for `MCFailover.live.cfg`, and "goal met: pass" for the other two.

Done when: `./tla check 12-03-ex2` prints "goal met: property WriteLands".
